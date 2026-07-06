# Food Safety Management System

Food Safety Management System adalah aplikasi siap-kustomisasi dari Nusakarya Digital Solution untuk perusahaan manufaktur makanan. Sistem mengintegrasikan:

- ISO 9001:2015;
- ISO 22000:2018;
- FSSC 22000 Version 6 dan sector PRP yang relevan;
- Codex CXC 1-1969 (GHP dan HACCP);
- GMP, SSOP, PRP, food defense, food fraud, allergen, traceability, dan recall.

> Checklist di aplikasi merupakan parafrasa untuk implementasi. Salinan standar ISO berlisensi, FSSC Scheme/BoS Decision List terkini, regulasi, customer code, dan sector PRP yang applicable tetap menjadi audit criteria definitif.

## Quick start

Prasyarat: Docker Desktop/Engine dengan Compose.

```powershell
Copy-Item .env.example .env
docker compose -f docker-compose.prod.yml up -d --build
```

Buka `http://localhost:8088`.

- Username awal: `admin`
- Password awal: `admin123`

Ganti password, JWT signing key, dan seluruh password database sebelum penggunaan produksi.

Database MySQL tersedia lokal pada port `3307` secara default. Seluruh migration dan seed di `FoodSafetyManagementSystem/FoodSafetyManagementSystem.Infrastructure/Migrations` dijalankan otomatis hanya ketika volume database pertama kali dibuat.

## Struktur

```text
FoodSafetyManagementSystem.Web/  Next.js 16 + TailAdmin + Tailwind
FoodSafetyManagementSystem/
  FoodSafetyManagementSystem.API/            ASP.NET Core Web API + JWT + Swagger
  FoodSafetyManagementSystem.Domain/Qms/        QMS/FSMS entities and contracts
  FoodSafetyManagementSystem.Infrastructure/    EF Core, MySQL mapping, SQL migrations
Documentation/                    system blueprint, forms, audit examples
deploy/nginx/                     same-origin frontend/API gateway
docker-compose.prod.yml           app + API + MySQL deployment
```

## Development

Backend:

```powershell
dotnet run --project FoodSafetyManagementSystem/FoodSafetyManagementSystem.API/FoodSafetyManagementSystem.API.csproj
```

Web frontend:

```powershell
Set-Location FoodSafetyManagementSystem.Web
npm ci
npm run dev
```

Set `NEXT_PUBLIC_API_BASE_URL=http://localhost:5241` when running frontend and API separately. Swagger is available at `http://localhost:5241/swagger` in Development.

## Modules

- Integrated FSMS Suite and connected capability map
- Command Center and departmental KPI
- Document Center Level 1–4 with clause linkage
- HACCP study, hazard analysis, CCP decision tree, OPRP selection
- CCP/OPRP/PRP monitoring
- Sanitation, CIP, pre-operation release, and environmental monitoring
- Allergen matrix, cleaning validation, artwork, and label control
- Laboratory testing, OOS investigation, COA, hold, and product release
- Risk, NCR, CAR, CAPA, complaint, and audit findings
- Supplier assurance and food fraud mitigation
- Traceability, mass balance, recall, and mock recall
- Training/competency matrix and objectives
- Context, interested parties, SWOT, SIPOC, Turtle, RACI, PDCA
- Clause-level ISO 9001, ISO 22000, and FSSC V6 audit checklist

Untuk arsitektur produk, pilihan edisi, dan gate sebelum deployment berbayar, lihat
[Productization Roadmap](Documentation/PRODUCTIZATION_ROADMAP.md).

## Production acceptance gates

Sebelum sertifikasi, perusahaan harus mengganti semua contoh dengan data aktual dan menyelesaikan:

1. scope, legal register, product/process list, dan sector category;
2. onsite-verified flow diagram untuk setiap product family;
3. scientific/site validation setiap CCP/OPRP dan shelf life;
4. food defense threat assessment dan food fraud vulnerability assessment;
5. allergen risk assessment dan cleaning validation;
6. traceability/mock recall serta mass balance aktual;
7. kompetensi personel dan bukti implementasi minimum yang disyaratkan CB;
8. internal audit penuh, management review, dan closure seluruh major gap.

Lihat [System Blueprint](Documentation/SYSTEM_BLUEPRINT.md), [Form Templates](Documentation/LEVEL4_FORM_TEMPLATES.md), dan [Audit Examples](Documentation/AUDIT_AND_CAPA_EXAMPLES.md).
