using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Persistence.Services.FailureCodeService;

public interface IFailureCodeService
{
    Task<List<FailureCode>> GetFailureCodesAsync();
    Task<FailureCode?> GetFailureCodeAsync(int id);
    Task<FailureCode> CreateFailureCodeAsync(FailureCode failureCode);
    Task<FailureCode?> UpdateFailureCodeAsync(int id, FailureCode failureCode);
    Task<bool> DeleteFailureCodeAsync(int id);
}
