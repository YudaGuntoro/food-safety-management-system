using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.EntityFrameworkCore;

namespace FoodSafetyManagementSystem.Repository.SparepartOrderRepository;

public class SparepartOrderRepository : ISparepartOrderRepository
{
    private static readonly SparepartOrderStatus[] ActiveStatuses =
    [
        SparepartOrderStatus.REQUESTED,
        SparepartOrderStatus.APPROVED,
        SparepartOrderStatus.ORDERED,
        SparepartOrderStatus.PARTIAL_RECEIVED
    ];

    private readonly FoodSafetyManagementSystemDbContext Context;

    public SparepartOrderRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

    public async Task<List<SparepartOrder>> GetSparepartOrdersAsync(int? sparepartId, SparepartOrderStatus? status, string? search)
    {
        var query = IncludeOrderDetails(Context.SparepartOrders.AsNoTracking());

        if (sparepartId.HasValue)
        {
            query = query.Where(x => x.SparepartId == sparepartId.Value);
        }

        if (status.HasValue)
        {
            query = query.Where(x => x.Status == status.Value);
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(x =>
                x.OrderNumber.Contains(search) ||
                (x.Sparepart != null && (x.Sparepart.PartCode.Contains(search) || x.Sparepart.PartName.Contains(search))) ||
                (x.WorkOrder != null && x.WorkOrder.WoNumber.Contains(search)));
        }

        return await query
            .OrderBy(x => ActiveStatuses.Contains(x.Status) ? 0 : 1)
            .ThenByDescending(x => x.RequestedAt)
            .ToListAsync();
    }

    public Task<SparepartOrder?> GetSparepartOrderAsync(int id)
    {
        return IncludeOrderDetails(Context.SparepartOrders.AsNoTracking()).FirstOrDefaultAsync(x => x.Id == id);
    }

    public async Task<SparepartOrder> CreateSparepartOrderAsync(SparepartOrder order)
    {
        if (order.RequestedQty <= 0)
        {
            throw new InvalidOperationException("Qty pengajuan sparepart harus lebih besar dari 0.");
        }

        if (!await Context.Spareparts.AnyAsync(x => x.Id == order.SparepartId))
        {
            throw new InvalidOperationException("Sparepart tidak ditemukan.");
        }

        if (order.WorkOrderId.HasValue && !await Context.WorkOrders.AnyAsync(x => x.Id == order.WorkOrderId.Value))
        {
            throw new InvalidOperationException("Work Order tidak ditemukan.");
        }

        var activeOrderExists = await Context.SparepartOrders.AnyAsync(x =>
            x.SparepartId == order.SparepartId &&
            ActiveStatuses.Contains(x.Status));
        if (activeOrderExists)
        {
            throw new InvalidOperationException("Sparepart masih memiliki pengajuan/order aktif.");
        }

        var now = DateTime.Now;
        order.Id = 0;
        order.OrderNumber = string.IsNullOrWhiteSpace(order.OrderNumber)
            ? await GenerateOrderNumberAsync()
            : order.OrderNumber;
        order.Status = SparepartOrderStatus.REQUESTED;
        order.ReceivedQty = 0;
        order.RequestedAt = now;
        order.CreatedAt = now;
        order.UpdatedAt = now;

        Context.SparepartOrders.Add(order);
        await Context.SaveChangesAsync();
        await LoadOrderDetailsAsync(order);
        return order;
    }

    public async Task<SparepartOrder?> ApproveSparepartOrderAsync(int id, SparepartOrderApproveRequest request)
    {
        var order = await GetTrackedOrderAsync(id);
        if (order == null)
        {
            return null;
        }

        EnsureStatus(order, SparepartOrderStatus.REQUESTED);
        var approvedQty = request.ApprovedQty ?? order.RequestedQty;
        if (approvedQty <= 0 || approvedQty > order.RequestedQty)
        {
            throw new InvalidOperationException("Approved qty harus lebih besar dari 0 dan tidak boleh melebihi requested qty.");
        }

        var now = DateTime.Now;
        order.Status = SparepartOrderStatus.APPROVED;
        order.ApprovedQty = approvedQty;
        order.ApprovedBy = request.ApprovedBy;
        order.ApprovedAt = now;
        MergeNotes(order, request.Notes);
        order.UpdatedAt = now;

        await Context.SaveChangesAsync();
        await LoadOrderDetailsAsync(order);
        return order;
    }

    public async Task<SparepartOrder?> RejectSparepartOrderAsync(int id, SparepartOrderRejectRequest request)
    {
        var order = await GetTrackedOrderAsync(id);
        if (order == null)
        {
            return null;
        }

        if (order.Status is not (SparepartOrderStatus.REQUESTED or SparepartOrderStatus.APPROVED))
        {
            throw new InvalidOperationException("Sparepart order hanya bisa rejected dari status REQUESTED atau APPROVED.");
        }

        var now = DateTime.Now;
        order.Status = SparepartOrderStatus.REJECTED;
        order.RejectedBy = request.RejectedBy;
        order.RejectedAt = now;
        MergeNotes(order, request.Notes);
        order.UpdatedAt = now;

        await Context.SaveChangesAsync();
        await LoadOrderDetailsAsync(order);
        return order;
    }

