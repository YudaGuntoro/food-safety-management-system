using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Persistence.Services.DashboardService;

public interface IDashboardService
{
    Task<DashboardSummaryResponse> GetDashboardSummaryAsync();
}
