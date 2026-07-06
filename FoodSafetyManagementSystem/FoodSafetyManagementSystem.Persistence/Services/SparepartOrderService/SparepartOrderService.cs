using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Repository.SparepartOrderRepository;

namespace FoodSafetyManagementSystem.Persistence.Services.SparepartOrderService;

public class SparepartOrderService : ISparepartOrderService
{
    protected readonly ISparepartOrderRepository Context;

    public SparepartOrderService(ISparepartOrderRepository data) => Context = data;

    public Task<List<SparepartOrder>> GetSparepartOrdersAsync(int? sparepartId, SparepartOrderStatus? status, string? search)
    {
        return Context.GetSparepartOrdersAsync(sparepartId, status, search);
    }

    public Task<SparepartOrder?> GetSparepartOrderAsync(int id)
    {
        return Context.GetSparepartOrderAsync(id);
    }

    public Task<SparepartOrder> CreateSparepartOrderAsync(SparepartOrder order)
    {
        return Context.CreateSparepartOrderAsync(order);
    }

    public Task<SparepartOrder?> ApproveSparepartOrderAsync(int id, SparepartOrderApproveRequest request)
    {
        return Context.ApproveSparepartOrderAsync(id, request);
    }

    public Task<SparepartOrder?> RejectSparepartOrderAsync(int id, SparepartOrderRejectRequest request)
    {
        return Context.RejectSparepartOrderAsync(id, request);
    }

    public Task<SparepartOrder?> MarkSparepartOrderOrderedAsync(int id, SparepartOrderMarkOrderedRequest request)
    {
        return Context.MarkSparepartOrderOrderedAsync(id, request);
    }

    public Task<SparepartOrder?> ReceiveSparepartOrderAsync(int id, SparepartOrderReceiveRequest request)
    {
        return Context.ReceiveSparepartOrderAsync(id, request);
    }

    public Task<SparepartOrder?> CancelSparepartOrderAsync(int id, SparepartOrderCancelRequest request)
    {
        return Context.CancelSparepartOrderAsync(id, request);
    }
}
