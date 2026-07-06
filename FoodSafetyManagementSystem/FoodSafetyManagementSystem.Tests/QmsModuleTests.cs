using FoodSafetyManagementSystem.API.Controllers;
using FoodSafetyManagementSystem.Domain.Qms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Xunit;

namespace FoodSafetyManagementSystem.Tests;

public class QmsModuleTests
{
    [Theory]
    [InlineData("SANITATION")]
    [InlineData("ALLERGEN")]
    [InlineData("LAB_RELEASE")]
    public async Task CreateRegisterItem_PersistsOperationalFsmsCategory(string category)
    {
        await using var db = CreateDbContext();
        var controller = CreateController(db);
        var input = new QmsRegisterItem
        {
            Category = category.ToLowerInvariant(),
            ReferenceNumber = $"{category}-TEST-001",
            Title = "Operational control test",
            Department = "Quality Assurance",
            Owner = "Process Owner",
            Status = "open",
            Priority = "high",
            Likelihood = 3,
            Severity = 4,
            MetadataJson = "{\"batch\":\"TEST-001\"}"
        };

        var result = await controller.CreateRegisterItem(input, CancellationToken.None);
        var stored = await db.QmsRegisterItems.SingleAsync();

        Assert.IsType<ObjectResult>(result);
        Assert.Equal(category, stored.Category);
        Assert.Equal(12, stored.RiskScore);
        Assert.Equal("HIGH", stored.Priority);
    }

    [Fact]
    public async Task CreateMonitoring_FailedControlWithoutDeviationAction_IsRejected()
    {
        await using var db = CreateDbContext();
        var controller = CreateController(db);
        var input = new QmsMonitoringRecord
        {
            FormCode = "FR-CCP-001",
            ControlPoint = "CCP-01 Cooking",
            Product = "Test sauce",
            BatchNumber = "BATCH-001",
            Parameter = "Temperature",
            Specification = ">= 85 C",
            ActualValue = "82 C",
            Result = "FAIL",
            CheckedBy = "Operator"
        };

        var result = await controller.CreateMonitoring(input, CancellationToken.None);

        Assert.IsType<BadRequestObjectResult>(result);
        Assert.Empty(await db.QmsMonitoringRecords.ToListAsync());
    }

    private static QmsController CreateController(FoodSafetyManagementSystemDbContext db) =>
        new(db)
        {
            ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext()
            }
        };

    private static FoodSafetyManagementSystemDbContext CreateDbContext()
    {
        var options = new DbContextOptionsBuilder<FoodSafetyManagementSystemDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options;

        return new FoodSafetyManagementSystemDbContext(options);
    }
}
