-- Spare Part Lifecycle Management
-- Adds new lifecycle tables only. Existing CMMS tables are not altered.

CREATE TABLE IF NOT EXISTS spare_part_lifecycle_standards (
    id INT NOT NULL AUTO_INCREMENT,
    sparepart_id INT NOT NULL,
    manufacturer VARCHAR(150) NULL,
    standard_lifetime_type VARCHAR(40) NOT NULL DEFAULT 'DAY_BASED',
    expected_lifetime_day INT NULL,
    expected_lifetime_hour DECIMAL(18,2) NULL,
    warning_threshold_percentage DECIMAL(5,2) NOT NULL DEFAULT 70.00,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_spare_part_lifecycle_standards_sparepart (sparepart_id),
    CONSTRAINT fk_spare_part_lifecycle_standards_sparepart
        FOREIGN KEY (sparepart_id) REFERENCES spareparts(id)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS spare_part_asset_mappings (
    id INT NOT NULL AUTO_INCREMENT,
    asset_id INT NOT NULL,
    sparepart_id INT NOT NULL,
    installed_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    installed_by VARCHAR(150) NULL,
    runtime_at_installation DECIMAL(18,2) NULL,
    notes TEXT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY ix_spare_part_asset_mappings_asset_sparepart_active (asset_id, sparepart_id, is_active),
    CONSTRAINT fk_spare_part_asset_mappings_asset
        FOREIGN KEY (asset_id) REFERENCES assets(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_spare_part_asset_mappings_sparepart
        FOREIGN KEY (sparepart_id) REFERENCES spareparts(id)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS spare_part_replacement_histories (
    id INT NOT NULL AUTO_INCREMENT,
    asset_id INT NOT NULL,
    sparepart_id INT NOT NULL,
    replacement_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    quantity DECIMAL(18,2) NOT NULL DEFAULT 1.00,
    technician VARCHAR(150) NULL,
    work_order_id INT NULL,
    reason VARCHAR(150) NULL,
    notes TEXT NULL,
    runtime_at_replacement DECIMAL(18,2) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY ix_spare_part_replacement_histories_asset_sparepart_date (asset_id, sparepart_id, replacement_date),
    KEY ix_spare_part_replacement_histories_work_order (work_order_id),
    CONSTRAINT fk_spare_part_replacement_histories_asset
        FOREIGN KEY (asset_id) REFERENCES assets(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_spare_part_replacement_histories_sparepart
        FOREIGN KEY (sparepart_id) REFERENCES spareparts(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_spare_part_replacement_histories_work_order
        FOREIGN KEY (work_order_id) REFERENCES work_orders(id)
        ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS spare_part_lifecycles (
    id INT NOT NULL AUTO_INCREMENT,
    asset_id INT NOT NULL,
    sparepart_id INT NOT NULL,
    last_replacement_date DATETIME NULL,
    last_replaced_by VARCHAR(150) NULL,
    runtime_at_replacement DECIMAL(18,2) NULL,
    current_age DECIMAL(18,2) NULL,
    remaining_life DECIMAL(18,2) NULL,
    health_percentage DECIMAL(5,2) NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'UNKNOWN',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_spare_part_lifecycles_asset_sparepart (asset_id, sparepart_id),
    CONSTRAINT fk_spare_part_lifecycles_asset
        FOREIGN KEY (asset_id) REFERENCES assets(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_spare_part_lifecycles_sparepart
        FOREIGN KEY (sparepart_id) REFERENCES spareparts(id)
        ON DELETE CASCADE
);

INSERT IGNORE INTO spare_part_lifecycle_standards
(sparepart_id, manufacturer, standard_lifetime_type, expected_lifetime_day, expected_lifetime_hour, warning_threshold_percentage, created_at, updated_at)
SELECT id, supplier, 'DAY_BASED', 180, NULL, 70.00, NOW(), NOW()
FROM spareparts;

INSERT INTO spare_part_asset_mappings
(asset_id, sparepart_id, installed_date, installed_by, runtime_at_installation, notes, is_active, created_at, updated_at)
SELECT
    wo.asset_id,
    usage_data.sparepart_id,
    MIN(usage_data.used_at),
    SUBSTRING_INDEX(GROUP_CONCAT(usage_data.used_by ORDER BY usage_data.used_at SEPARATOR ','), ',', 1),
    NULL,
    'Backfilled from historical work order sparepart usage.',
    1,
    NOW(),
    NOW()
FROM work_order_spareparts usage_data
JOIN work_orders wo ON wo.id = usage_data.work_order_id
LEFT JOIN spare_part_asset_mappings existing
    ON existing.asset_id = wo.asset_id
   AND existing.sparepart_id = usage_data.sparepart_id
   AND existing.is_active = 1
WHERE existing.id IS NULL
GROUP BY wo.asset_id, usage_data.sparepart_id;

INSERT INTO spare_part_replacement_histories
(asset_id, sparepart_id, replacement_date, quantity, technician, work_order_id, reason, notes, runtime_at_replacement, created_at)
SELECT
    wo.asset_id,
    usage_data.sparepart_id,
    usage_data.used_at,
    usage_data.qty_used,
    usage_data.used_by,
    usage_data.work_order_id,
    'WORK_ORDER_SPAREPART_USAGE',
    'Backfilled from work order sparepart usage.',
    NULL,
    NOW()
FROM work_order_spareparts usage_data
JOIN work_orders wo ON wo.id = usage_data.work_order_id
LEFT JOIN spare_part_replacement_histories existing
    ON existing.asset_id = wo.asset_id
   AND existing.sparepart_id = usage_data.sparepart_id
   AND existing.work_order_id = usage_data.work_order_id
   AND existing.replacement_date = usage_data.used_at
WHERE existing.id IS NULL;

INSERT INTO spare_part_lifecycles
(asset_id, sparepart_id, last_replacement_date, last_replaced_by, runtime_at_replacement, current_age, remaining_life, health_percentage, status, updated_at)
SELECT
    mapping.asset_id,
    mapping.sparepart_id,
    COALESCE(latest.replacement_date, mapping.installed_date),
    COALESCE(latest.technician, mapping.installed_by),
    latest.runtime_at_replacement,
    DATEDIFF(CURDATE(), DATE(COALESCE(latest.replacement_date, mapping.installed_date))),
    standard.expected_lifetime_day - DATEDIFF(CURDATE(), DATE(COALESCE(latest.replacement_date, mapping.installed_date))),
    ROUND(DATEDIFF(CURDATE(), DATE(COALESCE(latest.replacement_date, mapping.installed_date))) / standard.expected_lifetime_day * 100, 2),
    CASE
        WHEN ROUND(DATEDIFF(CURDATE(), DATE(COALESCE(latest.replacement_date, mapping.installed_date))) / standard.expected_lifetime_day * 100, 2) >= 100 THEN 'OVERDUE'
        WHEN ROUND(DATEDIFF(CURDATE(), DATE(COALESCE(latest.replacement_date, mapping.installed_date))) / standard.expected_lifetime_day * 100, 2) >= 90 THEN 'CRITICAL'
        WHEN ROUND(DATEDIFF(CURDATE(), DATE(COALESCE(latest.replacement_date, mapping.installed_date))) / standard.expected_lifetime_day * 100, 2) >= standard.warning_threshold_percentage THEN 'WARNING'
        ELSE 'NORMAL'
    END,
    NOW()
FROM spare_part_asset_mappings mapping
JOIN spare_part_lifecycle_standards standard ON standard.sparepart_id = mapping.sparepart_id
LEFT JOIN (
    SELECT ranked.*
    FROM (
        SELECT history.*,
               ROW_NUMBER() OVER (PARTITION BY history.asset_id, history.sparepart_id ORDER BY history.replacement_date DESC, history.id DESC) AS rn
        FROM spare_part_replacement_histories history
    ) ranked
    WHERE ranked.rn = 1
) latest ON latest.asset_id = mapping.asset_id AND latest.sparepart_id = mapping.sparepart_id
WHERE mapping.is_active = 1
  AND standard.standard_lifetime_type = 'DAY_BASED'
  AND standard.expected_lifetime_day IS NOT NULL
ON DUPLICATE KEY UPDATE
last_replacement_date = VALUES(last_replacement_date),
last_replaced_by = VALUES(last_replaced_by),
runtime_at_replacement = VALUES(runtime_at_replacement),
current_age = VALUES(current_age),
remaining_life = VALUES(remaining_life),
health_percentage = VALUES(health_percentage),
status = VALUES(status),
updated_at = NOW();
