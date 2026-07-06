# Integrated QMS–FSMS System Blueprint

## 1. Identitas dan scope template

| Field | Template siap isi |
|---|---|
| Nama perusahaan | `[PT Nama Perusahaan]` |
| Alamat dan lokasi | `[Alamat pabrik, gudang eksternal, head office]` |
| Aktivitas | Manufacture and distribution of `[product families]` |
| Produk | Minuman, bumbu, saus, snack, bakery, dairy, frozen/processed food sesuai aktual |
| FSSC category | Tentukan dari Scheme V6 dan scope aktual; contoh food manufacturing umumnya kelompok C dengan subcategory yang sesuai |
| Exclusion ISO 9001 | Hanya jika tidak applicable dan tidak memengaruhi conformity; dokumentasikan alasan |
| Regulatory market | BPOM/halal/SNI dan negara tujuan sesuai aktual |

Visi template: *Menjadi produsen pangan terpercaya yang menghadirkan produk aman, bermutu, legal, autentik, dan berkelanjutan.*

Misi:

1. melindungi konsumen melalui prevention-based food safety;
2. memenuhi kebutuhan pelanggan dan regulasi secara konsisten;
3. membangun budaya mutu dan keamanan pangan yang terbuka;
4. mengembangkan kompetensi, teknologi, supplier, dan proses;
5. mengurangi loss, waste, dan dampak operasional.

## 2. Kebijakan terpadu

Top Management berkomitmen menghasilkan pangan yang aman, legal, autentik, bermutu, dan sesuai persyaratan pelanggan; memenuhi kewajiban hukum dan persyaratan mutually agreed; menerapkan komunikasi internal/eksternal; menyediakan sumber daya dan kompetensi; memperkuat budaya mutu dan keamanan pangan; mengurangi food loss and waste; serta meningkatkan efektivitas QMS/FSMS secara berkelanjutan. Kebijakan menjadi kerangka sasaran, dikomunikasikan, dipahami, tersedia bagi pihak relevan, dan ditinjau minimum tahunan.

## 3. Arsitektur proses

```text
CONTEXT / CUSTOMER / REGULATORY REQUIREMENTS
                    |
                    v
MANAGEMENT: strategy -> policy -> objectives -> resources -> review
                    |
                    v
CORE: customer/NPD -> purchasing -> receiving -> production -> QC/release
                    -> storage -> distribution -> customer feedback
                    |
                    v
SUPPORT: people | PRP | sanitation | maintenance | calibration | IT | documents
                    |
                    v
EVALUATION: monitoring | laboratory | verification | audit | KPI | complaints
                    |
                    v
IMPROVEMENT: correction -> NCR -> RCA -> CAPA -> effectiveness -> change
```

Setiap process owner wajib menetapkan input, output, sequence/interface, criteria, resource, competence, documented information, risk/opportunity, KPI, verification, dan improvement.

## 4. SIPOC produksi

| Supplier | Input | Process | Output | Customer |
|---|---|---|---|---|
| Approved supplier, planning, QA, utilities | Material released, formula, order, packaging, people, equipment | Plan → clear line → weigh/mix → process → fill/pack → inspect → release | Conforming safe lot, BMR, yield, monitoring records | Warehouse, distributor, customer, consumer |

## 5. Turtle diagram — cooking

| Element | Control |
|---|---|
| Input/output | Mixed product → thermally processed product |
| With what | Validated kettle/retort, calibrated sensor, timer, utilities |
| With whom | Qualified operator; QC verifier; FST validation owner |
| How | BMR, WI Cooking, hazard control plan, deviation procedure |
| Measures | Temperature/time, CCP compliance, deviation, RFT, yield |
| Risks | Cold spot, sensor bias, wrong recipe, retrospective entry, utility loss |

## 6. RACI inti

| Activity | Top Mgmt | QA/FSTL | Process Owner | QC | Doc Control | Recall Team |
|---|---:|---:|---:|---:|---:|---:|
| Policy/objectives | A | R | C | I | I | I |
| HACCP approval | I | A/R | C | C | I | I |
| Product release | I | A | C | R | I | I |
| Document issue | I | A | C | I | R | I |
| NCR/CAPA | I | A | R | C | I | I |
| Recall decision | A | C | I | C | I | R |
| Management review | A/R | R | C | C | I | C |

`R` responsible, `A` accountable, `C` consulted, `I` informed. Tidak boleh ada aktivitas tanpa satu pihak accountable.

## 7. PDCA setiap proses

| Phase | Minimum evidence |
|---|---|
| Plan | Requirement, process criteria, risk, hazard/PRP need, resource, competency, KPI, contingency |
| Do | Current controlled procedure/WI, training, operational control, real-time records |
| Check | Monitoring, measuring, record review, verification, trend, audit, complaint |
| Act | Correction, affected-product control, RCA/CAPA, change control, update, learning |

## 8. Context, parties, dan SWOT

Context register harus membedakan isu internal/eksternal, dampak QMS/FSMS, owner, action, monitoring, dan review date. Pertimbangkan perubahan iklim pada supply, utilities, cold chain, pest, water, dan business continuity.

