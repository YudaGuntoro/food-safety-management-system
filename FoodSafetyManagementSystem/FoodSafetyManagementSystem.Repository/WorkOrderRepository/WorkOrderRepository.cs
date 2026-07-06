using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using FoodSafetyManagementSystem.Repository.Shared;
using Microsoft.EntityFrameworkCore;

namespace FoodSafetyManagementSystem.Repository.WorkOrderRepository;

public class WorkOrderRepository : IWorkOrderRepository
{
    private readonly FoodSafetyManagementSystemDbContext Context;

    public WorkOrderRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

    public async Task<List<WorkOrder>> GetWorkOrdersAsync(int? assetId, WorkOrderStatus? status, WorkOrderPriority? priority, MaintenanceType? maintenanceType)
    {
        var query = Context.WorkOrders
            .AsNoTracking()
            .IncludeWorkOrderMasters()
            .AsQueryable();

        if (assetId.HasValue)
        {
            query = query.Where(x => x.AssetId == assetId.Value);
        }

        if (status.HasValue)
        {
            var statusId = await CmmsMasterDataResolver.GetWorkOrderStatusIdAsync(Context, status.Value);
            query = query.Where(x => x.StatusId == statusId);
        }

        if (priority.HasValue)
        {
            var priorityId = await CmmsMasterDataResolver.GetWorkOrderPriorityIdAsync(Context, priority.Value);
            query = query.Where(x => x.PriorityId == priorityId);
        }

        if (maintenanceType.HasValue)
        {
            var maintenanceTypeId = await CmmsMasterDataResolver.GetMaintenanceTypeIdAsync(Context, maintenanceType.Value);
            query = query.Where(x => x.MaintenanceTypeId == maintenanceTypeId);
        }

        return await query.OrderByDescending(x => x.ReportedAt ?? x.CreatedAt).ToListAsync();
    }

    public Task<WorkOrder?> GetWorkOrderAsync(int id)
    {
        return Context.WorkOrders
            .AsNoTracking()
            .IncludeWorkOrderMasters()
            .FirstOrDefaultAsync(x => x.Id == id);
    }

    public async Task<WorkOrder> CreateWorkOrderAsync(WorkOrder workOrder)
    {
        if (!await Context.Assets.AnyAsync(x => x.Id == workOrder.AssetId))
        {
            throw new InvalidOperationException("Asset tidak ditemukan.");
        }

        await ValidateProblemReportReferenceAsync(workOrder.AssetId, workOrder.ProblemReportId);
        var now = DateTime.Now;
        await CmmsMasterDataResolver.ApplyWorkOrderMastersAsync(Context, workOrder);
        workOrder.AssignedTo = await ResolveAssignedTechnicianUserIdAsync(workOrder.AssignedTo);

        workOrder.Id = 0;
        workOrder.WoNumber = string.IsNullOrWhiteSpace(workOrder.WoNumber)
            ? await WorkOrderRules.GenerateWorkOrderNumberAsync(Context, workOrder.MaintenanceType)
            : workOrder.WoNumber;
        workOrder.ReportedAt ??= now;
        workOrder.CreatedAt = now;
        workOrder.UpdatedAt = now;
        await EnsureAssignedWorkOrderStartedAsync(workOrder, now);

        WorkOrderRules.CalculateWorkOrderDurations(workOrder);
        WorkOrderRules.ValidateWorkOrderForSave(workOrder);

        Context.WorkOrders.Add(workOrder);
        await Context.SaveChangesAsync();
        await SyncProblemReportStatusAsync(workOrder);
        await SyncDowntimeLogAsync(workOrder);
        await LoadWorkOrderMastersAsync(workOrder);
        return workOrder;
    }

