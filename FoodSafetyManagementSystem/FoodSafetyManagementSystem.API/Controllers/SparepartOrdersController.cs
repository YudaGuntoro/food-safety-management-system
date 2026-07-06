using System.Security.Claims;
using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Persistence.Services.SparepartOrderService;
using Microsoft.AspNetCore.Mvc;

namespace FoodSafetyManagementSystem.API.Controllers;

[ApiController]
[Route("api/sparepart-orders")]
public class SparepartOrdersController : FoodSafetyManagementSystemControllerBase
{
    private readonly ISparepartOrderService _service;

    public SparepartOrdersController(ISparepartOrderService service) => _service = service;

    [HttpGet]
    public async Task<IActionResult> Get(
        [FromQuery(Name = "sparepart_id")] int? sparepartId,
        [FromQuery] SparepartOrderStatus? status,
        [FromQuery] string? search)
    {
        return ApiOk(await _service.GetSparepartOrdersAsync(sparepartId, status, search));
    }

    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id)
    {
        var result = await _service.GetSparepartOrderAsync(id);
        return result == null ? ApiNotFound() : ApiOk(result);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] SparepartOrder order)
    {
        try
        {
            order.RequestedBy = string.IsNullOrWhiteSpace(order.RequestedBy) ? CurrentUserLabel() : order.RequestedBy;
            return ApiCreated(await _service.CreateSparepartOrderAsync(order));
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPatch("{id:int}/approve")]
    public async Task<IActionResult> Approve(int id, [FromBody] SparepartOrderApproveRequest request)
    {
        try
        {
            request.ApprovedBy = string.IsNullOrWhiteSpace(request.ApprovedBy) ? CurrentUserLabel() : request.ApprovedBy;
            var result = await _service.ApproveSparepartOrderAsync(id, request);
            return result == null ? ApiNotFound() : ApiOk(result, "Sparepart order approved");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPatch("{id:int}/reject")]
    public async Task<IActionResult> Reject(int id, [FromBody] SparepartOrderRejectRequest request)
    {
        try
        {
            request.RejectedBy = string.IsNullOrWhiteSpace(request.RejectedBy) ? CurrentUserLabel() : request.RejectedBy;
            var result = await _service.RejectSparepartOrderAsync(id, request);
            return result == null ? ApiNotFound() : ApiOk(result, "Sparepart order rejected");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPatch("{id:int}/order")]
    public async Task<IActionResult> MarkOrdered(int id, [FromBody] SparepartOrderMarkOrderedRequest request)
    {
        try
        {
            request.OrderedBy = string.IsNullOrWhiteSpace(request.OrderedBy) ? CurrentUserLabel() : request.OrderedBy;
            var result = await _service.MarkSparepartOrderOrderedAsync(id, request);
            return result == null ? ApiNotFound() : ApiOk(result, "Sparepart order marked as ordered");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPatch("{id:int}/receive")]
    public async Task<IActionResult> Receive(int id, [FromBody] SparepartOrderReceiveRequest request)
    {
        try
        {
            request.ReceivedBy = string.IsNullOrWhiteSpace(request.ReceivedBy) ? CurrentUserLabel() : request.ReceivedBy;
            var result = await _service.ReceiveSparepartOrderAsync(id, request);
            return result == null ? ApiNotFound() : ApiOk(result, "Sparepart order received");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPatch("{id:int}/cancel")]
    public async Task<IActionResult> Cancel(int id, [FromBody] SparepartOrderCancelRequest request)
    {
        try
        {
            request.CancelledBy = string.IsNullOrWhiteSpace(request.CancelledBy) ? CurrentUserLabel() : request.CancelledBy;
            var result = await _service.CancelSparepartOrderAsync(id, request);
            return result == null ? ApiNotFound() : ApiOk(result, "Sparepart order cancelled");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    private string CurrentUserLabel()
    {
        return User.FindFirst("full_name")?.Value
            ?? User.FindFirst(ClaimTypes.Name)?.Value
            ?? User.FindFirst("username")?.Value
            ?? "SYSTEM";
    }
}
