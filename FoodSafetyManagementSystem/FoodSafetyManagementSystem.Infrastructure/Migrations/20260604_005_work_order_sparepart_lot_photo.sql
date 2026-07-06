SET @lot_number_column_exists := (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'work_order_spareparts'
      AND COLUMN_NAME = 'lot_number'
);

SET @add_lot_number_sql := IF(
    @lot_number_column_exists = 0,
    'ALTER TABLE work_order_spareparts ADD COLUMN lot_number VARCHAR(120) NULL AFTER qty_used',
    'SELECT 1'
);

PREPARE add_lot_number_stmt FROM @add_lot_number_sql;
EXECUTE add_lot_number_stmt;
DEALLOCATE PREPARE add_lot_number_stmt;

SET @photo_id_column_exists := (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'work_order_spareparts'
      AND COLUMN_NAME = 'photo_id'
);

SET @add_photo_id_sql := IF(
    @photo_id_column_exists = 0,
    'ALTER TABLE work_order_spareparts ADD COLUMN photo_id INT NULL AFTER lot_number',
    'SELECT 1'
);

PREPARE add_photo_id_stmt FROM @add_photo_id_sql;
EXECUTE add_photo_id_stmt;
DEALLOCATE PREPARE add_photo_id_stmt;

SET @photo_id_index_exists := (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'work_order_spareparts'
      AND INDEX_NAME = 'ix_work_order_spareparts_photo_id'
);

SET @add_photo_id_index_sql := IF(
    @photo_id_index_exists = 0,
    'ALTER TABLE work_order_spareparts ADD KEY ix_work_order_spareparts_photo_id (photo_id)',
    'SELECT 1'
);

PREPARE add_photo_id_index_stmt FROM @add_photo_id_index_sql;
EXECUTE add_photo_id_index_stmt;
DEALLOCATE PREPARE add_photo_id_index_stmt;

SET @photo_id_fk_exists := (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'work_order_spareparts'
      AND CONSTRAINT_NAME = 'fk_wo_spareparts_photos'
);

SET @add_photo_id_fk_sql := IF(
    @photo_id_fk_exists = 0,
    'ALTER TABLE work_order_spareparts ADD CONSTRAINT fk_wo_spareparts_photos FOREIGN KEY (photo_id) REFERENCES work_order_photos(id) ON DELETE SET NULL',
    'SELECT 1'
);

PREPARE add_photo_id_fk_stmt FROM @add_photo_id_fk_sql;
EXECUTE add_photo_id_fk_stmt;
DEALLOCATE PREPARE add_photo_id_fk_stmt;
