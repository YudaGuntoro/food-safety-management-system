using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Repository.SparePartLifecycleRepository;

public interface ISparePartLifecycleRepository
{
    Task<List<SparePartLifecycleStandard>> GetStandardsAsync(string? search);
    Task<SparePartLifecycleStandard?> GetStandardAsync(int sparepartId);
    Task<SparePartLifecycleStandard> UpsertStandardAsync(SparePartLifecycleStandardRequest request);
    Task<List<SparePartLifecycleRow>> GetLifecycleRowsAsync(int? assetId, int? sparepartId, SparePartLifecycleStatus? status, string? search, decimal? currentRuntimeHour);
    Task<List<SparePartReplacementHistoryResponse>> GetReplacementHistoryAsync(int? assetId, int? sparepartId, int? workOrderId);
    Task<SparePartAssetMapping> CreateMappingAsync(SparePartAssetMappingRequest request);
    Task<SparePartAssetMapping?> UpdateMappingAsync(int id, SparePartAssetMappingRequest request);
    Task<bool> DeleteMappingAsync(int id);
    Task<SparePartReplacementHistory> CreateReplacementHistoryAsync(SparePartReplacementHistoryRequest request);
    Task RecordReplacementFromWorkOrderAsync(WorkOrder workOrder, WorkOrderSparepartRequest request, DateTime replacementDate);
    Task<SparePartLifecycleDashboardResponse> GetDashboardAsync();
}
