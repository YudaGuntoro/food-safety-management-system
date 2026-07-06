export type FsmsModule = {
  slug: string;
  name: string;
  shortName: string;
  description: string;
  category?: string;
  capability: string;
  controls: string[];
  kpis: string[];
  workflow: string[];
  accent: "cyan" | "blue" | "emerald" | "amber" | "violet" | "rose";
};

export const fsmsModules: FsmsModule[] = [
  {
    slug: "haccp",
    name: "HACCP & Hazard Control",
    shortName: "HACCP",
    description: "Kelola studi HACCP, flow process, hazard analysis, validasi, dan control plan per product family.",
    capability: "Hazard analysis",
    controls: ["Product & intended-use profile", "Verified process flow", "CCP/OPRP decision rationale", "Validation and verification evidence"],
    kpis: ["Study current", "Controls validated", "Review on time"],
    workflow: ["Define product", "Verify flow", "Analyse hazards", "Select controls", "Approve plan"],
    accent: "cyan",
  },
  {
    slug: "monitoring",
    name: "CCP / OPRP Monitoring",
    shortName: "Control Monitoring",
    description: "Pencatatan kontrol secara real-time dengan verifikasi, product hold, dan eskalasi deviasi.",
    capability: "Operational control",
    controls: ["Critical limit / action criterion", "Batch and line identification", "Independent verification", "Deviation-to-CAPA escalation"],
    kpis: ["CCP compliance", "OPRP compliance", "Verification on time"],
    workflow: ["Record", "Evaluate", "Hold if failed", "Verify", "Release or escalate"],
    accent: "blue",
  },
  {
    slug: "traceability",
    name: "Traceability & Recall",
    shortName: "Trace & Recall",
    description: "Bangun lot genealogy, mass balance, mock recall, contact escalation, dan bukti efektivitas.",
    category: "TRACEABILITY",
    capability: "Product genealogy",
    controls: ["One step back / forward", "Material-to-finished-lot genealogy", "Mass-balance reconciliation", "Timed mock recall"],
    kpis: ["Trace completion time", "Mass balance", "Contact effectiveness"],
    workflow: ["Select lot", "Trace backward", "Trace internal", "Trace forward", "Reconcile and approve"],
    accent: "emerald",
  },
  {
    slug: "capa",
    name: "NCR, CAR & CAPA",
    shortName: "CAPA",
    description: "Satukan containment, root-cause analysis, action plan, approval, dan effectiveness check.",
    category: "CAPA",
    capability: "Continual improvement",
    controls: ["Immediate containment", "5-Why / cause analysis", "Action ownership and approval", "Independent effectiveness review"],
    kpis: ["Closure on time", "Repeat issue rate", "Effectiveness pass"],
    workflow: ["Report", "Contain", "Investigate", "Implement", "Verify effectiveness", "Close"],
    accent: "amber",
  },
  {
    slug: "sanitation",
    name: "Sanitation, CIP & EMP",
    shortName: "Sanitation & EMP",
    description: "Jadwalkan SSOP/CIP, pre-op release, ATP/micro verification, environmental monitoring, dan trending.",
    category: "SANITATION",
    capability: "PRP verification",
    controls: ["Master sanitation schedule", "Pre-operation release", "ATP / allergen / microbiology verification", "Risk-based EMP zoning and trending"],
    kpis: ["Pre-op pass", "ATP first pass", "EMP adverse trend"],
    workflow: ["Schedule", "Clean", "Inspect", "Verify", "Release or reclean", "Trend"],
    accent: "cyan",
  },
  {
    slug: "suppliers",
    name: "Supplier Quality & Food Fraud",
    shortName: "Supplier Assurance",
    description: "Kelola approval, document expiry, vulnerability assessment, incoming performance, dan re-evaluation.",
    category: "SUPPLIER",
    capability: "Supply assurance",
    controls: ["Risk-tiered onboarding", "Specification and certificate expiry", "Food-fraud vulnerability assessment", "Performance scorecard and blocking"],
    kpis: ["Approved supply", "COA conformity", "OTIF / expiry risk"],
    workflow: ["Qualify", "Approve", "Monitor", "Re-evaluate", "Suspend or renew"],
    accent: "violet",
  },
  {
    slug: "allergens",
    name: "Allergen & Label Control",
    shortName: "Allergen & Label",
    description: "Hubungkan allergen matrix, line risk, cleaning validation, artwork approval, dan label reconciliation.",
    category: "ALLERGEN",
    capability: "Consumer protection",
    controls: ["Material-product-line allergen matrix", "Changeover risk and validated cleaning", "Artwork and formulation approval", "Barcode challenge and label reconciliation"],
    kpis: ["Label right-first-time", "Cleaning verification pass", "Allergen incidents"],
    workflow: ["Assess", "Approve artwork", "Clear line", "Verify label", "Reconcile", "Release"],
    accent: "rose",
  },
  {
    slug: "laboratory",
    name: "Laboratory & Product Release",
    shortName: "Lab & Release",
    description: "Kelola sampling plan, hasil uji, OOS investigation, COA, hold, dan release batch berwenang.",
    category: "LAB_RELEASE",
    capability: "Conformity decision",
    controls: ["Risk-based sampling plan", "Specification and method control", "OOS investigation", "Authorized electronic batch release"],
    kpis: ["Release SLA", "OOS closure", "Right-first-time"],
    workflow: ["Sample", "Test", "Review", "Investigate OOS", "Release / hold / reject"],
    accent: "blue",
  },
  {
    slug: "documents",
    name: "Document & Record Control",
    shortName: "Document Control",
    description: "Single source of truth untuk revision, approval, controlled copy, acknowledgement, dan retention.",
    capability: "Governed information",
    controls: ["Draft-review-approve workflow", "Revision and effective-date control", "Point-of-use distribution", "Retention and audit trail"],
    kpis: ["Current at point of use", "Review on time", "Acknowledgement"],
    workflow: ["Draft", "Review", "Approve", "Publish", "Acknowledge", "Revise / obsolete"],
    accent: "violet",
  },
];

export const fsmsModuleBySlug = Object.fromEntries(
  fsmsModules.map((module) => [module.slug, module]),
) as Record<string, FsmsModule>;
