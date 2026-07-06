using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.EntityFrameworkCore;

namespace FoodSafetyManagementSystem.Repository.SparepartRepository;

public class SparepartRepository : ISparepartRepository
{
    private static readonly SparepartOrderStatus[] ActiveOrderStatuses =
    [
        SparepartOrderStatus.REQUESTED,
        SparepartOrderStatus.APPROVED,
        SparepartOrderStatus.ORDERED,
        SparepartOrderStatus.PARTIAL_RECEIVED
    ];

    private readonly FoodSafetyManagementSystemDbContext Context;

    public SparepartRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

    public async Task<List<Sparepart>> GetSparepartsAsync(string? search, bool? lowStockOnly)
    {
        var query = Context.Spareparts.AsNoTracking().AsQueryable();
        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(x => x.PartCode.Contains(search) || x.PartName.Contains(search));
        }

        if (lowStockOnly == true)
        {
            query = query.Where(x => x.StockQty <= x.MinimumStock);
        }

        var spareparts = await query.OrderBy(x => x.PartCode).ToListAsync();
        await ApplyActiveOrderInfoAsync(spareparts);
        return spareparts;
    }

    public Task<Sparepart?> GetSparepartAsync(int id)
    {
        return GetSparepartWithActiveOrderAsync(id);
    }

    public async Task<Sparepart> CreateSparepartAsync(Sparepart sparepart)
    {
        sparepart.Id = 0;
        sparepart.CreatedAt = DateTime.Now;
        sparepart.UpdatedAt = DateTime.Now;
        Context.Spareparts.Add(sparepart);
        await Context.SaveChangesAsync();
        await ApplyActiveOrderInfoAsync([sparepart]);
        return sparepart;
    }

    public async Task<Sparepart?> UpdateSparepartAsync(int id, Sparepart sparepart)
    {
        var existing = await Context.Spareparts.FirstOrDefaultAsync(x => x.Id == id);
        if (existing == null)
        {
            return null;
        }

        existing.PartCode = sparepart.PartCode;
        existing.PartName = sparepart.PartName;
        existing.Category = sparepart.Category;
        existing.Unit = sparepart.Unit;
        existing.StockQty = sparepart.StockQty;
        existing.MinimumStock = sparepart.MinimumStock;
        existing.Location = sparepart.Location;
        existing.Supplier = sparepart.Supplier;
        existing.LeadTimeDays = sparepart.LeadTimeDays;
        existing.Price = sparepart.Price;
        existing.IsCritical = sparepart.IsCritical;
        existing.UpdatedAt = DateTime.Now;
        await Context.SaveChangesAsync();
        await ApplyActiveOrderInfoAsync([existing]);
        return existing;
    }

    public async Task<bool> DeleteSparepartAsync(int id)
    {
        var existing = await Context.Spareparts.FirstOrDefaultAsync(x => x.Id == id);
        if (existing == null)
        {
            return false;
        }

        Context.Spareparts.Remove(existing);
        await Context.SaveChangesAsync();
        return true;
    }

    private async Task<Sparepart?> GetSparepartWithActiveOrderAsync(int id)
    {
        var sparepart = await Context.Spareparts.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id);
        if (sparepart == null)
        {
            return null;
        }

        await ApplyActiveOrderInfoAsync([sparepart]);
        return sparepart;
    }

    private async Task ApplyActiveOrderInfoAsync(List<Sparepart> spareparts)
    {
        if (!spareparts.Any())
        {
            return;
        }

        var partIds = spareparts.Select(x => x.Id).ToList();
        var activeOrders = await Context.SparepartOrders
            .AsNoTracking()
            .Where(x => partIds.Contains(x.SparepartId) && ActiveOrderStatuses.Contains(x.Status))
            .OrderByDescending(x => x.UpdatedAt)
            .ThenByDescending(x => x.Id)
            .ToListAsync();
        var activeOrderByPart = activeOrders
            .GroupBy(x => x.SparepartId)
            .ToDictionary(x => x.Key, x => x.First());

        foreach (var sparepart in spareparts)
        {
            if (!activeOrderByPart.TryGetValue(sparepart.Id, out var activeOrder))
            {
                continue;
            }

            sparepart.ActiveOrderId = activeOrder.Id;
            sparepart.ActiveOrderStatus = activeOrder.Status;
            sparepart.ActiveOrderQtyRequested = activeOrder.RequestedQty;
            sparepart.ActiveOrderQtyReceived = activeOrder.ReceivedQty;
        }
    }
}
