CREATE TABLE IF NOT EXISTS qms_departments (
    id INT NOT NULL AUTO_INCREMENT,
    department_code VARCHAR(40) NOT NULL,
    department_name VARCHAR(120) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY ux_qms_departments_code (department_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT IGNORE INTO qms_departments (department_code, department_name) VALUES
('TOP_MGMT','Top Management'),
('PROCUREMENT','Procurement'),
('WAREHOUSE','Warehouse'),
('PRODUCTION','Production'),
('SANITATION','Sanitation'),
('FOOD_SAFETY','Food Safety Team'),
('QC','Quality Control'),
('DISTRIBUTION','Distribution'),
('CROSS_FUNCTIONAL','Cross-functional'),
('LABORATORY','Laboratory'),
('ENGINEERING','Engineering'),
('PACKAGING','Packaging'),
('SECURITY','Security'),
('ALL_DEPARTMENTS','All Departments');

CREATE TABLE IF NOT EXISTS qms_audit_program_departments (
    audit_program_id INT NOT NULL,
    department_id INT NOT NULL,
    PRIMARY KEY (audit_program_id, department_id),
    CONSTRAINT fk_qms_audit_program_departments_program
        FOREIGN KEY (audit_program_id) REFERENCES qms_audit_programs(id),
    CONSTRAINT fk_qms_audit_program_departments_department
        FOREIGN KEY (department_id) REFERENCES qms_departments(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS qms_audit_executions (
    id INT NOT NULL AUTO_INCREMENT,
    audit_program_id INT NOT NULL,
    execution_number INT NOT NULL DEFAULT 1,
    actual_start_date DATE NULL,
    actual_end_date DATE NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'PLANNED',
    notes TEXT NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY ux_qms_audit_execution_number (audit_program_id, execution_number),
    CONSTRAINT fk_qms_audit_executions_program
        FOREIGN KEY (audit_program_id) REFERENCES qms_audit_programs(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS qms_audit_execution_auditors (
    audit_execution_id INT NOT NULL,
    user_id INT NOT NULL,
    assignment_role VARCHAR(20) NOT NULL DEFAULT 'MEMBER',
    PRIMARY KEY (audit_execution_id, user_id),
    CONSTRAINT fk_qms_audit_execution_auditors_execution
        FOREIGN KEY (audit_execution_id) REFERENCES qms_audit_executions(id),
    CONSTRAINT fk_qms_audit_execution_auditors_user
        FOREIGN KEY (user_id) REFERENCES users(Id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT IGNORE INTO qms_audit_program_departments (audit_program_id, department_id)
SELECT program.id, department.id
FROM (
    SELECT 'AUD-2026-01' audit_code, 'TOP_MGMT' department_code
    UNION ALL SELECT 'AUD-2026-02', 'PROCUREMENT'
    UNION ALL SELECT 'AUD-2026-02', 'WAREHOUSE'
    UNION ALL SELECT 'AUD-2026-03', 'PRODUCTION'
    UNION ALL SELECT 'AUD-2026-03', 'SANITATION'
    UNION ALL SELECT 'AUD-2026-04', 'FOOD_SAFETY'
    UNION ALL SELECT 'AUD-2026-05', 'PRODUCTION'
    UNION ALL SELECT 'AUD-2026-05', 'QC'
    UNION ALL SELECT 'AUD-2026-06', 'WAREHOUSE'
    UNION ALL SELECT 'AUD-2026-06', 'DISTRIBUTION'
    UNION ALL SELECT 'AUD-2026-07', 'CROSS_FUNCTIONAL'
    UNION ALL SELECT 'AUD-2026-08', 'LABORATORY'
    UNION ALL SELECT 'AUD-2026-08', 'ENGINEERING'
    UNION ALL SELECT 'AUD-2026-09', 'PRODUCTION'
    UNION ALL SELECT 'AUD-2026-09', 'PACKAGING'
    UNION ALL SELECT 'AUD-2026-10', 'SECURITY'
    UNION ALL SELECT 'AUD-2026-10', 'PROCUREMENT'
    UNION ALL SELECT 'AUD-2026-11', 'ALL_DEPARTMENTS'
    UNION ALL SELECT 'AUD-2026-12', 'ALL_DEPARTMENTS'
) mapping
JOIN qms_audit_programs program ON program.audit_code = mapping.audit_code
JOIN qms_departments department ON department.department_code = mapping.department_code;

INSERT IGNORE INTO qms_audit_executions
(audit_program_id, execution_number, actual_start_date, actual_end_date, status, notes)
SELECT id, 1, actual_start_date, actual_end_date, status, ''
FROM qms_audit_programs
WHERE actual_start_date IS NOT NULL OR actual_end_date IS NOT NULL;

INSERT IGNORE INTO qms_audit_execution_auditors
(audit_execution_id, user_id, assignment_role)
SELECT execution.id,
       CASE program.audit_code
           WHEN 'AUD-2026-01' THEN 1
           WHEN 'AUD-2026-02' THEN 2
           WHEN 'AUD-2026-03' THEN 3
           WHEN 'AUD-2026-04' THEN 4
           WHEN 'AUD-2026-05' THEN 5
           ELSE 6
       END,
       'LEAD'
FROM qms_audit_executions execution
JOIN qms_audit_programs program ON program.id = execution.audit_program_id;

ALTER TABLE qms_audit_programs
    DROP INDEX ix_qms_audit_program_year_date,
    CHANGE COLUMN planned_date planned_start_date DATE NOT NULL,
    ADD COLUMN planned_end_date DATE NULL AFTER planned_start_date,
    DROP COLUMN actual_start_date,
    DROP COLUMN actual_end_date,
    DROP COLUMN status,
    DROP COLUMN lead_auditor,
    DROP COLUMN auditee,
    ADD KEY ix_qms_audit_program_year_start (audit_year, planned_start_date);

UPDATE qms_audit_programs
SET planned_end_date = planned_start_date
WHERE planned_end_date IS NULL;
