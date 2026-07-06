# Level 4 Form and Record Templates

Semua form memakai header: company/site, form title/code, revision, page, date/shift, area/line, product/lot, recorder, verifier. Field kosong diberi `N/A + alasan`. Koreksi manual: satu garis, data awal tetap terbaca, paraf, tanggal; electronic record membutuhkan audit trail.

## Incoming inspection — FR-INC-001

| PO | Supplier | Material/lot | Qty | Packaging/vehicle | COA | Spec/sample result | Allergen/status | Disposition | Inspector |
|---|---|---|---:|---|---|---|---|---|---|
| PO-260704-18 | PT Bahan Pangan Prima | Chili puree/CP240701 | 2,000 kg | Clean, seal intact | Match | pH 3.7; pass | No declared allergen | RELEASE | Sari |

## CCP monitoring — FR-CCP-001

| Time | CCP | Critical limit | Actual | Result | Operator | Deviation/correction | Product hold | Verifier |
|---|---|---|---|---|---|---|---|---|
| 09:15 | Cooking | ≥85°C for ≥5 min | 87.2°C / 6 min | Pass | Budi | N/A | N/A | Sari QC |

## OPRP monitoring — FR-OPRP-001

| Time | OPRP | Action criterion | Observation/result | Pass/fail | Correction | Affected lot | Checker/verifier |
|---|---|---|---|---|---|---|---|
| 10:05 | Allergen clearance | Visual clean + swab negative | Clean / negative | Pass | N/A | CRM-260704-B | Andi / Sari |

## Metal detector — FR-MD-001

| Time/reason | Product/lot | Recipe | Fe | Non-Fe | SS | Reject/bin lock | Result | Action/re-screen | QC |
|---|---|---|---|---|---|---|---|---|---|
| 11:00/hourly | Sauce/SCE-260704-A | SAUCE-01 | 1.5 mm reject | 2.0 mm reject | 2.5 mm reject | Pass | Pass | N/A | Sari |

## Calibration — FR-CAL-002

Fields: equipment ID, description/location, range/accuracy, standard ID and traceability, as-found, acceptance, adjustment, as-left, pass/fail, calibration date/next due, technician, reviewer, out-of-tolerance impact assessment and affected product.

## Temperature / humidity — FR-TMP-001 / FR-HUM-001

Fields: room/equipment ID, specification, timestamp, value, alarm/status, recorder, corrective action, product impact, verifier. Continuous logger exceptions tetap direview dan didokumentasikan.

## Cleaning / sanitation — FR-SAN-001

Fields: area/equipment, soil/allergen risk, method/chemical, concentration, time, temperature, completion, visual, ATP/allergen/micro result, pass/re-clean, pre-op release, operator/verifier.

## Pest monitoring — FR-PST-002

Fields: device/map ID, zone, pest/evidence, count, trend threshold, condition, immediate correction, root cause/action, owner/due, close verification. Pesticide use memiliki material, registration, dose, location, applicator, safety controls.

## Supplier evaluation — FR-SUP-001

| Criterion | Weight | Score | Weighted | Evidence |
|---|---:|---:|---:|---|
| Food safety/legal risk | 25 | 4/5 | 20 | Certification, regulatory history |
| Quality/COA conformity | 25 | 5/5 | 25 | 12-month data |
| Allergen/fraud controls | 20 | 4/5 | 16 | Declaration, vulnerability |
| Delivery/service | 15 | 5/5 | 15 | OTIF 97% |
| Audit/documentation | 15 | 5/5 | 15 | Audit 91 |
| **Total** | **100** |  | **91** | Approved; tier B |

Decision includes approved/conditional/rejected, material scope, review frequency, conditions, approver.

## Product release — FR-REL-001

Fields: product/lot/quantity, BMR completeness, CCP/OPRP verification, quality/micro/chemical result, packaging/label, deviation/CAPA status, retention sample, specification version, disposition, authorized releaser/date/time.

## NCR — FR-NCR-001

Fields: source, requirement, objective evidence, product/process/lot/quantity, severity, immediate correction, segregation/status, product impact, notification, owner, disposition, linked CAPA.

## CAPA — FR-CAPA-001

Fields: source/problem statement, containment, correction, RCA method/evidence, root cause, extent/similar issue, actions, owner/due/resource, risk assessment, document/training/change, effectiveness plan/result, verifier, closure approval.

## Internal audit checklist — FR-AUD-002

Fields: standard/clause, process, audit question, sample/evidence, interviewee, result (conform/minor/major/OFI/N/A), finding statement, report reference, auditor. Clause checklist tersedia di modul `Standards`.

## Training record — FR-TRN-002

Fields: title/objective, role/competency, trainer qualification, material/revision, date/duration/method, participant/signature, pre/post-test, OJT observation, pass criterion, retraining, effectiveness date/result, approver.

## Glass inspection — FR-GBP-002

Fields: register item ID, location, type, condition, protective cover, count, change, defect/breakage action, affected product isolation, cleanup tool, area release, inspector/verifier.

## Traceability / mass balance — FR-TRC-001

Fields: scenario/start/end, finished lot/quantity, customers/dispatch, process/BMR, rework, packaging lot, raw material lots/suppliers, theoretical vs actual reconciliation, waste/sample/WIP, percentage, missing link, action, approver.

Formula: `(accounted quantity ÷ target quantity) × 100%`; target site ditetapkan dan dijustifikasi, contoh `98–102%`.

## Recall simulation — FR-MRC-002

Fields: scenario/risk class, team activation time, scope/lot, trace result, mass balance, consignee contact, authority/CB/customer simulation, recovery %, elapsed time, communication effectiveness, gap, CAPA, management approval.

## Management review minutes — FR-MRM-002

Fields: date/attendees/quorum, agenda input, data/trend, discussion, decision, action, owner, due date, resource, status, effectiveness. Agenda lengkap lihat `AUDIT_AND_CAPA_EXAMPLES.md`.

## KPI dashboard — FR-KPI-001

Fields: department/objective, definition/formula, target, actual MTD/YTD, trend, source, owner, status, cause, recovery action, due date, management comment.

## Supporting templates

- `FR-RSK-001`: context/process risk register with inherent/residual scoring and acceptance.
- `FR-CHG-001`: change reason, impact on product/hazard/PRP/label/legal/equipment/competency, validation, approval, implementation, post-review.
- `FR-COM-001`: complainant, product/lot, symptom, food-safety triage, sample/photo, trace, investigation, response, CAPA, trend code.
- `FR-EMP-002`: zone/site, organism/indicator, method, sample point, result/limit, alert/action, vector swab, product impact, sanitation/CAPA, trend.

## Record retention baseline

| Record class | Baseline |
|---|---|
| CCP/OPRP, release, traceability, complaint | Shelf life + 1 year, minimum 3 years |
| Audit, CAPA, review, validation | Minimum 3 years after closure/supersession |
| Training/competency | Employment/authorization period + 3 years |
| Calibration/maintenance | Life of equipment or minimum 3 years |
| Legal/certification | Per legal/CB requirement, whichever is longer |

Site harus mengesahkan retention matrix berdasarkan hukum, customer, certification, product life, litigation, dan business need.