    public async Task<WorkOrder?> UpdateWorkOrderAsync(int id, WorkOrder workOrder)
    {
        var existing = await Context.WorkOrders.FirstOrDefaultAsync(x => x.Id == id);
        if (existing == null)
        {
            return null;
        }

        var previousProblemReportId = existing.ProblemReportId;
        var previousStatus = existing.Status;
        var persistedStartedAt = existing.StartedAt;
        var persistedCompletedAt = existing.CompletedAt;
        var persistedClosedAt = existing.ClosedAt;
        var persistedRepairStart = existing.RepairStart;
        var persistedRepairEnd = existing.RepairEnd;
        var now = DateTime.Now;
        await ValidateProblemReportReferenceAsync(workOrder.AssetId, workOrder.ProblemReportId);
        await CmmsMasterDataResolver.ApplyWorkOrderMastersAsync(Context, workOrder);
        workOrder.AssignedTo = await ResolveAssignedTechnicianUserIdAsync(workOrder.AssignedTo);

        existing.AssetId = workOrder.AssetId;
        existing.ProblemReportId = workOrder.ProblemReportId;
        existing.WoNumber = string.IsNullOrWhiteSpace(workOrder.WoNumber) ? existing.WoNumber : workOrder.WoNumber;
        existing.Title = workOrder.Title;
        existing.Description = workOrder.Description;
        existing.MaintenanceTypeId = workOrder.MaintenanceTypeId;
        existing.MaintenanceType = workOrder.MaintenanceType;
        existing.MaintenanceTypeDetail = null;
        existing.PriorityId = workOrder.PriorityId;
        existing.Priority = workOrder.Priority;
        existing.PriorityDetail = null;
        existing.StatusId = workOrder.StatusId;
        existing.Status = workOrder.Status;
        existing.StatusDetail = null;
        existing.ReportedBy = workOrder.ReportedBy;
        existing.AssignedTo = workOrder.AssignedTo;
        existing.ReportedAt = workOrder.ReportedAt;
        existing.ScheduledAt = workOrder.ScheduledAt;
        existing.StartedAt = workOrder.StartedAt;
        existing.CompletedAt = workOrder.CompletedAt;
        existing.ClosedAt = workOrder.ClosedAt;
        existing.DowntimeStart = workOrder.DowntimeStart;
        existing.DowntimeEnd = workOrder.DowntimeEnd;
        existing.RepairStart = workOrder.RepairStart;
        existing.RepairEnd = workOrder.RepairEnd;
        existing.FailureCode = workOrder.FailureCode;
        existing.RootCause = workOrder.RootCause;
        existing.ActionTaken = workOrder.ActionTaken;
        existing.Result = workOrder.Result;
        existing.UpdatedAt = now;

        await EnsureAssignedWorkOrderStartedAsync(existing, now);

        if (previousStatus == WorkOrderStatus.CLOSED && existing.Status != WorkOrderStatus.CLOSED)
        {
            throw new InvalidOperationException("Work order CLOSED tidak bisa dibuka kembali.");
        }

        if (previousStatus == WorkOrderStatus.COMPLETED && existing.Status is not (WorkOrderStatus.COMPLETED or WorkOrderStatus.CLOSED))
        {
            throw new InvalidOperationException("Work order COMPLETED hanya bisa diedit atau ditutup.");
        }

        if (existing.Status == WorkOrderStatus.COMPLETED)
        {
            if (previousStatus is not (WorkOrderStatus.IN_PROGRESS or WorkOrderStatus.PENDING or WorkOrderStatus.COMPLETED))
            {
                throw new InvalidOperationException("Work order hanya bisa complete dari status IN_PROGRESS atau PENDING.");
            }

            var isNewlyCompleted = previousStatus != WorkOrderStatus.COMPLETED || !persistedCompletedAt.HasValue;
            existing.StartedAt = persistedStartedAt ?? existing.StartedAt ?? now;
            existing.CompletedAt = isNewlyCompleted ? now : persistedCompletedAt;
            existing.ClosedAt = null;
            existing.RepairStart = persistedRepairStart ?? existing.StartedAt;
            existing.RepairEnd = isNewlyCompleted ? now : persistedRepairEnd ?? existing.CompletedAt;
        }

        if (existing.Status == WorkOrderStatus.CLOSED)
        {
            if (previousStatus is not (WorkOrderStatus.COMPLETED or WorkOrderStatus.CLOSED))
            {
                throw new InvalidOperationException("Work order tidak boleh CLOSED jika belum COMPLETED.");
            }

            existing.StartedAt = persistedStartedAt ?? existing.StartedAt ?? now;
            existing.CompletedAt = persistedCompletedAt ?? existing.CompletedAt ?? now;
            existing.ClosedAt = previousStatus == WorkOrderStatus.CLOSED && persistedClosedAt.HasValue ? persistedClosedAt : now;
            existing.RepairStart = persistedRepairStart ?? existing.RepairStart ?? existing.StartedAt;
            existing.RepairEnd = persistedRepairEnd ?? existing.RepairEnd ?? existing.CompletedAt;
        }

        if (existing.Status == WorkOrderStatus.COMPLETED && existing.DowntimeStart.HasValue && !existing.DowntimeEnd.HasValue)
        {
            existing.DowntimeEnd = existing.CompletedAt ?? DateTime.Now;
        }

        WorkOrderRules.CalculateWorkOrderDurations(existing);
        WorkOrderRules.ValidateWorkOrderForSave(existing);

        await Context.SaveChangesAsync();
        await SyncProblemReportStatusAsync(existing, previousProblemReportId);
        await SyncDowntimeLogAsync(existing);
        await LoadWorkOrderMastersAsync(existing);
        return existing;
    }

