using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Repository.WorkOrderSparepartRepository;

namespace FoodSafetyManagementSystem.Persistence.Services.WorkOrderSparepartService;

public class WorkOrderSparepartService : IWorkOrderSparepartService
{
    protected readonly IWorkOrderSparepartRepository Context;

    public WorkOrderSparepartService(IWorkOrderSparepartRepository data) => Context = data;

    public Task<List<WorkOrderSparepartUsage>> GetUsagesAsync(int workOrderId)
    {
        return Context.GetUsagesAsync(workOrderId);
    }

    public Task<WorkOrderSparepartUsage?> UseSparepartAsync(int workOrderId, WorkOrderSparepartRequest request)
    {
        return Context.UseSparepartAsync(workOrderId, request);
    }
}
