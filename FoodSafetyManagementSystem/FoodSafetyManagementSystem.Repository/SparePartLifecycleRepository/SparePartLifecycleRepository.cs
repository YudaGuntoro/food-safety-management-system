using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.EntityFrameworkCore;

namespace FoodSafetyManagementSystem.Repository.SparePartLifecycleRepository;

public class SparePartLifecycleRepository : ISparePartLifecycleRepository
{
    private readonly FoodSafetyManagementSystemDbContext Context;

    public SparePartLifecycleRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

    public async Task<List<SparePartLifecycleStandard>> GetStandardsAsync(string? search)
    {
        var query = Context.SparePartLifecycleStandards
            .AsNoTracking()
            .Include(x => x.Sparepart)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(x =>
                (x.Manufacturer != null && x.Manufacturer.Contains(search)) ||
                x.Sparepart!.PartCode.Contains(search) ||
                x.Sparepart.PartName.Contains(search));
        }

        return await query
            .OrderBy(x => x.Sparepart!.PartCode)
            .ToListAsync();
    }

    public Task<SparePartLifecycleStandard?> GetStandardAsync(int sparepartId)
    {
        return Context.SparePartLifecycleStandards
            .AsNoTracking()
            .Include(x => x.Sparepart)
            .FirstOrDefaultAsync(x => x.SparepartId == sparepartId);
    }

    public async Task<SparePartLifecycleStandard> UpsertStandardAsync(SparePartLifecycleStandardRequest request)
    {
        await EnsureSparepartExistsAsync(request.SparepartId);
        var standard = await GetTrackedStandardAsync(request.SparepartId);
        if (standard == null)
        {
            standard = new SparePartLifecycleStandard
            {
                SparepartId = request.SparepartId,
                CreatedAt = DateTime.Now
            };
            Context.SparePartLifecycleStandards.Add(standard);
        }

        ApplyStandardRequest(standard, request, requireLifetime: true);
        await Context.SaveChangesAsync();
        return standard;
    }

    public async Task<List<SparePartLifecycleRow>> GetLifecycleRowsAsync(int? assetId, int? sparepartId, SparePartLifecycleStatus? status, string? search, decimal? currentRuntimeHour)
    {
        var rows = await LoadLifecycleRowsAsync(assetId, sparepartId, search, currentRuntimeHour);
        if (status.HasValue)
        {
            rows = rows.Where(x => x.Status == status.Value).ToList();
        }

        return rows
            .OrderByDescending(x => x.Status == SparePartLifecycleStatus.OVERDUE)
            .ThenByDescending(x => x.Status == SparePartLifecycleStatus.CRITICAL)
            .ThenByDescending(x => x.Status == SparePartLifecycleStatus.WARNING)
            .ThenBy(x => x.AssetCode)
            .ThenBy(x => x.PartCode)
            .ToList();
    }

    public async Task<List<SparePartReplacementHistoryResponse>> GetReplacementHistoryAsync(int? assetId, int? sparepartId, int? workOrderId)
    {
        var query = Context.SparePartReplacementHistories
            .AsNoTracking()
            .Include(x => x.Asset)
            .Include(x => x.Sparepart)
            .Include(x => x.WorkOrder)
            .AsQueryable();

        if (assetId.HasValue)
        {
            query = query.Where(x => x.AssetId == assetId.Value);
        }

        if (sparepartId.HasValue)
        {
            query = query.Where(x => x.SparepartId == sparepartId.Value);
        }

        if (workOrderId.HasValue)
        {
            query = query.Where(x => x.WorkOrderId == workOrderId.Value);
        }

        return await query
            .OrderByDescending(x => x.ReplacementDate)
            .ThenByDescending(x => x.Id)
            .Select(x => new SparePartReplacementHistoryResponse
            {
                Id = x.Id,
                AssetId = x.AssetId,
                AssetCode = x.Asset!.AssetCode,
                AssetName = x.Asset.AssetName,
                SparepartId = x.SparepartId,
                PartCode = x.Sparepart!.PartCode,
                PartName = x.Sparepart.PartName,
                ReplacementDate = x.ReplacementDate,
                Quantity = x.Quantity,
                Technician = x.Technician,
                WorkOrderId = x.WorkOrderId,
                WoNumber = x.WorkOrder != null ? x.WorkOrder.WoNumber : null,
                Reason = x.Reason,
                Notes = x.Notes,
                RuntimeAtReplacement = x.RuntimeAtReplacement,
                CreatedAt = x.CreatedAt
            })
            .ToListAsync();
    }

    public async Task<SparePartAssetMapping> CreateMappingAsync(SparePartAssetMappingRequest request)
    {
        await EnsureAssetExistsAsync(request.AssetId);
        await EnsureSparepartExistsAsync(request.SparepartId);

        var exists = await Context.SparePartAssetMappings.AnyAsync(x =>
            x.AssetId == request.AssetId &&
            x.SparepartId == request.SparepartId &&
            x.IsActive);
        if (exists)
        {
            throw new InvalidOperationException("Sparepart sudah aktif terpasang pada asset ini.");
        }

        if (ShouldUpsertStandard(request))
        {
            await UpsertStandardWithoutSaveAsync(request, requireLifetime: true);
        }

        var mapping = new SparePartAssetMapping
        {
            AssetId = request.AssetId,
            SparepartId = request.SparepartId,
            InstalledDate = request.InstalledDate ?? DateTime.Now,
            InstalledBy = request.InstalledBy,
            RuntimeAtInstallation = request.RuntimeAtInstallation,
            Notes = request.Notes,
            IsActive = request.IsActive,
            CreatedAt = DateTime.Now,
            UpdatedAt = DateTime.Now
        };

        Context.SparePartAssetMappings.Add(mapping);
        await RefreshLifecycleAsync(request.AssetId, request.SparepartId, request.RuntimeAtInstallation);
        await Context.SaveChangesAsync();
        return mapping;
    }

    public async Task<SparePartAssetMapping?> UpdateMappingAsync(int id, SparePartAssetMappingRequest request)
    {
        var mapping = await Context.SparePartAssetMappings.FirstOrDefaultAsync(x => x.Id == id);
        if (mapping == null)
        {
            return null;
        }

        await EnsureAssetExistsAsync(request.AssetId);
        await EnsureSparepartExistsAsync(request.SparepartId);

        if (ShouldUpsertStandard(request))
        {
            await UpsertStandardWithoutSaveAsync(request, requireLifetime: true);
        }

        mapping.AssetId = request.AssetId;
        mapping.SparepartId = request.SparepartId;
        mapping.InstalledDate = request.InstalledDate ?? mapping.InstalledDate;
        mapping.InstalledBy = request.InstalledBy;
        mapping.RuntimeAtInstallation = request.RuntimeAtInstallation;
        mapping.Notes = request.Notes;
        mapping.IsActive = request.IsActive;
        mapping.UpdatedAt = DateTime.Now;

        await RefreshLifecycleAsync(mapping.AssetId, mapping.SparepartId, request.RuntimeAtInstallation);
        await Context.SaveChangesAsync();
        return mapping;
    }

    public async Task<bool> DeleteMappingAsync(int id)
    {
        var mapping = await Context.SparePartAssetMappings.FirstOrDefaultAsync(x => x.Id == id);
        if (mapping == null)
        {
            return false;
        }

        Context.SparePartAssetMappings.Remove(mapping);
        await Context.SaveChangesAsync();
        return true;
    }

    public async Task<SparePartReplacementHistory> CreateReplacementHistoryAsync(SparePartReplacementHistoryRequest request)
    {
        if (request.Quantity <= 0)
        {
            throw new InvalidOperationException("Quantity replacement harus lebih besar dari 0.");
        }

        await EnsureAssetExistsAsync(request.AssetId);
        await EnsureSparepartExistsAsync(request.SparepartId);
        await EnsureActiveMappingAsync(request.AssetId, request.SparepartId, request.ReplacementDate ?? DateTime.Now, request.Technician, request.RuntimeAtReplacement);

        var history = new SparePartReplacementHistory
        {
            AssetId = request.AssetId,
            SparepartId = request.SparepartId,
            ReplacementDate = request.ReplacementDate ?? DateTime.Now,
            Quantity = request.Quantity,
            Technician = request.Technician,
            WorkOrderId = request.WorkOrderId,
            Reason = request.Reason,
            Notes = request.Notes,
            RuntimeAtReplacement = request.RuntimeAtReplacement,
            CreatedAt = DateTime.Now
        };

        Context.SparePartReplacementHistories.Add(history);
        await RefreshLifecycleAsync(request.AssetId, request.SparepartId, request.RuntimeAtReplacement);
        await Context.SaveChangesAsync();
        return history;
    }

    public async Task RecordReplacementFromWorkOrderAsync(WorkOrder workOrder, WorkOrderSparepartRequest request, DateTime replacementDate)
    {
        var technician = request.UsedBy;
        if (string.IsNullOrWhiteSpace(technician) && workOrder.AssignedTo.HasValue)
        {
            technician = await Context.Users
                .Where(x => x.Id == workOrder.AssignedTo.Value)
                .Select(x => x.FullName)
                .FirstOrDefaultAsync();
        }

        await EnsureActiveMappingAsync(workOrder.AssetId, request.SparepartId, replacementDate, technician, request.RuntimeAtReplacement);

        Context.SparePartReplacementHistories.Add(new SparePartReplacementHistory
        {
            AssetId = workOrder.AssetId,
            SparepartId = request.SparepartId,
            ReplacementDate = replacementDate,
            Quantity = request.QtyUsed,
            Technician = technician,
            WorkOrderId = workOrder.Id,
            Reason = string.IsNullOrWhiteSpace(request.Reason) ? "WORK_ORDER_SPAREPART_USAGE" : request.Reason,
            Notes = request.Notes,
            RuntimeAtReplacement = request.RuntimeAtReplacement,
            CreatedAt = DateTime.Now
        });

        await RefreshLifecycleAsync(workOrder.AssetId, request.SparepartId, request.RuntimeAtReplacement);
    }

    public async Task<SparePartLifecycleDashboardResponse> GetDashboardAsync()
    {
        var rows = await LoadLifecycleRowsAsync(null, null, null, null);
        var histories = await Context.SparePartReplacementHistories
            .AsNoTracking()
            .Include(x => x.Asset)
            .Include(x => x.Sparepart)
            .ToListAsync();

        var now = DateTime.Now;
        var monthlyCost = histories
            .Where(x => x.ReplacementDate.Year == now.Year && x.ReplacementDate.Month == now.Month)
            .Sum(ReplacementCost);
        var yearlyCost = histories
            .Where(x => x.ReplacementDate.Year == now.Year)
            .Sum(ReplacementCost);

        var costPerAsset = histories
            .GroupBy(x => new { x.AssetId, x.Asset!.AssetCode, x.Asset.AssetName })
            .Select(x => new SparePartCostByAsset
            {
                AssetId = x.Key.AssetId,
                AssetCode = x.Key.AssetCode,
                AssetName = x.Key.AssetName,
                Cost = x.Sum(ReplacementCost)
            })
            .OrderByDescending(x => x.Cost)
            .ToList();

        var costPerPart = histories
            .GroupBy(x => new { x.SparepartId, x.Sparepart!.PartCode, x.Sparepart.PartName })
            .Select(x => new SparePartCostByPart
            {
                SparepartId = x.Key.SparepartId,
                PartCode = x.Key.PartCode,
                PartName = x.Key.PartName,
                Cost = x.Sum(ReplacementCost)
            })
            .OrderByDescending(x => x.Cost)
            .ToList();

        var frequencyByAsset = histories
            .GroupBy(x => new { x.AssetId, x.Asset!.AssetCode, x.Asset.AssetName })
            .Select(x => new SparePartAssetReplacementFrequency
            {
                AssetId = x.Key.AssetId,
                AssetCode = x.Key.AssetCode,
                AssetName = x.Key.AssetName,
                ReplacementCount = x.Count()
            })
            .OrderByDescending(x => x.ReplacementCount)
            .FirstOrDefault();

        return new SparePartLifecycleDashboardResponse
        {
            TotalInstalledSpareParts = rows.Count,
            NearEndOfLifeCount = rows.Count(x => x.Status is SparePartLifecycleStatus.WARNING or SparePartLifecycleStatus.CRITICAL),
            OverdueReplacementCount = rows.Count(x => x.Status == SparePartLifecycleStatus.OVERDUE),
            MonthlySparePartCost = monthlyCost,
            YearlySparePartCost = yearlyCost,
            AssetWithHighestReplacementFrequency = frequencyByAsset,
            NearEndOfLife = rows
                .Where(x => x.Status is SparePartLifecycleStatus.WARNING or SparePartLifecycleStatus.CRITICAL)
                .OrderByDescending(x => x.HealthPercentage ?? 0)
                .Take(10)
                .ToList(),
            OverdueReplacement = rows
                .Where(x => x.Status == SparePartLifecycleStatus.OVERDUE)
                .OrderByDescending(x => x.HealthPercentage ?? 0)
                .Take(10)
                .ToList(),
            FrequentlyReplacedParts = histories
                .GroupBy(x => new { x.SparepartId, x.Sparepart!.PartCode, x.Sparepart.PartName })
                .Select(x => new SparePartFrequentlyReplaced
                {
                    SparepartId = x.Key.SparepartId,
                    PartCode = x.Key.PartCode,
                    PartName = x.Key.PartName,
                    TotalReplacement = x.Count(),
                    LastReplacementDate = x.Max(item => item.ReplacementDate)
                })
                .OrderByDescending(x => x.TotalReplacement)
                .Take(10)
                .ToList(),
            CostPerAsset = costPerAsset.Take(10).ToList(),
            CostPerSparePart = costPerPart.Take(10).ToList()
        };
    }

    private async Task<List<SparePartLifecycleRow>> LoadLifecycleRowsAsync(int? assetId, int? sparepartId, string? search, decimal? currentRuntimeHour)
    {
        var query = Context.SparePartAssetMappings
            .AsNoTracking()
            .Include(x => x.Asset)
            .Include(x => x.Sparepart)
            .Where(x => x.IsActive)
            .AsQueryable();

        if (assetId.HasValue)
        {
            query = query.Where(x => x.AssetId == assetId.Value);
        }

        if (sparepartId.HasValue)
        {
            query = query.Where(x => x.SparepartId == sparepartId.Value);
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(x =>
                x.Asset!.AssetCode.Contains(search) ||
                x.Asset.AssetName.Contains(search) ||
                x.Sparepart!.PartCode.Contains(search) ||
                x.Sparepart.PartName.Contains(search));
        }

        var mappings = await query.OrderBy(x => x.Asset!.AssetCode).ThenBy(x => x.Sparepart!.PartCode).ToListAsync();
        var standards = await Context.SparePartLifecycleStandards.AsNoTracking().ToDictionaryAsync(x => x.SparepartId);
        var lifecycles = await Context.SparePartLifecycles.AsNoTracking().ToDictionaryAsync(x => $"{x.AssetId}:{x.SparepartId}");
        var histories = await Context.SparePartReplacementHistories
            .AsNoTracking()
            .GroupBy(x => new { x.AssetId, x.SparepartId })
            .Select(x => new
            {
                x.Key.AssetId,
                x.Key.SparepartId,
                Count = x.Count(),
                Quantity = x.Sum(item => item.Quantity)
            })
            .ToListAsync();
        var historyByKey = histories.ToDictionary(x => $"{x.AssetId}:{x.SparepartId}");

        return mappings.Select(mapping =>
        {
            standards.TryGetValue(mapping.SparepartId, out var standard);
            lifecycles.TryGetValue($"{mapping.AssetId}:{mapping.SparepartId}", out var lifecycle);
            historyByKey.TryGetValue($"{mapping.AssetId}:{mapping.SparepartId}", out var history);
            return BuildRow(mapping, standard, lifecycle, history?.Count ?? 0, history?.Quantity ?? 0, currentRuntimeHour);
        }).ToList();
    }

    private SparePartLifecycleRow BuildRow(
        SparePartAssetMapping mapping,
        SparePartLifecycleStandard? standard,
        SparePartLifecycle? lifecycle,
        int replacementCount,
        decimal totalReplacementQuantity,
        decimal? currentRuntimeHour)
    {
        var lifetimeType = standard?.StandardLifetimeType ?? SparePartLifetimeType.DAY_BASED;
        var lastDate = lifecycle?.LastReplacementDate ?? mapping.InstalledDate;
        var lastBy = lifecycle?.LastReplacedBy ?? mapping.InstalledBy;
        var runtimeAtReplacement = lifecycle?.RuntimeAtReplacement ?? mapping.RuntimeAtInstallation;
        var calculation = CalculateHealth(lifetimeType, standard, lastDate, runtimeAtReplacement, currentRuntimeHour, lifecycle);

        return new SparePartLifecycleRow
        {
            MappingId = mapping.Id,
            AssetId = mapping.AssetId,
            AssetCode = mapping.Asset?.AssetCode ?? string.Empty,
            AssetName = mapping.Asset?.AssetName ?? string.Empty,
            SparepartId = mapping.SparepartId,
            PartCode = mapping.Sparepart?.PartCode ?? string.Empty,
            PartName = mapping.Sparepart?.PartName ?? string.Empty,
            Category = mapping.Sparepart?.Category,
            Manufacturer = standard?.Manufacturer,
            Unit = mapping.Sparepart?.Unit ?? string.Empty,
            UnitPrice = mapping.Sparepart?.Price,
            StandardLifetimeType = lifetimeType,
            ExpectedLifetimeDay = standard?.ExpectedLifetimeDay,
            ExpectedLifetimeHour = standard?.ExpectedLifetimeHour,
            InstalledDate = mapping.InstalledDate,
            InstalledBy = mapping.InstalledBy,
            RuntimeAtInstallation = mapping.RuntimeAtInstallation,
            LastReplacementDate = lastDate,
            LastReplacedBy = lastBy,
            RuntimeAtReplacement = runtimeAtReplacement,
            CurrentAge = calculation.CurrentAge,
            RemainingLife = calculation.RemainingLife,
            HealthPercentage = calculation.HealthPercentage,
            Status = calculation.Status,
            LifetimeUnit = lifetimeType == SparePartLifetimeType.RUNNING_HOUR_BASED ? "hour" : "day",
            ReplacementCount = replacementCount,
            TotalReplacementQuantity = totalReplacementQuantity,
            TotalReplacementCost = totalReplacementQuantity * (mapping.Sparepart?.Price ?? 0),
            Notes = mapping.Notes
        };
    }

    private static (decimal? CurrentAge, decimal? RemainingLife, decimal? HealthPercentage, SparePartLifecycleStatus Status) CalculateHealth(
        SparePartLifetimeType lifetimeType,
        SparePartLifecycleStandard? standard,
        DateTime baselineDate,
        decimal? baselineRuntime,
        decimal? currentRuntimeHour,
        SparePartLifecycle? lifecycle)
    {
        if (standard == null)
        {
            return (null, null, null, SparePartLifecycleStatus.UNKNOWN);
        }

        decimal? used;
        decimal? expected;

        if (lifetimeType == SparePartLifetimeType.RUNNING_HOUR_BASED)
        {
            expected = standard.ExpectedLifetimeHour;
            used = currentRuntimeHour.HasValue && baselineRuntime.HasValue
                ? Math.Max(0, currentRuntimeHour.Value - baselineRuntime.Value)
                : lifecycle?.CurrentAge;
        }
        else
        {
            expected = standard.ExpectedLifetimeDay;
            used = Math.Max(0, (decimal)(DateTime.Now.Date - baselineDate.Date).TotalDays);
        }

        if (!expected.HasValue || expected.Value <= 0 || !used.HasValue)
        {
            return (used, null, null, SparePartLifecycleStatus.UNKNOWN);
        }

        var health = Math.Round(used.Value / expected.Value * 100, 2);
        var remaining = Math.Round(expected.Value - used.Value, 2);
        return (Math.Round(used.Value, 2), remaining, health, ResolveStatus(health, standard.WarningThresholdPercentage));
    }

    private static SparePartLifecycleStatus ResolveStatus(decimal health, decimal warningThreshold)
    {
        if (health >= 100)
        {
            return SparePartLifecycleStatus.OVERDUE;
        }

        if (health >= 90)
        {
            return SparePartLifecycleStatus.CRITICAL;
        }

        return health >= warningThreshold ? SparePartLifecycleStatus.WARNING : SparePartLifecycleStatus.NORMAL;
    }

    private async Task RefreshLifecycleAsync(int assetId, int sparepartId, decimal? currentRuntimeHour)
    {
        var mapping = Context.SparePartAssetMappings.Local
            .Where(x => x.AssetId == assetId && x.SparepartId == sparepartId && x.IsActive)
            .OrderByDescending(x => x.InstalledDate)
            .FirstOrDefault()
            ?? await Context.SparePartAssetMappings
                .Where(x => x.AssetId == assetId && x.SparepartId == sparepartId && x.IsActive)
                .OrderByDescending(x => x.InstalledDate)
                .FirstOrDefaultAsync();
        if (mapping == null)
        {
            return;
        }

        var latestHistory = Context.SparePartReplacementHistories.Local
            .Where(x => x.AssetId == assetId && x.SparepartId == sparepartId)
            .OrderByDescending(x => x.ReplacementDate)
            .ThenByDescending(x => x.Id)
            .FirstOrDefault()
            ?? await Context.SparePartReplacementHistories
                .Where(x => x.AssetId == assetId && x.SparepartId == sparepartId)
                .OrderByDescending(x => x.ReplacementDate)
                .ThenByDescending(x => x.Id)
                .FirstOrDefaultAsync();
        var standard = Context.SparePartLifecycleStandards.Local.FirstOrDefault(x => x.SparepartId == sparepartId)
            ?? await Context.SparePartLifecycleStandards.FirstOrDefaultAsync(x => x.SparepartId == sparepartId);
        var lifecycle = Context.SparePartLifecycles.Local.FirstOrDefault(x => x.AssetId == assetId && x.SparepartId == sparepartId)
            ?? await Context.SparePartLifecycles.FirstOrDefaultAsync(x => x.AssetId == assetId && x.SparepartId == sparepartId);
        if (lifecycle == null)
        {
            lifecycle = new SparePartLifecycle
            {
                AssetId = assetId,
                SparepartId = sparepartId
            };
            Context.SparePartLifecycles.Add(lifecycle);
        }

        var baselineDate = latestHistory?.ReplacementDate ?? mapping.InstalledDate;
        var baselineRuntime = latestHistory?.RuntimeAtReplacement ?? mapping.RuntimeAtInstallation;
        var calculation = CalculateHealth(standard?.StandardLifetimeType ?? SparePartLifetimeType.DAY_BASED, standard, baselineDate, baselineRuntime, currentRuntimeHour, lifecycle);

        lifecycle.LastReplacementDate = baselineDate;
        lifecycle.LastReplacedBy = latestHistory?.Technician ?? mapping.InstalledBy;
        lifecycle.RuntimeAtReplacement = baselineRuntime;
        lifecycle.CurrentAge = calculation.CurrentAge;
        lifecycle.RemainingLife = calculation.RemainingLife;
        lifecycle.HealthPercentage = calculation.HealthPercentage;
        lifecycle.Status = calculation.Status;
        lifecycle.UpdatedAt = DateTime.Now;
    }

    private async Task EnsureActiveMappingAsync(int assetId, int sparepartId, DateTime installedDate, string? installedBy, decimal? runtimeAtInstallation)
    {
        var mapping = await Context.SparePartAssetMappings.FirstOrDefaultAsync(x =>
            x.AssetId == assetId &&
            x.SparepartId == sparepartId &&
            x.IsActive);
        if (mapping != null)
        {
            return;
        }

        Context.SparePartAssetMappings.Add(new SparePartAssetMapping
        {
            AssetId = assetId,
            SparepartId = sparepartId,
            InstalledDate = installedDate,
            InstalledBy = installedBy,
            RuntimeAtInstallation = runtimeAtInstallation,
            Notes = "Created automatically from replacement history.",
            IsActive = true,
            CreatedAt = DateTime.Now,
            UpdatedAt = DateTime.Now
        });
    }

    private async Task EnsureAssetExistsAsync(int assetId)
    {
        if (!await Context.Assets.AnyAsync(x => x.Id == assetId))
        {
            throw new InvalidOperationException("Asset tidak ditemukan.");
        }
    }

    private async Task EnsureSparepartExistsAsync(int sparepartId)
    {
        if (!await Context.Spareparts.AnyAsync(x => x.Id == sparepartId))
        {
            throw new InvalidOperationException("Sparepart tidak ditemukan.");
        }
    }

    private async Task UpsertStandardWithoutSaveAsync(SparePartLifecycleStandardRequest request, bool requireLifetime)
    {
        var standard = await GetTrackedStandardAsync(request.SparepartId);
        if (standard == null)
        {
            standard = new SparePartLifecycleStandard
            {
                SparepartId = request.SparepartId,
                CreatedAt = DateTime.Now
            };
            Context.SparePartLifecycleStandards.Add(standard);
        }

        ApplyStandardRequest(standard, request, requireLifetime);
    }

    private Task<SparePartLifecycleStandard?> GetTrackedStandardAsync(int sparepartId)
    {
        return Context.SparePartLifecycleStandards.FirstOrDefaultAsync(x => x.SparepartId == sparepartId);
    }

    private static void ApplyStandardRequest(SparePartLifecycleStandard standard, SparePartLifecycleStandardRequest request, bool requireLifetime)
    {
        if (request.StandardLifetimeType == SparePartLifetimeType.DAY_BASED)
        {
            if (requireLifetime && (!request.ExpectedLifetimeDay.HasValue || request.ExpectedLifetimeDay.Value <= 0))
            {
                throw new InvalidOperationException("Expected lifetime day wajib diisi untuk day based lifecycle.");
            }
        }
        else if (requireLifetime && (!request.ExpectedLifetimeHour.HasValue || request.ExpectedLifetimeHour.Value <= 0))
        {
            throw new InvalidOperationException("Expected lifetime hour wajib diisi untuk running hour lifecycle.");
        }

        standard.Manufacturer = request.Manufacturer;
        standard.StandardLifetimeType = request.StandardLifetimeType;
        standard.ExpectedLifetimeDay = request.StandardLifetimeType == SparePartLifetimeType.DAY_BASED ? request.ExpectedLifetimeDay : null;
        standard.ExpectedLifetimeHour = request.StandardLifetimeType == SparePartLifetimeType.RUNNING_HOUR_BASED ? request.ExpectedLifetimeHour : null;
        standard.WarningThresholdPercentage = request.WarningThresholdPercentage.GetValueOrDefault(70);
        standard.UpdatedAt = DateTime.Now;
    }

    private static bool ShouldUpsertStandard(SparePartLifecycleStandardRequest request)
    {
        return request.ExpectedLifetimeDay.HasValue ||
               request.ExpectedLifetimeHour.HasValue ||
               request.WarningThresholdPercentage.HasValue ||
               !string.IsNullOrWhiteSpace(request.Manufacturer);
    }

    private static decimal ReplacementCost(SparePartReplacementHistory history)
    {
        return history.Quantity * (history.Sparepart?.Price ?? 0);
    }
}
