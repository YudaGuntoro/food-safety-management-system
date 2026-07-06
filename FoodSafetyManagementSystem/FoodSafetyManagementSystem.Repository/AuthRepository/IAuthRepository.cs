using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Repository.AuthRepository;

public interface IAuthRepository
{
    Task<AppUser?> GetUserForLoginAsync(string username);
    Task UpdateLastLoginAsync(int userId, DateTime lastLoginAt);
}
