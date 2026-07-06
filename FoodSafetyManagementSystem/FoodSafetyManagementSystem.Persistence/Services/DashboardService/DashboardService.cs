using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Repository.DashboardRepository;

namespace FoodSafetyManagementSystem.Persistence.Services.DashboardService;

public class DashboardService : IDashboardService
{
    protected readonly IDashboardRepository Context;

    public DashboardService(IDashboardRepository data) => Context = data;

    public Task<DashboardSummaryResponse> GetDashboardSummaryAsync()
    {
        return Context.GetDashboardSummaryAsync();
    }
}
