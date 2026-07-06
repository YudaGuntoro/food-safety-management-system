using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Repository.ProblemReportRepository;

public interface IProblemReportRepository
{
    Task<List<ProblemReport>> GetProblemReportsAsync(int? assetId, ProblemReportStatus? status, ProblemReportCategory? category, string? reportedBy);
    Task<ProblemReport?> GetProblemReportAsync(int id);
    Task<string> GetNextReportNumberAsync();
    Task<ProblemReport> CreateProblemReportAsync(ProblemReport report);
    Task<ProblemReport?> UpdateProblemReportAsync(int id, ProblemReport report);
    Task<bool> DeleteProblemReportAsync(int id);
}
