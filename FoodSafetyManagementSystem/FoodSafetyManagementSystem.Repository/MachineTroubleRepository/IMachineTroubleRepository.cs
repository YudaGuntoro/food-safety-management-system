using FoodSafetyManagementSystem.Domain.Mapping.Entities;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace FoodSafetyManagementSystem.Repository.MachineTroubleRepository
{
    public interface IMachineTroubleRepository
    {
        Task<IEnumerable<MachineStatus>> GetMachineStatusTroubleAsync();
    }
}
