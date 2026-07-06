using FoodSafetyManagementSystem.Domain.Mapping.Entities;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace FoodSafetyManagementSystem.Persistence.Services.MachineTroubleService
{
    public interface IMachineTroubleService
    {
        Task<IEnumerable<MachineStatus>> GetMachineStatusTrouble();
    }
}
