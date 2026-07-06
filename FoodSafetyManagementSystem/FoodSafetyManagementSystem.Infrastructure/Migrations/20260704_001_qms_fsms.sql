-- Integrated QMS/FSMS schema for ISO 9001:2015, ISO 22000:2018 and FSSC 22000 V6.
-- Safe to run repeatedly on MySQL 8.

CREATE TABLE IF NOT EXISTS qms_documents (
    id INT AUTO_INCREMENT PRIMARY KEY,
    document_number VARCHAR(80) NOT NULL,
    title VARCHAR(250) NOT NULL,
    level INT NOT NULL,
    category VARCHAR(80) NOT NULL,
    revision VARCHAR(20) NOT NULL DEFAULT '00',
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
    department VARCHAR(120) NOT NULL,
    owner VARCHAR(150) NOT NULL,
    approver VARCHAR(150) NOT NULL,
    purpose LONGTEXT NOT NULL,
    scope LONGTEXT NOT NULL,
    responsibilities LONGTEXT NOT NULL,
    procedure_text LONGTEXT NOT NULL,
    forms TEXT NOT NULL,
    retained_records TEXT NOT NULL,
    kpi TEXT NOT NULL,
    risks TEXT NOT NULL,
    related_clauses TEXT NOT NULL,
    related_documents TEXT NOT NULL,
    effective_date DATETIME NULL,
    review_date DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_qms_documents_number (document_number),
    KEY ix_qms_documents_level_status (level, status)
);

CREATE TABLE IF NOT EXISTS qms_register_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(60) NOT NULL,
    reference_number VARCHAR(80) NOT NULL,
    title VARCHAR(250) NOT NULL,
    description LONGTEXT NOT NULL,
    department VARCHAR(120) NOT NULL,
    owner VARCHAR(150) NOT NULL,
    status VARCHAR(40) NOT NULL DEFAULT 'OPEN',
    priority VARCHAR(40) NOT NULL DEFAULT 'MEDIUM',
    likelihood INT NOT NULL DEFAULT 0,
    severity INT NOT NULL DEFAULT 0,
    risk_score INT NOT NULL DEFAULT 0,
    root_cause TEXT NOT NULL,
    correction TEXT NOT NULL,
    corrective_action TEXT NOT NULL,
    verification TEXT NOT NULL,
    metadata_json JSON NOT NULL,
    due_date DATETIME NULL,
    closed_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_qms_register_reference (reference_number),
    KEY ix_qms_register_category_status (category, status),
    KEY ix_qms_register_due_date (due_date)
);

CREATE TABLE IF NOT EXISTS qms_checklist_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    standard_name VARCHAR(80) NOT NULL,
    clause VARCHAR(40) NOT NULL,
    topic VARCHAR(250) NOT NULL,
    audit_question TEXT NOT NULL,
    expected_evidence TEXT NOT NULL,
    result VARCHAR(30) NOT NULL DEFAULT 'NOT_AUDITED',
    auditor_note TEXT NOT NULL,
    sort_order INT NOT NULL,
    KEY ix_qms_checklist_standard_clause (standard_name, clause)
);

CREATE TABLE IF NOT EXISTS qms_hazard_analysis (
    id INT AUTO_INCREMENT PRIMARY KEY,
    plan_code VARCHAR(80) NOT NULL,
    product_family VARCHAR(120) NOT NULL,
    process_step_no INT NOT NULL,
    process_step VARCHAR(180) NOT NULL,
    hazard_type VARCHAR(30) NOT NULL,
    hazard TEXT NOT NULL,
    cause TEXT NOT NULL,
    existing_controls TEXT NOT NULL,
    likelihood INT NOT NULL,
    severity INT NOT NULL,
    risk_score INT NOT NULL,
    significant VARCHAR(20) NOT NULL,
    control_type VARCHAR(20) NOT NULL,
    decision_tree TEXT NOT NULL,
    critical_limit TEXT NOT NULL,
    monitoring TEXT NOT NULL,
    correction TEXT NOT NULL,
    verification TEXT NOT NULL,
    validation_text TEXT NOT NULL,
    records TEXT NOT NULL,
    KEY ix_qms_hazard_plan_step (plan_code, process_step_no)
);

CREATE TABLE IF NOT EXISTS qms_monitoring_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    form_code VARCHAR(80) NOT NULL,
    control_point VARCHAR(80) NOT NULL,
    product VARCHAR(120) NOT NULL,
    batch_number VARCHAR(100) NOT NULL,
    parameter_name VARCHAR(100) NOT NULL,
    specification VARCHAR(100) NOT NULL,
    actual_value VARCHAR(100) NOT NULL,
    result VARCHAR(20) NOT NULL,
    checked_by VARCHAR(150) NOT NULL,
    verified_by VARCHAR(150) NOT NULL,
    deviation_action TEXT NOT NULL,
    monitored_at DATETIME NOT NULL,
    verified_at DATETIME NULL,
    KEY ix_qms_monitoring_point_time (control_point, monitored_at),
    KEY ix_qms_monitoring_batch (batch_number)
);

