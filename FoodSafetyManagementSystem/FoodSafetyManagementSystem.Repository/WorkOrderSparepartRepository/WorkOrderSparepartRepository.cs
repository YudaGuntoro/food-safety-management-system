using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using FoodSafetyManagementSystem.Repository.SparePartLifecycleRepository;
using Microsoft.EntityFrameworkCore;
using SparePartLifecycleRepositoryImpl = FoodSafetyManagementSystem.Repository.SparePartLifecycleRepository.SparePartLifecycleRepository;

namespace FoodSafetyManagementSystem.Repository.WorkOrderSparepartRepository;

public class WorkOrderSparepartRepository : IWorkOrderSparepartRepository
{
    private readonly FoodSafetyManagementSystemDbContext Context;
    private readonly ISparePartLifecycleRepository SparePartLifecycleRepository;

    public WorkOrderSparepartRepository(FoodSafetyManagementSystemDbContext context) : this(context, new SparePartLifecycleRepositoryImpl(context))
    {
    }

    public WorkOrderSparepartRepository(FoodSafetyManagementSystemDbContext context, ISparePartLifecycleRepository sparePartLifecycleRepository)
    {
        Context = context;
        SparePartLifecycleRepository = sparePartLifecycleRepository;
    }

    public Task<List<WorkOrderSparepartUsage>> GetUsagesAsync(int workOrderId)
    {
        return Context.WorkOrderSparepartUsages
            .AsNoTracking()
            .Where(x => x.WorkOrderId == workOrderId)
            .OrderByDescending(x => x.UsedAt)
            .Select(x => new WorkOrderSparepartUsage
            {
                Id = x.Id,
                WorkOrderId = x.WorkOrderId,
                SparepartId = x.SparepartId,
                QtyUsed = x.QtyUsed,
                LotNumber = x.LotNumber,
                PhotoId = x.PhotoId,
                UsedBy = x.UsedBy,
                UsedAt = x.UsedAt,
                Sparepart = x.Sparepart == null
                    ? null
                    : new Sparepart
                    {
                        Id = x.Sparepart.Id,
                        PartCode = x.Sparepart.PartCode,
                        PartName = x.Sparepart.PartName,
                        Unit = x.Sparepart.Unit
                    },
                Photo = x.Photo == null
                    ? null
                    : new WorkOrderPhoto
                    {
                        Id = x.Photo.Id,
                        WorkOrderId = x.Photo.WorkOrderId,
                        FileName = x.Photo.FileName,
                        ContentType = x.Photo.ContentType,
                        SizeBytes = x.Photo.SizeBytes,
                        UploadedBy = x.Photo.UploadedBy,
                        UploadedAt = x.Photo.UploadedAt
                    }
            })
            .ToListAsync();
    }

    public async Task<WorkOrderSparepartUsage?> UseSparepartAsync(int workOrderId, WorkOrderSparepartRequest request)
    {
        if (request.QtyUsed <= 0)
        {
            throw new InvalidOperationException("Qty pemakaian sparepart harus lebih besar dari 0.");
        }

        var lotNumber = request.LotNumber?.Trim();
        if (string.IsNullOrWhiteSpace(lotNumber))
        {
            throw new InvalidOperationException("Nomor lot sparepart wajib diisi.");
        }

        if (lotNumber.Length > 120)
        {
            throw new InvalidOperationException("Nomor lot maksimal 120 karakter.");
        }

        var workOrder = await Context.WorkOrders.FirstOrDefaultAsync(x => x.Id == workOrderId);
        if (workOrder == null)
        {
            return null;
        }

        var sparepart = await Context.Spareparts.FirstOrDefaultAsync(x => x.Id == request.SparepartId);
        if (sparepart == null)
        {
            throw new InvalidOperationException("Sparepart tidak ditemukan.");
        }

        if (sparepart.StockQty - request.QtyUsed < 0)
        {
            throw new InvalidOperationException("Stock sparepart tidak boleh minus.");
        }

        if (request.PhotoId.HasValue)
        {
            var photoExists = await Context.WorkOrderPhotos.AnyAsync(x => x.Id == request.PhotoId.Value && x.WorkOrderId == workOrderId);
            if (!photoExists)
            {
                throw new InvalidOperationException("Foto sparepart tidak ditemukan pada work order ini.");
            }
        }

        sparepart.StockQty -= request.QtyUsed;
        sparepart.UpdatedAt = DateTime.Now;

        var usage = new WorkOrderSparepartUsage
        {
            WorkOrderId = workOrderId,
            SparepartId = request.SparepartId,
            QtyUsed = request.QtyUsed,
            LotNumber = lotNumber,
            PhotoId = request.PhotoId,
            UsedBy = request.UsedBy,
            UsedAt = request.UsedAt ?? DateTime.Now
        };

        Context.WorkOrderSparepartUsages.Add(usage);
        Context.InventoryTransactions.Add(new InventoryTransaction
        {
            SparepartId = sparepart.Id,
            TransactionType = "ISSUE",
            Quantity = request.QtyUsed * -1,
            BalanceAfter = sparepart.StockQty,
            ReferenceType = "WORK_ORDER",
            ReferenceId = workOrderId,
            PerformedBy = request.UsedBy,
            TransactionAt = usage.UsedAt,
            Remarks = $"Used for {workOrder.WoNumber}; Lot {lotNumber}"
        });

        await SparePartLifecycleRepository.RecordReplacementFromWorkOrderAsync(workOrder, request, usage.UsedAt);

        await Context.SaveChangesAsync();

        usage.Sparepart = sparepart;
        if (usage.PhotoId.HasValue)
        {
            usage.Photo = await Context.WorkOrderPhotos
                .AsNoTracking()
                .Where(x => x.Id == usage.PhotoId.Value && x.WorkOrderId == workOrderId)
                .Select(x => new WorkOrderPhoto
                {
                    Id = x.Id,
                    WorkOrderId = x.WorkOrderId,
                    FileName = x.FileName,
                    ContentType = x.ContentType,
                    SizeBytes = x.SizeBytes,
                    UploadedBy = x.UploadedBy,
                    UploadedAt = x.UploadedAt
                })
                .FirstOrDefaultAsync();
        }

        return usage;
    }
}
