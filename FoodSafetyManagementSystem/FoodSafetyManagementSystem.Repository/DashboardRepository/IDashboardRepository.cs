using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Repository.DashboardRepository;

public interface IDashboardRepository
{
    Task<DashboardSummaryResponse> GetDashboardSummaryAsync();
}
