using FoodSafetyManagementSystem.Domain.Mapping.Entities;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.EntityFrameworkCore;

namespace FoodSafetyManagementSystem.Repository.MachineTroubleRepository;

public class MachineTroubleRepository : IMachineTroubleRepository
{
    private readonly FoodSafetyManagementSystemDbContext Context;

    public MachineTroubleRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

    public async Task<IEnumerable<MachineStatus>> GetMachineStatusTroubleAsync()
    {
        return await Context.MachineStatusHistory
            .AsNoTracking()
            .Where(x => x.Status != "Run" && x.EndTime == null)
            .OrderByDescending(x => x.StartTime)
            .ToListAsync();
    }
}