-- Every controlled document stores the nine implementation fields requested by the system owner.
INSERT IGNORE INTO qms_documents
(document_number,title,level,category,revision,status,department,owner,approver,purpose,scope,responsibilities,procedure_text,forms,retained_records,kpi,risks,related_clauses,related_documents,effective_date,review_date)
VALUES
('IMS-MAN-001','Integrated Management Manual',1,'MANUAL','00','EFFECTIVE','Management System','QA Manager','President Director','Menetapkan kerangka QMS dan FSMS terpadu serta hubungan prosesnya.','Seluruh aktivitas dan lokasi manufaktur pangan dari penerimaan sampai distribusi.','Top Management menetapkan arah; QA Manager memelihara sistem; seluruh process owner menerapkan kontrol.','Tentukan konteks dan scope; petakan proses; kelola risiko; operasikan PRP dan hazard control plan; ukur kinerja; audit; tinjau; perbaiki.','FR-IMS-001 Context Register; FR-IMS-002 Process Map','Manual disetujui, perubahan, bukti komunikasi; simpan selama berlaku + 3 tahun.','Pencapaian sasaran >=90%; audit closure tepat waktu >=95%.','Perubahan regulasi, lemahnya integrasi proses, sumber daya tidak memadai.','ISO 9001 4-10; ISO 22000 4-10; FSSC V6 Part 2','Seluruh prosedur IMS',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('COR-MAN-001','Company Profile',1,'CORPORATE','00','EFFECTIVE','Corporate','Corporate Secretary','President Director','Mendefinisikan identitas, produk, proses, lokasi, kapasitas, pasar, dan status legal perusahaan.','Entitas, pabrik, produk, proses serta layanan pendukung dalam scope sertifikasi.','Corporate memelihara data; QA memverifikasi scope; Top Management menyetujui.','Perbarui profil saat ada perubahan legal, produk, lokasi, proses, kapasitas atau pasar; lakukan verifikasi tahunan.','FR-COR-001 Company Data Sheet','Izin usaha, layout, daftar produk, scope statement; legal + 5 tahun.','Akurasi profil 100%; review tepat waktu 100%.','Scope salah, izin kedaluwarsa, klaim sertifikasi tidak tepat.','ISO 9001 4.3; ISO 22000 4.3; FSSC 2.5.5','IMS-MAN-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('QMS-MAN-001','Quality Manual',1,'MANUAL','00','EFFECTIVE','Quality Assurance','QA Manager','President Director','Menjelaskan penerapan QMS untuk menghasilkan produk sesuai persyaratan pelanggan dan regulasi.','Desain bila berlaku, pembelian, produksi, QC, penyimpanan, distribusi dan layanan pelanggan.','QA Manager mengendalikan manual; process owner memastikan efektivitas proses.','Kelola konteks, kepemimpinan, perencanaan, support, operasi, evaluasi dan improvement melalui siklus PDCA.','FR-QMS-001 Clause Matrix','Manual dan matriks kesesuaian; selama berlaku + 3 tahun.','Customer complaint <= target; right-first-time >=98%; COPQ turun tahunan.','Spesifikasi tidak jelas, variasi proses, perubahan tidak terkendali.','ISO 9001 4-10','IMS-MAN-001; QMS-SOP series',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('FSMS-MAN-001','Food Safety Manual',1,'MANUAL','00','EFFECTIVE','Food Safety Team','Food Safety Team Leader','President Director','Menjelaskan FSMS, PRP, komunikasi dan hazard control plan untuk menjamin pangan aman.','Seluruh produk, proses, utility, personel dan pihak eksternal dalam rantai pangan yang dikendalikan.','FSTL memimpin tim; PRP owner menjalankan program; QA memverifikasi; Top Management menyediakan sumber daya.','Pelihara PRP; karakterisasi bahan dan produk; validasi flow; analisis bahaya; tetapkan OPRP/CCP; monitor, verifikasi dan update.','FR-HACCP-001 s.d. FR-HACCP-010','HACCP study, monitoring, validation dan verification; umur simpan + 1 tahun, minimum 3 tahun.','CCP compliance 100%; OPRP compliance >=99.5%; food safety incident 0.','Hazard tidak teridentifikasi, limit tidak tervalidasi, respons deviasi lambat.','ISO 22000 4-10; Codex CXC 1-1969; FSSC V6','HACCP-PLAN-001; PRP-SOP series',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('COR-POL-001','Vision, Mission and Integrated Policy',1,'POLICY','00','EFFECTIVE','Top Management','President Director','Board of Directors','Memberikan arah organisasi dan komitmen terhadap mutu, keamanan pangan, kepatuhan, budaya dan perbaikan.','Semua pekerja dan aktivitas dalam scope IMS.','President Director menetapkan; HR dan QA mengomunikasikan; seluruh pekerja memahami kontribusinya.','Tinjau kesesuaian strategi; setujui; komunikasikan; ukur awareness; review minimum tahunan.','FR-TRN-002 Policy Awareness','Kebijakan, bukti sosialisasi dan evaluasi pemahaman; 3 tahun.','Awareness score >=90%; objective achievement >=90%.','Kebijakan generik, tidak dipahami, tidak menjadi dasar sasaran.','ISO 9001 5.2; ISO 22000 5.2; FSSC 2.5.8','IMS-MAN-001; OBJ-REG-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('COR-ORG-001','Organization Chart and Role Profile',1,'ORGANIZATION','00','EFFECTIVE','Human Resources','HR Manager','President Director','Menetapkan struktur, kewenangan, independensi dan jalur eskalasi QMS/FSMS.','Seluruh jabatan dalam scope, termasuk Food Safety Team dan deputi.','HR menjaga struktur; atasan menetapkan kompetensi; QA memastikan peran sistem tercakup.','Tetapkan posisi dan RACI; verifikasi independensi release/audit; setujui; komunikasikan; update saat perubahan.','FR-HR-001 Job Description; FR-HR-002 RACI','Bagan organisasi, uraian jabatan, surat penunjukan; masa kerja + 3 tahun.','Role profile tersedia 100%; posisi kritis dengan deputi 100%.','Konflik kewenangan, tidak ada deputi, keputusan release tidak independen.','ISO 9001 5.3,7.1.2; ISO 22000 5.3,7.1.2','TRN-SOP-001; IMS-MAN-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('IMS-MAP-001','Process Interaction and PDCA Map',1,'PROCESS MAP','00','EFFECTIVE','Management System','QA Manager','President Director','Menunjukkan urutan, interaksi, input-output, owner, KPI, risiko dan PDCA setiap proses.','Proses manajemen, inti, support dan improvement.','QA memelihara peta; process owner memvalidasi interface.','Petakan SIPOC; tentukan interface dan kriteria; tetapkan KPI; evaluasi perubahan; review pada management review.','FR-IMS-003 SIPOC; FR-IMS-004 Turtle','Peta proses dan riwayat review; selama berlaku + 3 tahun.','Interface issue closed >=95%; process KPI achieved >=90%.','Handover terputus, KPI lokal bertentangan, input/output tidak jelas.','ISO 9001 4.4; ISO 22000 4.4','IMS-MAN-001; RSK-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR));

-- Level 2 procedures. Common governance fields are deliberately explicit so each record is deployable and traceable.
INSERT IGNORE INTO qms_documents
(document_number,title,level,category,revision,status,department,owner,approver,purpose,scope,responsibilities,procedure_text,forms,retained_records,kpi,risks,related_clauses,related_documents,effective_date,review_date)
SELECT code,title,2,category,'00','EFFECTIVE',department,owner,'QA Manager',
CONCAT('Menetapkan cara terkendali untuk ',LOWER(title),'.'),
CONCAT('Berlaku pada seluruh aktivitas ',LOWER(title),' di lokasi dan fungsi dalam scope IMS.'),
CONCAT(owner,' sebagai process owner; QA memverifikasi kesesuaian; pelaksana mengisi record secara akurat; approver memastikan sumber daya dan efektivitas.'),
CONCAT('1) Tetapkan input, kriteria dan penanggung jawab. 2) Verifikasi kesiapan sebelum aktivitas. 3) Laksanakan ',LOWER(title),' sesuai spesifikasi dan kontrol risiko. 4) Catat hasil pada formulir terkait. 5) Eskalasi penyimpangan, lakukan koreksi/CAPA. 6) Verifikasi efektivitas dan analisis KPI. 7) Review prosedur minimum tahunan atau saat perubahan.'),
form_code,
CONCAT('Form yang telah diisi, bukti verifikasi, lampiran dan approval elektronik; retensi minimum 3 tahun atau umur simpan produk + 1 tahun, mana yang lebih lama.'),
kpi,
risks,
clauses,
related,
UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)
FROM (
    SELECT 'DCC-SOP-001' code,'Document Control' title,'SYSTEM' category,'Quality Assurance' department,'Document Controller' owner,'FR-DCC-001 Document Change Request; FR-DCC-002 Master List Document' form_code,'Dokumen review tepat waktu 100%; obsolete copy ditemukan 0' kpi,'Dokumen tidak sah digunakan; revisi lama di area kerja; approval tidak lengkap' risks,'ISO 9001 7.5; ISO 22000 7.5' clauses,'REC-SOP-001' related
    UNION ALL SELECT 'REC-SOP-001','Record Control','SYSTEM','Quality Assurance','Document Controller','FR-REC-001 Master List Record; FR-REC-002 Record Disposal','Record dapat ditelusur <=10 menit >=98%; kehilangan record 0','Record tidak terbaca, berubah tanpa jejak, retensi tidak cukup','ISO 9001 7.5; ISO 22000 7.5','DCC-SOP-001'
    UNION ALL SELECT 'AUD-SOP-001','Internal Audit','ASSURANCE','Quality Assurance','Lead Internal Auditor','FR-AUD-001 Audit Program; FR-AUD-002 Checklist; FR-AUD-003 Report','Program terlaksana 100%; laporan terbit <=3 hari','Auditor tidak independen; coverage tidak lengkap; bukti lemah','ISO 9001 9.2; ISO 22000 9.2; FSSC Part 2','CAPA-SOP-001'
    UNION ALL SELECT 'MRM-SOP-001','Management Review','GOVERNANCE','Top Management','QA Manager','FR-MRM-001 Agenda; FR-MRM-002 Minutes; FR-MRM-003 Action Log','Rapat sesuai jadwal 100%; action closure >=95%','Input tidak lengkap; keputusan tanpa owner; action tidak ditutup','ISO 9001 9.3; ISO 22000 9.3','OBJ-SOP-001; AUD-SOP-001'
    UNION ALL SELECT 'CA-SOP-001','Corrective Action','IMPROVEMENT','Quality Assurance','QA Manager','FR-NCR-001 NCR; FR-CAR-001 CAR','Recurrence <2%; closure tepat waktu >=95%','Akar masalah dangkal; koreksi dianggap tindakan korektif','ISO 9001 10.2; ISO 22000 10.1','CAPA-SOP-001'
    UNION ALL SELECT 'PA-SOP-001','Preventive Action','IMPROVEMENT','Management System','Risk Coordinator','FR-RSK-001 Risk Register; FR-PA-001 Action','Risk treatment tepat waktu >=95%','Peluang bahaya terlewat; tindakan tidak proporsional','ISO 9001 6.1; ISO 22000 6.1','RSK-SOP-001'
    UNION ALL SELECT 'CAPA-SOP-001','CAPA Management','IMPROVEMENT','Quality Assurance','CAPA Coordinator','FR-CAPA-001 CAPA; FR-CAPA-002 Effectiveness Review','CAPA overdue <5%; effectiveness pass >=90%','Containment lambat; akar masalah salah; verifikasi bias','ISO 9001 10.2; ISO 22000 10.1','CA-SOP-001; NCR-SOP-001'
    UNION ALL SELECT 'RSK-SOP-001','Risk and Opportunity Management','GOVERNANCE','Management System','Risk Coordinator','FR-RSK-001 Risk Register; FR-RSK-002 Treatment Plan','High risk memiliki treatment 100%; residual risk accepted 100%','Skoring tidak konsisten; owner tidak jelas; emerging risk terlambat','ISO 9001 6.1; ISO 22000 6.1','CHG-SOP-001; HACCP-SOP-001'
    UNION ALL SELECT 'CHG-SOP-001','Change Management','GOVERNANCE','Management System','Change Control Board','FR-CHG-001 Change Request; FR-CHG-002 Verification','Perubahan dinilai sebelum implementasi 100%; post review 100%','Perubahan memengaruhi hazard, label atau validasi tanpa kajian','ISO 9001 6.3,8.5.6; ISO 22000 6.3,8.5,10.3; FSSC 2.5.15','RSK-SOP-001'
    UNION ALL SELECT 'COM-SOP-001','Complaint Handling','CUSTOMER','Quality Assurance','Customer Quality Manager','FR-COM-001 Complaint; FR-COM-002 Trend','Response awal <=1 hari >=95%; closure <=14 hari >=90%','Produk berisiko tidak di-escalate; lot salah; tren terlewat','ISO 9001 8.2.1,9.1.2,10.2; ISO 22000 7.4','REC-SOP-001; CAPA-SOP-001'
    UNION ALL SELECT 'SUP-SOP-001','Supplier Evaluation and Approval','SUPPLY','Procurement','Supplier Quality Manager','FR-SUP-001 Evaluation; FR-SUP-002 Approved Supplier List','Approved supplier compliance 100%; supplier OTIF >=95%','Bahan adulterated; allergen tidak dideklarasi; COA tidak valid','ISO 9001 8.4; ISO 22000 7.1.6; FSSC 2.5.1,2.5.4','FF-SOP-001; PUR-SOP-001'
    UNION ALL SELECT 'PUR-SOP-001','Purchasing Control','SUPPLY','Procurement','Procurement Manager','FR-PUR-001 Purchase Requisition; FR-PUR-002 PO Review','PO dengan spesifikasi benar 100%; emergency purchase <2%','Salah spesifikasi; supplier belum approved; perubahan tidak dikomunikasikan','ISO 9001 8.4; ISO 22000 7.1.6','SUP-SOP-001'
    UNION ALL SELECT 'INC-SOP-001','Incoming Inspection','OPERATIONS','Quality Control','QC Supervisor','FR-INC-001 Incoming Inspection; FR-INC-002 COA Verification','Lot diperiksa 100%; disposition <=24 jam >=95%','Sampling tidak representatif; status hold tidak jelas; COA palsu','ISO 9001 8.4,8.6; ISO 22000 8.2,8.5','SAM-WI-001; LAB-SOP-001'
    UNION ALL SELECT 'PRO-SOP-001','Production Control','OPERATIONS','Production','Production Manager','FR-PRO-001 Batch Manufacturing Record; FR-PRO-002 Process Check','Batch right-first-time >=98%; yield sesuai target >=95%','Salah formula; parameter proses lepas; kontaminasi silang','ISO 9001 8.5; ISO 22000 8.1,8.5','LCL-WI-001; HACCP-SOP-001'
    UNION ALL SELECT 'QC-SOP-001','Quality Control and Product Release','OPERATIONS','Quality Control','QC Manager','FR-QC-001 Test Report; FR-REL-001 Product Release','Release sesuai SLA >=95%; unauthorized release 0','Metode tidak valid; sampel salah; release sebelum hasil lengkap','ISO 9001 8.6; ISO 22000 8.8,8.9; FSSC 2.5.9','LAB-SOP-001'
    UNION ALL SELECT 'PKG-SOP-001','Packaging and Label Control','OPERATIONS','Packaging','Packaging Manager','FR-PKG-001 Packaging Check; FR-LBL-001 Label Verification','Label compliance 100%; packaging defect <0.5%','Salah label, allergen, kode produksi, net content atau kemasan','ISO 9001 8.5; ISO 22000 8.5; FSSC 2.5.2,2.5.11','LBL-WI-001; ALG-SOP-001'
    UNION ALL SELECT 'WH-SOP-001','Storage and Warehouse Control','LOGISTICS','Warehouse','Warehouse Manager','FR-WH-001 Temperature; FR-WH-002 Stock Rotation','FEFO compliance 100%; inventory accuracy >=99%','Suhu menyimpang; cross contamination; expired stock terkirim','ISO 9001 8.5.4; ISO 22000 8.2; ISO/TS 22002-1','TMP-FRM-001; PEST-SOP-001'
    UNION ALL SELECT 'DST-SOP-001','Distribution and Transport Control','LOGISTICS','Logistics','Logistics Manager','FR-DST-001 Vehicle Inspection; FR-DST-002 Dispatch','Vehicle pass 100%; on-time delivery >=95%','Cold chain putus; kendaraan kotor; seal rusak; salah pelanggan','ISO 9001 8.5.4; ISO 22000 8.1; FSSC 2.5.10','TRC-SOP-001'
    UNION ALL SELECT 'MNT-SOP-001','Preventive and Corrective Maintenance','PRP','Engineering','Engineering Manager','FR-MNT-001 PM Plan; FR-MNT-002 Work Permit; FR-MNT-003 Handover','PM compliance >=95%; food contamination incident 0','Pelumas bocor; part hilang; debris; line dirilis tanpa inspeksi','ISO 9001 7.1.3; ISO 22000 7.1.3,8.2; FSSC 2.5.15','LCL-WI-001'
    UNION ALL SELECT 'CAL-SOP-001','Calibration and Verification','ASSURANCE','Quality Assurance','Calibration Coordinator','FR-CAL-001 Master List; FR-CAL-002 Calibration Record','On-time calibration 100%; out-of-tolerance impact assessed 100%','Alat tidak akurat; standar tidak tertelusur; dampak produk tidak dikaji','ISO 9001 7.1.5; ISO 22000 8.7','CAPA-SOP-001'
    UNION ALL SELECT 'SAN-SOP-001','Cleaning and Sanitation SSOP','PRP','Sanitation','Sanitation Manager','FR-SAN-001 Cleaning Checklist; FR-SAN-002 Pre-op Inspection','Pre-op pass 100%; ATP pass >=95%','Biofilm; residu kimia; area terlewat; alat cleaning silang area','ISO 22000 8.2; ISO/TS 22002-1; Codex GHP','SAN-WI-001; CIP-WI-001'
    UNION ALL SELECT 'PST-SOP-001','Pest Control','PRP','Quality Assurance','Pest Control Coordinator','FR-PST-001 Pest Map; FR-PST-002 Monitoring; FR-PST-003 Trend','Activity closed <=7 hari 100%; infestation 0','Pest ingress; pesticide contamination; trend tidak direspons','ISO 22000 8.2; ISO/TS 22002-1','WH-SOP-001'
    UNION ALL SELECT 'HYG-SOP-001','Personal Hygiene and Personnel Practices','PRP','Human Resources','Hygiene Coordinator','FR-HYG-001 Hygiene Inspection; FR-HYG-002 Health Declaration','Hygiene compliance >=98%; illness reporting 100%','Personel sakit; handwashing gagal; benda pribadi masuk produk','ISO 22000 7.1.2,8.2; Codex GHP; ISO/TS 22002-1','TRN-SOP-001'
    UNION ALL SELECT 'GBP-SOP-001','Glass and Brittle Plastic Control','PRP','Quality Assurance','Foreign Material Coordinator','FR-GBP-001 Register; FR-GBP-002 Inspection; FR-GBP-003 Breakage Report','Inspection completion 100%; unregistered item 0','Pecahan masuk produk; area isolasi tidak cukup; cleanup tidak diverifikasi','ISO 22000 8.2,8.9; ISO/TS 22002-1','FMC-SOP-001'
    UNION ALL SELECT 'FMC-SOP-001','Foreign Material Control','PRP','Quality Assurance','Foreign Material Coordinator','FR-FMC-001 Sieve/Magnet Check; FR-MD-001 Detector Check','Detector challenge pass 100%; foreign body complaint 0','Metal, batu, plastik, kayu; detector bypass; reject gagal','ISO 22000 8.5,8.9; FSSC 2.5.11','MD-WI-001; XR-WI-001'
    UNION ALL SELECT 'TRC-SOP-001','Traceability and Mass Balance','RESPONSE','Quality Assurance','Traceability Coordinator','FR-TRC-001 Traceability; FR-TRC-002 Mass Balance','Trace <=2 jam 100%; mass balance 98-102%','Lot code tidak unik; rework tidak terhubung; supplier/customer trace putus','ISO 9001 8.5.2; ISO 22000 8.3; FSSC 2.5.2','RCL-SOP-001'
    UNION ALL SELECT 'RCL-SOP-001','Product Recall and Withdrawal','RESPONSE','Recall Team','Recall Coordinator','FR-RCL-001 Recall Decision; FR-RCL-002 Distribution List; FR-RCL-003 Report','Tim aktif <=30 menit; effectiveness check 100%','Keputusan lambat; pelanggan tidak lengkap; komunikasi regulator gagal','ISO 9001 8.7; ISO 22000 8.4,8.9.5','TRC-SOP-001; MRC-SOP-001'
    UNION ALL SELECT 'MRC-SOP-001','Mock Recall','RESPONSE','Recall Team','Recall Coordinator','FR-MRC-001 Scenario; FR-MRC-002 Simulation Report','Mock recall 2x/tahun; trace <=2 jam; recovery >=99%','Skenario terlalu mudah; shift/supplier tidak diuji; gap tanpa CAPA','ISO 22000 8.3,8.4; FSSC V6','RCL-SOP-001'
    UNION ALL SELECT 'FD-SOP-001','Food Defense','SECURITY','Food Defense Team','Food Defense Team Leader','FR-FD-001 Threat Assessment; FR-FD-002 Site Inspection','High threat mitigated 100%; access violation 0','Sabotase, tampering, insider threat, unauthorized access','FSSC 2.5.3; ISO 22000 6.1,8.4','EMR-SOP-001'
    UNION ALL SELECT 'FF-SOP-001','Food Fraud Prevention','SUPPLY','Food Fraud Team','Food Fraud Team Leader','FR-FF-001 Vulnerability Assessment; FR-FF-002 Mitigation Plan','High vulnerability mitigated 100%; authenticity failure 0','Substitusi, dilution, counterfeit, concealment, mislabeling','FSSC 2.5.4; ISO 22000 6.1','SUP-SOP-001'
    UNION ALL SELECT 'ALG-SOP-001','Allergen Management','PRP','Quality Assurance','Allergen Coordinator','FR-ALG-001 Allergen Matrix; FR-ALG-002 Changeover; FR-ALG-003 Validation','Label allergen accuracy 100%; changeover pass 100%','Undeclared allergen; cross-contact; rework salah; cleaning tidak valid','FSSC 2.5.6; ISO 22000 8.2,8.5','PKG-SOP-001; SAN-SOP-001'
    UNION ALL SELECT 'WST-SOP-001','Waste and Food Loss Management','PRP','EHS','EHS Manager','FR-WST-001 Waste Log; FR-WST-002 Food Loss KPI','Food loss turun sesuai target; removal sesuai jadwal 100%','Pest attraction; cross contamination; produk reject kembali ke rantai pangan','ISO/TS 22002-1; FSSC 2.5.16','SAN-SOP-001'
    UNION ALL SELECT 'LAB-SOP-001','Laboratory and Sampling Control','ASSURANCE','Laboratory','Laboratory Manager','FR-LAB-001 Sample Log; FR-LAB-002 Test Worksheet; FR-LAB-003 Proficiency','PT satisfactory 100%; test turnaround >=95%','Metode tidak fit; sample mix-up; media/reagen gagal; hasil diubah','ISO 9001 7.1.5,8.6; ISO 22000 8.8; FSSC 2.5.1','SAM-WI-001; QC-SOP-001'
    UNION ALL SELECT 'TRN-SOP-001','Training, Competency and Awareness','SUPPORT','Human Resources','Training Coordinator','FR-TRN-001 Matrix; FR-TRN-002 Attendance; FR-TRN-003 Effectiveness','Mandatory training completion 100%; effectiveness >=90%','Personel belum kompeten menjalankan CCP/OPRP; record hanya attendance','ISO 9001 7.2,7.3; ISO 22000 7.2,7.3; FSSC 2.5.8','COR-ORG-001'
    UNION ALL SELECT 'EMR-SOP-001','Emergency Preparedness and Response','RESPONSE','EHS','Emergency Coordinator','FR-EMR-001 Scenario Plan; FR-EMR-002 Drill Report','Drill >=2/tahun; response time sesuai target 100%','Kebakaran, banjir, listrik/air gagal, ammonia leak, cyber incident','ISO 9001 8.4/8.5; ISO 22000 8.4','RCL-SOP-001; BCP-SOP-001'
    UNION ALL SELECT 'HACCP-SOP-001','HACCP Study and Hazard Control Plan','FOOD SAFETY','Food Safety Team','Food Safety Team Leader','FR-HACCP-001 Product Description; FR-HACCP-002 Flow; FR-HACCP-003 Hazard Analysis; FR-HACCP-004 Control Plan','Study review tepat waktu 100%; CCP validation current 100%','Bahaya tidak lengkap; flow tidak onsite verified; OPRP/CCP salah klasifikasi','ISO 22000 8.5; Codex HACCP','FSMS-MAN-001'
    UNION ALL SELECT 'NCR-SOP-001','Nonconformity and Nonconforming Output','IMPROVEMENT','Quality Assurance','QA Manager','FR-NCR-001 NCR; FR-NCP-001 Hold/Release','Segregation <=15 menit 100%; unauthorized use 0','Produk tidak sesuai tercampur; status tidak terlihat; konsesi tanpa otorisasi','ISO 9001 8.7,10.2; ISO 22000 8.9','CAPA-SOP-001'
    UNION ALL SELECT 'OBJ-SOP-001','Objectives and KPI Management','GOVERNANCE','Management System','QA Manager','FR-OBJ-001 Objective Plan; FR-KPI-001 Dashboard','Objective achievement >=90%; data submitted on time 100%','KPI mudah dimanipulasi; target tanpa baseline; action tidak ditetapkan','ISO 9001 6.2,9.1; ISO 22000 6.2,9.1','MRM-SOP-001'
    UNION ALL SELECT 'ENV-SOP-001','Environmental Monitoring Program','PRP','Quality Assurance','Microbiology Manager','FR-EMP-001 Zoning Map; FR-EMP-002 Sampling; FR-EMP-003 Trend','Sampling completion 100%; pathogen positive escalated 100%','Harborage site tidak disampel; zonasi salah; positive tanpa vector swab','FSSC 2.5.7; ISO 22000 8.2','SAN-SOP-001'
) p;

