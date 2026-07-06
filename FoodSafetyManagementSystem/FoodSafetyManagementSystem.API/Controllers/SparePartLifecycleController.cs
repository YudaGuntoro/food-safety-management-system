using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Persistence.Services.SparePartLifecycleService;
using Microsoft.AspNetCore.Mvc;

namespace FoodSafetyManagementSystem.API.Controllers;

[ApiController]
[Route("api/spare-part-lifecycle")]
public class SparePartLifecycleController : FoodSafetyManagementSystemControllerBase
{
    private readonly ISparePartLifecycleService _service;

    public SparePartLifecycleController(ISparePartLifecycleService service) => _service = service;

    [HttpGet("dashboard")]
    public async Task<IActionResult> Dashboard()
    {
        return ApiOk(await _service.GetDashboardAsync());
    }

    [HttpGet("standards")]
    public async Task<IActionResult> Standards([FromQuery] string? search)
    {
        return ApiOk(await _service.GetStandardsAsync(search));
    }

    [HttpGet("standards/{sparepartId:int}")]
    public async Task<IActionResult> Standard(int sparepartId)
    {
        var result = await _service.GetStandardAsync(sparepartId);
        return result == null ? ApiNotFound() : ApiOk(result);
    }

    [HttpPost("standards")]
    public async Task<IActionResult> UpsertStandard([FromBody] SparePartLifecycleStandardRequest request)
    {
        try
        {
            return ApiOk(await _service.UpsertStandardAsync(request), "Standard lifecycle saved");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpGet("mappings")]
    public async Task<IActionResult> Mappings(
        [FromQuery(Name = "asset_id")] int? assetId,
        [FromQuery(Name = "sparepart_id")] int? sparepartId,
        [FromQuery] SparePartLifecycleStatus? status,
        [FromQuery] string? search,
        [FromQuery(Name = "current_runtime_hour")] decimal? currentRuntimeHour)
    {
        return ApiOk(await _service.GetLifecycleRowsAsync(assetId, sparepartId, status, search, currentRuntimeHour));
    }

    [HttpGet("assets/{assetId:int}")]
    public async Task<IActionResult> AssetLifecycle(int assetId, [FromQuery(Name = "current_runtime_hour")] decimal? currentRuntimeHour)
    {
        return ApiOk(await _service.GetLifecycleRowsAsync(assetId, null, null, null, currentRuntimeHour));
    }

    [HttpPost("mappings")]
    public async Task<IActionResult> CreateMapping([FromBody] SparePartAssetMappingRequest request)
    {
        try
        {
            return ApiCreated(await _service.CreateMappingAsync(request));
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPut("mappings/{id:int}")]
    public async Task<IActionResult> UpdateMapping(int id, [FromBody] SparePartAssetMappingRequest request)
    {
        try
        {
            var result = await _service.UpdateMappingAsync(id, request);
            return result == null ? ApiNotFound() : ApiOk(result, "Mapping updated");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpDelete("mappings/{id:int}")]
    public async Task<IActionResult> DeleteMapping(int id)
    {
        return await _service.DeleteMappingAsync(id) ? ApiNoContent() : ApiNotFound();
    }

    [HttpGet("history")]
    public async Task<IActionResult> History(
        [FromQuery(Name = "asset_id")] int? assetId,
        [FromQuery(Name = "sparepart_id")] int? sparepartId,
        [FromQuery(Name = "work_order_id")] int? workOrderId)
    {
        return ApiOk(await _service.GetReplacementHistoryAsync(assetId, sparepartId, workOrderId));
    }

    [HttpPost("history")]
    public async Task<IActionResult> CreateHistory([FromBody] SparePartReplacementHistoryRequest request)
    {
        try
        {
            return ApiCreated(await _service.CreateReplacementHistoryAsync(request), "Replacement history recorded");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }
}
