# Audit, NCR, CAR, dan CAPA Examples

## 1. Penulisan temuan yang defensible

Gunakan struktur `requirement + objective evidence + gap`. Jangan menulis opini atau solusi sebagai requirement.

### Major example

**Criteria:** hazard control plan mensyaratkan monitoring setiap batch dan pengendalian potentially unsafe product saat critical limit gagal.

**Evidence:** pada batch `SCE-260701-B`, chart cooking menunjukkan 81.4°C dibanding limit site 85°C; batch sudah dirilis, tidak ada deviation assessment, hold, atau authorized disposition.

**Statement:** organisasi tidak menunjukkan pengendalian produk yang diproses di bawah critical limit. Kegagalan langsung pada CCP dan release produk menyebabkan breakdown kontrol yang dapat memengaruhi food safety.

**Immediate response:** aktifkan incident/recall risk assessment; hentikan release; trace dan hold lot terkait; informasikan top management; evaluasi regulatory/customer notification.

### Minor example

**Criteria:** program supplier mensyaratkan annual allergen declaration yang current.

**Evidence:** 2 dari sampel 24 approved suppliers memiliki declaration kedaluwarsa 34 dan 51 hari; incoming material masih memiliki COA dan tidak ada perubahan formula yang dilaporkan.

**Statement:** pemeliharaan informasi allergen supplier tidak konsisten dengan program yang ditetapkan.

### OFI example

Trend pest saat ini direview per device. Organisasi dapat mempertimbangkan heat map per zone dan korelasi dengan weather/door activity agar emerging trend lebih dini terlihat. OFI bukan nonconformity dan tidak boleh dipaksakan sebagai requirement.

## 2. NCR contoh terisi

| Field | Isi |
|---|---|
| Number | NCR-2026-001 |
| Source | CCP verification / metal detector |
| Date/time | 04-Jul-2026 14:00 |
| Product/lot | Chili Sauce / SCE-260704-A |
| Requirement | SS 2.5 mm test piece harus terdeteksi dan ditolak |
| Evidence/NC | End-shift challenge terdeteksi tetapi reject flap gagal mengalihkan pack |
| Quantity affected | 840 carton sejak last satisfactory check |
| Immediate correction | Stop line; lock reject bin; clean flap; successful re-challenge |
| Product control | HOLD; 100% re-screen after repair |
| Authority | QC Supervisor hold; QA Manager disposition |

## 3. CAR / root cause

Problem statement: automatic reject gagal satu kali pada end-shift check.

5 Why:

1. pack tidak masuk reject bin — flap tidak bergerak penuh;
2. flap terhalang — serpihan karton berada pada pivot;
3. debris mencapai pivot — guard terbuka di sisi case erector;
4. guard tidak dipersyaratkan — hygienic/foreign material design review tidak mencakup interface;
5. change commissioning checklist fokus pada detector sensitivity, belum pada fail-safe reject path.

Root cause system: commissioning/change-control checklist tidak mewajibkan risk assessment seluruh reject path dan interface equipment.

## 4. CAPA contoh terisi

| Element | Action |
|---|---|
| Containment | Hold dan re-screen 840 carton; verify reject function |
| Correction | Clean pivot dan pasang temporary cover |
| Corrective action 1 | Pasang permanent hygienic guard pada seluruh line sejenis |
| Corrective action 2 | Revisi equipment commissioning checklist mencakup detector, reject, bin lock/full alarm, conveyor stop/fail-safe |
| Corrective action 3 | Training Engineering, QC, dan project team |
| Systemic extent | Review 7 detector/X-ray systems; 2 perlu guard |
| Owner / due | Engineering Manager / 18-Jul-2026 |
| Effectiveness | 30 hari, seluruh start/hourly/end challenge pass; zero debris at pivot; QA observation 3 shift |
| Closure authority | QA Manager setelah evidence dan effectiveness accepted |

Correction mengatasi kejadian; corrective action menghilangkan penyebab agar tidak berulang. “Retraining” sendiri tidak cukup jika penyebab sistem bukan knowledge/skill.

## 5. Preventive action / risk treatment

ISO 9001:2015 tidak memiliki klausul preventive action terpisah; konsepnya ditangani melalui risk-based thinking. Organisasi tetap boleh memakai nama prosedur tersebut, selama action berasal dari risk/opportunity dan tidak membingungkan dengan correction/CAPA.

## 6. Management review minutes — agenda minimum

- status action review sebelumnya;
- perubahan context, interested parties, climate relevance, legal/customer/Scheme requirements;
- QMS/FSMS performance dan objective;
- monitoring/measurement, verification, PRP, CCP/OPRP, environmental monitoring;
- customer satisfaction, complaint, incident, withdrawal/recall, emergency;
- supplier/external provider performance;
- audit dan nonconformity/CAPA;
- adequacy of resources, competency, infrastructure, lab, maintenance/calibration;
- risk/opportunity, food defense/fraud, allergen, culture, food loss/waste;
- opportunities for improvement dan kebutuhan perubahan/update FSMS.

Output wajib memiliki decision, owner, due date, resource, dan follow-up status.
