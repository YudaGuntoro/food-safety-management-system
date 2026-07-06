using FoodSafetyManagementSystem.Domain.Qms;
using FoodSafetyManagementSystem.Infrastructure.Context;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace FoodSafetyManagementSystem.API.Controllers;

[ApiController]
[Route("api/qms")]
public class QmsController(FoodSafetyManagementSystemDbContext db) : FoodSafetyManagementSystemControllerBase
{
    [HttpGet("dashboard")]
    public async Task<IActionResult> Dashboard(CancellationToken cancellationToken)
    {
        var now = DateTime.UtcNow;
        var effectiveDocuments = await db.QmsDocuments.CountAsync(x => x.Status == QmsWorkflowStatus.Effective, cancellationToken);
        var dueReview = await db.QmsDocuments.CountAsync(x => x.ReviewDate != null && x.ReviewDate <= now.AddDays(30), cancellationToken);
        var actions = db.QmsRegisterItems.Where(x => x.Category == "CAPA" || x.Category == "NCR");
        var totalActions = await actions.CountAsync(cancellationToken);
        var closedActions = await actions.CountAsync(x => x.Status == "CLOSED", cancellationToken);
        var openActions = await actions.CountAsync(x => x.Status != "CLOSED", cancellationToken);
        var overdueActions = await actions.CountAsync(x => x.Status != "CLOSED" && x.DueDate < now, cancellationToken);
        var openFindings = await db.QmsRegisterItems.CountAsync(x => x.Category == "AUDIT_FINDING" && x.Status != "CLOSED", cancellationToken);
        var significantHazards = await db.QmsHazardAnalyses.CountAsync(x => x.Significant == "YES", cancellationToken);
        var totalMonitoring = await db.QmsMonitoringRecords.CountAsync(cancellationToken);
        var passedMonitoring = await db.QmsMonitoringRecords.CountAsync(x => x.Result == "PASS", cancellationToken);
        var recentActions = await actions.OrderByDescending(x => x.CreatedAt).Take(6).ToListAsync(cancellationToken);
        var recentMonitoring = await db.QmsMonitoringRecords.OrderByDescending(x => x.MonitoredAt).Take(6).ToListAsync(cancellationToken);

        return ApiOk(new QmsDashboardDto(
            effectiveDocuments,
            dueReview,
            openActions,
            overdueActions,
            openFindings,
            significantHazards,
            totalActions == 0 ? 100 : Math.Round(closedActions * 100m / totalActions, 1),
            totalMonitoring == 0 ? 100 : Math.Round(passedMonitoring * 100m / totalMonitoring, 1),
            recentActions,
            recentMonitoring));
    }

