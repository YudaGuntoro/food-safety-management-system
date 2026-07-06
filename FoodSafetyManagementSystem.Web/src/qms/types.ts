export type DocumentLevel = 1 | 2 | 3 | 4;

export type QmsDocument = {
  id: number;
  documentNumber: string;
  title: string;
  level: DocumentLevel;
  category: string;
  revision: string;
  status: string;
  department: string;
  owner: string;
  approver: string;
  purpose: string;
  scope: string;
  responsibilities: string;
  procedure: string;
  forms: string;
  retainedRecords: string;
  kpi: string;
  risks: string;
  relatedClauses: string;
  relatedDocuments: string;
  effectiveDate?: string;
  reviewDate?: string;
};

export type RegisterItem = {
  id: number;
  category: string;
  referenceNumber: string;
  title: string;
  description: string;
  department: string;
  owner: string;
  status: string;
  priority: string;
  likelihood: number;
  severity: number;
  riskScore: number;
  rootCause: string;
  correction: string;
  correctiveAction: string;
  verification: string;
  dueDate?: string;
  metadataJson?: string;
};

export type ChecklistItem = {
  id: number;
  standard: string;
  clause: string;
  topic: string;
  auditQuestion: string;
  expectedEvidence: string;
  result: string;
  auditorNote: string;
  sortOrder: number;
};

export type HazardItem = {
  id: number;
  planCode: string;
  productFamily: string;
  processStepNo: number;
  processStep: string;
  hazardType: string;
  hazard: string;
  cause: string;
  existingControls: string;
  likelihood: number;
  severity: number;
  riskScore: number;
  significant: string;
  controlType: string;
  decisionTree: string;
  criticalLimit: string;
  monitoring: string;
  correction: string;
  verification: string;
  validation: string;
  records: string;
};

export type MonitoringRecord = {
  id: number;
  formCode: string;
  controlPoint: string;
  product: string;
  batchNumber: string;
  parameter: string;
  specification: string;
  actualValue: string;
  result: string;
  checkedBy: string;
  verifiedBy: string;
  deviationAction: string;
  monitoredAt: string;
};

export type AuditProgramItem = {
  id: number;
  auditCode: string;
  auditName: string;
  auditYear: number;
  plannedDate: string;
  plannedEndDate?: string;
  executionId?: number;
  actualStartDate?: string;
  actualEndDate?: string;
  status: string;
  leadAuditorUserId?: number;
  leadAuditor: string;
  auditee: string;
  scope: string;
};

export type AuditUser = {
  id: number;
  username: string;
  full_name: string;
  role: string | number;
  status: string | number;
};

export type QmsDashboard = {
  effectiveDocuments: number;
  documentsDueReview: number;
  openActions: number;
  overdueActions: number;
  openFindings: number;
  significantHazards: number;
  actionClosureRate: number;
  monitoringCompliance: number;
  recentActions: RegisterItem[];
  recentMonitoring: MonitoringRecord[];
};