    public async Task<bool> DeleteWorkOrderAsync(int id)
    {
        var existing = await Context.WorkOrders.FirstOrDefaultAsync(x => x.Id == id);
        if (existing == null)
        {
            return false;
        }

        if (existing.ProblemReportId.HasValue)
        {
            var report = await Context.ProblemReports.FirstOrDefaultAsync(x => x.Id == existing.ProblemReportId.Value);
            if (report != null)
            {
                await CmmsMasterDataResolver.SetProblemReportStatusAsync(Context, report, ProblemReportStatus.PENDING);
                report.UpdatedAt = DateTime.Now;
            }
        }

        Context.WorkOrders.Remove(existing);
        await Context.SaveChangesAsync();
        return true;
    }

    public async Task<WorkOrder?> AssignWorkOrderAsync(int id, WorkOrderAssignRequest request)
    {
        var workOrder = await Context.WorkOrders
            .IncludeWorkOrderMasters()
            .FirstOrDefaultAsync(x => x.Id == id);
        if (workOrder == null)
        {
            return null;
        }

        if (workOrder.Status is not (WorkOrderStatus.OPEN or WorkOrderStatus.ASSIGNED))
        {
            throw new InvalidOperationException("Work order hanya bisa assign dari status OPEN atau ASSIGNED.");
        }

        var now = DateTime.Now;
        workOrder.AssignedTo = await ResolveAssignedTechnicianUserIdAsync(request.AssignedTo);
        workOrder.ScheduledAt = request.ScheduledAt ?? workOrder.ScheduledAt ?? now;
        await EnsureAssignedWorkOrderStartedAsync(workOrder, now);
        workOrder.UpdatedAt = now;
        await Context.SaveChangesAsync();
        await SyncProblemReportStatusAsync(workOrder);
        await LoadWorkOrderMastersAsync(workOrder);
        return workOrder;
    }

    public async Task<WorkOrder?> StartWorkOrderAsync(int id)
    {
        var workOrder = await Context.WorkOrders
            .IncludeWorkOrderMasters()
            .FirstOrDefaultAsync(x => x.Id == id);
        if (workOrder == null)
        {
            return null;
        }

        var now = DateTime.Now;
        if (workOrder.Status == WorkOrderStatus.IN_PROGRESS)
        {
            workOrder.StartedAt ??= now;
            workOrder.RepairStart ??= workOrder.StartedAt;
            workOrder.UpdatedAt = now;
            await Context.SaveChangesAsync();
            await SyncProblemReportStatusAsync(workOrder);
            await LoadWorkOrderMastersAsync(workOrder);
            return workOrder;
        }

        if (workOrder.Status != WorkOrderStatus.ASSIGNED)
        {
            throw new InvalidOperationException("Work order hanya bisa start dari status ASSIGNED.");
        }

        await CmmsMasterDataResolver.SetWorkOrderStatusAsync(Context, workOrder, WorkOrderStatus.IN_PROGRESS);
        workOrder.StartedAt ??= now;
        workOrder.RepairStart ??= workOrder.StartedAt;
        workOrder.UpdatedAt = now;
        await Context.SaveChangesAsync();
        await SyncProblemReportStatusAsync(workOrder);
        await LoadWorkOrderMastersAsync(workOrder);
        return workOrder;
    }