    [HttpGet("documents")]
    public async Task<IActionResult> Documents([FromQuery] int? level, [FromQuery] string? category, [FromQuery] string? search, CancellationToken cancellationToken)
    {
        var query = db.QmsDocuments.AsNoTracking();
        if (level.HasValue) query = query.Where(x => (int)x.Level == level);
        if (!string.IsNullOrWhiteSpace(category)) query = query.Where(x => x.Category == category);
        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim();
            query = query.Where(x => x.DocumentNumber.Contains(term) || x.Title.Contains(term) || x.RelatedClauses.Contains(term));
        }
        return ApiOk(await query.OrderBy(x => x.Level).ThenBy(x => x.DocumentNumber).ToListAsync(cancellationToken));
    }

    [HttpGet("documents/{id:int}")]
    public async Task<IActionResult> Document(int id, CancellationToken cancellationToken)
    {
        var document = await db.QmsDocuments.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id, cancellationToken);
        return document is null ? ApiNotFound("Dokumen tidak ditemukan") : ApiOk(document);
    }

    [HttpPost("documents")]
    public async Task<IActionResult> CreateDocument([FromBody] QmsDocument document, CancellationToken cancellationToken)
    {
        document.Id = 0;
        document.CreatedAt = document.UpdatedAt = DateTime.UtcNow;
        db.QmsDocuments.Add(document);
        await db.SaveChangesAsync(cancellationToken);
        return ApiCreated(document, "Dokumen berhasil dibuat");
    }

    [HttpPut("documents/{id:int}")]
    public async Task<IActionResult> UpdateDocument(int id, [FromBody] QmsDocument input, CancellationToken cancellationToken)
    {
        var document = await db.QmsDocuments.FindAsync([id], cancellationToken);
        if (document is null) return ApiNotFound("Dokumen tidak ditemukan");
        db.Entry(document).CurrentValues.SetValues(input);
        document.Id = id;
        document.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(cancellationToken);
        return ApiOk(document, "Dokumen berhasil diperbarui");
    }

    [HttpGet("register/{category}")]
    public async Task<IActionResult> Register(string category, [FromQuery] string? status, CancellationToken cancellationToken)
    {
        var query = db.QmsRegisterItems.AsNoTracking().Where(x => x.Category == category.ToUpper());
        if (!string.IsNullOrWhiteSpace(status)) query = query.Where(x => x.Status == status.ToUpper());
        return ApiOk(await query.OrderByDescending(x => x.CreatedAt).ToListAsync(cancellationToken));
    }

    [HttpPost("register")]
    public async Task<IActionResult> CreateRegisterItem([FromBody] QmsRegisterItem item, CancellationToken cancellationToken)
    {
        try
        {
            NormalizeAndValidateRegisterItem(item);
            item.Id = 0;
            item.CreatedAt = item.UpdatedAt = DateTime.UtcNow;
            db.QmsRegisterItems.Add(item);
            await db.SaveChangesAsync(cancellationToken);
            return ApiCreated(item, "Record berhasil dibuat");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpPut("register/{id:int}")]
    public async Task<IActionResult> UpdateRegisterItem(int id, [FromBody] QmsRegisterItem input, CancellationToken cancellationToken)
    {
        try
        {
            NormalizeAndValidateRegisterItem(input);
            var item = await db.QmsRegisterItems.FindAsync([id], cancellationToken);
            if (item is null) return ApiNotFound("Record tidak ditemukan");
            db.Entry(item).CurrentValues.SetValues(input);
            item.Id = id;
            item.UpdatedAt = DateTime.UtcNow;
            await db.SaveChangesAsync(cancellationToken);
            return ApiOk(item, "Record berhasil diperbarui");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpGet("checklists")]
    public async Task<IActionResult> Checklists([FromQuery] string? standard, CancellationToken cancellationToken)
    {
        var query = db.QmsChecklistItems.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(standard)) query = query.Where(x => x.Standard == standard);
        return ApiOk(await query.OrderBy(x => x.Standard).ThenBy(x => x.SortOrder).ToListAsync(cancellationToken));
    }

    [HttpGet("hazards")]
    public async Task<IActionResult> Hazards([FromQuery] string? planCode, CancellationToken cancellationToken)
    {
        var query = db.QmsHazardAnalyses.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(planCode)) query = query.Where(x => x.PlanCode == planCode);
        return ApiOk(await query.OrderBy(x => x.PlanCode).ThenBy(x => x.ProcessStepNo).ToListAsync(cancellationToken));
    }

    [HttpPost("hazards")]
    public async Task<IActionResult> CreateHazard([FromBody] QmsHazardAnalysis hazard, CancellationToken cancellationToken)
    {
        hazard.Id = 0;
        hazard.RiskScore = hazard.Likelihood * hazard.Severity;
        db.QmsHazardAnalyses.Add(hazard);
        await db.SaveChangesAsync(cancellationToken);
        return ApiCreated(hazard, "Analisis bahaya berhasil dibuat");
    }

    [HttpGet("monitoring")]
    public async Task<IActionResult> Monitoring([FromQuery] string? controlPoint, [FromQuery] string? batchNumber, CancellationToken cancellationToken)
    {
        var query = db.QmsMonitoringRecords.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(controlPoint)) query = query.Where(x => x.ControlPoint == controlPoint);
        if (!string.IsNullOrWhiteSpace(batchNumber)) query = query.Where(x => x.BatchNumber == batchNumber);
        return ApiOk(await query.OrderByDescending(x => x.MonitoredAt).Take(500).ToListAsync(cancellationToken));
    }

    [HttpPost("monitoring")]
    public async Task<IActionResult> CreateMonitoring([FromBody] QmsMonitoringRecord record, CancellationToken cancellationToken)
    {
        try
        {
            record.Result = record.Result.Trim().ToUpperInvariant();
            if (string.IsNullOrWhiteSpace(record.ControlPoint) ||
                string.IsNullOrWhiteSpace(record.BatchNumber) ||
                string.IsNullOrWhiteSpace(record.Parameter) ||
                string.IsNullOrWhiteSpace(record.ActualValue) ||
                string.IsNullOrWhiteSpace(record.CheckedBy))
                throw new InvalidOperationException("Control point, batch, parameter, actual value, dan checker wajib diisi.");
            if (record.Result is not ("PASS" or "FAIL"))
                throw new InvalidOperationException("Result monitoring harus PASS atau FAIL.");
            if (record.Result == "FAIL" && string.IsNullOrWhiteSpace(record.DeviationAction))
                throw new InvalidOperationException("Deviation action wajib diisi untuk hasil FAIL.");

            record.Id = 0;
            if (record.MonitoredAt == default) record.MonitoredAt = DateTime.UtcNow;
            db.QmsMonitoringRecords.Add(record);
            await db.SaveChangesAsync(cancellationToken);
            return ApiCreated(record, "Monitoring berhasil direkam");
        }
        catch (Exception ex)
        {
            return ApiBadRequest(ex);
        }
    }

    [HttpGet("audit-program")]
    public async Task<IActionResult> AuditProgram([FromQuery] int? year, CancellationToken cancellationToken)
    {
        var selectedYear = year ?? DateTime.UtcNow.Year;
        var programs = await AuditProgramQuery()
            .AsNoTracking()
            .Where(x => x.AuditYear == selectedYear)
            .OrderBy(x => x.PlannedStartDate)
            .ToListAsync(cancellationToken);
        return ApiOk(programs.Select(ToAuditProgramDto).ToList());
    }

    [HttpPut("audit-program/{id:int}")]
    public async Task<IActionResult> UpdateAuditProgram(int id, [FromBody] QmsAuditExecutionUpdateRequest input, CancellationToken cancellationToken)
    {
        if (input.ActualEndDate.HasValue && !input.ActualStartDate.HasValue)
            return ApiBadRequest(new InvalidOperationException("Tanggal mulai aktual wajib diisi sebelum tanggal selesai."));
        if (input.ActualEndDate < input.ActualStartDate)
            return ApiBadRequest(new InvalidOperationException("Tanggal selesai aktual tidak boleh sebelum tanggal mulai."));

        var program = await db.QmsAuditPrograms
            .Include(x => x.Executions)
            .ThenInclude(x => x.Auditors)
            .FirstOrDefaultAsync(x => x.Id == id, cancellationToken);
        if (program is null) return ApiNotFound("Program audit tidak ditemukan");

        if (input.LeadAuditorUserId.HasValue)
        {
            var auditorExists = await db.Users.AnyAsync(
                x => x.Id == input.LeadAuditorUserId.Value && x.Status == FoodSafetyManagementSystem.Domain.Cmms.AppUserStatus.ACTIVE,
                cancellationToken);
            if (!auditorExists) return ApiBadRequest(new InvalidOperationException("Lead auditor tidak ditemukan atau tidak aktif."));
        }

        var execution = program.Executions.OrderByDescending(x => x.ExecutionNumber).FirstOrDefault();
        if (execution is null)
        {
            execution = new QmsAuditExecution
            {
                AuditProgramId = program.Id,
                ExecutionNumber = 1,
                CreatedAt = DateTime.UtcNow
            };
            db.QmsAuditExecutions.Add(execution);
        }

        execution.ActualStartDate = input.ActualStartDate;
        execution.ActualEndDate = input.ActualEndDate;
        execution.Status = input.ActualEndDate.HasValue
            ? "COMPLETED"
            : input.ActualStartDate.HasValue
                ? "IN_PROGRESS"
                : program.PlannedStartDate.Date < DateTime.UtcNow.Date ? "OVERDUE" : "PLANNED";
        execution.UpdatedAt = DateTime.UtcNow;

        var currentLeads = execution.Auditors.Where(x => x.AssignmentRole == "LEAD").ToList();
        foreach (var currentLead in currentLeads.Where(x => x.UserId != input.LeadAuditorUserId))
            db.QmsAuditExecutionAuditors.Remove(currentLead);

        if (input.LeadAuditorUserId.HasValue)
        {
            var existingAssignment = execution.Auditors.FirstOrDefault(x => x.UserId == input.LeadAuditorUserId.Value);
            if (existingAssignment is not null)
                existingAssignment.AssignmentRole = "LEAD";
            else
                execution.Auditors.Add(new QmsAuditExecutionAuditor
                {
                    UserId = input.LeadAuditorUserId.Value,
                    AssignmentRole = "LEAD"
                });
        }

        await db.SaveChangesAsync(cancellationToken);
        var updated = await AuditProgramQuery().AsNoTracking().FirstAsync(x => x.Id == id, cancellationToken);
        return ApiOk(ToAuditProgramDto(updated), "Aktual audit berhasil diperbarui");
    }

    private IQueryable<QmsAuditProgram> AuditProgramQuery() =>
        db.QmsAuditPrograms
            .Include(x => x.Departments)
            .ThenInclude(x => x.Department)
            .Include(x => x.Executions)
            .ThenInclude(x => x.Auditors)
            .ThenInclude(x => x.User);

    private static void NormalizeAndValidateRegisterItem(QmsRegisterItem item)
    {
        item.Category = item.Category.Trim().ToUpperInvariant();
        item.ReferenceNumber = item.ReferenceNumber.Trim().ToUpperInvariant();
        item.Status = item.Status.Trim().ToUpperInvariant();
        item.Priority = item.Priority.Trim().ToUpperInvariant();

        if (!Regex.IsMatch(item.Category, "^[A-Z0-9_]{2,60}$"))
            throw new InvalidOperationException("Kategori record tidak valid.");
        if (string.IsNullOrWhiteSpace(item.ReferenceNumber))
            throw new InvalidOperationException("Reference number wajib diisi.");
        if (string.IsNullOrWhiteSpace(item.Title))
            throw new InvalidOperationException("Judul record wajib diisi.");
        if (string.IsNullOrWhiteSpace(item.Owner))
            throw new InvalidOperationException("Owner record wajib diisi.");
        if (item.Likelihood is < 0 or > 5 || item.Severity is < 0 or > 5)
            throw new InvalidOperationException("Likelihood dan severity harus berada pada rentang 0 sampai 5.");
        if (item.Priority is not ("LOW" or "MEDIUM" or "HIGH" or "CRITICAL"))
            throw new InvalidOperationException("Priority record tidak valid.");

        item.MetadataJson = string.IsNullOrWhiteSpace(item.MetadataJson) ? "{}" : item.MetadataJson;
        using var _ = JsonDocument.Parse(item.MetadataJson);
        item.RiskScore = item.Likelihood * item.Severity;
    }

    private static QmsAuditProgramDto ToAuditProgramDto(QmsAuditProgram program)
    {
        var execution = program.Executions.OrderByDescending(x => x.ExecutionNumber).FirstOrDefault();
        var lead = execution?.Auditors.FirstOrDefault(x => x.AssignmentRole == "LEAD");
        var status = execution?.Status
            ?? (program.PlannedStartDate.Date < DateTime.UtcNow.Date ? "OVERDUE" : "PLANNED");

        return new QmsAuditProgramDto(
            program.Id,
            program.AuditCode,
            program.AuditName,
            program.AuditYear,
            program.PlannedStartDate,
            program.PlannedEndDate,
            execution?.Id,
            execution?.ActualStartDate,
            execution?.ActualEndDate,
            status,
            lead?.UserId,
            lead?.User.FullName ?? "",
            string.Join(", ", program.Departments.Select(x => x.Department.DepartmentName).OrderBy(x => x)),
            program.Scope);
    }
}