-- Level 3 work instructions.
INSERT IGNORE INTO qms_documents
(document_number,title,level,category,revision,status,department,owner,approver,purpose,scope,responsibilities,procedure_text,forms,retained_records,kpi,risks,related_clauses,related_documents,effective_date,review_date)
VALUES
('MIX-WI-001','WI Mesin Mixing',3,'WORK INSTRUCTION','00','EFFECTIVE','Production','Mixing Operator','Production Manager','Menjamin penimbangan, urutan bahan, waktu dan kecepatan mixing konsisten.','Semua batch pada mesin mixing.','Operator menjalankan dan mencatat; Line Leader memverifikasi formula dan line clearance; QC memeriksa parameter.','Verifikasi line clearance dan status alat; cocokkan batch sheet; lakukan double-check bahan kritis; masukkan bahan sesuai urutan; set waktu/kecepatan; inspeksi homogenitas; catat hasil dan tahan batch bila menyimpang.','FR-PRO-001 BMR; FR-MIX-001 Mixing Log','BMR dan mixing log; umur simpan + 1 tahun.','Parameter compliance 100%; mixing defect <0.5%.','Salah bahan, salah urutan, carry-over allergen, benda asing.','ISO 9001 8.5.1; ISO 22000 8.1,8.5','PRO-SOP-001; ALG-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('CKG-WI-001','WI Cooking',3,'WORK INSTRUCTION','00','EFFECTIVE','Production','Cooking Operator','Production Manager','Memastikan proses panas mencapai keamanan dan mutu yang divalidasi.','Kettle/retort/pasteurizer sesuai produk.','Operator memonitor; QC verifikasi; FST memvalidasi limit.','Pre-check alat; pilih recipe; mulai proses; monitor suhu produk pada titik dingin dan waktu tahan; catat real-time; hentikan dan isolasi produk jika limit tidak tercapai; lakukan evaluasi deviasi.','FR-CCP-001 CCP Cooking Monitoring','CCP log dan chart; umur simpan + 1 tahun minimum 3 tahun.','CCP compliance 100%; missing record 0.','Survival pathogen, sensor bias, cold spot, pencatatan retrospektif.','ISO 22000 8.5.4,8.9; Codex HACCP','HACCP-SOP-001; CAL-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('FIL-WI-001','WI Filling',3,'WORK INSTRUCTION','00','EFFECTIVE','Production','Filling Operator','Production Manager','Mengendalikan kebersihan, fill volume, closure dan kode saat filling.','Filler dan capper seluruh lini.','Operator setup/monitor; QC verifikasi berat, seal dan kode.','Lakukan pre-op; sanitasi contact part; set parameter; verifikasi first-off; cek volume/torque/seal/kode sesuai frekuensi; segregasi sejak last-good-check bila gagal.','FR-FIL-001 Filling Check','Filling check dan hold tag; umur simpan + 1 tahun.','Fill compliance >=99.5%; seal defect <0.2%.','Post-process contamination, underfill, seal bocor, salah kode.','ISO 9001 8.5; ISO 22000 8.1,8.5','PRO-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('PAC-WI-001','WI Packing',3,'WORK INSTRUCTION','00','EFFECTIVE','Packaging','Packing Operator','Packaging Manager','Menjamin produk, kemasan, jumlah, label dan pallet sesuai.','Secondary packing sampai palletizing.','Operator mengemas; leader memverifikasi line clearance; QC melakukan patrol.','Clear line; cocokkan material dengan order; periksa kondisi, label, kode dan jumlah; lakukan challenge vision bila ada; segregasi reject; rekonsiliasi material cetak.','FR-PKG-001 Packing Check; FR-LBL-001 Label Check','Packing log dan rekonsiliasi; 3 tahun.','Packing accuracy >=99.8%; mix-up 0.','Product mix-up, label salah, kemasan rusak, material sisa.','ISO 9001 8.5; FSSC 2.5.2,2.5.11','PKG-SOP-001; LBL-WI-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('MD-WI-001','WI Metal Detector',3,'CONTROL MEASURE','00','EFFECTIVE','Quality Control','QC Inspector','QC Manager','Memastikan detektor metal mampu mendeteksi dan menolak test piece tervalidasi.','Semua metal detector pada produk jadi/WIP.','QC melakukan challenge; operator menjaga aliran; Engineering memperbaiki; QA memutuskan produk terdampak.','Pastikan reject bin terkunci; gunakan Fe/Non-Fe/SS test piece tersertifikasi pada posisi worst case; uji awal, periodik, changeover dan akhir; bila gagal hentikan, isolasi sejak last good check, perbaiki, re-test dan re-screen 100%.','FR-MD-001 Metal Detector Check','Check sheet, certificate test piece, deviation/re-screen; umur simpan + 1 tahun.','Challenge pass 100%; reject verification 100%.','Test piece salah, reject mechanism gagal, produk terdampak lolos.','ISO 22000 8.5,8.9; FSSC 2.5.11','FMC-SOP-001; CAL-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('XR-WI-001','WI X-Ray Inspection',3,'CONTROL MEASURE','00','EFFECTIVE','Quality Control','QC Inspector','QC Manager','Memastikan sistem X-ray mendeteksi kontaminan sesuai capability tervalidasi.','Lini yang menggunakan X-ray.','QC challenge; operator mengendalikan reject; Engineering menangani fault.','Verifikasi recipe dan reject; challenge test card tiap jenis kontaminan pada posisi worst case; uji sesuai frekuensi; investigasi setiap reject; saat gagal isolasi produk dan re-screen setelah sistem lulus.','FR-XR-001 X-Ray Check','Check, image reject, maintenance, re-screen; umur simpan + 1 tahun.','Challenge pass 100%; unexplained reject investigated 100%.','Blind spot, recipe salah, auto reject bypass.','ISO 22000 8.5,8.9; FSSC 2.5.11','FMC-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('LBL-WI-001','WI Label Checking',3,'WORK INSTRUCTION','00','EFFECTIVE','Packaging','Line QC','QC Manager','Mencegah salah label dan memastikan informasi legal, allergen, lot serta expiry benar.','Penerimaan label, setup, changeover dan line run.','Warehouse issue material benar; operator pasang; QC melakukan double verification.','Cocokkan kode material dan approved artwork; scan barcode bila tersedia; periksa nama, net content, allergen, izin, lot, tanggal; simpan first/middle/last sample; rekonsiliasi dan musnahkan sisa terkendali.','FR-LBL-001 Label Verification','Approved artwork, label samples, reconciliation; umur simpan + 1 tahun.','Label accuracy 100%; reconciliation 100%.','Undeclared allergen, salah expiry, regulatory noncompliance.','ISO 9001 8.5; FSSC 2.5.2,2.5.6','PKG-SOP-001; ALG-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('SAM-WI-001','WI Sampling',3,'WORK INSTRUCTION','00','EFFECTIVE','Laboratory','Sampler/QC Inspector','Laboratory Manager','Menghasilkan sampel representatif tanpa kontaminasi atau mix-up.','Bahan baku, kemasan, WIP, produk jadi, air dan lingkungan.','Sampler menjaga aseptic technique dan chain of custody; lab memeriksa penerimaan.','Konfirmasi plan dan lot; siapkan alat steril; tentukan titik secara acak/terstratifikasi; ambil jumlah cukup; label unik; segel; catat chain of custody; transport pada kondisi ditentukan.','FR-LAB-001 Sample Log; FR-SAM-001 Chain of Custody','Sample log, disposal dan hasil uji; 3 tahun.','Sample rejection <1%; labeling accuracy 100%.','Sampel tidak representatif, kontaminasi silang, suhu transport salah.','ISO 9001 8.6; ISO 22000 8.8; FSSC 2.5.1','LAB-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('SAN-WI-001','WI Sanitation',3,'SSOP','00','EFFECTIVE','Sanitation','Sanitation Leader','Sanitation Manager','Memberikan langkah cleaning dan sanitizing manual yang konsisten.','Peralatan, utensil, lantai, drain dan area produksi.','Sanitation crew menjalankan; leader inspeksi; QA pre-op release.','Lockout bila perlu; dry clean; pre-rinse; apply detergent pada konsentrasi/waktu/suhu; scrub; rinse; inspect; sanitize; air dry; assemble; lakukan visual/ATP/allergen/micro verification sesuai risiko.','FR-SAN-001 Cleaning Checklist; FR-SAN-002 Pre-op','Cleaning, chemical concentration, verification; 3 tahun.','Pre-op pass 100%; ATP pass >=95%.','Biofilm, chemical residue, aerosol dari drain, reassembly salah.','ISO 22000 8.2; Codex GHP; ISO/TS 22002-1','SAN-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('CIP-WI-001','WI CIP',3,'SSOP','00','EFFECTIVE','Sanitation','CIP Operator','Sanitation Manager','Menjamin siklus CIP tervalidasi mencapai seluruh circuit.','Tank, pipe, pasteurizer dan filler yang dibersihkan CIP.','Operator memilih circuit/recipe; Engineering menjaga interlock; QA verifikasi.','Verifikasi line routing; pre-rinse; caustic wash; intermediate rinse; acid bila dijadwalkan; final rinse; sanitize; monitor time/temperature/concentration/flow; tahan equipment bila parameter gagal.','FR-CIP-001 CIP Cycle Record','Trend CIP, titration/conductivity, verification; 3 tahun.','Valid cycle 100%; repeat CIP <3%.','Dead leg, salah valve route, konsentrasi/suhu/flow tidak tercapai.','ISO 22000 8.2,8.5; FSSC 2.5.15','SAN-SOP-001; CAL-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)),
('LCL-WI-001','WI Line Clearance',3,'WORK INSTRUCTION','00','EFFECTIVE','Production','Line Leader','Production Manager','Mencegah carry-over bahan, label, allergen, part atau dokumen dari order sebelumnya.','Start-up, changeover, restart setelah maintenance dan akhir produksi.','Operator membersihkan; Line Leader memeriksa; QC memberi release independen untuk changeover kritis.','Stop dan identifikasi last batch; keluarkan bahan/label/dokumen; bersihkan sesuai matriks; inspeksi area tersembunyi; rekonsiliasi; pasang material baru; double-check identity; dokumentasikan release.','FR-LCL-001 Line Clearance Checklist','Checklist, reconciliation dan deviation; 3 tahun.','Line clearance completion 100%; mix-up 0.','Allergen carry-over, label lama, part/tool tertinggal.','ISO 9001 8.5; ISO 22000 8.2,8.5; FSSC 2.5.6','PRO-SOP-001; PKG-SOP-001',UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR));

-- Level 4 forms and records.
INSERT IGNORE INTO qms_documents
(document_number,title,level,category,revision,status,department,owner,approver,purpose,scope,responsibilities,procedure_text,forms,retained_records,kpi,risks,related_clauses,related_documents,effective_date,review_date)
SELECT code,title,4,'FORM / RECORD','00','EFFECTIVE',department,owner,'QA Manager',
CONCAT('Menyediakan bukti objektif dan format pencatatan terkendali untuk ',LOWER(title),'.'),
CONCAT('Digunakan pada aktivitas ',LOWER(title),' sesuai prosedur terkait.'),
CONCAT(owner,' mengisi real-time; supervisor memeriksa kelengkapan; QA/Document Control menyimpan dan mengendalikan perubahan format.'),
CONCAT('Isi header identitas, tanggal/waktu, lot/area, parameter dan hasil tanpa ruang kosong. Gunakan N/A dengan alasan. Koreksi satu garis, paraf dan tanggal; dilarang menghapus data asli. Tandatangani checker dan verifier; eskalasi hasil tidak sesuai melalui NCR/CAPA.'),
code,
CONCAT(title,' yang telah diisi beserta lampiran dan approval; retensi minimum 3 tahun atau umur simpan + 1 tahun.'),
'Kelengkapan record 100%; on-time verification >=98%',
'Data retrospektif; identitas lot salah; field kosong; perubahan tanpa audit trail',
clauses,
related,
UTC_TIMESTAMP(),DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 YEAR)
FROM (
    SELECT 'FR-INC-001' code,'Incoming Inspection Form' title,'Quality Control' department,'QC Inspector' owner,'ISO 9001 8.4,8.6; ISO 22000 8.5' clauses,'INC-SOP-001' related
    UNION ALL SELECT 'FR-CCP-001','CCP Monitoring Form','Production','CCP Operator','ISO 22000 8.5.4; Codex HACCP','HACCP-SOP-001'
    UNION ALL SELECT 'FR-OPRP-001','OPRP Monitoring Form','Production','OPRP Operator','ISO 22000 8.5.4','HACCP-SOP-001'
    UNION ALL SELECT 'FR-MD-001','Metal Detector Check Sheet','Quality Control','QC Inspector','ISO 22000 8.5,8.9','MD-WI-001'
    UNION ALL SELECT 'FR-CAL-002','Calibration Record','Quality Assurance','Calibration Coordinator','ISO 9001 7.1.5; ISO 22000 8.7','CAL-SOP-001'
    UNION ALL SELECT 'FR-TMP-001','Temperature Record','Production / Warehouse','Area Operator','ISO 22000 8.2,8.5','WH-SOP-001'
    UNION ALL SELECT 'FR-HUM-001','Humidity Record','Warehouse','Warehouse Operator','ISO 9001 8.5.4; ISO 22000 8.2','WH-SOP-001'
    UNION ALL SELECT 'FR-SAN-001','Cleaning Checklist','Sanitation','Sanitation Operator','ISO 22000 8.2; Codex GHP','SAN-SOP-001'
    UNION ALL SELECT 'FR-PST-002','Pest Monitoring Form','Quality Assurance','Pest Control Coordinator','ISO 22000 8.2','PST-SOP-001'
    UNION ALL SELECT 'FR-SUP-001','Supplier Evaluation Form','Procurement','Supplier Quality','ISO 9001 8.4; ISO 22000 7.1.6','SUP-SOP-001'
    UNION ALL SELECT 'FR-REL-001','Product Release Form','Quality Control','Authorized Releaser','ISO 9001 8.6; ISO 22000 8.9','QC-SOP-001'
    UNION ALL SELECT 'FR-NCR-001','Non Conformance Report','Quality Assurance','NCR Coordinator','ISO 9001 8.7,10.2; ISO 22000 8.9,10.1','NCR-SOP-001'
    UNION ALL SELECT 'FR-CAPA-001','CAPA Form','Quality Assurance','CAPA Coordinator','ISO 9001 10.2; ISO 22000 10.1','CAPA-SOP-001'
    UNION ALL SELECT 'FR-AUD-002','Internal Audit Checklist','Quality Assurance','Lead Auditor','ISO 9001 9.2; ISO 22000 9.2; FSSC V6','AUD-SOP-001'
    UNION ALL SELECT 'FR-TRN-002','Training Record','Human Resources','Training Coordinator','ISO 9001 7.2; ISO 22000 7.2','TRN-SOP-001'
    UNION ALL SELECT 'FR-GBP-002','Glass Inspection Checklist','Quality Assurance','Foreign Material Coordinator','ISO 22000 8.2,8.9','GBP-SOP-001'
    UNION ALL SELECT 'FR-TRC-001','Traceability Form','Quality Assurance','Traceability Coordinator','ISO 9001 8.5.2; ISO 22000 8.3','TRC-SOP-001'
    UNION ALL SELECT 'FR-MRC-002','Recall Simulation Report','Recall Team','Recall Coordinator','ISO 22000 8.3,8.4','MRC-SOP-001'
    UNION ALL SELECT 'FR-MRM-002','Management Review Minutes','Top Management','QA Manager','ISO 9001 9.3; ISO 22000 9.3','MRM-SOP-001'
    UNION ALL SELECT 'FR-KPI-001','KPI Dashboard','Management System','Data Analyst','ISO 9001 9.1; ISO 22000 9.1','OBJ-SOP-001'
    UNION ALL SELECT 'FR-RSK-001','Risk Register','Management System','Risk Coordinator','ISO 9001 6.1; ISO 22000 6.1','RSK-SOP-001'
    UNION ALL SELECT 'FR-CHG-001','Change Request Form','Management System','Change Coordinator','ISO 9001 6.3,8.5.6; ISO 22000 6.3','CHG-SOP-001'
    UNION ALL SELECT 'FR-COM-001','Customer Complaint Form','Quality Assurance','Customer Quality','ISO 9001 9.1.2,10.2','COM-SOP-001'
    UNION ALL SELECT 'FR-EMP-002','Environmental Monitoring Record','Quality Assurance','Microbiology Analyst','FSSC 2.5.7','ENV-SOP-001'
) f;

-- Representative live registers and filled examples.
INSERT IGNORE INTO qms_register_items
(category,reference_number,title,description,department,owner,status,priority,likelihood,severity,risk_score,root_cause,correction,corrective_action,verification,metadata_json,due_date,closed_at)
VALUES
('RISK','RSK-2026-001','Undeclared allergen akibat salah label','Risiko label varian non-milk terpasang pada produk mengandung milk.','Packaging','Packaging Manager','IN_PROGRESS','CRITICAL',3,5,15,'Kontrol artwork dan barcode belum interlock.','Hold seluruh produk sejak last good check dan lakukan 100% label inspection.','Pasang barcode interlock; validasi challenge; revisi WI label; retraining operator.','QA melakukan challenge acak tiga shift selama 30 hari.','{"process":"Packaging","existingControl":"double check","residualTarget":5}',DATE_ADD(UTC_TIMESTAMP(), INTERVAL 14 DAY),NULL),
('NCR','NCR-2026-001','Metal detector gagal challenge SS 2.5 mm','Challenge pada akhir shift tidak tertolak. Produk sejak pemeriksaan sebelumnya ditahan.','Quality Control','QC Supervisor','VERIFICATION','HIGH',2,5,10,'Reject flap tertahan serpihan karton.','Stop line, bersihkan flap, challenge ulang dan tahan produk 2 jam sebelumnya.','Tambah inspeksi reject flap setiap start/changeover dan shield area karton.','Re-screen lulus; review 30 hari tanpa pengulangan.','{"lot":"SCE-260704-A","quantityHeld":840}',DATE_ADD(UTC_TIMESTAMP(), INTERVAL 5 DAY),NULL),
('CAPA','CAPA-2026-001','Perbaikan efektivitas pre-op sanitation','ATP fail berulang pada gasket filler.','Sanitation','Sanitation Manager','IN_PROGRESS','HIGH',4,4,16,'Gasket tidak dilepas pada cleaning rutin dan visual standard tidak menunjukkan titik tersebut.','Re-clean, bongkar gasket dan swab ulang sebelum release.','Revisi SSOP bergambar; ubah frekuensi dismantling; validasi ulang ATP dan micro.','30 hasil berturut-turut harus lulus dan trending disetujui QA.','{"source":"Internal Audit","method":"5 Why"}',DATE_ADD(UTC_TIMESTAMP(), INTERVAL 21 DAY),NULL),
('AUDIT_FINDING','AUD-FND-2026-001','Minor - verifikasi supplier allergen terlambat','Dua dari 24 supplier belum menyerahkan pernyataan allergen tahun berjalan.','Procurement','Supplier Quality Manager','OPEN','MEDIUM',2,4,8,'Reminder dan escalation tidak otomatis.','Supplier ditempatkan conditional approval dan incoming diperketat.','Workflow reminder 60/30/7 hari dan block PO pada expiry.','Cek 100% dokumen supplier aktif setelah 60 hari.','{"standard":"FSSC 22000 V6","clause":"2.5.6"}',DATE_ADD(UTC_TIMESTAMP(), INTERVAL 30 DAY),NULL),
('COMPLAINT','COM-2026-001','Seal bocor pada saus batch SCE-260630','Pelanggan melaporkan 3 pouch bocor dari satu karton.','Quality Assurance','Customer Quality Manager','OPEN','HIGH',3,3,9,'Dalam investigasi.','Minta foto/sampel, tahan retain dan stok batch, cek distribution data.','Menunggu hasil analisis seal strength dan jaw setting.','Efektivitas ditentukan setelah akar masalah disetujui.','{"customer":"PT Contoh Retail","batch":"SCE-260630"}',DATE_ADD(UTC_TIMESTAMP(), INTERVAL 10 DAY),NULL),
('OBJECTIVE','OBJ-QA-2026-001','CCP compliance 100%','Tidak boleh ada CCP monitoring yang terlewat atau di luar limit tanpa pengendalian.','Quality Assurance','Food Safety Team Leader','IN_PROGRESS','CRITICAL',1,5,5,'','','','Review bulanan pada Food Safety Team Meeting.','{"target":100,"unit":"%","frequency":"monthly","actual":100}',DATE_ADD(UTC_TIMESTAMP(), INTERVAL 180 DAY),NULL),
('TRAINING','TRN-2026-001','HACCP awareness operator','Pelatihan bahaya, CCP/OPRP, limit, monitoring, koreksi dan eskalasi.','Production','Training Coordinator','CLOSED','HIGH',0,0,0,'','','','Post-test rata-rata 92%; observasi kompetensi lulus 47/48, satu retraining selesai.','{"participants":48,"score":92,"trainer":"FSTL"}',NULL,UTC_TIMESTAMP());

-- Example HACCP study for shelf-stable sauce. Limits must be validated for the actual product/process before use.
INSERT IGNORE INTO qms_hazard_analysis
(id,plan_code,product_family,process_step_no,process_step,hazard_type,hazard,cause,existing_controls,likelihood,severity,risk_score,significant,control_type,decision_tree,critical_limit,monitoring,correction,verification,validation_text,records)
VALUES
(1,'HACCP-SAUCE-001','Shelf-stable acidified sauce',10,'Receiving ingredients','BIOLOGICAL','Pathogens and high microbial load','Contaminated agricultural raw material','Approved supplier, COA, incoming inspection',2,4,8,'YES','OPRP','Control essential; later heat step exists, but incoming specification reduces load and toxin risk.','Supplier/COA and incoming criteria per approved specification','Each lot: identity, condition, COA and risk-based testing by QC','Hold/reject lot; notify supplier; assess related lots','Monthly supplier trend; annual audit by risk','Specification based on regulatory limits, supplier capability and finished product process validation','FR-INC-001; COA; test report'),
(2,'HACCP-SAUCE-001','Shelf-stable acidified sauce',20,'Weighing and mixing','CHEMICAL','Undeclared allergen cross-contact','Wrong material, rework or inadequate line clearance','Barcode check, allergen zoning, line clearance',3,5,15,'YES','OPRP','Specific control prevents cross-contact; measurable action criterion and immediate correction available.','Correct material/rework identity; completed allergen line clearance; no residue above validated cleaning criterion','Every batch/changeover by operator, independently verified by line leader/QC','Stop; hold affected product; correct material/cleaning; assess label and rework','Daily record review; allergen swab per validation schedule','Cleaning validation on worst-case allergen/product/equipment combination','FR-LCL-001; FR-ALG-002; BMR'),
(3,'HACCP-SAUCE-001','Shelf-stable acidified sauce',30,'Cooking / pasteurization','BIOLOGICAL','Survival of vegetative pathogens','Inadequate product temperature or holding time','Validated thermal process and calibrated probe',2,5,10,'YES','CCP','A control at this step is essential; failure can create unacceptable hazard and no later kill step exists.','Example only: product core >=85 C for >=5 minutes; replace with validated scheduled process','Continuous temperature plus independent time check each batch by operator','Stop and hold; continue process only if validated; otherwise reprocess under approved instruction or dispose','QC review each batch; probe verification daily; calibration; record audit','Thermal study considering pH, viscosity, load, cold spot and target organism','FR-CCP-001; chart; calibration; deviation report'),
(4,'HACCP-SAUCE-001','Shelf-stable acidified sauce',40,'Filling and closing','BIOLOGICAL','Post-process contamination and growth','Unsanitary filler, low fill temperature, closure leak','Pre-op, hot fill controls, closure checks',3,5,15,'YES','OPRP','Operational controls jointly prevent recontamination; deviations are detectable and affected product identifiable.','Fill temperature and closure integrity per validated product/package specification','At startup and defined frequency: temperature, torque/seal, visual integrity','Stop; isolate since last good check; adjust; recheck; evaluate/rework affected product','Record review; incubation/leak test; sanitation verification','Hot-fill/closure validation and shelf-life study','FR-FIL-001; pre-op; closure test'),
(5,'HACCP-SAUCE-001','Shelf-stable acidified sauce',50,'Metal detection','PHYSICAL','Ferrous, non-ferrous or stainless steel fragment','Equipment wear or ingredient contamination','Metal detector with automatic reject',2,4,8,'YES','CCP','Final specific control; failure can allow hazardous metal to reach consumer.','Validated sensitivity by product/package, e.g. Fe 1.5 mm, Non-Fe 2.0 mm, SS 2.5 mm','Challenge start, hourly, changeover and end using certified test pieces','Stop; hold since last good; repair; successful challenge; re-screen 100%','Daily QA review; annual performance validation; preventive maintenance','Capability study at worst-case product effect, speed, position and pack','FR-MD-001; reject log; re-screen record'),
(6,'HACCP-SAUCE-001','Shelf-stable acidified sauce',60,'Labeling and packing','CHEMICAL','Undeclared allergen / incorrect instructions','Wrong label or obsolete artwork','Approved artwork, barcode, double check, reconciliation',3,5,15,'YES','OPRP','Label control is essential and no later step corrects undeclared allergen.','Correct approved label and readable lot/expiry; allergen statement matches formula','First-off, hourly, changeover and last-off by operator plus QC','Stop; hold since last good; replace label; 100% inspect/relabel; escalate if dispatched','Batch record review; reconciliation; mock traceability','Barcode system challenge and label verification validation','FR-LBL-001; label samples; reconciliation');

INSERT IGNORE INTO qms_monitoring_records
(id,form_code,control_point,product,batch_number,parameter_name,specification,actual_value,result,checked_by,verified_by,deviation_action,monitored_at,verified_at)
VALUES
(1,'FR-CCP-001','CCP-01 Cooking','Chili Sauce','SCE-260704-A','Temperature / holding time','>=85 C / >=5 min','87.2 C / 6 min','PASS','Budi Operator','Sari QC','',DATE_SUB(UTC_TIMESTAMP(), INTERVAL 4 HOUR),DATE_SUB(UTC_TIMESTAMP(), INTERVAL 3 HOUR)),
(2,'FR-OPRP-001','OPRP-01 Allergen Line Clearance','Cream Sauce','CRM-260704-B','Visual + allergen swab','Visual clean / swab negative','Clean / negative','PASS','Andi Leader','Sari QC','',DATE_SUB(UTC_TIMESTAMP(), INTERVAL 3 HOUR),DATE_SUB(UTC_TIMESTAMP(), INTERVAL 2 HOUR)),
(3,'FR-MD-001','CCP-02 Metal Detector','Chili Sauce','SCE-260704-A','Fe/NFe/SS challenge','1.5/2.0/2.5 mm rejected','All rejected','PASS','Sari QC','Rina QA','',DATE_SUB(UTC_TIMESTAMP(), INTERVAL 2 HOUR),DATE_SUB(UTC_TIMESTAMP(), INTERVAL 1 HOUR)),
(4,'FR-TMP-001','PRP Cold Storage','Frozen Filling','FRZ-260704-C','Room temperature','<=-18 C','-19.4 C','PASS','Dedi Warehouse','Agus Supervisor','',DATE_SUB(UTC_TIMESTAMP(), INTERVAL 1 HOUR),UTC_TIMESTAMP());

-- Clause-level internal audit checklist. Questions are implementation paraphrases, not reproduced ISO text.
INSERT IGNORE INTO qms_checklist_items
(id,standard_name,clause,topic,audit_question,expected_evidence,result,auditor_note,sort_order)
VALUES
(1,'ISO 9001:2015','4.1','Context','Apakah isu internal/eksternal termasuk perubahan iklim telah ditentukan, dipantau dan ditinjau?','Context register, PESTLE/SWOT, review minutes, action', 'NOT_AUDITED','',401),
(2,'ISO 9001:2015','4.2','Interested parties','Apakah pihak berkepentingan dan kebutuhan relevannya ditentukan serta ditinjau?','Interested party matrix, legal/customer requirements', 'NOT_AUDITED','',402),
(3,'ISO 9001:2015','4.3','Scope','Apakah scope jelas, beralasan dan mencakup produk, lokasi, proses serta applicability?','Approved scope, site map, product/process list', 'NOT_AUDITED','',403),
(4,'ISO 9001:2015','4.4','Process system','Apakah proses, interaksi, kriteria, sumber daya, owner, risiko dan evaluasinya ditetapkan?','Process map, SIPOC/turtle, KPI, risk register', 'NOT_AUDITED','',404),
(5,'ISO 9001:2015','5.1','Leadership','Apakah top management menunjukkan akuntabilitas, integrasi dan customer focus?','Business plan, resource decisions, meeting and gemba evidence', 'NOT_AUDITED','',501),
(6,'ISO 9001:2015','5.2','Quality policy','Apakah kebijakan sesuai konteks, memberi kerangka sasaran, dikomunikasikan dan tersedia?','Approved policy, awareness interviews, display', 'NOT_AUDITED','',502),
(7,'ISO 9001:2015','5.3','Roles','Apakah tanggung jawab dan kewenangan ditetapkan, dipahami dan dilaporkan?','Organization chart, job descriptions, RACI', 'NOT_AUDITED','',503),
(8,'ISO 9001:2015','6.1','Risk and opportunities','Apakah risiko/peluang ditetapkan, ditangani, diintegrasikan dan efektivitasnya dinilai?','Risk register, treatment plan, effectiveness review', 'NOT_AUDITED','',601),
(9,'ISO 9001:2015','6.2','Objectives','Apakah sasaran terukur, dimonitor, dikomunikasikan dan memiliki rencana pencapaian?','Objective plan, KPI trend, owners/resources/deadlines', 'NOT_AUDITED','',602),
(10,'ISO 9001:2015','6.3','Planned changes','Apakah perubahan QMS direncanakan dengan mempertimbangkan tujuan, dampak, sumber daya dan tanggung jawab?','Change request, risk/validation, post implementation review', 'NOT_AUDITED','',603),
(11,'ISO 9001:2015','7.1','Resources','Apakah personel, infrastruktur, lingkungan, alat ukur dan knowledge memadai?','Manpower plan, maintenance, calibration, work environment, knowledge base', 'NOT_AUDITED','',701),
(12,'ISO 9001:2015','7.2','Competence','Apakah kompetensi ditetapkan dan efektivitas tindakan kompetensi dievaluasi?','Competency matrix, training/OJT tests, observation', 'NOT_AUDITED','',702),
(13,'ISO 9001:2015','7.3','Awareness','Apakah personel memahami kebijakan, sasaran, kontribusi dan konsekuensi ketidaksesuaian?','Interviews, briefing, assessment', 'NOT_AUDITED','',703),
(14,'ISO 9001:2015','7.4','Communication','Apakah what/when/with whom/how/who untuk komunikasi ditetapkan?','Communication matrix and samples', 'NOT_AUDITED','',704),
(15,'ISO 9001:2015','7.5','Documented information','Apakah pembuatan, approval, distribusi, akses, perubahan, retensi dan disposal terkendali?','Master lists, revision history, access, backup, disposal', 'NOT_AUDITED','',705),
(16,'ISO 9001:2015','8.1','Operational planning','Apakah persyaratan, kriteria, sumber daya, kontrol dan record operasi direncanakan?','Control plan, production plan, acceptance criteria', 'NOT_AUDITED','',801),
(17,'ISO 9001:2015','8.2','Customer requirements','Apakah komunikasi, penetapan, review dan perubahan requirement produk terkendali?','Contracts/PO review, specifications, change communication', 'NOT_AUDITED','',802),
(18,'ISO 9001:2015','8.3','Design and development','Jika berlaku, apakah input, control, output dan perubahan desain dikelola berbasis risiko?','Design plan, reviews, verification/validation, changes or justified exclusion', 'NOT_AUDITED','',803),
(19,'ISO 9001:2015','8.4','External providers','Apakah approval, monitoring, re-evaluation dan purchasing controls berbasis risiko?','ASL, evaluation, audit, specifications, incoming data', 'NOT_AUDITED','',804),
(20,'ISO 9001:2015','8.5','Production/service','Apakah produksi, identifikasi, customer property, preservation, post-delivery dan perubahan terkendali?','BMR, WI, traceability, storage, change records', 'NOT_AUDITED','',805),
(21,'ISO 9001:2015','8.6','Release','Apakah release dilakukan setelah acceptance criteria dipenuhi dan oleh personel berwenang?','Test results, release form, e-signature/authority', 'NOT_AUDITED','',806),
(22,'ISO 9001:2015','8.7','Nonconforming outputs','Apakah output tidak sesuai diidentifikasi, dikendalikan, didisposisi dan direkam?','Hold area/status, NCR, concession, re-verification', 'NOT_AUDITED','',807),
(23,'ISO 9001:2015','9.1','Performance evaluation','Apakah organisasi menentukan apa/metode/waktu analisis dan mengevaluasi customer satisfaction?','KPI plan, trends, complaint/survey, analysis decisions', 'NOT_AUDITED','',901),
(24,'ISO 9001:2015','9.2','Internal audit','Apakah program mempertimbangkan pentingnya proses/perubahan/hasil lalu dan auditor objektif?','Program, competence, checklist, reports, corrections', 'NOT_AUDITED','',902),
(25,'ISO 9001:2015','9.3','Management review','Apakah seluruh input ditinjau dan output mencakup improvement, changes dan resources?','Minutes with complete inputs, decisions, owners and follow-up', 'NOT_AUDITED','',903),
(26,'ISO 9001:2015','10.1','Improvement','Apakah peluang improvement dipilih untuk memenuhi requirement dan meningkatkan satisfaction?','Improvement pipeline, projects and benefits', 'NOT_AUDITED','',1001),
(27,'ISO 9001:2015','10.2','Nonconformity/CAPA','Apakah reaction, cause, similar issue review, action dan effectiveness evidence memadai?','NCR/CAPA with containment, RCA, actions and verification', 'NOT_AUDITED','',1002),
(28,'ISO 9001:2015','10.3','Continual improvement','Apakah kesesuaian, kecukupan dan efektivitas QMS terus ditingkatkan berdasarkan analisis/review?','Trends, management review, completed improvement', 'NOT_AUDITED','',1003),

(101,'ISO 22000:2018','4.1-4.4','FSMS context and processes','Apakah konteks, interested parties, scope dan proses FSMS ditetapkan serta dipelihara?','Context, parties, scope, process interaction', 'NOT_AUDITED','',401),
(102,'ISO 22000:2018','5.1-5.3','Leadership, policy and roles','Apakah leadership, food safety policy, FSTL dan kewenangan pelaporan berjalan efektif?','Policy, FST appointment, role interviews, resource decisions', 'NOT_AUDITED','',501),
(103,'ISO 22000:2018','6.1','Organizational risks/opportunities','Apakah risiko tingkat sistem—berbeda dari hazard analysis—ditetapkan dan ditangani?','Business/FSMS risk register and treatments', 'NOT_AUDITED','',601),
(104,'ISO 22000:2018','6.2','FS objectives','Apakah food safety objectives terukur, dimonitor dan memiliki action plan?','Objectives, metrics, action plan', 'NOT_AUDITED','',602),
(105,'ISO 22000:2018','6.3','Planning changes','Apakah perubahan FSMS direncanakan dengan menilai purpose, integrity, resources dan roles?','Change control and impact assessment', 'NOT_AUDITED','',603),
(106,'ISO 22000:2018','7.1','Resources and external processes','Apakah people, infrastructure, environment, external FSMS elements dan supplier controls memadai?','Resources, external expert validation, supplier controls', 'NOT_AUDITED','',701),
(107,'ISO 22000:2018','7.2-7.3','Competence and awareness','Apakah personel termasuk FST/CCP operators kompeten dan sadar dampak kegagalan?','Matrix, qualification, interviews, effectiveness', 'NOT_AUDITED','',702),
(108,'ISO 22000:2018','7.4','Communication','Apakah komunikasi eksternal/internal mencakup informasi produk, hazard, perubahan, complaint dan emergency?','Communication matrix and records', 'NOT_AUDITED','',704),
(109,'ISO 22000:2018','7.5','Documented information','Apakah dokumen/record FSMS dibuat, diperbarui, dilindungi, tersedia dan diretensi?','Document and record control samples', 'NOT_AUDITED','',705),
(110,'ISO 22000:2018','8.1','Operational control','Apakah proses untuk safe product direncanakan, dikendalikan dan perubahan/outsource dikelola?','Operational plans, criteria and records', 'NOT_AUDITED','',801),
(111,'ISO 22000:2018','8.2','PRPs','Apakah PRP dipilih sesuai sektor/site/product, disetujui FST dan diverifikasi?','PRP programs, zoning, inspection/trends', 'NOT_AUDITED','',802),
(112,'ISO 22000:2018','8.3','Traceability','Apakah hubungan lot bahan, rework, proses, produk dan distribusi bisa direkonstruksi dan diuji?','Trace test and mass balance', 'NOT_AUDITED','',803),
(113,'ISO 22000:2018','8.4','Emergency','Apakah emergency yang berdampak food safety direncanakan, diuji, direview dan dikomunikasikan?','Scenarios, contacts, drills and review', 'NOT_AUDITED','',804),
(114,'ISO 22000:2018','8.5.1','Preliminary information','Apakah karakteristik bahan, kemasan, produk akhir, intended use dan flow diagram lengkap/current?','Specifications, intended use, flow and onsite confirmation', 'NOT_AUDITED','',851),
(115,'ISO 22000:2018','8.5.2','Hazard analysis','Apakah hazard reasonably expected diidentifikasi, dinilai dengan metodologi konsisten dan kontrol dipilih?','Hazard analysis with sources, scoring and rationale', 'NOT_AUDITED','',852),
(116,'ISO 22000:2018','8.5.3','Validation of controls','Apakah kontrol/kombinasi kontrol divalidasi sebelum implementasi dan setelah perubahan?','Scientific/plant validation protocol, result and approval', 'NOT_AUDITED','',853),
(117,'ISO 22000:2018','8.5.4','Hazard control plan','Apakah CCP/OPRP memiliki limit/action criterion, monitoring, correction, responsibility dan record?','Control plan and completed records', 'NOT_AUDITED','',854),
(118,'ISO 22000:2018','8.6','Updating PRP/control plan','Apakah informasi awal, flow, PRP dan hazard control plan di-update setelah perubahan?','Review/change records and revised study', 'NOT_AUDITED','',860),
(119,'ISO 22000:2018','8.7','Monitoring/measuring control','Apakah alat/metode monitoring sesuai, dikalibrasi/diverifikasi dan dampak alat gagal dinilai?','Calibration, verification and out-of-tolerance assessment', 'NOT_AUDITED','',870),
(120,'ISO 22000:2018','8.8','Verification','Apakah verification plan menetapkan tujuan, metode, frekuensi, tanggung jawab dan analisis hasil?','Verification schedule, results and trend analysis', 'NOT_AUDITED','',880),
(121,'ISO 22000:2018','8.9','Nonconformity/product control','Apakah correction, corrective action, potentially unsafe product, release dan withdrawal/recall terkendali?','Deviation, hold/release, evaluation, recall records', 'NOT_AUDITED','',890),
(122,'ISO 22000:2018','9.1','Evaluation and analysis','Apakah monitoring data dianalisis untuk kinerja, verification, audit dan kebutuhan update?','KPI and verification analysis with actions', 'NOT_AUDITED','',901),
(123,'ISO 22000:2018','9.2','Internal audit','Apakah audit mencakup ISO, PRP sektor dan additional FSSC sesuai risiko?','Risk-based program and complete criteria coverage', 'NOT_AUDITED','',902),
(124,'ISO 22000:2018','9.3','Management review','Apakah FSMS performance, changes, emergency/recall, communication dan resource needs ditinjau?','Complete review minutes and action follow-up', 'NOT_AUDITED','',903),
(125,'ISO 22000:2018','10.1-10.3','Improvement and update','Apakah NC/CAPA, continual improvement dan update FSMS dilakukan sistematis?','CAPA, improvement, annual/triggered FSMS update', 'NOT_AUDITED','',1001),

(201,'FSSC 22000 V6','2.5.1','Services and purchased materials','Apakah laboratorium, emergency purchase dan supplier specification/review dikendalikan sesuai requirement?','Lab competence, emergency purchase, specification review', 'NOT_AUDITED','',251),
(202,'FSSC 22000 V6','2.5.2','Product labeling/printed materials','Apakah label memenuhi legal/customer, klaim tervalidasi dan printed materials terlacak?','Artwork approval, legal review, claim evidence, reconciliation', 'NOT_AUDITED','',252),
(203,'FSSC 22000 V6','2.5.3','Food defense','Apakah threat assessment dan mitigation plan mencakup scope serta dipelihara oleh tim kompeten?','Threat assessment, plan, drills, access checks', 'NOT_AUDITED','',253),
(204,'FSSC 22000 V6','2.5.4','Food fraud mitigation','Apakah vulnerability assessment dan mitigation plan mencakup bahan/proses/produk?','Vulnerability assessment, horizon scan, tests/actions', 'NOT_AUDITED','',254),
(205,'FSSC 22000 V6','2.5.5','Logo use','Apakah logo/claim FSSC digunakan hanya dengan cara yang diizinkan?','Packaging, website, stationery and claim review', 'NOT_AUDITED','',255),
(206,'FSSC 22000 V6','2.5.6','Allergen management','Apakah daftar, risk assessment, cross-contact controls, validation/verification dan training tersedia?','Allergen matrix, zoning, label/rework/cleaning records', 'NOT_AUDITED','',256),
(207,'FSSC 22000 V6','2.5.7','Environmental monitoring','Apakah program berbasis risiko memuat target, lokasi, metode, frekuensi, trend dan tindakan?','EMP rationale, map, results, trends, vector swabs', 'NOT_AUDITED','',257),
(208,'FSSC 22000 V6','2.5.8','Food safety and quality culture','Apakah objectives/plan budaya mencakup komunikasi, training, feedback, engagement dan measurement?','Culture plan, survey, observations, management review', 'NOT_AUDITED','',258),
(209,'FSSC 22000 V6','2.5.9','Quality control','Apakah quality parameters, release, quantity control, calibration dan objectives dikelola?','Quality specs, QC plan, release, weight/volume records', 'NOT_AUDITED','',259),
(210,'FSSC 22000 V6','2.5.10','Transport/storage/warehousing','Apakah FEFO/FIFO, tanker, transport dan kondisi gudang sesuai kategori?','Warehouse/vehicle checks, stock rotation, tank cleaning', 'NOT_AUDITED','',2510),
(211,'FSSC 22000 V6','2.5.11','Cross-contamination and foreign matter','Apakah risk assessment dan detection/removal equipment termasuk breakage management efektif?','Foreign material risk, detector validation/checks, glass register', 'NOT_AUDITED','',2511),
(212,'FSSC 22000 V6','2.5.12','PRP verification','Apakah inspeksi rutin site/PRP dilakukan berbasis risiko dan menghasilkan tindakan?','GMP inspection schedule, reports, trends and CAPA', 'NOT_AUDITED','',2512),
(213,'FSSC 22000 V6','2.5.13','Product design/development','Apakah produk/proses baru menilai hazard, shelf life, equipment, trial dan perubahan FSMS?','NPD stage gate, trials, shelf life and HACCP update', 'NOT_AUDITED','',2513),
(214,'FSSC 22000 V6','2.5.14','Health status','Apakah proses health screening/medical checks sesuai hukum dan risiko?','Health declaration, medical policy, confidentiality controls', 'NOT_AUDITED','',2514),
(215,'FSSC 22000 V6','2.5.15','Equipment management','Apakah pembelian/perubahan equipment memiliki hygienic design specification, risk assessment dan commissioning?','URS, design review, FAT/SAT, validation, change records', 'NOT_AUDITED','',2515),
(216,'FSSC 22000 V6','2.5.16','Food loss and waste','Apakah policy/objectives, controls dan disposition donation/by-product mencegah food safety impact?','Policy, baseline/KPI, donation controls, waste records', 'NOT_AUDITED','',2516),
(217,'FSSC 22000 V6','2.5.17','Communication requirements','Apakah serious events dan perubahan certification information dikomunikasikan tepat waktu?','Incident escalation, CB/regulator communication log', 'NOT_AUDITED','',2517),
(218,'FSSC 22000 V6','2.5.18','Multi-site certification','Jika berlaku, apakah central function, internal audit dan sampling controls memenuhi scheme?','Central control, site audit and competence records or N/A rationale', 'NOT_AUDITED','',2518);