    public async Task<WorkOrder?> CompleteWorkOrderAsync(int id, WorkOrderCompleteRequest request)
    {
        var workOrder = await Context.WorkOrders
            .IncludeWorkOrderMasters()
            .FirstOrDefaultAsync(x => x.Id == id);
        if (workOrder == null)
        {
            return null;
        }

        if (workOrder.Status is not (WorkOrderStatus.IN_PROGRESS or WorkOrderStatus.PENDING))
        {
            throw new InvalidOperationException("Work order hanya bisa complete dari status IN_PROGRESS atau PENDING.");
        }

        var now = DateTime.Now;
        workOrder.StartedAt ??= now;
        workOrder.CompletedAt = now;
        workOrder.DowntimeStart = request.DowntimeStart ?? workOrder.DowntimeStart;
        workOrder.DowntimeEnd = request.DowntimeEnd ?? workOrder.DowntimeEnd;
        workOrder.RepairStart ??= workOrder.StartedAt;
        workOrder.RepairEnd = now;
        workOrder.FailureCode = string.IsNullOrWhiteSpace(request.FailureCode) ? workOrder.FailureCode : request.FailureCode;
        workOrder.RootCause = string.IsNullOrWhiteSpace(request.RootCause) ? workOrder.RootCause : request.RootCause;
        workOrder.ActionTaken = string.IsNullOrWhiteSpace(request.ActionTaken) ? workOrder.ActionTaken : request.ActionTaken;
        workOrder.Result = string.IsNullOrWhiteSpace(request.Result) ? workOrder.Result : request.Result;
        if (workOrder.DowntimeStart.HasValue && !workOrder.DowntimeEnd.HasValue)
        {
            workOrder.DowntimeEnd = workOrder.CompletedAt;
        }
        await CmmsMasterDataResolver.SetWorkOrderStatusAsync(Context, workOrder, WorkOrderStatus.COMPLETED);
        workOrder.UpdatedAt = now;

        WorkOrderRules.CalculateWorkOrderDurations(workOrder);
        WorkOrderRules.ValidateWorkOrderForSave(workOrder);
        await Context.SaveChangesAsync();
        await SyncProblemReportStatusAsync(workOrder);
        await SyncDowntimeLogAsync(workOrder);
        await LoadWorkOrderMastersAsync(workOrder);
        return workOrder;
    }

    public async Task<WorkOrder?> CloseWorkOrderAsync(int id, WorkOrderCloseRequest request)
    {
        var workOrder = await Context.WorkOrders
            .IncludeWorkOrderMasters()
            .FirstOrDefaultAsync(x => x.Id == id);
        if (workOrder == null)
        {
            return null;
        }

        if (workOrder.Status != WorkOrderStatus.COMPLETED)
        {
            throw new InvalidOperationException("Work order tidak boleh CLOSED jika belum COMPLETED.");
        }

        workOrder.FailureCode = string.IsNullOrWhiteSpace(request.FailureCode) ? workOrder.FailureCode : request.FailureCode;
        workOrder.RootCause = string.IsNullOrWhiteSpace(request.RootCause) ? workOrder.RootCause : request.RootCause;
        workOrder.ActionTaken = string.IsNullOrWhiteSpace(request.ActionTaken) ? workOrder.ActionTaken : request.ActionTaken;
        workOrder.Result = string.IsNullOrWhiteSpace(request.Result) ? workOrder.Result : request.Result;
        var now = DateTime.Now;
        workOrder.ClosedAt = now;
        await CmmsMasterDataResolver.SetWorkOrderStatusAsync(Context, workOrder, WorkOrderStatus.CLOSED);
        workOrder.UpdatedAt = now;

        WorkOrderRules.ValidateWorkOrderForSave(workOrder);
        await Context.SaveChangesAsync();
        await SyncProblemReportStatusAsync(workOrder);
        await LoadWorkOrderMastersAsync(workOrder);
        return workOrder;
    }

