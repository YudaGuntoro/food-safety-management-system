using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Repository.WorkOrderSparepartRepository;

public interface IWorkOrderSparepartRepository
{
    Task<List<WorkOrderSparepartUsage>> GetUsagesAsync(int workOrderId);
    Task<WorkOrderSparepartUsage?> UseSparepartAsync(int workOrderId, WorkOrderSparepartRequest request);
}
