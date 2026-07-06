using FoodSafetyManagementSystem.Domain.Cmms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.EntityFrameworkCore;

namespace FoodSafetyManagementSystem.Repository.AuthRepository;

public class AuthRepository : IAuthRepository
{
    private readonly FoodSafetyManagementSystemDbContext Context;

    public AuthRepository(FoodSafetyManagementSystemDbContext context) => Context = context;

    public Task<AppUser?> GetUserForLoginAsync(string username)
    {
        return Context.Users.AsNoTracking().FirstOrDefaultAsync(x => x.Username == username);
    }

    public async Task UpdateLastLoginAsync(int userId, DateTime lastLoginAt)
    {
        var user = await Context.Users.FirstOrDefaultAsync(x => x.Id == userId);
        if (user == null)
        {
            return;
        }

        user.LastLoginAt = lastLoginAt;
        user.UpdatedAt = DateTime.Now;
        await Context.SaveChangesAsync();
    }
}
