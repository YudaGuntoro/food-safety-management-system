using FoodSafetyManagementSystem.Persistence.Services.DashboardService;
using Microsoft.AspNetCore.Mvc;

namespace FoodSafetyManagementSystem.API.Controllers;

[ApiController]
[Route("api/dashboard")]
public class DashboardController : FoodSafetyManagementSystemControllerBase
{
    private readonly IDashboardService _service;

    public DashboardController(IDashboardService service) => _service = service;

    [HttpGet("summary")]
    public async Task<IActionResult> Summary()
    {
        return ApiOk(await _service.GetDashboardSummaryAsync());
    }
}
