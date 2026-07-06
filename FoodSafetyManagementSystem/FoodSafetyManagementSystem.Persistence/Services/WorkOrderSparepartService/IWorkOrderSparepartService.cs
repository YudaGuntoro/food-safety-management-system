using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Persistence.Services.WorkOrderSparepartService;

public interface IWorkOrderSparepartService
{
    Task<List<WorkOrderSparepartUsage>> GetUsagesAsync(int workOrderId);
    Task<WorkOrderSparepartUsage?> UseSparepartAsync(int workOrderId, WorkOrderSparepartRequest request);
}
