param(
    [string]$BaseUrl = "http://localhost:5241",
    [string]$Username = "admin",
    [Parameter(Mandatory = $true)]
    [string]$Password
)

$ErrorActionPreference = "Stop"
$base = $BaseUrl.TrimEnd("/")
$today = Get-Date

function Due-Date([int]$days) {
    return $today.AddDays($days).ToString("yyyy-MM-ddTHH:mm:ss")
}

function Demo-Metadata([hashtable]$value) {
    return $value | ConvertTo-Json -Compress -Depth 8
}

$loginBody = @{
    username = $Username
    password = $Password
} | ConvertTo-Json

$login = Invoke-RestMethod `
    -Uri "$base/api/auth/login" `
    -Method Post `
    -ContentType "application/json" `
    -Body $loginBody

$token = $login.data.access_token
if ([string]::IsNullOrWhiteSpace($token)) {
    throw "Login berhasil tetapi access token tidak ditemukan."
}

$headers = @{ Authorization = "Bearer $token" }

$registers = @(
    @{
        category = "RISK"; referenceNumber = "RSK-DEMO-002"; title = "Cold-chain excursion saat distribusi"
        description = "Risiko suhu produk chilled melebihi 5 C ketika antre bongkar di distributor."
        department = "Logistics"; owner = "Logistics Manager"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 3; severity = 4; rootCause = "Belum ada geofence alert dan escalation matrix."
        correction = "Tahan lot terdampak dan review temperature logger."
        correctiveAction = "Aktifkan geofence, alert 15 menit, dan qualification ulang transporter."
        verification = "Tiga bulan pengiriman tanpa excursion tidak terkendali."; dueDate = Due-Date 18
        metadataJson = Demo-Metadata @{ process = "Distribution"; residualTarget = 4; trend = "improving" }
    },
    @{
        category = "RISK"; referenceNumber = "RSK-DEMO-003"; title = "Kontinuitas pasokan chili puree"
        description = "Ketergantungan pada satu pemasok meningkatkan risiko shortage dan pembelian darurat."
        department = "Procurement"; owner = "Procurement Manager"; status = "OPEN"; priority = "MEDIUM"
        likelihood = 3; severity = 3; rootCause = "Alternative supplier belum selesai trial."
        correction = "Naikkan safety stock bahan kritis menjadi enam minggu."
        correctiveAction = "Qualify supplier kedua dan lakukan comparative product trial."
        verification = "Supplier kedua approved dan dua batch trial memenuhi spesifikasi."; dueDate = Due-Date 35
        metadataJson = Demo-Metadata @{ material = "Chili puree"; supplyRisk = "single-source" }
    },
    @{
        category = "NCR"; referenceNumber = "NCR-DEMO-002"; title = "Kode kedaluwarsa buram pada 18 pouch"
        description = "Patrol QC menemukan print lot dan expiry tidak terbaca jelas pada line packing."
        department = "Packaging"; owner = "Packaging Supervisor"; status = "VERIFICATION"; priority = "HIGH"
        likelihood = 2; severity = 4; rootCause = "Printhead kotor dan inspeksi first-off tidak mencakup rub test."
        correction = "Stop line, tahan sejak last-good check, bersihkan printer, dan inspeksi 100 persen."
        correctiveAction = "Tambah rub test pada startup/changeover dan PM mingguan printhead."
        verification = "Review 20 batch berturut-turut tanpa pengulangan."; dueDate = Due-Date 7
        metadataJson = Demo-Metadata @{ batch = "SCE-260705-B"; heldPouches = 1260 }
    },
    @{
        category = "CAR"; referenceNumber = "CAR-DEMO-002"; title = "Perkuat verifikasi foreign-material control"
        description = "CAR diterbitkan setelah tren reject X-ray meningkat pada produk dengan rempah kering."
        department = "Quality Control"; owner = "QC Manager"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 3; severity = 4; rootCause = "Incoming sieve verification supplier tidak konsisten."
        correction = "Perketat incoming inspection dan tahan lot supplier terkait."
        correctiveAction = "Revisi specification, supplier CAPA, dan verification challenge X-ray."
        verification = "Reject rate kembali di bawah baseline selama delapan minggu."; dueDate = Due-Date 21
        metadataJson = Demo-Metadata @{ source = "trend-analysis"; detector = "XR-01" }
    },
    @{
        category = "CAPA"; referenceNumber = "CAPA-DEMO-002"; title = "Eliminasi temuan berulang pre-op filler"
        description = "ATP fail pada area gasket terjadi dua kali dalam satu bulan."
        department = "Sanitation"; owner = "Sanitation Manager"; status = "IN_PROGRESS"; priority = "CRITICAL"
        likelihood = 4; severity = 4; rootCause = "Dismantling point belum masuk visual SSOP dan waktu cleaning terlalu pendek."
        correction = "Reclean, swab ulang, dan tahan release line."
        correctiveAction = "Revalidasi siklus, revisi SSOP bergambar, serta qualification ulang operator."
        verification = "Tiga puluh hasil ATP dan lima hasil mikro berturut-turut lulus."; dueDate = Due-Date 14
        metadataJson = Demo-Metadata @{ method = "5-Why"; effectivenessTarget = 100 }
    },
    @{
        category = "AUDIT_FINDING"; referenceNumber = "AUD-DEMO-002"; title = "Minor - bukti review emergency contact belum lengkap"
        description = "Dua nomor kontak customer malam hari belum diverifikasi pada review triwulanan."
        department = "Recall Team"; owner = "Recall Coordinator"; status = "OPEN"; priority = "MEDIUM"
        likelihood = 2; severity = 4; rootCause = "Checklist review tidak meminta bukti callback."
        correction = "Lakukan callback dan perbarui daftar kontak."
        correctiveAction = "Tambahkan evidence callback dan escalation pada checklist triwulanan."
        verification = "Sampling seluruh kontak kritis pada audit follow-up."; dueDate = Due-Date 10
        metadataJson = Demo-Metadata @{ standard = "ISO 22000:2018"; clause = "8.4" }
    },
    @{
        category = "SUPPLIER"; referenceNumber = "SUP-DEMO-021"; title = "PT Rempah Nusantara"
        description = "Approved supplier chili powder; audit 94, COA conformity 99.7 persen, OTIF 96 persen."
        department = "Procurement"; owner = "Supplier Quality Manager"; status = "APPROVED"; priority = "LOW"
        likelihood = 1; severity = 3; rootCause = ""; correction = ""
        correctiveAction = "Pertahankan quarterly scorecard dan annual authenticity review."
        verification = "Review Q2 disetujui Supplier Quality."; dueDate = Due-Date 120
        metadataJson = Demo-Metadata @{ riskTier = "A"; auditScore = 94; coa = 99.7; otif = 96 }
    },
    @{
        category = "SUPPLIER"; referenceNumber = "SUP-DEMO-022"; title = "CV Flexible Packaging"
        description = "Conditional approval karena migration test terbaru masih menunggu laporan laboratorium eksternal."
        department = "Procurement"; owner = "Packaging Quality Engineer"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 2; severity = 4; rootCause = "Laporan migration test renewal terlambat."
        correction = "Batasi PO dan lakukan incoming verification setiap lot."
        correctiveAction = "Supplier mengirim laporan ISO 17025 dan memperbaiki expiry reminder."
        verification = "QA review laporan sebelum full approval."; dueDate = Due-Date 12
        metadataJson = Demo-Metadata @{ riskTier = "B"; approval = "CONDITIONAL"; documentExpiry = "migration-test" }
    },
    @{
        category = "SUPPLIER"; referenceNumber = "SUP-DEMO-023"; title = "PT Dairy Ingredients Asia"
        description = "Supplier milk powder dengan allergen declaration, food fraud assessment, dan COA capability lengkap."
        department = "Procurement"; owner = "Supplier Quality Manager"; status = "APPROVED"; priority = "MEDIUM"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""
        correctiveAction = "Audit dua tahunan dan identity test berbasis risiko."
        verification = "Dokumen legal, halal, allergen, dan specification current."; dueDate = Due-Date 180
        metadataJson = Demo-Metadata @{ riskTier = "A"; allergen = "MILK"; authenticityRisk = "medium" }
    },
    @{
        category = "COMPLAINT"; referenceNumber = "COM-DEMO-014"; title = "Pouch menggembung - batch SCE-260701-A"
        description = "Customer melaporkan dua pouch menggembung dari satu karton."
        department = "Quality Assurance"; owner = "Customer Quality Manager"; status = "IN_PROGRESS"; priority = "CRITICAL"
        likelihood = 2; severity = 5; rootCause = "Investigasi thermal record, seal, dan retain sample berlangsung."
        correction = "Tahan stok terkait dan minta sampel serta distribution detail."
        correctiveAction = "Ditentukan setelah hasil mikro dan package integrity."
        verification = "QA disposition dan komunikasi customer terdokumentasi."; dueDate = Due-Date 5
        metadataJson = Demo-Metadata @{ batch = "SCE-260701-A"; complaintType = "swelling"; samples = 2 }
    },
    @{
        category = "COMPLAINT"; referenceNumber = "COM-DEMO-015"; title = "Net content di bawah label claim"
        description = "Satu botol ditemukan 8 gram di bawah declared net content."
        department = "Quality Assurance"; owner = "Customer Quality Manager"; status = "VERIFICATION"; priority = "MEDIUM"
        likelihood = 2; severity = 2; rootCause = "Filling nozzle drift mendekati batas bawah."
        correction = "Verifikasi retain, checkweigher data, dan stok."
        correctiveAction = "Centering target filler dan tambah reaction limit."
        verification = "Capability Cpk minimal 1.33 selama tiga produksi."; dueDate = Due-Date 9
        metadataJson = Demo-Metadata @{ sku = "SCE-500"; type = "net-content"; cpkTarget = 1.33 }
    },
    @{
        category = "TRACEABILITY"; referenceNumber = "TRC-DEMO-008"; title = "Cream sauce CRM-260704-B"
        description = "Supplier-to-customer trace selesai 52 menit; mass balance 99.7 persen."
        department = "Quality Assurance"; owner = "Traceability Coordinator"; status = "PASS"; priority = "HIGH"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""
        correctiveAction = "Follow-up selisih 0.3 persen pada sample retention."
        verification = "QA Manager approved."; dueDate = Due-Date 30
        metadataJson = Demo-Metadata @{ batch = "CRM-260704-B"; elapsedMinutes = 52; massBalance = 99.7 }
    },
    @{
        category = "TRACEABILITY"; referenceNumber = "TRC-DEMO-009"; title = "Chili powder lot RM-CP-0703"
        description = "Backward trace menghubungkan supplier lot ke empat finished-product batch."
        department = "Warehouse"; owner = "Traceability Coordinator"; status = "PASS"; priority = "MEDIUM"
        likelihood = 1; severity = 4; rootCause = ""; correction = ""
        correctiveAction = "Digitalisasi satu transfer WIP yang masih manual."
        verification = "Seluruh customer dan quantity berhasil direkonsiliasi."; dueDate = Due-Date 45
        metadataJson = Demo-Metadata @{ rawLot = "RM-CP-0703"; finishedBatches = 4; massBalance = 99.9 }
    },
    @{
        category = "RECALL"; referenceNumber = "MRC-DEMO-002"; title = "Mock recall - undeclared milk"
        description = "Simulasi salah label cream sauce; tim aktif 18 menit dan trace selesai 68 menit."
        department = "Recall Team"; owner = "Recall Coordinator"; status = "CLOSED"; priority = "CRITICAL"
        likelihood = 1; severity = 5; rootCause = "Satu kontak distributor malam hari tidak current."
        correction = "Kontak diperbarui selama drill."
        correctiveAction = "Callback test triwulanan untuk seluruh kontak kritis."
        verification = "Recovery 99.8 persen dan effectiveness check 100 persen."; dueDate = Due-Date -5
        metadataJson = Demo-Metadata @{ scenario = "undeclared-milk"; traceMinutes = 68; recovery = 99.8 }
    },
    @{
        category = "RECALL"; referenceNumber = "MRC-DEMO-003"; title = "Mock withdrawal - foreign material"
        description = "Simulasi withdrawal satu lot akibat detector failure pada shift malam."
        department = "Recall Team"; owner = "Recall Coordinator"; status = "VERIFICATION"; priority = "HIGH"
        likelihood = 1; severity = 4; rootCause = "Satu warehouse eksternal terlambat mengirim stock confirmation."
        correction = "Escalation ke warehouse manager."
        correctiveAction = "Tambah response SLA dan alternate contact."
        verification = "Repeat communication drill bulan depan."; dueDate = Due-Date 20
        metadataJson = Demo-Metadata @{ scenario = "metal-detector"; traceMinutes = 84; responseTarget = 120 }
    },
    @{
        category = "TRAINING"; referenceNumber = "TRN-DEMO-011"; title = "CCP cooking operator qualification"
        description = "Delapan operator menyelesaikan teori, praktik, deviation drill, dan observasi tiga batch."
        department = "Production"; owner = "Training Coordinator"; status = "CLOSED"; priority = "CRITICAL"
        likelihood = 0; severity = 0; rootCause = ""; correction = ""; correctiveAction = ""
        verification = "8 dari 8 operator qualified; rata-rata assessment 94 persen."; dueDate = Due-Date 330
        metadataJson = Demo-Metadata @{ participants = 8; qualified = 8; score = 94 }
    },
    @{
        category = "TRAINING"; referenceNumber = "TRN-DEMO-012"; title = "Internal auditor ISO 22000"
        description = "Pelatihan audit technique, sampling, evidence, report writing, dan witnessed audit."
        department = "Quality Assurance"; owner = "Lead Auditor"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 0; severity = 0; rootCause = ""; correction = ""
        correctiveAction = "Dua peserta menunggu witnessed audit."
        verification = "Authorization setelah satisfactory witnessed audit."; dueDate = Due-Date 16
        metadataJson = Demo-Metadata @{ participants = 6; authorized = 4; pending = 2 }
    },
    @{
        category = "OBJECTIVE"; referenceNumber = "OBJ-DEMO-OPS-002"; title = "Pre-op release compliance 100 persen"
        description = "Seluruh line harus memiliki release QA sebelum production start."
        department = "Sanitation"; owner = "Sanitation Manager"; status = "ON_TRACK"; priority = "CRITICAL"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""
        correctiveAction = "Review miss dan late release pada daily operation meeting."
        verification = "YTD 100 persen; target 100 persen."; dueDate = Due-Date 175
        metadataJson = Demo-Metadata @{ target = 100; actual = 100; unit = "percent"; frequency = "daily" }
    },
    @{
        category = "OBJECTIVE"; referenceNumber = "OBJ-DEMO-SUP-003"; title = "Supplier conformity minimal 98 persen"
        description = "Mengukur accepted lots tanpa deviation terhadap total incoming lots."
        department = "Procurement"; owner = "Supplier Quality Manager"; status = "AT_RISK"; priority = "MEDIUM"
        likelihood = 2; severity = 3; rootCause = "Dua packaging supplier mengalami repeat dimensional issue."
        correction = "Terapkan tightened inspection."
        correctiveAction = "Supplier improvement plan dan weekly scorecard."
        verification = "Current 97.2 persen; recovery target dalam enam minggu."; dueDate = Due-Date 40
        metadataJson = Demo-Metadata @{ target = 98; actual = 97.2; unit = "percent"; trend = "recovering" }
    },
    @{
        category = "SANITATION"; referenceNumber = "SAN-DEMO-042"; title = "Pre-op release mixing line 1"
        description = "Visual, ATP, chemical-residue, dan assembly check selesai sebelum startup."
        department = "Sanitation"; owner = "Sanitation Leader"; status = "APPROVED"; priority = "HIGH"
        likelihood = 1; severity = 4; rootCause = ""; correction = ""; correctiveAction = ""
        verification = "Visual pass; ATP 18 RLU terhadap limit 100 RLU."; dueDate = Due-Date 1
        metadataJson = Demo-Metadata @{ area = "Mixing Line 1"; program = "PRE_OP"; atp = 18; limit = 100 }
    },
    @{
        category = "SANITATION"; referenceNumber = "CIP-DEMO-043"; title = "CIP circuit filler A"
        description = "Siklus caustic, rinse, acid, final rinse, dan sanitization mencapai parameter tervalidasi."
        department = "Sanitation"; owner = "CIP Operator"; status = "CLOSED"; priority = "HIGH"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""; correctiveAction = ""
        verification = "Time, temperature, concentration, conductivity, dan flow pass."; dueDate = Due-Date 1
        metadataJson = Demo-Metadata @{ circuit = "Filler-A"; temperature = 72; concentration = 1.8; result = "PASS" }
    },
    @{
        category = "SANITATION"; referenceNumber = "EMP-DEMO-044"; title = "Zone 3 drain trend alert"
        description = "Tiga hasil indicator meningkat memicu vector sampling dan intensified cleaning."
        department = "Quality Assurance"; owner = "Microbiology Manager"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 3; severity = 4; rootCause = "Moisture accumulation pada drain cover."
        correction = "Deep clean, sanitize, dan delapan vector swab."
        correctiveAction = "Perbaiki drain cover serta tingkatkan frekuensi sampling sementara."
        verification = "Tiga sampling round berturut-turut satisfactory."; dueDate = Due-Date 8
        metadataJson = Demo-Metadata @{ zone = 3; area = "Packing 1"; vectorSwabs = 8; trend = "alert" }
    },
    @{
        category = "ALLERGEN"; referenceNumber = "ALG-DEMO-015"; title = "Milk to non-milk changeover - line 1"
        description = "Line clearance, validated cleaning, allergen swab, artwork, dan barcode challenge."
        department = "Quality Assurance"; owner = "Allergen Coordinator"; status = "APPROVED"; priority = "CRITICAL"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""
        correctiveAction = "Pertahankan worst-case cleaning validation."
        verification = "Swab negatif; barcode pass; reconciliation 100 persen."; dueDate = Due-Date 1
        metadataJson = Demo-Metadata @{ from = "MILK"; to = "NON_MILK"; line = "Line 1"; swab = "NEGATIVE" }
    },
    @{
        category = "ALLERGEN"; referenceNumber = "LBL-DEMO-016"; title = "First-off label cream sauce 500 g"
        description = "Artwork revision, allergen declaration, legal text, lot, expiry, dan barcode diverifikasi."
        department = "Packaging"; owner = "Line QC"; status = "CLOSED"; priority = "CRITICAL"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""; correctiveAction = ""
        verification = "Independent check pass dan label sample disimpan."; dueDate = Due-Date 1
        metadataJson = Demo-Metadata @{ sku = "CRM-500"; artworkRevision = "07"; allergen = "MILK"; barcode = "PASS" }
    },
    @{
        category = "ALLERGEN"; referenceNumber = "ALG-DEMO-017"; title = "Annual allergen matrix review"
        description = "Review seluruh raw material, rework, product, line, cleaning method, dan label claim."
        department = "Quality Assurance"; owner = "Allergen Coordinator"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 2; severity = 5; rootCause = "Dua specification supplier sedang renewal."
        correction = "Conditional control sampai declaration current."
        correctiveAction = "Automated expiry reminder dan PO blocking."
        verification = "Seluruh declaration approved sebelum close."; dueDate = Due-Date 22
        metadataJson = Demo-Metadata @{ materials = 146; products = 38; pendingDeclarations = 2 }
    },
    @{
        category = "LAB_RELEASE"; referenceNumber = "REL-DEMO-189"; title = "Release batch SCE-260705-A"
        description = "Review pH, viscosity, microbiology, net content, seal integrity, dan CCP records."
        department = "Laboratory"; owner = "Authorized Releaser"; status = "APPROVED"; priority = "HIGH"
        likelihood = 1; severity = 4; rootCause = ""; correction = ""; correctiveAction = ""
        verification = "Delapan dari delapan acceptance criteria pass."; dueDate = Due-Date 1
        metadataJson = Demo-Metadata @{ batch = "SCE-260705-A"; disposition = "RELEASED"; coa = "COA-DEMO-189" }
    },
    @{
        category = "LAB_RELEASE"; referenceNumber = "OOS-DEMO-007"; title = "Viscosity cream sauce di atas spesifikasi"
        description = "Initial result 4850 cP terhadap upper limit 4500 cP; batch tetap hold."
        department = "Laboratory"; owner = "Laboratory Manager"; status = "IN_PROGRESS"; priority = "HIGH"
        likelihood = 3; severity = 3; rootCause = "Phase I laboratory investigation berlangsung."
        correction = "Electronic hold batch dan preserve sample serta raw data."
        correctiveAction = "Review analyst, instrument, sample, method, dan manufacturing causes."
        verification = "Independent QA review sebelum disposition."; dueDate = Due-Date 4
        metadataJson = Demo-Metadata @{ batch = "CRM-260705-C"; result = 4850; upperLimit = 4500; unit = "cP" }
    },
    @{
        category = "LAB_RELEASE"; referenceNumber = "LAB-DEMO-008"; title = "Monthly water microbiology verification"
        description = "Seluruh potable water point dan point-of-use selesai diuji sesuai sampling plan."
        department = "Laboratory"; owner = "Microbiology Analyst"; status = "CLOSED"; priority = "HIGH"
        likelihood = 1; severity = 5; rootCause = ""; correction = ""; correctiveAction = ""
        verification = "12 dari 12 titik memenuhi specification."; dueDate = Due-Date 28
        metadataJson = Demo-Metadata @{ program = "WATER"; sampled = 12; passed = 12; result = "PASS" }
    }
)