    public Task<List<WorkOrderPhoto>> GetWorkOrderPhotosAsync(int workOrderId)
    {
        return Context.WorkOrderPhotos
            .AsNoTracking()
            .Where(x => x.WorkOrderId == workOrderId)
            .OrderByDescending(x => x.UploadedAt)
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
            .ToListAsync();
    }

    public Task<WorkOrderPhoto?> GetWorkOrderPhotoAsync(int workOrderId, int photoId)
    {
        return Context.WorkOrderPhotos
            .AsNoTracking()
            .FirstOrDefaultAsync(x => x.WorkOrderId == workOrderId && x.Id == photoId);
    }

    public async Task<WorkOrderPhoto?> AddWorkOrderPhotoAsync(int workOrderId, WorkOrderPhoto photo)
    {
        if (!await Context.WorkOrders.AnyAsync(x => x.Id == workOrderId))
        {
            return null;
        }

        photo.Id = 0;
        photo.WorkOrderId = workOrderId;
        photo.UploadedAt = DateTime.Now;
        Context.WorkOrderPhotos.Add(photo);
        await Context.SaveChangesAsync();
        return photo;
    }

    public async Task<WorkOrderPhoto?> DeleteWorkOrderPhotoAsync(int workOrderId, int photoId)
    {
        var photo = await Context.WorkOrderPhotos.FirstOrDefaultAsync(x => x.WorkOrderId == workOrderId && x.Id == photoId);
        if (photo == null)
        {
            return null;
        }

        Context.WorkOrderPhotos.Remove(photo);
        await Context.SaveChangesAsync();
        return photo;
    }

    private async Task SyncDowntimeLogAsync(WorkOrder workOrder)
    {
        if (!workOrder.DowntimeStart.HasValue || !workOrder.DowntimeEnd.HasValue)
        {
            return;
        }

        var log = await Context.DowntimeLogs.FirstOrDefaultAsync(x =>
            x.WorkOrderId == workOrder.Id ||
            (workOrder.ProblemReportId.HasValue && x.ProblemReportId == workOrder.ProblemReportId.Value));
        if (log == null)
        {
            log = new DowntimeLog
            {
                AssetId = workOrder.AssetId,
                WorkOrderId = workOrder.Id,
                ProblemReportId = workOrder.ProblemReportId,
                DowntimeCategory = WorkOrderRules.MapDowntimeCategory(workOrder),
                Description = workOrder.Title,
                CreatedAt = DateTime.Now
            };
            Context.DowntimeLogs.Add(log);
        }

        log.AssetId = workOrder.AssetId;
        log.WorkOrderId = workOrder.Id;
        log.ProblemReportId = workOrder.ProblemReportId;
        log.DowntimeCategory = WorkOrderRules.MapDowntimeCategory(workOrder);
        log.StartTime = workOrder.DowntimeStart.Value;
        log.EndTime = workOrder.DowntimeEnd.Value;
        log.DurationMinutes = workOrder.DowntimeMinutes;
        log.Description = workOrder.Title;
        await CmmsMasterDataResolver.ApplyDowntimeLogMastersAsync(Context, log);
        await Context.SaveChangesAsync();
    }

    private async Task ValidateProblemReportReferenceAsync(int assetId, int? problemReportId)
    {
        if (!problemReportId.HasValue)
        {
            return;
        }

        var report = await Context.ProblemReports.AsNoTracking().FirstOrDefaultAsync(x => x.Id == problemReportId.Value);
        if (report == null)
        {
            throw new InvalidOperationException("Report problem tidak ditemukan.");
        }

        if (report.AssetId != assetId)
        {
            throw new InvalidOperationException("Asset work order harus sama dengan asset report problem.");
        }
    }

