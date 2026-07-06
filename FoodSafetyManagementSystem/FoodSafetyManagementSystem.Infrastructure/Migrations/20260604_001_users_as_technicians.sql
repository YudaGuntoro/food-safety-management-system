-- Use users with role TECHNICIAN as the technician roster.
-- Password for each seeded technician user is the same as the username.

INSERT INTO users
(username, full_name, email, phone, role, status, password_hash, password_salt, created_at, updated_at)
VALUES
('tech-andi', 'Andi Wijaya', 'andi.wijaya@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', 'tAi+WY/wA1DKfF03L5QsNyhhGk3mOtbTXc+ewdARcRQ=', 'N51id4+9hjIkBcNirDKyBg==', NOW(), NOW()),
('tech-budi', 'Budi Santoso', 'budi.santoso@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', 'TumDpvk25BmatoWoOwqxk8ooQKuEpassK1liSqxGE+E=', 'RolIccoG/7r99dE8miXhtw==', NOW(), NOW()),
('tech-citra', 'Citra Lestari', 'citra.lestari@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', '/gpiqDl3AEGwik+E2FVM4duB6uFZfP2al9lGr7WJzHY=', 'zW8R2fK+qAqy+J6giQB8eA==', NOW(), NOW()),
('tech-dedi', 'Dedi Kurniawan', 'dedi.kurniawan@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', '9/9lq93+eIFBJOpKGCbsdprK8NxGMbHRAnmXDNuXbSU=', 'O6b/4CpqX01Dcnf8VmKRzA==', NOW(), NOW()),
('tech-eka', 'Eka Prasetyo', 'eka.prasetyo@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', 'yzW38uhxolESat3tXORNOky9S+VM4NkqS+BebUYZedg=', 'H+d/oXelsVOIBz69gG2KZQ==', NOW(), NOW()),
('tech-fajar', 'Fajar Nugroho', 'fajar.nugroho@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', '6iPcCij5KJ1jxd9JbWxSqhwpWQET+Rs5q1sQGx2Oqvg=', 'W+fSRbBufj2n52aeoRq33A==', NOW(), NOW()),
('tech-gita', 'Gita Permata', 'gita.permata@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', 'BDneayW6ZqWXBKpv3fkaTPoaMK81IfoTjJLDJpjL16A=', 'gWTVi7aQjFFE3jV2EG264A==', NOW(), NOW()),
('tech-hendra', 'Hendra Saputra', 'hendra.saputra@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', 'iJoCMUWyPp5sE+BRfQwbyOZsxqHvRX8LZUBg3TOPL60=', 'eiQIfu0oUBCWIQDqCEHZwg==', NOW(), NOW()),
('tech-intan', 'Intan Maharani', 'intan.maharani@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', 'hsSRw3mfPO6C6WOy6u3HSkR9rULQK+zrGxvj1AXppTI=', '3pj0hpKos8kFzQtJRNgcdQ==', NOW(), NOW()),
('tech-joko', 'Joko Firmansyah', 'joko.firmansyah@cmms.local', NULL, 'TECHNICIAN', 'ACTIVE', '49F5W0F0EeGyiW19H1H4YIqf23I+5J2D6c5N0rlOs4M=', 'vcPpAHDVvXQALL3/+IDgeg==', NOW(), NOW())
ON DUPLICATE KEY UPDATE
full_name = VALUES(full_name),
email = VALUES(email),
phone = VALUES(phone),
role = VALUES(role),
status = VALUES(status),
password_hash = VALUES(password_hash),
password_salt = VALUES(password_salt),
updated_at = NOW();

SET @technicians_exists := (
    SELECT COUNT(*)
    FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'technicians'
);

SET @assigned_to_fk_name := (
    SELECT CONSTRAINT_NAME
    FROM information_schema.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'work_orders'
      AND COLUMN_NAME = 'assigned_to'
      AND REFERENCED_TABLE_NAME IS NOT NULL
    LIMIT 1
);

SET @drop_assigned_to_fk_sql := IF(
    @assigned_to_fk_name IS NULL,
    'SELECT 1',
    CONCAT('ALTER TABLE work_orders DROP FOREIGN KEY `', @assigned_to_fk_name, '`')
);
PREPARE stmt FROM @drop_assigned_to_fk_sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

CREATE TEMPORARY TABLE IF NOT EXISTS tmp_work_order_user_assignments (
    work_order_id INT PRIMARY KEY,
    user_id INT NULL
);

TRUNCATE TABLE tmp_work_order_user_assignments;

SET @map_assignments_sql := IF(
    @technicians_exists = 0,
    'SELECT 1',
    'INSERT INTO tmp_work_order_user_assignments (work_order_id, user_id)
     SELECT wo.id, MIN(u.id)
     FROM work_orders wo
     JOIN technicians t ON t.id = wo.assigned_to
     JOIN users u ON u.role = ''TECHNICIAN''
       AND u.status = ''ACTIVE''
       AND (
           LOWER(u.email) = LOWER(t.email)
           OR LOWER(u.full_name) = LOWER(t.name)
           OR LOWER(u.username) = LOWER(t.employee_no)
       )
     WHERE wo.assigned_to IS NOT NULL
     GROUP BY wo.id'
);
PREPARE stmt FROM @map_assignments_sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @remap_assignments_sql := IF(
    @technicians_exists = 0,
    'SELECT 1',
    'UPDATE work_orders wo
     LEFT JOIN tmp_work_order_user_assignments mapped ON mapped.work_order_id = wo.id
     SET wo.assigned_to = mapped.user_id
     WHERE wo.assigned_to IS NOT NULL'
);
PREPARE stmt FROM @remap_assignments_sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

DROP TEMPORARY TABLE IF EXISTS tmp_work_order_user_assignments;

UPDATE work_orders wo
LEFT JOIN users u
  ON u.id = wo.assigned_to
 AND u.role = 'TECHNICIAN'
 AND u.status = 'ACTIVE'
SET wo.assigned_to = NULL
WHERE wo.assigned_to IS NOT NULL
  AND u.id IS NULL;

SET @drop_technicians_sql := IF(
    @technicians_exists = 0,
    'SELECT 1',
    'DROP TABLE technicians'
);
PREPARE stmt FROM @drop_technicians_sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

ALTER TABLE work_orders
ADD CONSTRAINT fk_work_orders_assigned_user
FOREIGN KEY (assigned_to) REFERENCES users(id)
ON DELETE SET NULL;
