"use client";

import { useEffect, useMemo, useState } from "react";
import DatePicker from "@/components/form/date-picker";
import {
  demoChecklist,
  demoDocuments,
  demoHazards,
  demoMonitoring,
  demoRegisters,
  moduleMeta,
} from "./data";
import { qmsApi } from "./api";
import FsmsSuitePage from "./FsmsSuitePage";
import { fsmsModuleBySlug } from "./product-catalog";
import type { AuditProgramItem, AuditUser, ChecklistItem, HazardItem, MonitoringRecord, QmsDashboard, QmsDocument, RegisterItem } from "./types";

const card = "rounded-2xl border border-gray-200 bg-white text-gray-900 shadow-theme-xs dark:border-gray-800 dark:bg-white/[0.03] dark:text-white/90";
const modalCard = "qms-modal-panel relative z-10 rounded-2xl border border-gray-200 text-gray-900 shadow-2xl dark:border-gray-700 dark:text-white/90";
const muted = "text-gray-500 dark:text-gray-400";
const demoFallbackEnabled = process.env.NEXT_PUBLIC_ENABLE_DEMO_FALLBACK === "true";

function Badge({ value }: { value: string }) {
  const key = value.toUpperCase();
  const tone =
    ["PASS", "CLOSED", "APPROVED", "EFFECTIVE", "ON_TRACK"].includes(key)
      ? "bg-success-50 text-success-700 dark:bg-success-500/15 dark:text-success-400"
      : ["CRITICAL", "OVERDUE", "FAIL", "REJECTED"].includes(key)
        ? "bg-error-50 text-error-700 dark:bg-error-500/15 dark:text-error-400"
        : ["HIGH", "VERIFICATION", "IN_PROGRESS", "REVIEW"].includes(key)
          ? "bg-warning-50 text-warning-700 dark:bg-warning-500/15 dark:text-warning-400"
          : "bg-brand-50 text-brand-700 dark:bg-brand-500/15 dark:text-brand-300";
  return <span className={`inline-flex rounded-full px-2.5 py-1 text-[11px] font-bold tracking-wide ${tone}`}>{value.replaceAll("_", " ")}</span>;
}

function PageHeading({ title, subtitle, action }: { title: string; subtitle: string; action?: React.ReactNode }) {
  return (
    <div className="mb-6 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
      <div>
        <h1 className="text-2xl font-bold text-gray-900 dark:text-white/90 md:text-3xl">{title}</h1>
        <p className={`mt-2 max-w-3xl text-sm ${muted}`}>{subtitle}</p>
      </div>
      {action}
    </div>
  );
}

function EmptyState({ text }: { text: string }) {
  return <div className={`${card} p-10 text-center text-sm ${muted}`}>{text}</div>;
}

function Dashboard() {
  const [dashboard, setDashboard] = useState<QmsDashboard | null>(null);
  useEffect(() => { qmsApi.dashboard().then(setDashboard).catch(() => undefined); }, []);
  const openActions = dashboard?.openActions
    ?? (demoFallbackEnabled ? demoRegisters.filter((x) => ["CAPA", "NCR", "AUDIT_FINDING"].includes(x.category) && x.status !== "CLOSED").length : 0);
  const recentActions = dashboard?.recentActions?.length
    ? dashboard.recentActions
    : demoFallbackEnabled ? demoRegisters.filter((x) => ["RISK", "NCR", "CAPA", "AUDIT_FINDING"].includes(x.category)) : [];
  const recentMonitoring = dashboard?.recentMonitoring?.length ? dashboard.recentMonitoring : demoFallbackEnabled ? demoMonitoring : [];
  const metrics = [
    ["Controlled Documents", dashboard?.effectiveDocuments ?? (demoFallbackEnabled ? demoDocuments.length : 0), `${dashboard?.documentsDueReview ?? 0} due for review`, "DOC", "brand"],
    ["Control Compliance", dashboard ? `${dashboard.monitoringCompliance}%` : "—", `${recentMonitoring.length} latest records loaded`, "OK", "success"],
    ["Open Actions", openActions, `${dashboard?.overdueActions ?? 0} overdue actions`, "ACT", "warning"],
    ["Action Closure", dashboard ? `${dashboard.actionClosureRate}%` : "—", `${demoChecklist.length} audit criteria configured`, "AUD", "brand"],
  ];
  const departmentKpi = [
    ["Quality Assurance", 94, "Audit closure, complaints, release"],
    ["Production", 97, "RFT, yield, CCP/OPRP"],
    ["Sanitation", 91, "Pre-op, ATP, EMP"],
    ["Procurement", 88, "Supplier, COA, OTIF"],
    ["Warehouse", 96, "FEFO, temperature, accuracy"],
  ];
  return (
    <>
      <PageHeading title="Food Safety Management System" subtitle="Command center untuk status mutu, keamanan pangan, compliance, operational controls, dan continual improvement." action={<button onClick={() => window.print()} className="secondary-button">Print management pack</button>} />
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {metrics.map(([label, value, note, icon, color]) => (
          <div key={String(label)} className={`${card} overflow-hidden p-5`}>
            <div className="flex items-start justify-between">
              <div>
                <p className={`text-sm font-medium ${muted}`}>{label}</p>
                <p className="mt-2 text-3xl font-bold text-gray-900 dark:text-white">{value}</p>
              </div>
              <div className={`flex h-11 w-11 items-center justify-center rounded-xl text-xl ${
                color === "success" ? "bg-success-50 text-success-600" : color === "warning" ? "bg-warning-50 text-warning-600" : "bg-brand-50 text-brand-600"
              }`}>{icon}</div>
            </div>
            <p className={`mt-4 text-xs ${muted}`}>{note}</p>
          </div>
        ))}
      </div>
      <div className="mt-6 grid gap-6 xl:grid-cols-[1.35fr_.9fr]">
        <div className={`${card} p-5`}>
          <div className="mb-5 flex items-center justify-between">
            <div><h2 className="font-bold text-gray-900 dark:text-white">Department performance</h2><p className={`text-xs ${muted}`}>Current month weighted score</p></div>
            <Badge value="ON TRACK" />
          </div>
          <div className="space-y-5">
            {departmentKpi.map(([name, score, detail]) => (
              <div key={String(name)}>
                <div className="mb-2 flex justify-between text-sm"><span className="font-medium text-gray-700 dark:text-gray-200">{name}</span><span className="font-bold text-gray-900 dark:text-white">{score}%</span></div>
                <div className="h-2 overflow-hidden rounded-full bg-gray-100 dark:bg-gray-800"><div className="h-full rounded-full bg-gradient-to-r from-brand-500 to-blue-light-500" style={{ width: `${score}%` }} /></div>
                <p className={`mt-1 text-[11px] ${muted}`}>{detail}</p>
              </div>
            ))}
          </div>
        </div>
        <div className={`${card} p-5`}>
          <h2 className="font-bold text-gray-900 dark:text-white">Food safety control pulse</h2>
          <p className={`mb-5 text-xs ${muted}`}>Latest verified operational checks</p>
          <div className="space-y-3">
            {recentMonitoring.slice(0, 6).map((row) => (
              <div key={row.id} className="flex items-center gap-3 rounded-xl border border-gray-100 p-3 dark:border-gray-800">
                <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-success-50 font-bold text-success-600">✓</div>
                <div className="min-w-0 flex-1"><p className="truncate text-sm font-semibold text-gray-800 dark:text-white/90">{row.controlPoint}</p><p className={`truncate text-xs ${muted}`}>{row.batchNumber} · {row.actualValue}</p></div>
                <Badge value={row.result} />
              </div>
            ))}
          </div>
        </div>
      </div>
      <div className={`${card} mt-6 p-5`}>
        <div className="mb-4 flex items-center justify-between"><div><h2 className="font-bold text-gray-900 dark:text-white">Priority action board</h2><p className={`text-xs ${muted}`}>Risk-ranked issues requiring management attention</p></div><span className="text-xs font-semibold text-brand-600">PDCA live</span></div>
        <div className="overflow-x-auto"><table className="w-full min-w-[760px] text-left text-sm"><thead><tr className="border-y border-gray-100 text-xs uppercase text-gray-400 dark:border-gray-800"><th className="py-3">Reference</th><th>Issue</th><th>Owner</th><th>Risk</th><th>Status</th><th>Due</th></tr></thead><tbody>
          {recentActions.slice(0, 8).map((x) => <tr key={x.id} className="border-b border-gray-100 dark:border-gray-800"><td className="py-4 font-mono text-xs text-brand-600">{x.referenceNumber}</td><td className="font-medium text-gray-800 dark:text-white/90">{x.title}</td><td className={muted}>{x.owner}</td><td><span className="font-bold">{x.riskScore}</span></td><td><Badge value={x.status} /></td><td className={muted}>{x.dueDate || "—"}</td></tr>)}
        </tbody></table></div>
      </div>
    </>
  );
}