    public async Task<SparepartOrder?> MarkSparepartOrderOrderedAsync(int id, SparepartOrderMarkOrderedRequest request)
    {
        var order = await GetTrackedOrderAsync(id);
        if (order == null)
        {
            return null;
        }

        if (order.Status is not (SparepartOrderStatus.REQUESTED or SparepartOrderStatus.APPROVED))
        {
            throw new InvalidOperationException("Sparepart order hanya bisa masuk ORDERED dari status REQUESTED atau APPROVED.");
        }

        var now = DateTime.Now;
        order.Status = SparepartOrderStatus.ORDERED;
        order.ApprovedQty ??= order.RequestedQty;
        order.ApprovedAt ??= now;
        order.OrderedBy = request.OrderedBy;
        order.OrderedAt = now;
        order.Supplier = string.IsNullOrWhiteSpace(request.Supplier) ? order.Supplier : request.Supplier;
        order.PoNumber = string.IsNullOrWhiteSpace(request.PoNumber) ? order.PoNumber : request.PoNumber;
        order.Eta = request.Eta ?? order.Eta;
        MergeNotes(order, request.Notes);
        order.UpdatedAt = now;

        await Context.SaveChangesAsync();
        await LoadOrderDetailsAsync(order);
        return order;
    }

    public async Task<SparepartOrder?> ReceiveSparepartOrderAsync(int id, SparepartOrderReceiveRequest request)
    {
        if (request.QtyReceived <= 0)
        {
            throw new InvalidOperationException("Qty received harus lebih besar dari 0.");
        }

        var order = await Context.SparepartOrders
            .Include(x => x.Sparepart)
            .Include(x => x.WorkOrder)
            .FirstOrDefaultAsync(x => x.Id == id);
        if (order == null)
        {
            return null;
        }

        if (order.Status is not (SparepartOrderStatus.ORDERED or SparepartOrderStatus.PARTIAL_RECEIVED))
        {
            throw new InvalidOperationException("Receive hanya bisa dilakukan dari status ORDERED atau PARTIAL_RECEIVED.");
        }

        if (order.Sparepart == null)
        {
            throw new InvalidOperationException("Sparepart tidak ditemukan.");
        }

        var targetQty = order.ApprovedQty ?? order.RequestedQty;
        if (order.ReceivedQty + request.QtyReceived > targetQty)
        {
            throw new InvalidOperationException("Total received qty tidak boleh melebihi approved/requested qty.");
        }

        var now = DateTime.Now;
        order.ReceivedQty += request.QtyReceived;
        order.Status = order.ReceivedQty >= targetQty
            ? SparepartOrderStatus.RECEIVED
            : SparepartOrderStatus.PARTIAL_RECEIVED;
        order.ReceivedBy = request.ReceivedBy;
        order.LastReceivedAt = now;
        MergeNotes(order, request.Notes);
        order.UpdatedAt = now;

        order.Sparepart.StockQty += request.QtyReceived;
        order.Sparepart.UpdatedAt = now;
        Context.InventoryTransactions.Add(new InventoryTransaction
        {
            SparepartId = order.SparepartId,
            TransactionType = "RECEIPT",
            Quantity = request.QtyReceived,
            BalanceAfter = order.Sparepart.StockQty,
            ReferenceType = "SPAREPART_ORDER",
            ReferenceId = order.Id,
            PerformedBy = request.ReceivedBy,
            TransactionAt = now,
            Remarks = string.IsNullOrWhiteSpace(request.Notes)
                ? $"Received from {order.OrderNumber}"
                : request.Notes
        });

        await Context.SaveChangesAsync();
        return order;
    }

    public async Task<SparepartOrder?> CancelSparepartOrderAsync(int id, SparepartOrderCancelRequest request)
    {
        var order = await GetTrackedOrderAsync(id);
        if (order == null)
        {
            return null;
        }

        if (order.Status is SparepartOrderStatus.RECEIVED or SparepartOrderStatus.REJECTED or SparepartOrderStatus.CANCELLED or SparepartOrderStatus.PARTIAL_RECEIVED)
        {
            throw new InvalidOperationException("Sparepart order tidak bisa dibatalkan pada status saat ini.");
        }

        var now = DateTime.Now;
        order.Status = SparepartOrderStatus.CANCELLED;
        order.CancelledBy = request.CancelledBy;
        order.CancelledAt = now;
        MergeNotes(order, request.Notes);
        order.UpdatedAt = now;

        await Context.SaveChangesAsync();
        await LoadOrderDetailsAsync(order);
        return order;
    }

    private static IQueryable<SparepartOrder> IncludeOrderDetails(IQueryable<SparepartOrder> query)
    {
        return query.Include(x => x.Sparepart).Include(x => x.WorkOrder);
    }

    private Task<SparepartOrder?> GetTrackedOrderAsync(int id)
    {
        return Context.SparepartOrders.FirstOrDefaultAsync(x => x.Id == id);
    }

    private async Task LoadOrderDetailsAsync(SparepartOrder order)
    {
        await Context.Entry(order).Reference(x => x.Sparepart).LoadAsync();
        await Context.Entry(order).Reference(x => x.WorkOrder).LoadAsync();
    }

    private async Task<string> GenerateOrderNumberAsync()
    {
        var datePart = DateTime.Now.ToString("yyyyMMdd");
        var countToday = await Context.SparepartOrders.CountAsync(x => x.OrderNumber.StartsWith($"SPR-{datePart}"));
        return $"SPR-{datePart}-{countToday + 1:0000}";
    }

    private static void EnsureStatus(SparepartOrder order, SparepartOrderStatus expected)
    {
        if (order.Status != expected)
        {
            throw new InvalidOperationException($"Sparepart order status saat ini {order.Status}, tidak bisa diproses sebagai {expected}.");
        }
    }

    private static void MergeNotes(SparepartOrder order, string? notes)
    {
        if (string.IsNullOrWhiteSpace(notes))
        {
            return;
        }

        order.Notes = string.IsNullOrWhiteSpace(order.Notes)
            ? notes.Trim()
            : $"{order.Notes}\n{notes.Trim()}";
    }
}
