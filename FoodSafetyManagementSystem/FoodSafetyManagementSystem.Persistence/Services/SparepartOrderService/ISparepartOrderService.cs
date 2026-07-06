using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Persistence.Services.SparepartOrderService;

public interface ISparepartOrderService
{
    Task<List<SparepartOrder>> GetSparepartOrdersAsync(int? sparepartId, SparepartOrderStatus? status, string? search);
    Task<SparepartOrder?> GetSparepartOrderAsync(int id);
    Task<SparepartOrder> CreateSparepartOrderAsync(SparepartOrder order);
    Task<SparepartOrder?> ApproveSparepartOrderAsync(int id, SparepartOrderApproveRequest request);
    Task<SparepartOrder?> RejectSparepartOrderAsync(int id, SparepartOrderRejectRequest request);
    Task<SparepartOrder?> MarkSparepartOrderOrderedAsync(int id, SparepartOrderMarkOrderedRequest request);
    Task<SparepartOrder?> ReceiveSparepartOrderAsync(int id, SparepartOrderReceiveRequest request);
    Task<SparepartOrder?> CancelSparepartOrderAsync(int id, SparepartOrderCancelRequest request);
}