function DocumentCenter() {
  const [documents, setDocuments] = useState<QmsDocument[]>(demoFallbackEnabled ? demoDocuments : []);
  const [level, setLevel] = useState<number>(0);
  const [query, setQuery] = useState("");
  const [selected, setSelected] = useState<QmsDocument | null>(null);
  useEffect(() => { qmsApi.documents().then(setDocuments).catch(() => undefined); }, []);
  const filtered = useMemo(() => documents.filter((x) =>
    (!level || x.level === level) &&
    (!query || `${x.documentNumber} ${x.title} ${x.department} ${x.relatedClauses}`.toLowerCase().includes(query.toLowerCase()))
  ), [documents, level, query]);
  const levelLabel = ["", "Level 1 · Manual", "Level 2 · SOP", "Level 3 · WI", "Level 4 · Form"];
  return (
    <>
      <PageHeading title="Document Center" subtitle="Single source of truth untuk manual, SOP, work instruction, form, record template, revision, approval, dan clause linkage." action={<button className="primary-button" onClick={() => setSelected(documents[0])}>Preview controlled copy</button>} />
      <div className={`${card} mb-5 p-4`}>
        <div className="flex flex-col gap-3 md:flex-row">
          <input className="control-input flex-1" value={query} onChange={(e) => setQuery(e.target.value)} placeholder="Search number, title, owner, or ISO clause…" />
          <select className="control-input md:w-52" value={level} onChange={(e) => setLevel(Number(e.target.value))}><option value={0}>All document levels</option>{[1,2,3,4].map((x) => <option key={x} value={x}>{levelLabel[x]}</option>)}</select>
          <button className="secondary-button" onClick={() => { setLevel(0); setQuery(""); }}>Reset</button>
        </div>
        <div className="mt-4 grid grid-cols-2 gap-2 sm:grid-cols-4">
          {[1,2,3,4].map((x) => <button key={x} onClick={() => setLevel(level === x ? 0 : x)} className={`rounded-xl border p-3 text-left transition ${level === x ? "border-brand-500 bg-brand-50 dark:bg-brand-500/10" : "border-gray-200 hover:border-brand-300 dark:border-gray-800"}`}><span className="block text-xs text-gray-500">Level {x}</span><span className="text-lg font-bold text-gray-900 dark:text-white">{documents.filter((d) => d.level === x).length}</span><span className={`ml-2 text-xs ${muted}`}>{levelLabel[x].split("·")[1]}</span></button>)}
        </div>
      </div>
      <div className={`${card} overflow-hidden`}>
        <div className="overflow-x-auto"><table className="w-full min-w-[900px] text-left text-sm"><thead className="bg-gray-50 text-xs uppercase text-gray-500 dark:bg-gray-900"><tr><th className="px-5 py-4">Document</th><th>Level / category</th><th>Owner</th><th>Revision</th><th>Status</th><th>Review date</th><th className="pr-5 text-right">Action</th></tr></thead><tbody>
          {filtered.map((x) => <tr key={x.id} className="border-t border-gray-100 dark:border-gray-800"><td className="px-5 py-4"><p className="font-mono text-xs font-bold text-brand-600">{x.documentNumber}</p><p className="mt-1 font-semibold text-gray-800 dark:text-white/90">{x.title}</p></td><td><p className="font-medium text-gray-700 dark:text-gray-300">Level {x.level}</p><p className={`text-xs ${muted}`}>{x.category}</p></td><td><p className="text-gray-700 dark:text-gray-300">{x.department}</p><p className={`text-xs ${muted}`}>{x.owner}</p></td><td className="font-mono">Rev. {x.revision}</td><td><Badge value={x.status} /></td><td className={muted}>{x.reviewDate?.slice(0, 10)}</td><td className="pr-5 text-right"><button onClick={() => setSelected(x)} className="rounded-lg border border-gray-200 px-3 py-2 text-xs font-semibold text-brand-600 hover:bg-brand-50 dark:border-gray-700">Open</button></td></tr>)}
        </tbody></table></div>
        {!filtered.length && <EmptyState text="Tidak ada dokumen yang cocok." />}
      </div>
      {selected && <DocumentDrawer document={selected} onClose={() => setSelected(null)} />}
    </>
  );
}

function DocumentDrawer({ document, onClose }: { document: QmsDocument; onClose: () => void }) {
  const sections = [
    ["1. Tujuan", document.purpose], ["2. Ruang Lingkup", document.scope], ["3. Tanggung Jawab", document.responsibilities],
    ["4. Prosedur", document.procedure], ["5. Formulir", document.forms], ["6. Record & Retensi", document.retainedRecords],
    ["7. KPI", document.kpi], ["8. Risiko", document.risks], ["9. Klausul Terkait", document.relatedClauses],
    ["10. Dokumen Terkait", document.relatedDocuments],
  ];
  return (
    <div className="fixed inset-0 z-[99999] flex justify-end bg-gray-950/45 backdrop-blur-sm" onMouseDown={onClose}>
      <div className="h-full w-full max-w-3xl overflow-y-auto bg-white p-5 text-gray-900 shadow-2xl dark:bg-gray-900 dark:text-white/90 md:p-8" onMouseDown={(e) => e.stopPropagation()}>
        <div className="mb-6 flex items-start justify-between gap-4 border-b border-gray-200 pb-5 dark:border-gray-800">
          <div><p className="font-mono text-xs font-bold tracking-wide text-brand-600">{document.documentNumber} · REV {document.revision}</p><h2 className="mt-2 text-2xl font-bold text-gray-900 dark:text-white">{document.title}</h2><div className="mt-3 flex flex-wrap gap-2"><Badge value={document.status} /><Badge value={`LEVEL ${document.level}`} /><span className={`text-xs ${muted}`}>Effective {document.effectiveDate?.slice(0,10)}</span></div></div>
          <button onClick={onClose} className="icon-button shrink-0">×</button>
        </div>
        <div className="mb-6 grid gap-3 rounded-xl bg-gray-50 p-4 text-xs dark:bg-white/[0.03] sm:grid-cols-3"><div><span className={muted}>Owner</span><p className="mt-1 font-semibold text-gray-900 dark:text-white/90">{document.owner}</p></div><div><span className={muted}>Approver</span><p className="mt-1 font-semibold text-gray-900 dark:text-white/90">{document.approver}</p></div><div><span className={muted}>Next review</span><p className="mt-1 font-semibold text-gray-900 dark:text-white/90">{document.reviewDate?.slice(0,10)}</p></div></div>
        <div className="space-y-5">{sections.map(([title, content]) => <section key={title}><h3 className="mb-2 text-sm font-bold text-gray-900 dark:text-white">{title}</h3><p className="whitespace-pre-line text-sm leading-6 text-gray-600 dark:text-gray-300">{content}</p></section>)}</div>
        <div className="mt-8 flex justify-end gap-3 border-t border-gray-200 pt-5 dark:border-gray-800"><button className="secondary-button" onClick={() => window.print()}>Print / PDF</button><button className="primary-button" onClick={onClose}>Close</button></div>
      </div>
    </div>
  );
}

