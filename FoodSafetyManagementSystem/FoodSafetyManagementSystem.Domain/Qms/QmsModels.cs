using System.ComponentModel.DataAnnotations;
using FoodSafetyManagementSystem.Domain.Cmms;

namespace FoodSafetyManagementSystem.Domain.Qms;

public enum QmsDocumentLevel
{
    Level1 = 1,
    Level2 = 2,
    Level3 = 3,
    Level4 = 4
}

public enum QmsWorkflowStatus
{
    Draft,
    Review,
    Approved,
    Effective,
    Obsolete,
    Open,
    InProgress,
    Verification,
    Closed,
    Overdue
}

public class QmsDocument
{
    public int Id { get; set; }
    [MaxLength(80)] public string DocumentNumber { get; set; } = "";
    [MaxLength(250)] public string Title { get; set; } = "";
    public QmsDocumentLevel Level { get; set; }
    [MaxLength(80)] public string Category { get; set; } = "";
    [MaxLength(20)] public string Revision { get; set; } = "00";
    public QmsWorkflowStatus Status { get; set; } = QmsWorkflowStatus.Draft;
    [MaxLength(120)] public string Department { get; set; } = "";
    [MaxLength(150)] public string Owner { get; set; } = "";
    [MaxLength(150)] public string Approver { get; set; } = "";
    public string Purpose { get; set; } = "";
    public string Scope { get; set; } = "";
    public string Responsibilities { get; set; } = "";
    public string Procedure { get; set; } = "";
    public string Forms { get; set; } = "";
    public string RetainedRecords { get; set; } = "";
    public string Kpi { get; set; } = "";
    public string Risks { get; set; } = "";
    public string RelatedClauses { get; set; } = "";
    public string RelatedDocuments { get; set; } = "";
    public DateTime? EffectiveDate { get; set; }
    public DateTime? ReviewDate { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}

public class QmsRegisterItem
{
    public int Id { get; set; }
    [MaxLength(60)] public string Category { get; set; } = "";
    [MaxLength(80)] public string ReferenceNumber { get; set; } = "";
    [MaxLength(250)] public string Title { get; set; } = "";
    public string Description { get; set; } = "";
    [MaxLength(120)] public string Department { get; set; } = "";
    [MaxLength(150)] public string Owner { get; set; } = "";
    [MaxLength(40)] public string Status { get; set; } = "OPEN";
    [MaxLength(40)] public string Priority { get; set; } = "MEDIUM";
    public int Likelihood { get; set; }
    public int Severity { get; set; }
    public int RiskScore { get; set; }
    public string RootCause { get; set; } = "";
    public string Correction { get; set; } = "";
    public string CorrectiveAction { get; set; } = "";
    public string Verification { get; set; } = "";
    public string MetadataJson { get; set; } = "{}";
    public DateTime? DueDate { get; set; }
    public DateTime? ClosedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}

public class QmsChecklistItem
{
    public int Id { get; set; }
    [MaxLength(80)] public string Standard { get; set; } = "";
    [MaxLength(40)] public string Clause { get; set; } = "";
    [MaxLength(250)] public string Topic { get; set; } = "";
    public string AuditQuestion { get; set; } = "";
    public string ExpectedEvidence { get; set; } = "";
    [MaxLength(30)] public string Result { get; set; } = "NOT_AUDITED";
    public string AuditorNote { get; set; } = "";
    public int SortOrder { get; set; }
}

public class QmsHazardAnalysis
{
    public int Id { get; set; }
    [MaxLength(80)] public string PlanCode { get; set; } = "";
    [MaxLength(120)] public string ProductFamily { get; set; } = "";
    public int ProcessStepNo { get; set; }
    [MaxLength(180)] public string ProcessStep { get; set; } = "";
    [MaxLength(30)] public string HazardType { get; set; } = "";
    public string Hazard { get; set; } = "";
    public string Cause { get; set; } = "";
    public string ExistingControls { get; set; } = "";
    public int Likelihood { get; set; }
    public int Severity { get; set; }
    public int RiskScore { get; set; }
    [MaxLength(20)] public string Significant { get; set; } = "NO";
    [MaxLength(20)] public string ControlType { get; set; } = "PRP";
    public string DecisionTree { get; set; } = "";
    public string CriticalLimit { get; set; } = "";
    public string Monitoring { get; set; } = "";
    public string Correction { get; set; } = "";
    public string Verification { get; set; } = "";
    public string Validation { get; set; } = "";
    public string Records { get; set; } = "";
}

public class QmsMonitoringRecord
{
    public int Id { get; set; }
    [MaxLength(80)] public string FormCode { get; set; } = "";
    [MaxLength(80)] public string ControlPoint { get; set; } = "";
    [MaxLength(120)] public string Product { get; set; } = "";
    [MaxLength(100)] public string BatchNumber { get; set; } = "";
    [MaxLength(100)] public string Parameter { get; set; } = "";
    [MaxLength(100)] public string Specification { get; set; } = "";
    [MaxLength(100)] public string ActualValue { get; set; } = "";
    [MaxLength(20)] public string Result { get; set; } = "PASS";
    [MaxLength(150)] public string CheckedBy { get; set; } = "";
    [MaxLength(150)] public string VerifiedBy { get; set; } = "";
    public string DeviationAction { get; set; } = "";
    public DateTime MonitoredAt { get; set; } = DateTime.UtcNow;
    public DateTime? VerifiedAt { get; set; }
}

public class QmsAuditProgram
{
    public int Id { get; set; }
    [MaxLength(40)] public string AuditCode { get; set; } = "";
    [MaxLength(180)] public string AuditName { get; set; } = "";
    public int AuditYear { get; set; }
    public DateTime PlannedStartDate { get; set; }
    public DateTime? PlannedEndDate { get; set; }
    public string Scope { get; set; } = "";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public ICollection<QmsAuditProgramDepartment> Departments { get; set; } = [];
    public ICollection<QmsAuditExecution> Executions { get; set; } = [];
}

public class QmsDepartment
{
    public int Id { get; set; }
    [MaxLength(40)] public string DepartmentCode { get; set; } = "";
    [MaxLength(120)] public string DepartmentName { get; set; } = "";
    public ICollection<QmsAuditProgramDepartment> AuditPrograms { get; set; } = [];
}

public class QmsAuditProgramDepartment
{
    public int AuditProgramId { get; set; }
    public QmsAuditProgram AuditProgram { get; set; } = null!;
    public int DepartmentId { get; set; }
    public QmsDepartment Department { get; set; } = null!;
}

public class QmsAuditExecution
{
    public int Id { get; set; }
    public int AuditProgramId { get; set; }
    public QmsAuditProgram AuditProgram { get; set; } = null!;
    public int ExecutionNumber { get; set; } = 1;
    public DateTime? ActualStartDate { get; set; }
    public DateTime? ActualEndDate { get; set; }
    [MaxLength(30)] public string Status { get; set; } = "PLANNED";
    public string Notes { get; set; } = "";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public ICollection<QmsAuditExecutionAuditor> Auditors { get; set; } = [];
}

public class QmsAuditExecutionAuditor
{
    public int AuditExecutionId { get; set; }
    public QmsAuditExecution AuditExecution { get; set; } = null!;
    public int UserId { get; set; }
    public AppUser User { get; set; } = null!;
    [MaxLength(20)] public string AssignmentRole { get; set; } = "MEMBER";
}

public record QmsAuditProgramDto(
    int Id,
    string AuditCode,
    string AuditName,
    int AuditYear,
    DateTime PlannedDate,
    DateTime? PlannedEndDate,
    int? ExecutionId,
    DateTime? ActualStartDate,
    DateTime? ActualEndDate,
    string Status,
    int? LeadAuditorUserId,
    string LeadAuditor,
    string Auditee,
    string Scope);

public record QmsAuditExecutionUpdateRequest(
    DateTime? ActualStartDate,
    DateTime? ActualEndDate,
    int? LeadAuditorUserId);

public record QmsDashboardDto(
    int EffectiveDocuments,
    int DocumentsDueReview,
    int OpenActions,
    int OverdueActions,
    int OpenFindings,
    int SignificantHazards,
    decimal ActionClosureRate,
    decimal MonitoringCompliance,
    IReadOnlyList<QmsRegisterItem> RecentActions,
    IReadOnlyList<QmsMonitoringRecord> RecentMonitoring);
