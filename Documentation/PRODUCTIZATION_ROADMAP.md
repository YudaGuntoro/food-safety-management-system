# Integrated FSMS Product Architecture

## Product position

Integrated FSMS is one application with independently evolvable operational submodules. Shared identity, batch context, ownership, evidence, actions, and audit trail connect every submodule. CMMS remains a peer capability and can supply equipment, maintenance, calibration, and downtime context to FSMS.

```text
Integrated Management Platform
|-- FSMS Suite
|   |-- HACCP & Hazard Control
|   |-- CCP / OPRP Monitoring
|   |-- Traceability & Recall
|   |-- NCR, CAR & CAPA
|   |-- Sanitation, CIP & EMP
|   |-- Supplier Quality & Food Fraud
|   |-- Allergen & Label Control
|   |-- Laboratory & Product Release
|   `-- Document & Record Control
|-- QMS assurance and management tools
`-- CMMS
```

## Current product foundation

- A single authenticated web application and API;
- shared FSMS module catalog and navigation;
- HACCP analysis and control-plan workspace;
- CCP/OPRP/PRP monitoring with server-side deviation validation;
- connected register backbone for actions and operational evidence;
- sanitation/EMP, allergen/label, and laboratory/release workspaces;
- traceability, recall, audit, supplier, complaint, training, KPI, and document workspaces;
- MySQL seed data for a sales demonstration;
- Docker deployment and automated backend tests.

The seed limits, specifications, product families, risk scores, owners, and workflows are implementation examples. They must be configured and validated for each customer's site.
Disconnected sample fallback is disabled by default. It may be enabled only for an intentional sales demo with
`NEXT_PUBLIC_ENABLE_DEMO_FALLBACK=true`; production must keep it `false` so failed writes are never presented as saved records.

## Recommended commercial editions

| Edition | Intended customer | Included scope |
|---|---|---|
| Core | Small manufacturer beginning digital FSMS | Documents, HACCP, monitoring, NCR/CAPA, audit checklist |
| Professional | Multi-line manufacturer or certification program | Core plus traceability/recall, sanitation/EMP, supplier, allergen/label, lab/release |
| Enterprise | Multi-site operation requiring integrations | Professional plus CMMS integration, SSO, IoT/API connectors, consolidated analytics, and multi-site governance |

Edition enforcement, licensing, and multi-tenancy are commercial roadmap items and are not implied by the current UI.

## Non-negotiable gates before the first paid production deployment

1. Replace default credentials, secrets, example limits, and example company data.
2. Complete role/permission mapping down to action and site scope.
3. Add tenant/site isolation if customers will share infrastructure.
4. Add immutable audit events for create, edit, approve, verify, release, and delete actions.
5. Add controlled file storage, malware scanning, backup restore tests, and retention enforcement.
6. Add electronic-signature policy and re-authentication for critical approvals.
7. Complete customer-specific validation, UAT, performance testing, vulnerability testing, and disaster recovery.
8. Define support SLA, versioning, migration, incident response, privacy, licensing, and data-export terms.

## Delivery sequence

### Release 1 — sellable pilot

- module catalog and coherent product navigation;
- customer branding and master-data setup;
- HACCP, monitoring, CAPA, documents, and audit;
- sanitation/EMP, allergen/label, and lab/release operational registers;
- deployment runbook, backups, training, and pilot UAT.

### Release 2 — operational depth

- material, product, batch, line, specification, and sampling master data;
- barcode lot genealogy and mass-balance engine;
- product hold/release ledger;
- configurable form builder and approval workflow;
- notifications, escalation, attachments, and evidence versioning.

### Release 3 — enterprise controls

- multi-site and tenant isolation;
- SSO/MFA, granular authorization, and electronic signatures;
- IoT and laboratory/ERP integration;
- licensing, feature flags, usage telemetry, and customer administration;
- consolidated analytics and regulatory/customer reporting.
