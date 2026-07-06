using FoodSafetyManagementSystem.Domain.Mapping.Entities;
using FoodSafetyManagementSystem.Repository.MachineTroubleRepository;
using FoodSafetyManagementSystem.Repository.PreventiveRepository;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace FoodSafetyManagementSystem.Persistence.Services.MachineTroubleService
{
    public class MachineTroubleService : IMachineTroubleService
    {
        protected readonly IMachineTroubleRepository Context;
        public MachineTroubleService(IMachineTroubleRepository Data) => Context = Data;

        public Task<IEnumerable<MachineStatus>> GetMachineStatusTrouble()
        {
            return Context.GetMachineStatusTroubleAsync();
        }
    }
}
