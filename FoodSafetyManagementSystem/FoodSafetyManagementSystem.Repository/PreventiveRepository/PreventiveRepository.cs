using FoodSafetyManagementSystem.Domain.Mapping.Entities;
using FoodSafetyManagementSystem.Domain.Mapping.Request;
using FoodSafetyManagementSystem.Infrastructure.Context;

namespace FoodSafetyManagementSystem.Repository.PreventiveRepository
{
    public class PreventiveRepository : IPreventiveRepository
    {
        private readonly FoodSafetyManagementSystemDbContext Context;

        public PreventiveRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

        public async Task<bool> InsertPreventiveAsync(RequestPreventive data)
        {
            var preventive = new Preventive
            {
                Line = data.Line,
                Machine = data.Machine,
                Technician = data.Technician,
                Action = data.Action,
                Image = data.Image ?? Array.Empty<byte>(),
                TimeStamp = data.TimeStamp == default ? DateTime.Now : data.TimeStamp
            };

            Context.PreventiveHistory.Add(preventive);
            return await Context.SaveChangesAsync() > 0;
        }
    }
}
