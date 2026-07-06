CREATE TABLE IF NOT EXISTS qms_audit_programs (
    id INT NOT NULL AUTO_INCREMENT,
    audit_code VARCHAR(40) NOT NULL,
    audit_name VARCHAR(180) NOT NULL,
    audit_year INT NOT NULL,
    planned_date DATE NOT NULL,
    actual_start_date DATE NULL,
    actual_end_date DATE NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'PLANNED',
    lead_auditor VARCHAR(150) NOT NULL DEFAULT '',
    auditee VARCHAR(180) NOT NULL DEFAULT '',
    scope TEXT NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY ux_qms_audit_program_code (audit_code),
    KEY ix_qms_audit_program_year_date (audit_year, planned_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT IGNORE INTO qms_audit_programs
(audit_code, audit_name, audit_year, planned_date, actual_start_date, actual_end_date, status, lead_auditor, auditee, scope)
VALUES
('AUD-2026-01','IMS & Leadership',2026,'2026-01-15','2026-01-16','2026-01-16','COMPLETED','QA Manager','Top Management','Context, leadership, policy, objectives, management review'),
('AUD-2026-02','Supplier / Incoming',2026,'2026-02-12','2026-02-13','2026-02-13','COMPLETED','Supplier Quality Lead','Procurement & Warehouse','Supplier approval, purchasing, incoming inspection and traceability'),
('AUD-2026-03','PRP / GMP',2026,'2026-03-17','2026-03-18','2026-03-18','COMPLETED','Food Safety Team Leader','Production & Sanitation','GMP, GHP, SSOP, pest control and personal hygiene'),
('AUD-2026-04','HACCP / CCP',2026,'2026-04-14','2026-04-14','2026-04-15','COMPLETED','Lead Food Safety Auditor','Food Safety Team','Hazard analysis, validation, CCP and OPRP implementation'),
('AUD-2026-05','Production / QC',2026,'2026-05-19','2026-05-20','2026-05-20','COMPLETED','QA Internal Auditor','Production & Quality Control','Production controls, inspection, release and nonconforming output'),
('AUD-2026-06','Warehouse / Trace',2026,'2026-06-16','2026-06-17','2026-06-17','COMPLETED','QA Internal Auditor','Warehouse & Distribution','Storage, FEFO, traceability, mass balance and distribution'),
('AUD-2026-07','FSSC Additional',2026,'2026-07-15',NULL,NULL,'PLANNED','Lead Food Safety Auditor','Cross-functional','FSSC 22000 Version 6 additional requirements'),
('AUD-2026-08','Laboratory / Calibration',2026,'2026-08-18',NULL,NULL,'PLANNED','QA Internal Auditor','Laboratory & Engineering','Laboratory controls, sampling, calibration and verification'),
('AUD-2026-09','Allergen / Label',2026,'2026-09-15',NULL,NULL,'PLANNED','Food Safety Team Leader','Production & Packaging','Allergen management, label control and printed materials'),
('AUD-2026-10','Food Defense / Fraud',2026,'2026-10-13',NULL,NULL,'PLANNED','Food Defense Coordinator','Security & Procurement','Threat assessment, vulnerability assessment and mitigation'),
('AUD-2026-11','Full System Audit',2026,'2026-11-10',NULL,NULL,'PLANNED','Lead Internal Auditor','All Departments','ISO 9001, ISO 22000 and FSSC 22000 full system coverage'),
('AUD-2026-12','CAPA Effectiveness',2026,'2026-12-08',NULL,NULL,'PLANNED','QA Manager','All Process Owners','Closure and effectiveness verification of NCR, CAR and CAPA');
