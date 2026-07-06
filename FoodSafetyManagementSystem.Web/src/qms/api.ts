import { apiGet, apiPost, apiPut } from "@/food-safety/api";
import type { AuditProgramItem, AuditUser, ChecklistItem, HazardItem, MonitoringRecord, QmsDashboard, QmsDocument, RegisterItem } from "./types";

export const qmsApi = {
  dashboard: () => apiGet<QmsDashboard>("/api/qms/dashboard"),
  documents: () => apiGet<QmsDocument[]>("/api/qms/documents"),
  register: (category: string) => apiGet<RegisterItem[]>(`/api/qms/register/${category}`),
  createRegister: (item: Partial<RegisterItem>) => apiPost<RegisterItem>("/api/qms/register", item),
  checklists: () => apiGet<ChecklistItem[]>("/api/qms/checklists"),
  hazards: () => apiGet<HazardItem[]>("/api/qms/hazards"),
  monitoring: () => apiGet<MonitoringRecord[]>("/api/qms/monitoring"),
  createMonitoring: (item: Partial<MonitoringRecord>) => apiPost<MonitoringRecord>("/api/qms/monitoring", item),
  auditProgram: (year: number) => apiGet<AuditProgramItem[]>(`/api/qms/audit-program?year=${year}`),
  auditors: () => apiGet<AuditUser[]>("/api/users?status=Active"),
  updateAuditProgram: (item: AuditProgramItem) => apiPut<AuditProgramItem>(`/api/qms/audit-program/${item.id}`, {
    actualStartDate: item.actualStartDate || null,
    actualEndDate: item.actualEndDate || null,
    leadAuditorUserId: item.leadAuditorUserId || null,
  }),
};
