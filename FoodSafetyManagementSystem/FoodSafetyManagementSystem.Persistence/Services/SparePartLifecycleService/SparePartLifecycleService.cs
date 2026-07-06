using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Repository.SparePartLifecycleRepository;

namespace FoodSafetyManagementSystem.Persistence.Services.SparePartLifecycleService;

public class SparePartLifecycleService : ISparePartLifecycleService
{
    protected readonly ISparePartLifecycleRepository Context;

    public SparePartLifecycleService(ISparePartLifecycleRepository data) => Context = data;

    public Task<List<SparePartLifecycleStandard>> GetStandardsAsync(string? search)
    {
        return Context.GetStandardsAsync(search);
    }

    public Task<SparePartLifecycleStandard?> GetStandardAsync(int sparepartId)
    {
        return Context.GetStandardAsync(sparepartId);
    }

    public Task<SparePartLifecycleStandard> UpsertStandardAsync(SparePartLifecycleStandardRequest request)
    {
        return Context.UpsertStandardAsync(request);
    }

    public Task<List<SparePartLifecycleRow>> GetLifecycleRowsAsync(int? assetId, int? sparepartId, SparePartLifecycleStatus? status, string? search, decimal? currentRuntimeHour)
    {
        return Context.GetLifecycleRowsAsync(assetId, sparepartId, status, search, currentRuntimeHour);
    }

    public Task<List<SparePartReplacementHistoryResponse>> GetReplacementHistoryAsync(int? assetId, int? sparepartId, int? workOrderId)
    {
        return Context.GetReplacementHistoryAsync(assetId, sparepartId, workOrderId);
    }

    public Task<SparePartAssetMapping> CreateMappingAsync(SparePartAssetMappingRequest request)
    {
        return Context.CreateMappingAsync(request);
    }

    public Task<SparePartAssetMapping?> UpdateMappingAsync(int id, SparePartAssetMappingRequest request)
    {
        return Context.UpdateMappingAsync(id, request);
    }

    public Task<bool> DeleteMappingAsync(int id)
    {
        return Context.DeleteMappingAsync(id);
    }

    public Task<SparePartReplacementHistory> CreateReplacementHistoryAsync(SparePartReplacementHistoryRequest request)
    {
        return Context.CreateReplacementHistoryAsync(request);
    }

    public Task<SparePartLifecycleDashboardResponse> GetDashboardAsync()
    {
        return Context.GetDashboardAsync();
    }
}