function ModuleControlPanel({ module }: { module: string }) {
  const profile = fsmsModuleBySlug[module];
  if (!profile) return null;

  return (
    <div className={`${card} mb-6 overflow-hidden`}>
      <div className="grid xl:grid-cols-[.8fr_1.2fr]">
        <div className="bg-gradient-to-br from-gray-950 to-brand-950 p-5 text-white md:p-6">
          <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-cyan-300">{profile.capability}</p>
          <h2 className="mt-2 text-xl font-bold">{profile.shortName} control model</h2>
          <p className="mt-2 text-sm leading-6 text-gray-300">{profile.description}</p>
          <div className="mt-5 grid grid-cols-3 gap-2">
            {profile.kpis.map((kpi) => (
              <div key={kpi} className="rounded-xl border border-white/10 bg-white/5 p-3">
                <span className="text-[10px] leading-4 text-gray-300">{kpi}</span>
              </div>
            ))}
          </div>
        </div>
        <div className="p-5 md:p-6">
          <div className="grid gap-5 lg:grid-cols-[.8fr_1.2fr]">
            <div>
              <p className="text-xs font-bold uppercase tracking-wide text-gray-400">Minimum controls</p>
              <ul className="mt-3 space-y-2">
                {profile.controls.map((control) => (
                  <li key={control} className="flex gap-2 text-xs leading-5 text-gray-600 dark:text-gray-300">
                    <span className="mt-1.5 h-2 w-2 shrink-0 rounded-full bg-success-500" />
                    {control}
                  </li>
                ))}
              </ul>
            </div>
            <div>
              <p className="text-xs font-bold uppercase tracking-wide text-gray-400">Connected workflow</p>
              <div className="mt-3 flex flex-wrap items-center gap-2">
                {profile.workflow.map((step, index) => (
                  <div key={step} className="flex items-center gap-2">
                    <span className="rounded-lg border border-gray-200 bg-gray-50 px-2.5 py-2 text-[11px] font-semibold text-gray-700 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-200">
                      {step}
                    </span>
                    {index < profile.workflow.length - 1 && <span className="text-brand-400">→</span>}
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function RegisterPage({ module }: { module: string }) {
  const meta = moduleMeta[module];
  const registerTitle = /\bregister\b/i.test(meta.title) ? meta.title : `${meta.title} Register`;
  const categories = module === "capa" ? ["NCR", "CAR", "CAPA"] : [meta.category || ""];
  const [items, setItems] = useState<RegisterItem[]>(demoFallbackEnabled ? demoRegisters.filter((x) => categories.includes(x.category)) : []);
  const [categoryFilter, setCategoryFilter] = useState("ALL");
  const [showForm, setShowForm] = useState(false);
  const visibleItems = module === "capa" && categoryFilter !== "ALL" ? items.filter((x) => x.category === categoryFilter) : items;
  useEffect(() => {
    Promise.all(categories.map((x) => qmsApi.register(x))).then((rows) => setItems(rows.flat())).catch(() => undefined);
  }, [module]); // eslint-disable-line react-hooks/exhaustive-deps
  return (
    <>
      <PageHeading title={meta.title} subtitle={meta.subtitle} action={<button onClick={() => setShowForm(true)} className="primary-button">+ New record</button>} />
      <ModuleControlPanel module={module} />
      {module === "audits" && <AuditProgram />}
      {module === "recall" && <ProcessFlow title="Recall decision & execution" steps={["Signal / complaint", "Risk assessment", "Recall decision", "Activate team", "Notify authority & customers", "Recover & reconcile", "Effectiveness check", "CAPA & close"]} />}
      {module === "traceability" && <ProcessFlow title="Lot genealogy" steps={["Approved supplier", "Incoming lot", "Storage status", "Batch / rework", "Process records", "Finished lot", "Dispatch", "Customer"]} />}
      {module === "suppliers" && <SupplierScorecard />}
      {module === "training" && <TrainingMatrix />}
      {module === "objectives" && <ObjectivesMatrix />}
      <div className={`${card} overflow-hidden ${["audits","recall","traceability","suppliers","training","objectives"].includes(module) ? "mt-6" : ""}`}>
        <div className="flex flex-col gap-3 border-b border-gray-100 px-5 py-4 dark:border-gray-800 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2 className="font-bold text-gray-900 dark:text-white">{registerTitle}</h2>
            <p className={`mt-0.5 text-xs ${muted}`}>{visibleItems.length} controlled {visibleItems.length === 1 ? "record" : "records"}</p>
            {module === "capa" && <div className="mt-3 flex flex-wrap gap-2">{["ALL","NCR","CAR","CAPA"].map((category) => { const count = category === "ALL" ? items.length : items.filter((item) => item.category === category).length; return <button key={category} onClick={() => setCategoryFilter(category)} className={`rounded-lg border px-3 py-1.5 text-[11px] font-bold transition ${categoryFilter === category ? "border-brand-500 bg-brand-500 text-white" : "border-gray-200 bg-white text-gray-600 hover:border-brand-300 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-300"}`}>{category === "ALL" ? "All" : category} <span className="ml-1 opacity-75">{count}</span></button>; })}</div>}
          </div>
          <button className="secondary-button self-start sm:self-auto" onClick={() => exportCsv(items, `${module}-register.csv`)}>Export CSV</button>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[1180px] table-fixed text-left text-sm">
            <thead className="bg-gray-50 text-[11px] uppercase tracking-wide text-gray-500 dark:bg-gray-900 dark:text-gray-400">
              <tr>
                <th className={`${module === "capa" ? "w-[24%]" : "w-[29%]"} px-5 py-4`}>Reference / issue</th>
                {module === "capa" && <th className="w-[7%] px-4 py-4">Type</th>}
                <th className="w-[14%] px-4 py-4">Department / owner</th>
                <th className="w-[9%] px-4 py-4">Priority</th>
                <th className="w-[6%] px-4 py-4 text-center">Risk</th>
                <th className="w-[10%] px-4 py-4">Status</th>
                <th className="w-[11%] px-4 py-4">Due date</th>
                <th className="w-[21%] px-5 py-4">Next action / verification</th>
              </tr>
            </thead>
            <tbody>
              {visibleItems.map((x) => (
                <tr key={x.id} className="border-t border-gray-100 align-top transition-colors hover:bg-gray-50/70 dark:border-gray-800 dark:hover:bg-white/[0.02]">
                  <td className="px-5 py-5"><p className="font-mono text-xs font-bold text-brand-600 dark:text-brand-400">{x.referenceNumber}</p><p className="mt-1.5 font-semibold leading-5 text-gray-800 dark:text-white/90">{x.title}</p><p className={`mt-1.5 text-xs leading-5 ${muted}`}>{x.description}</p></td>
                  {module === "capa" && <td className="px-4 py-5"><Badge value={x.category} /></td>}
                  <td className="px-4 py-5"><p className="font-medium text-gray-800 dark:text-white/90">{x.department}</p><p className={`mt-1 text-xs leading-5 ${muted}`}>{x.owner}</p></td>
                  <td className="px-4 py-5"><Badge value={x.priority} /></td>
                  <td className="px-4 py-5 text-center"><span className={`inline-flex h-9 w-9 items-center justify-center rounded-lg font-bold ${x.riskScore >= 15 ? "bg-error-50 text-error-600 dark:bg-error-500/15 dark:text-error-400" : x.riskScore >= 8 ? "bg-warning-50 text-warning-700 dark:bg-warning-500/15 dark:text-warning-400" : "bg-success-50 text-success-700 dark:bg-success-500/15 dark:text-success-400"}`}>{x.riskScore}</span></td>
                  <td className="px-4 py-5"><Badge value={x.status} /></td>
                  <td className={`px-4 py-5 whitespace-nowrap ${muted}`}>{formatQmsDate(x.dueDate)}</td>
                  <td className="px-5 py-5"><p className="text-xs leading-5 text-gray-600 dark:text-gray-300">{x.correctiveAction || x.verification || "No open action"}</p></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        {!visibleItems.length && <EmptyState text="Belum ada record pada kategori ini. Gunakan New record untuk mulai." />}
      </div>
      {showForm && <RegisterModal category={module === "capa" && categoryFilter !== "ALL" ? categoryFilter : categories[0]} onClose={() => setShowForm(false)} onCreated={(x) => { setItems((old) => [x, ...old]); setShowForm(false); }} />}
    </>
  );
}

function RegisterModal({ category, onClose, onCreated }: { category: string; onClose: () => void; onCreated: (item: RegisterItem) => void }) {
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const [form, setForm] = useState({ title: "", department: "Quality Assurance", owner: "", priority: "MEDIUM", description: "", likelihood: 2, severity: 3, dueDate: "" });
  const save = async () => {
    if (!form.title || !form.owner) return;
    setSaving(true);
    setError("");
    const candidate: RegisterItem = { id: Date.now(), category, referenceNumber: `${category}-${new Date().getFullYear()}-${String(Date.now()).slice(-4)}`, status: "OPEN", riskScore: form.likelihood * form.severity, rootCause: "", correction: "", correctiveAction: "", verification: "", ...form };
    try {
      onCreated(await qmsApi.createRegister(candidate));
    } catch (saveError) {
      if (demoFallbackEnabled) onCreated(candidate);
      else setError(saveError instanceof Error ? saveError.message : "Record gagal disimpan.");
    }
    setSaving(false);
  };
  return <div className="fixed inset-0 z-[99999] flex items-center justify-center bg-gray-950/85 p-4 backdrop-blur-md" onMouseDown={onClose}><div className={`${modalCard} w-full max-w-2xl p-6`} onMouseDown={(e) => e.stopPropagation()}><div className="mb-5 flex justify-between"><div><h2 className="text-xl font-bold text-gray-900 dark:text-white">Create {category} record</h2><p className={`text-xs ${muted}`}>Reference number and risk score are generated automatically.</p></div><button className="icon-button" onClick={onClose}>×</button></div><div className="grid gap-4 sm:grid-cols-2">
    <label className="sm:col-span-2"><span className="mb-1 block text-xs font-semibold">Title *</span><input className="control-input" value={form.title} onChange={(e) => setForm({...form,title:e.target.value})} /></label>
    <label><span className="mb-1 block text-xs font-semibold">Department</span><input className="control-input" value={form.department} onChange={(e) => setForm({...form,department:e.target.value})} /></label>
    <label><span className="mb-1 block text-xs font-semibold">Owner *</span><input className="control-input" value={form.owner} onChange={(e) => setForm({...form,owner:e.target.value})} /></label>
    <label><span className="mb-1 block text-xs font-semibold">Priority</span><select className="control-input" value={form.priority} onChange={(e) => setForm({...form,priority:e.target.value})}>{["LOW","MEDIUM","HIGH","CRITICAL"].map(x=><option key={x}>{x}</option>)}</select></label>
    <label><span className="mb-1 block text-xs font-semibold">Due date</span><DatePicker id={`register-due-date-${category}`} className="h-11 pr-10" dateFormat="Y-m-d" defaultDate={form.dueDate || undefined} onChange={([date]) => setForm({...form,dueDate:date ? formatAuditDate(date) : ""})} placeholder="Select date" /></label>
    <label><span className="mb-1 block text-xs font-semibold">Likelihood (1–5)</span><input type="number" min={1} max={5} className="control-input" value={form.likelihood} onChange={(e) => setForm({...form,likelihood:Number(e.target.value)})} /></label>
    <label><span className="mb-1 block text-xs font-semibold">Severity (1–5)</span><input type="number" min={1} max={5} className="control-input" value={form.severity} onChange={(e) => setForm({...form,severity:Number(e.target.value)})} /></label>
    <label className="sm:col-span-2"><span className="mb-1 block text-xs font-semibold">Description</span><textarea className="control-textarea" value={form.description} onChange={(e) => setForm({...form,description:e.target.value})} /></label>
  </div>{error && <p className="mt-4 rounded-lg bg-error-50 px-3 py-2 text-xs font-medium text-error-700 dark:bg-error-500/10 dark:text-error-300">{error}</p>}<div className="mt-6 flex justify-end gap-3"><button className="secondary-button" onClick={onClose}>Cancel</button><button disabled={saving || !form.title || !form.owner} className="primary-button" onClick={save}>{saving ? "Saving…" : "Create record"}</button></div></div></div>;
}

function HaccpPage() {
  const [hazards, setHazards] = useState<HazardItem[]>(demoFallbackEnabled ? demoHazards : []);
  const [selected, setSelected] = useState<HazardItem | null>(null);
  useEffect(() => { qmsApi.hazards().then(setHazards).catch(() => undefined); }, []);
  return (
    <>
      <PageHeading title="HACCP Study" subtitle="Contoh lengkap untuk shelf-stable acidified sauce. Nilai limit adalah contoh implementasi dan wajib divalidasi terhadap produk, formula, alat, serta regulasi aktual." action={<button onClick={() => exportCsv(hazards, "hazard-analysis.csv")} className="secondary-button">Export hazard analysis</button>} />
      <ProcessFlow title="Verified process flow" steps={["Supplier approval", "Receiving", "Storage", "Weighing", "Mixing", "Cooking", "Filling", "Metal detect", "Label & pack", "Finished storage", "Dispatch"]} />
      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <InfoCard title="Product description" lines={["Acidified sauce, hot-filled", "Ambient stable, sealed pouch/bottle", "General public; allergen variants identified", "Shelf life per validated study"]} />
        <InfoCard title="HACCP team" lines={["FSTL / QA Manager", "Production & Engineering", "QC / Microbiology", "Procurement & Warehouse"]} />
        <InfoCard title="Method" lines={["Likelihood × Severity (1–5)", "Significant threshold and rationale", "Control selection assessment", "Codex 7 principles / 12 steps"]} />
      </div>
      <div className={`${card} mt-6 overflow-hidden`}><div className="border-b border-gray-100 px-5 py-4 dark:border-gray-800"><h2 className="font-bold text-gray-900 dark:text-white">Hazard analysis & control measure categorization</h2><p className={`text-xs ${muted}`}>Click a row to inspect control plan, validation, and records.</p></div><div className="overflow-x-auto"><table className="w-full min-w-[980px] text-left text-sm"><thead className="bg-gray-50 text-xs uppercase text-gray-500 dark:bg-gray-900"><tr><th className="px-5 py-4">Step</th><th>Hazard</th><th>Type</th><th>L × S</th><th>Significant</th><th>Control</th><th>Critical limit / action criterion</th></tr></thead><tbody>{hazards.map((x) => <tr key={x.id} onClick={() => setSelected(x)} className="cursor-pointer border-t border-gray-100 hover:bg-brand-25 dark:border-gray-800 dark:hover:bg-white/[0.03]"><td className="px-5 py-4"><p className="font-semibold">{x.processStepNo}. {x.processStep}</p></td><td><p className="max-w-xs font-medium">{x.hazard}</p><p className={`max-w-xs text-xs ${muted}`}>{x.cause}</p></td><td><Badge value={x.hazardType} /></td><td className="font-bold">{x.likelihood} × {x.severity} = {x.riskScore}</td><td><Badge value={x.significant} /></td><td><Badge value={x.controlType} /></td><td className="max-w-sm py-4 pr-5 text-xs leading-5">{x.criticalLimit}</td></tr>)}</tbody></table></div></div>
      <div className="mt-6 grid gap-6 lg:grid-cols-2"><DecisionTree /><div className={`${card} p-5`}><h2 className="font-bold text-gray-900 dark:text-white">OPRP identification criteria</h2><p className={`mt-2 text-sm leading-6 ${muted}`}>Penetapan mempertimbangkan likelihood of failure, severity consequence, posisi dalam sistem, feasibility of monitoring, dan apakah control measure tunggal/combined. CCP memakai critical limit; OPRP memakai action criterion. Keduanya harus memiliki monitoring, correction, responsible person, record, validation, dan verification.</p><div className="mt-4 rounded-xl border border-warning-200 bg-warning-50 p-4 text-xs leading-5 text-warning-800 dark:border-warning-500/20 dark:bg-warning-500/10 dark:text-warning-300">Jangan menetapkan CCP hanya karena “biasanya begitu”. Simpan alasan keputusan dan evidence validation untuk setiap product family/site.</div></div></div>
      {selected && <HazardDrawer hazard={selected} onClose={() => setSelected(null)} />}
    </>
  );
}

function HazardDrawer({ hazard, onClose }: { hazard: HazardItem; onClose: () => void }) {
  const fields = [["Hazard / cause", `${hazard.hazard}\n${hazard.cause}`], ["Existing controls", hazard.existingControls], ["Decision rationale", hazard.decisionTree], ["Critical limit / action criterion", hazard.criticalLimit], ["Monitoring (what/how/when/who)", hazard.monitoring], ["Correction / affected product", hazard.correction], ["Verification", hazard.verification], ["Validation", hazard.validation], ["Records", hazard.records]];
  return <div className="fixed inset-0 z-[99999] flex justify-end bg-gray-950/45" onMouseDown={onClose}><div className="h-full w-full max-w-2xl overflow-y-auto bg-white p-7 dark:bg-gray-900" onMouseDown={(e)=>e.stopPropagation()}><div className="flex justify-between"><div><p className="text-xs font-bold text-brand-600">{hazard.planCode} · STEP {hazard.processStepNo}</p><h2 className="mt-2 text-2xl font-bold">{hazard.processStep}</h2><div className="mt-3 flex gap-2"><Badge value={hazard.hazardType}/><Badge value={hazard.controlType}/><Badge value={`RISK ${hazard.riskScore}`}/></div></div><button className="icon-button" onClick={onClose}>×</button></div><div className="mt-7 space-y-5">{fields.map(([name,value])=><div key={name}><h3 className="text-xs font-bold uppercase tracking-wide text-gray-400">{name}</h3><p className="mt-1 whitespace-pre-line text-sm leading-6 text-gray-700 dark:text-gray-300">{value}</p></div>)}</div></div></div>;
}

function DecisionTree() {
  return <div className={`${card} p-5`}><h2 className="font-bold text-gray-900 dark:text-white">CCP decision tree</h2><div className="mt-4 space-y-2 text-sm">{[
    ["Q1", "Apakah control measure tersedia untuk hazard signifikan?"],
    ["Q2", "Apakah step ini secara spesifik dirancang menghilangkan/mengurangi hazard?"],
    ["Q3", "Dapatkah hazard terjadi/meningkat ke level tidak dapat diterima?"],
    ["Q4", "Akankah step berikutnya menghilangkan/mengurangi hazard ke acceptable level?"],
  ].map(([q,t],i)=><div key={q} className="flex gap-3"><div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-brand-500 text-xs font-bold text-white">{q}</div><div className="flex-1 rounded-xl border border-gray-200 p-3 dark:border-gray-800">{t}<p className={`mt-1 text-xs ${muted}`}>{i===0 ? "Jika tidak: modifikasi proses/produk/control." : "Catat Yes/No beserta evidence dan alasan."}</p></div></div>)}</div></div>;
}

function MonitoringPage() {
  const [records, setRecords] = useState<MonitoringRecord[]>(demoFallbackEnabled ? demoMonitoring : []);
  const [showForm, setShowForm] = useState(false);
  useEffect(() => { qmsApi.monitoring().then(setRecords).catch(() => undefined); }, []);
  return <><PageHeading title="CCP / OPRP / PRP Monitoring" subtitle="Pencatatan real-time, verification, deviation containment, affected-product assessment, dan audit trail." action={<button onClick={()=>setShowForm(true)} className="primary-button">+ Record monitoring</button>} /><div className="grid gap-4 md:grid-cols-3"><InfoCard title="CCP rule" lines={["Critical limit wajib tervalidasi", "Deviation → stop/hold immediately", "Authorized disposition only"]}/><InfoCard title="OPRP rule" lines={["Action criterion terukur/observable", "Correction + product assessment", "Trend failure frequency"]}/><InfoCard title="Data integrity" lines={["Real-time entry", "Unique user & timestamp", "Verifier independent where required"]}/></div><div className={`${card} mt-6 overflow-hidden`}><div className="overflow-x-auto"><table className="w-full min-w-[960px] text-left text-sm"><thead className="bg-gray-50 text-xs uppercase text-gray-500 dark:bg-gray-900"><tr><th className="px-5 py-4">Time / form</th><th>Control point</th><th>Product / batch</th><th>Parameter</th><th>Spec</th><th>Actual</th><th>Result</th><th>Checker / verifier</th></tr></thead><tbody>{records.map(x=><tr key={x.id} className="border-t border-gray-100 dark:border-gray-800"><td className="px-5 py-4"><p>{new Date(x.monitoredAt).toLocaleString("id-ID")}</p><p className="font-mono text-xs text-brand-600">{x.formCode}</p></td><td className="font-semibold">{x.controlPoint}</td><td><p>{x.product}</p><p className={`text-xs ${muted}`}>{x.batchNumber}</p></td><td>{x.parameter}</td><td>{x.specification}</td><td className="font-bold">{x.actualValue}</td><td><Badge value={x.result}/></td><td><p>{x.checkedBy}</p><p className={`text-xs ${muted}`}>{x.verifiedBy || "Awaiting verification"}</p></td></tr>)}</tbody></table></div></div>{showForm&&<MonitoringModal onClose={()=>setShowForm(false)} onCreated={(x)=>{setRecords(old=>[x,...old]);setShowForm(false)}}/>}</>;
}

function MonitoringModal({onClose,onCreated}:{onClose:()=>void;onCreated:(x:MonitoringRecord)=>void}) {
  const [form,setForm]=useState({controlPoint:"CCP-01 Cooking",formCode:"FR-CCP-001",product:"",batchNumber:"",parameter:"Temperature / holding",specification:"≥85°C / ≥5 min",actualValue:"",result:"PASS",checkedBy:"",verifiedBy:"",deviationAction:""});
  const [saving,setSaving]=useState(false);
  const [error,setError]=useState("");
  const save=async()=>{
    const item:MonitoringRecord={id:Date.now(),monitoredAt:new Date().toISOString(),...form};
    setSaving(true);
    setError("");
    try {
      onCreated(await qmsApi.createMonitoring(item));
    } catch (saveError) {
      if (demoFallbackEnabled) onCreated(item);
      else setError(saveError instanceof Error ? saveError.message : "Monitoring gagal disimpan.");
    } finally {
      setSaving(false);
    }
  };
  return <div className="fixed inset-0 z-[99999] flex items-center justify-center bg-gray-950/85 p-4 backdrop-blur-md" onMouseDown={onClose}><div className={`${modalCard} max-h-[90vh] w-full max-w-2xl overflow-y-auto p-6`} onMouseDown={e=>e.stopPropagation()}><div className="mb-5 flex justify-between"><div><h2 className="text-xl font-bold">New monitoring record</h2><p className={`text-xs ${muted}`}>A failed result requires deviation action.</p></div><button className="icon-button" onClick={onClose}>×</button></div><div className="grid gap-4 sm:grid-cols-2">{Object.entries(form).map(([key,value])=><label key={key} className={key==="deviationAction"?"sm:col-span-2":""}><span className="mb-1 block text-xs font-semibold">{key.replace(/([A-Z])/g," $1")}</span>{key==="deviationAction"?<textarea className="control-textarea" value={value} onChange={e=>setForm({...form,[key]:e.target.value})}/>:key==="result"?<select className="control-input" value={value} onChange={e=>setForm({...form,result:e.target.value})}><option>PASS</option><option>FAIL</option></select>:<input className="control-input" value={value} onChange={e=>setForm({...form,[key]:e.target.value})}/>}</label>)}</div>{error && <p className="mt-4 rounded-lg bg-error-50 px-3 py-2 text-xs font-medium text-error-700 dark:bg-error-500/10 dark:text-error-300">{error}</p>}<div className="mt-6 flex justify-end gap-3"><button className="secondary-button" onClick={onClose}>Cancel</button><button className="primary-button" onClick={save} disabled={saving||!form.product||!form.batchNumber||!form.actualValue||!form.checkedBy||(form.result==="FAIL"&&!form.deviationAction)}>{saving?"Saving…":"Save record"}</button></div></div></div>;
}

function StandardsPage() {
  const [rows,setRows]=useState<ChecklistItem[]>(demoFallbackEnabled ? demoChecklist : []);
  const [standard,setStandard]=useState("ISO 9001:2015");
  const [query,setQuery]=useState("");
  useEffect(()=>{qmsApi.checklists().then(setRows).catch(()=>undefined)},[]);
  const visible=rows.filter(x=>x.standard===standard&&(!query||`${x.clause} ${x.topic} ${x.auditQuestion}`.toLowerCase().includes(query.toLowerCase())));
  return <><PageHeading title="Standards & Audit Checklist" subtitle="Checklist adalah parafrasa implementation-focused. Gunakan salinan standar berlisensi dan dokumen Scheme resmi sebagai audit criteria definitif." action={<button className="secondary-button" onClick={()=>exportCsv(visible,"audit-checklist.csv")}>Export checklist</button>}/><div className={`${card} mb-5 p-4`}><div className="flex flex-col gap-3 md:flex-row"><select className="control-input md:w-60" value={standard} onChange={e=>setStandard(e.target.value)}>{["ISO 9001:2015","ISO 22000:2018","FSSC 22000 V6"].map(x=><option key={x}>{x}</option>)}</select><input className="control-input flex-1" placeholder="Search clause, topic, audit question…" value={query} onChange={e=>setQuery(e.target.value)}/><div className="flex items-center rounded-lg bg-brand-50 px-4 text-sm font-bold text-brand-700">{visible.length} checks</div></div></div><div className={`${card} overflow-hidden`}><div className="overflow-x-auto"><table className="w-full min-w-[980px] text-left text-sm"><thead className="bg-gray-50 text-xs uppercase text-gray-500 dark:bg-gray-900"><tr><th className="px-5 py-4">Clause</th><th>Topic & audit question</th><th>Expected objective evidence</th><th>Result</th><th>Auditor note</th></tr></thead><tbody>{visible.map(x=><tr key={x.id} className="border-t border-gray-100 align-top dark:border-gray-800"><td className="px-5 py-4 font-mono font-bold text-brand-600">{x.clause}</td><td className="max-w-md py-4 pr-5"><p className="font-bold text-gray-800 dark:text-white/90">{x.topic}</p><p className={`mt-1 text-xs leading-5 ${muted}`}>{x.auditQuestion}</p></td><td className="max-w-sm py-4 pr-5 text-xs leading-5 text-gray-600 dark:text-gray-300">{x.expectedEvidence}</td><td className="py-4 pr-5"><select className="rounded-lg border border-gray-200 bg-transparent px-2 py-2 text-xs dark:border-gray-700" value={x.result} onChange={e=>setRows(old=>old.map(r=>r.id===x.id?{...r,result:e.target.value}:r))}>{["NOT_AUDITED","CONFORM","MINOR_NC","MAJOR_NC","OFI","N/A"].map(v=><option key={v}>{v}</option>)}</select></td><td className="py-4 pr-5"><input className="control-input min-w-48" placeholder="Evidence / sample / note" value={x.auditorNote} onChange={e=>setRows(old=>old.map(r=>r.id===x.id?{...r,auditorNote:e.target.value}:r))}/></td></tr>)}</tbody></table></div></div></>;
}

function OrganizationPage() {
  return <><PageHeading title="Organization Toolkit" subtitle="Editable baseline untuk konteks, interested parties, SWOT, process architecture, SIPOC, Turtle, RACI, dan PDCA."/><div className="grid gap-6 xl:grid-cols-2"><Toolkit title="Context of organization" headers={["Issue","Impact","Response"]} rows={[["Climate / extreme heat","Cold chain, utilities, raw material variability","BCP, supplier diversification, temperature capacity"],["Regulatory change","Label, limits, license","Legal register + change control"],["Automation / cyber","Traceability and production continuity","Access, backup, restore drill"],["Workforce capability","CCP/OPRP reliability","Role qualification + deputies"]]}/><Toolkit title="Interested parties" headers={["Party","Need / expectation","Monitoring"]} rows={[["Consumer","Safe, legal, consistent product","Complaint, testing, recall"],["Customer / retailer","Specification, delivery, certification","Scorecard, review"],["Regulator","Legal compliance and reporting","Legal register, inspection"],["Employee","Safe work, clarity, competence","Survey, training, KPI"],["Supplier","Clear spec and forecast","Scorecard, review"]]}/><Toolkit title="SWOT analysis" headers={["Type","Example","Strategic action"]} rows={[["Strength","Integrated lab and experienced FST","Internal validation capability"],["Weakness","Manual records in high-volume line","Digital monitoring roadmap"],["Opportunity","Customer demand for certified supply","FSSC certification program"],["Threat","Adulteration and supply volatility","Fraud mitigation + dual source"]]}/><Toolkit title="RACI — core controls" headers={["Activity","A","R / C / I"]} rows={[["Product release","QC Manager","R: QC · C: QA/Production · I: Warehouse"],["HACCP approval","FSTL","R: FST · C: Ops/Engineering · I: Top Mgmt"],["Recall decision","President Director","R: Recall Coord · C: Legal/QA · I: CB/Customer"],["CAPA closure","QA Manager","R: Process Owner · C: Auditor · I: Management"]]}/></div><div className={`${card} mt-6 p-5`}><h2 className="font-bold text-gray-900 dark:text-white">Process interaction</h2><div className="mt-5 grid items-center gap-3 text-center text-sm md:grid-cols-[1fr_auto_1fr_auto_1fr]"><FlowGroup title="Management" items={["Context & strategy","Policy & objectives","Management review"]}/><Arrow/><FlowGroup title="Core realization" items={["Customer / NPD","Supply & receiving","Production & QC","Storage & distribution"]}/><Arrow/><FlowGroup title="Customer outcome" items={["Safe conforming product","Satisfaction","Feedback / complaint"]}/></div><div className="mt-3 grid gap-3 text-center text-sm md:grid-cols-2"><FlowGroup title="Support" items={["People & competence","Maintenance / calibration","IT / documents","PRP & sanitation"]}/><FlowGroup title="Evaluation & improvement" items={["Monitoring / lab","Audit","NCR / CAPA","Risk & change"]}/></div></div><div className="mt-6 grid gap-6 xl:grid-cols-3"><Toolkit title="SIPOC — Production" headers={["S","I","P / O / C"]} rows={[["Approved suppliers","Materials/specs","Plan → make → inspect / Product & record / Warehouse/customer"],["Planning & QA","Order/control plan","Schedule → process → release / Released lot / Customer"]]}/><Toolkit title="Turtle — Cooking" headers={["Element","Definition"]} rows={[["With what","Validated kettle, calibrated probe, utilities"],["With whom","Qualified operator, QC verifier"],["How","BMR, WI Cooking, CCP plan"],["Measures","Temperature/time, deviation, RFT"]]}/><Toolkit title="PDCA — each process" headers={["Phase","Minimum control"]} rows={[["Plan","Inputs, criteria, risk, resources, KPI"],["Do","WI, competence, operational records"],["Check","Monitoring, verification, audit, trend"],["Act","Correction, CAPA, change, improvement"]]}/></div></>;
}

function AuditProgram() {
  const year = 2026;
  const months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
  const [audits, setAudits] = useState<AuditProgramItem[]>([]);
  const [auditors, setAuditors] = useState<AuditUser[]>([]);
  const [savingId, setSavingId] = useState<number | null>(null);
  const [message, setMessage] = useState("");

  useEffect(() => {
    Promise.all([qmsApi.auditProgram(year), qmsApi.auditors()])
      .then(([program, users]) => { setAudits(program); setAuditors(users); })
      .catch(() => setMessage("Program audit belum dapat dimuat."));
  }, []);

  const updateField = (id: number, field: keyof AuditProgramItem, value: string | number | undefined) => {
    setAudits((rows) => rows.map((row) => row.id === id ? { ...row, [field]: value || undefined } : row));
  };

  const saveActual = async (item: AuditProgramItem) => {
    setSavingId(item.id);
    setMessage("");
    try {
      const updated = await qmsApi.updateAuditProgram(item);
      setAudits((rows) => rows.map((row) => row.id === item.id ? updated : row));
      setMessage(`${item.auditCode}: aktual audit tersimpan.`);
    } catch {
      setMessage(`${item.auditCode}: gagal menyimpan aktual audit.`);
    } finally {
      setSavingId(null);
    }
  };

  const dateValue = (value?: string) => value?.slice(0, 10) || "";
  const monthOf = (value?: string) => value ? Number(value.slice(5, 7)) : 0;

  return (
    <div className={`${card} mb-6 overflow-hidden`}>
      <div className="p-5">
        <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-start">
          <div>
            <h2 className="font-bold text-gray-900 dark:text-white">Annual audit program · {year}</h2>
            <p className={`text-xs ${muted}`}>Rencana dan realisasi audit berbasis risiko, termasuk tanggal aktual pelaksanaan.</p>
          </div>
          <div className="flex flex-wrap gap-4 text-xs">
            <span className="flex items-center gap-2"><i className="h-3 w-3 rounded-sm bg-brand-500"/>Rencana</span>
            <span className="flex items-center gap-2"><i className="h-3 w-3 rounded-full bg-success-500"/>Aktual</span>
          </div>
        </div>
        {message && <p className="mt-3 text-xs font-medium text-brand-500">{message}</p>}
        <div className="mt-5 overflow-x-auto">
          <div className="min-w-[820px]">
            <div className="grid grid-cols-[190px_repeat(12,1fr)] text-center text-[10px] font-bold text-gray-400">
              <span/>
              {months.map((month) => <span key={month}>{month}</span>)}
            </div>
            {audits.map((audit) => (
              <div key={audit.id} className="mt-2 grid grid-cols-[190px_repeat(12,1fr)] items-center text-xs">
                <span className="truncate pr-3 font-medium text-gray-800 dark:text-white/90" title={audit.auditName}>{audit.auditName}</span>
                {months.map((_, index) => {
                  const month = index + 1;
                  const planned = monthOf(audit.plannedDate) === month;
                  const actual = monthOf(audit.actualStartDate) === month;
                  return (
                    <span
                      key={month}
                      title={`Rencana: ${dateValue(audit.plannedDate)}${audit.actualStartDate ? ` · Aktual: ${dateValue(audit.actualStartDate)}` : ""}`}
                      className="mx-auto flex h-6 w-8 items-center justify-center gap-1 rounded-md bg-gray-100 dark:bg-gray-800"
                    >
                      {planned && <i className="h-3 w-3 rounded-sm bg-brand-500"/>}
                      {actual && <i className="h-3 w-3 rounded-full bg-success-500"/>}
                    </span>
                  );
                })}
              </div>
            ))}
          </div>
        </div>
      </div>
      <div className="border-t border-gray-100 dark:border-gray-800">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[1120px] text-left text-sm">
            <thead className="bg-gray-50 text-xs uppercase text-gray-500 dark:bg-gray-900">
              <tr><th className="px-5 py-4">Audit</th><th>Planned</th><th>Actual start</th><th>Actual finish</th><th>Lead auditor</th><th>Status</th><th className="pr-5 text-right">Action</th></tr>
            </thead>
            <tbody>
              {audits.map((audit) => (
                <tr key={audit.id} className="border-t border-gray-100 dark:border-gray-800">
                  <td className="px-5 py-4"><p className="font-mono text-xs font-bold text-brand-500">{audit.auditCode}</p><p className="mt-1 font-semibold text-gray-800 dark:text-white/90">{audit.auditName}</p></td>
                  <td className="font-medium text-gray-700 dark:text-gray-300">{dateValue(audit.plannedDate)}</td>
                  <td><DatePicker id={`audit-actual-start-${audit.id}`} className="h-10 w-40 pr-10" dateFormat="Y-m-d" defaultDate={dateValue(audit.actualStartDate) || undefined} onChange={([date]) => updateField(audit.id, "actualStartDate", date ? formatAuditDate(date) : undefined)} placeholder="Select date"/></td>
                  <td><DatePicker id={`audit-actual-finish-${audit.id}`} className="h-10 w-40 pr-10" dateFormat="Y-m-d" defaultDate={dateValue(audit.actualEndDate) || undefined} onChange={([date]) => updateField(audit.id, "actualEndDate", date ? formatAuditDate(date) : undefined)} placeholder="Select date"/></td>
                  <td><select aria-label={`Lead auditor ${audit.auditName}`} className="control-input w-48" value={audit.leadAuditorUserId || ""} onChange={(event) => updateField(audit.id, "leadAuditorUserId", event.target.value ? Number(event.target.value) : undefined)}><option value="">Pilih auditor</option>{auditors.map((auditor) => <option key={auditor.id} value={auditor.id}>{auditor.full_name}</option>)}</select></td>
                  <td><Badge value={audit.status}/></td>
                  <td className="pr-5 text-right"><button className="secondary-button" disabled={savingId === audit.id} onClick={() => saveActual(audit)}>{savingId === audit.id ? "Saving..." : "Save actual"}</button></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}

function formatAuditDate(date: Date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function formatQmsDate(value?: string) {
  if (!value) return "—";
  const [year, month, day] = value.slice(0, 10).split("-").map(Number);
  if (!year || !month || !day) return value;
  return new Intl.DateTimeFormat("en-GB", { day: "2-digit", month: "short", year: "numeric" })
    .format(new Date(year, month - 1, day));
}

function SupplierScorecard() {
  return <div className={`${card} mb-6 p-5`}><div className="grid gap-5 md:grid-cols-4">{[["Quality / COA","99.4%"],["Delivery OTIF","97%"],["Audit score","91"],["Risk tier","B · Medium"]].map(([a,b])=><div key={a} className="rounded-xl bg-gray-50 p-4 dark:bg-gray-900"><p className={`text-xs ${muted}`}>{a}</p><p className="mt-1 text-2xl font-bold">{b}</p></div>)}</div><p className={`mt-4 text-xs ${muted}`}>Approval gate: legal identity · specification · allergen/GMO statements · food fraud vulnerability · COA capability · certification · risk-based audit · performance trend.</p></div>;
}

function TrainingMatrix() {
  const rows=[["CCP Cooking Operator","GMP","HACCP","Cooking WI","CCP qualification","Annual"],["QC Inspector","GMP","Sampling","MD/X-Ray","Release authorization","Annual"],["Sanitation Operator","GMP","Chemical safety","SSOP/CIP","ATP technique","Annual"],["Internal Auditor","ISO/FSSC","Audit technique","Report writing","Lead observation","3 years"]];
  return <Toolkit title="Competency & training matrix" headers={["Role","Core","Technical / authorization"]} rows={rows.map(x=>[x[0],`${x[1]} · ${x[2]}`,`${x[3]} · ${x[4]} · refresh ${x[5]}`])}/>;
}

function ObjectivesMatrix() {
  return <Toolkit title="Department KPI baseline" headers={["Department","KPI / target","Frequency"]} rows={[
    ["QA","CCP 100%; complaint closure ≥90%; audit closure ≥95%","Daily / monthly"],
    ["Production","RFT ≥98%; yield ≥target; OPRP ≥99.5%","Shift / monthly"],
    ["QC / Lab","Release SLA ≥95%; PT satisfactory 100%","Weekly / annual"],
    ["Engineering","PM ≥95%; calibration 100%; contamination event 0","Monthly"],
    ["Sanitation","Pre-op 100%; ATP pass ≥95%; repeat clean <3%","Daily / monthly"],
    ["Procurement","Approved supplier 100%; OTIF ≥95%; spec current 100%","Monthly"],
    ["Warehouse","FEFO 100%; inventory ≥99%; temp compliance 100%","Daily / monthly"],
    ["HR","Mandatory training 100%; effectiveness ≥90%","Monthly"],
  ]}/>;
}

function ProcessFlow({ title, steps }: { title: string; steps: string[] }) {
  return <div className={`${card} overflow-x-auto p-5`}><h2 className="mb-4 font-bold text-gray-900 dark:text-white">{title}</h2><div className="flex min-w-max items-center gap-2">{steps.map((step,i)=><div key={step} className="flex items-center gap-2"><div className="min-w-32 rounded-xl border border-brand-100 bg-brand-50 px-4 py-3 text-center text-xs font-semibold text-brand-800 dark:border-brand-500/20 dark:bg-brand-500/10 dark:text-brand-300"><span className="mb-1 block text-[10px] opacity-60">{String(i+1).padStart(2,"0")}</span>{step}</div>{i<steps.length-1&&<span className="text-brand-400">→</span>}</div>)}</div></div>;
}

function InfoCard({ title, lines }: { title: string; lines: string[] }) {
  return <div className={`${card} p-5`}><h3 className="font-bold text-gray-900 dark:text-white">{title}</h3><ul className="mt-3 space-y-2">{lines.map(x=><li key={x} className={`flex gap-2 text-xs leading-5 ${muted}`}><span className="mt-2 h-1.5 w-1.5 shrink-0 rounded-full bg-brand-500"/>{x}</li>)}</ul></div>;
}

function Toolkit({ title, headers, rows }: { title: string; headers: string[]; rows: string[][] }) {
  return <div className={`${card} overflow-hidden`}><div className="border-b border-gray-100 px-5 py-4 dark:border-gray-800"><h2 className="font-bold text-gray-900 dark:text-white">{title}</h2></div><div className="overflow-x-auto"><table className="w-full min-w-[480px] text-left text-xs"><thead className="bg-gray-50 uppercase text-gray-400 dark:bg-gray-900"><tr>{headers.map((x,i)=><th key={x} className={`py-3 ${i===0?"pl-5":"px-3"}`}>{x}</th>)}</tr></thead><tbody>{rows.map((row,i)=><tr key={i} className="border-t border-gray-100 dark:border-gray-800">{row.map((x,j)=><td key={j} className={`py-3 leading-5 text-gray-600 dark:text-gray-300 ${j===0?"pl-5 font-semibold text-gray-800 dark:text-white":"px-3"}`}>{x}</td>)}</tr>)}</tbody></table></div></div>;
}

function FlowGroup({title,items}:{title:string;items:string[]}) {
  return <div className="rounded-2xl border border-brand-100 bg-gradient-to-br from-brand-50 to-blue-light-50 p-4 dark:border-brand-500/20 dark:from-brand-500/10 dark:to-blue-light-500/10"><p className="mb-3 font-bold text-brand-800 dark:text-brand-300">{title}</p><div className="flex flex-wrap justify-center gap-2">{items.map(x=><span key={x} className="rounded-lg bg-white px-3 py-2 text-xs shadow-sm dark:bg-gray-900">{x}</span>)}</div></div>;
}
function Arrow(){return <span className="hidden text-2xl text-brand-400 md:block">→</span>}

function exportCsv(rows: object[], filename: string) {
  if (!rows.length) return;
  const flat = rows as Record<string, unknown>[];
  const keys = Object.keys(flat[0]);
  const quote = (value: unknown) => `"${String(value ?? "").replaceAll('"', '""')}"`;
  const csv = [keys.map(quote).join(","), ...flat.map((row) => keys.map((key) => quote(row[key])).join(","))].join("\n");
  const link = document.createElement("a");
  link.href = URL.createObjectURL(new Blob([csv], { type: "text/csv;charset=utf-8" }));
  link.download = filename;
  link.click();
  URL.revokeObjectURL(link.href);
}

export default function QmsPortalPage({ module }: { module: string }) {
  if (module === "dashboard") return <Dashboard />;
  if (module === "fsms") return <FsmsSuitePage />;
  if (module === "documents") return <DocumentCenter />;
  if (module === "haccp") return <HaccpPage />;
  if (module === "monitoring") return <MonitoringPage />;
  if (module === "standards") return <StandardsPage />;
  if (module === "organization") return <OrganizationPage />;
  if (moduleMeta[module]?.category) return <RegisterPage module={module} />;
  return <><PageHeading title="Module not found" subtitle="The requested QMS module is not configured."/><EmptyState text="Pilih modul dari sidebar."/></>;
}