$createdRegisters = 0
$skippedRegisters = 0
$registers | Group-Object -Property { $_.category } | ForEach-Object {
    $category = $_.Name
    if ([string]::IsNullOrWhiteSpace($category)) {
        throw "Kategori demo tidak boleh kosong."
    }
    $existingResponse = Invoke-RestMethod -Uri "$base/api/qms/register/$category" -Headers $headers
    $existingReferences = @($existingResponse.data | ForEach-Object { $_.referenceNumber })

    foreach ($item in $_.Group) {
        if ($existingReferences -contains $item.referenceNumber) {
            $skippedRegisters++
            continue
        }

        $payload = @{
            id = 0
            category = $item.category
            referenceNumber = $item.referenceNumber
            title = $item.title
            description = $item.description
            department = $item.department
            owner = $item.owner
            status = $item.status
            priority = $item.priority
            likelihood = $item.likelihood
            severity = $item.severity
            riskScore = 0
            rootCause = $item.rootCause
            correction = $item.correction
            correctiveAction = $item.correctiveAction
            verification = $item.verification
            metadataJson = $item.metadataJson
            dueDate = $item.dueDate
        } | ConvertTo-Json -Depth 8

        Invoke-RestMethod `
            -Uri "$base/api/qms/register" `
            -Method Post `
            -Headers $headers `
            -ContentType "application/json" `
            -Body $payload | Out-Null
        $createdRegisters++
    }
}

$monitoringRows = @(
    @{
        formCode = "FR-CCP-001"; controlPoint = "CCP-01 Cooking"; product = "Chili Sauce"; batchNumber = "SCE-DEMO-705-A"
        parameter = "Temperature / holding"; specification = ">=85 C / >=5 min"; actualValue = "87.4 C / 6 min"
        result = "PASS"; checkedBy = "Budi Operator"; verifiedBy = "Sari QC"; deviationAction = ""; monitoredAt = $today.AddHours(-7).ToString("o")
    },
    @{
        formCode = "FR-OPRP-001"; controlPoint = "OPRP-01 Allergen Clearance"; product = "Chili Sauce"; batchNumber = "SCE-DEMO-705-A"
        parameter = "Visual / allergen swab"; specification = "Clean / negative"; actualValue = "Clean / negative"
        result = "PASS"; checkedBy = "Andi Leader"; verifiedBy = "Rina QA"; deviationAction = ""; monitoredAt = $today.AddHours(-6).ToString("o")
    },
    @{
        formCode = "FR-MD-001"; controlPoint = "CCP-02 Metal Detector"; product = "Chili Sauce"; batchNumber = "SCE-DEMO-705-A"
        parameter = "Fe / NFe / SS challenge"; specification = "1.5 / 2.0 / 2.5 mm rejected"; actualValue = "All rejected"
        result = "PASS"; checkedBy = "Sari QC"; verifiedBy = "Rina QA"; deviationAction = ""; monitoredAt = $today.AddHours(-5).ToString("o")
    },
    @{
        formCode = "FR-CCP-001"; controlPoint = "CCP-01 Cooking"; product = "Cream Sauce"; batchNumber = "CRM-DEMO-705-B"
        parameter = "Temperature / holding"; specification = ">=85 C / >=5 min"; actualValue = "83.1 C / 4 min"
        result = "FAIL"; checkedBy = "Doni Operator"; verifiedBy = "Sari QC"
        deviationAction = "Stop process; hold batch; continue heating under approved instruction; restart holding-time measurement."
        monitoredAt = $today.AddHours(-4).ToString("o")
    },
    @{
        formCode = "FR-CCP-001"; controlPoint = "CCP-01 Cooking"; product = "Cream Sauce"; batchNumber = "CRM-DEMO-705-B"
        parameter = "Temperature / holding"; specification = ">=85 C / >=5 min"; actualValue = "86.2 C / 6 min"
        result = "PASS"; checkedBy = "Doni Operator"; verifiedBy = "Sari QC"; deviationAction = ""; monitoredAt = $today.AddHours(-3.5).ToString("o")
    },
    @{
        formCode = "FR-LBL-001"; controlPoint = "OPRP-02 Label Verification"; product = "Cream Sauce"; batchNumber = "CRM-DEMO-705-B"
        parameter = "Artwork / barcode / allergen"; specification = "Approved rev 07 / pass / milk declared"; actualValue = "Rev 07 / pass / milk declared"
        result = "PASS"; checkedBy = "Line QC"; verifiedBy = "QA Supervisor"; deviationAction = ""; monitoredAt = $today.AddHours(-3).ToString("o")
    },
    @{
        formCode = "FR-TMP-001"; controlPoint = "PRP-03 Cold Storage"; product = "Frozen Filling"; batchNumber = "FRZ-DEMO-705-C"
        parameter = "Room temperature"; specification = "<=-18 C"; actualValue = "-19.2 C"
        result = "PASS"; checkedBy = "Dedi Warehouse"; verifiedBy = "Warehouse Supervisor"; deviationAction = ""; monitoredAt = $today.AddHours(-2).ToString("o")
    },
    @{
        formCode = "FR-PREOP-001"; controlPoint = "PRP-04 Pre-op Filler"; product = "Line release"; batchNumber = "PREOP-DEMO-705-D"
        parameter = "Visual / ATP"; specification = "Pass / <100 RLU"; actualValue = "Pass / 18 RLU"
        result = "PASS"; checkedBy = "Sanitation Leader"; verifiedBy = "Rina QA"; deviationAction = ""; monitoredAt = $today.AddHours(-1).ToString("o")
    }
)

$existingMonitoringResponse = Invoke-RestMethod -Uri "$base/api/qms/monitoring" -Headers $headers
$existingMonitoringKeys = @(
    $existingMonitoringResponse.data |
        ForEach-Object { "$($_.formCode)|$($_.controlPoint)|$($_.batchNumber)|$($_.actualValue)" }
)

$createdMonitoring = 0
$skippedMonitoring = 0
foreach ($row in $monitoringRows) {
    $key = "$($row.formCode)|$($row.controlPoint)|$($row.batchNumber)|$($row.actualValue)"
    if ($existingMonitoringKeys -contains $key) {
        $skippedMonitoring++
        continue
    }

    $payload = @{
        id = 0
        formCode = $row.formCode
        controlPoint = $row.controlPoint
        product = $row.product
        batchNumber = $row.batchNumber
        parameter = $row.parameter
        specification = $row.specification
        actualValue = $row.actualValue
        result = $row.result
        checkedBy = $row.checkedBy
        verifiedBy = $row.verifiedBy
        deviationAction = $row.deviationAction
        monitoredAt = $row.monitoredAt
    } | ConvertTo-Json

    Invoke-RestMethod `
        -Uri "$base/api/qms/monitoring" `
        -Method Post `
        -Headers $headers `
        -ContentType "application/json" `
        -Body $payload | Out-Null
    $createdMonitoring++
}

[pscustomobject]@{
    RegisterCreated = $createdRegisters
    RegisterSkipped = $skippedRegisters
    MonitoringCreated = $createdMonitoring
    MonitoringSkipped = $skippedMonitoring
    BaseUrl = $base
}
