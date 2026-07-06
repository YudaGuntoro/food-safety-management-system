using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Repository.KpiRepository;

public interface IKpiRepository
{
    Task<ReliabilityKpiResponse> GetReliabilityKpiAsync(int? assetId, DateTime? startDate, DateTime? endDate);
}