    private async Task<int?> ResolveAssignedTechnicianUserIdAsync(int? assignedTo)
    {
        if (!assignedTo.HasValue)
        {
            return null;
        }

        var exists = await Context.Users.AnyAsync(x =>
            x.Id == assignedTo.Value &&
            x.Role == AppUserRole.TECHNICIAN &&
            x.Status == AppUserStatus.ACTIVE);

        if (exists)
        {
            return assignedTo.Value;
        }

        throw new InvalidOperationException("User technician aktif tidak ditemukan.");
    }

    private async Task EnsureAssignedWorkOrderStartedAsync(WorkOrder workOrder, DateTime now)
    {
        if (!workOrder.AssignedTo.HasValue)
        {
            return;
        }

        if (workOrder.Status is WorkOrderStatus.OPEN or WorkOrderStatus.ASSIGNED)
        {
            await CmmsMasterDataResolver.SetWorkOrderStatusAsync(Context, workOrder, WorkOrderStatus.IN_PROGRESS);
        }

        if (workOrder.Status != WorkOrderStatus.IN_PROGRESS)
        {
            return;
        }

        workOrder.ScheduledAt ??= now;
        workOrder.StartedAt ??= now;
        workOrder.RepairStart ??= workOrder.StartedAt;
    }

    private async Task SyncProblemReportStatusAsync(WorkOrder workOrder, int? previousProblemReportId = null)
    {
        if (previousProblemReportId.HasValue && previousProblemReportId != workOrder.ProblemReportId)
        {
            var previousReport = await Context.ProblemReports.FirstOrDefaultAsync(x => x.Id == previousProblemReportId.Value);
            if (previousReport != null)
            {
                await CmmsMasterDataResolver.SetProblemReportStatusAsync(Context, previousReport, ProblemReportStatus.PENDING);
                previousReport.UpdatedAt = DateTime.Now;
            }
        }

        if (!workOrder.ProblemReportId.HasValue)
        {
            await Context.SaveChangesAsync();
            return;
        }

        var report = await Context.ProblemReports
            .IncludeProblemReportMasters()
            .FirstOrDefaultAsync(x => x.Id == workOrder.ProblemReportId.Value);
        if (report == null)
        {
            return;
        }

        await CmmsMasterDataResolver.SetProblemReportStatusAsync(Context, report, MapProblemReportStatus(workOrder.Status));
        SyncProblemReportDowntime(report, workOrder);
        report.UpdatedAt = DateTime.Now;
        await Context.SaveChangesAsync();
    }

    private static void SyncProblemReportDowntime(ProblemReport report, WorkOrder workOrder)
    {
        if (report.Category != ProblemReportCategory.DOWNTIME || !workOrder.DowntimeStart.HasValue)
        {
            return;
        }

        report.DowntimeStart ??= workOrder.DowntimeStart;
        report.DowntimeEnd = workOrder.DowntimeEnd;

        if (report.DowntimeStart.HasValue && report.DowntimeEnd.HasValue)
        {
            report.DowntimeMinutes = Math.Max(0, (int)Math.Round((report.DowntimeEnd.Value - report.DowntimeStart.Value).TotalMinutes));
            return;
        }

        report.DowntimeMinutes = null;
    }

    private static ProblemReportStatus MapProblemReportStatus(WorkOrderStatus status)
    {
        return status switch
        {
            WorkOrderStatus.IN_PROGRESS => ProblemReportStatus.IN_PROGRESS,
            WorkOrderStatus.COMPLETED => ProblemReportStatus.COMPLETED,
            WorkOrderStatus.CLOSED => ProblemReportStatus.COMPLETED,
            WorkOrderStatus.CANCELLED => ProblemReportStatus.CANCELLED,
            _ => ProblemReportStatus.PENDING
        };
    }

    private async Task LoadWorkOrderMastersAsync(WorkOrder workOrder)
    {
        await Context.Entry(workOrder).Reference(x => x.MaintenanceTypeDetail).LoadAsync();
        await Context.Entry(workOrder).Reference(x => x.PriorityDetail).LoadAsync();
        await Context.Entry(workOrder).Reference(x => x.StatusDetail).LoadAsync();
    }
}