Interested parties minimum: consumer, customer, regulator, certification body, owner, employee, supplier, contractor, community, logistics, laboratory, insurer/emergency service. Catat kebutuhan yang menjadi compliance obligation atau system requirement.

SWOT tidak berdiri sendiri: setiap weakness/threat material masuk risk register; strength/opportunity yang dipilih masuk objective atau improvement portfolio.

## 9. Risk management

Gunakan skala 1–5 yang disetujui:

| Score | Level | Rule |
|---:|---|---|
| 1–4 | Low | Maintain controls; routine review |
| 5–9 | Medium | Owner/action as justified |
| 10–14 | High | Treatment plan and management monitoring |
| 15–25 | Critical | Immediate containment; no acceptance without authorized rationale |

Risk register field: source/process, event, cause, consequence, existing controls, likelihood, severity, score, legal/food-safety flag, treatment, owner, due date, residual score, acceptance, evidence, review trigger.

Hazard analysis menggunakan metodologi khusus FSMS dan tidak boleh digantikan oleh business risk register.

## 10. HACCP / hazard control

Codex sequence:

1. bentuk tim multidisiplin;
2. deskripsikan produk;
3. tetapkan intended use dan vulnerable consumers;
4. buat flow diagram;
5. konfirmasi flow onsite untuk semua shift/variant;
6. daftar dan analisis biological, chemical/allergen, physical, dan radiological hazard yang reasonably expected;
7. tentukan significant hazard dan control measure;
8. kategorikan control melalui assessment menjadi PRP, OPRP, atau CCP;
9. validasi control measure/kombinasinya;
10. tetapkan critical limit/action criterion, monitoring, correction, responsibility, dan record;
11. lakukan verification dan analisis hasil;
12. update saat bahan, formula, process, equipment, packaging, shelf life, regulation, complaint, incident, atau scientific knowledge berubah.

Flow contoh saus:

```text
Receive -> Store -> Weigh -> Mix -> Cook[CCP] -> Fill[OPRP]
        -> Metal Detect[CCP] -> Label[OPRP] -> Case -> Store -> Dispatch
```

Limit pada seed hanyalah contoh. Site harus menyimpan protocol, basis ilmiah/regulasi, worst case, acceptance, result, approver, deviation, dan revalidation trigger.

## 11. Document numbering

Format: `[FUNCTION]-[TYPE]-[NNN]`

| Segment | Contoh |
|---|---|
| Function | IMS, COR, QMS, FSMS, HACCP, DCC, AUD, SAN, ALG, TRC |
| Type | MAN, POL, MAP, SOP, WI, FRM/FR |
| Sequence | 001–999, tidak digunakan ulang |

Revision mulai `00`; minor/major tetap naik satu urutan. Controlled copy wajib menunjukkan number, title, revision, effective date, page, owner, approver, status. Obsolete copy ditarik dari point of use; copy legal/knowledge diberi watermark `OBSOLETE`.

## 12. Master list record

Field minimum: record name/code, source procedure, owner, media/location, indexing, access, protection/backup, retention, legal/customer basis, disposal method. Retention default bukan pengganti regulasi: gunakan yang terpanjang antara legal/customer, shelf life + 1 tahun, dan minimum internal.

## 13. Quality dan food safety objectives

| Objective | Target | Owner | Frequency |
|---|---:|---|---|
| CCP compliance | 100% | FSTL/Production | Shift/month |
| OPRP compliance | ≥99.5% | Process owner | Shift/month |
| Food safety incident / recall | 0; readiness 100% | QA/Recall Team | Continuous |
| Complaint closure ≤14 days | ≥90% | Customer Quality | Monthly |
| Right-first-time | ≥98% | Production | Monthly |
| Supplier conformity | ≥98% | Supplier Quality | Monthly |
| Pre-op pass | 100% | Sanitation | Daily |
| Calibration on time | 100% | Calibration Coordinator | Monthly |
| Audit/CAPA on-time closure | ≥95% | QA/Owners | Monthly |
| Mandatory training | 100%; effectiveness ≥90% | HR/Owners | Monthly |
| Food loss | Annual reduction against baseline | Operations/EHS | Monthly |
| Culture plan | ≥90% milestone; trend improves | Top Mgmt/HR/QA | Quarterly |

## 14. Annual audit program

Program harus berbasis risiko dan mencakup semua clauses ISO 9001/22000, applicable sector PRP, FSSC additional requirements, Interpretation Articles, dan BoS decisions. Audit semua shift, seasonal product, outsourced process, dan high-risk control dalam cycle. Auditor independen dari pekerjaan yang diaudit dan memiliki bukti kompetensi.

## 15. Implementation gates

| Phase | Deliverable | Exit criterion |
|---|---|---|
| Diagnose | Gap assessment and scope | Major architecture decisions approved |
| Design | Documents, PRP, HACCP, registers | Owners approve controls |
| Implement | Training and records | Minimum evidence period met |
| Verify | Validation, trace, drill, internal audit | Critical controls demonstrated |
| Review | Management review and CAPA | Major gaps closed |
| Certify | Stage 1/2 readiness | Audit criteria current and evidence retrievable |
