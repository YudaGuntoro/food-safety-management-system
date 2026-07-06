INSERT IGNORE INTO qms_register_items
(category, reference_number, title, description, department, owner, status, priority,
 likelihood, severity, risk_score, root_cause, correction, corrective_action, verification,
 metadata_json, due_date, closed_at)
VALUES
('CAR','CAR-2026-001','Perbaikan kontrol verifikasi label',
 'Corrective action diterbitkan setelah investigasi NCR salah label menemukan kelemahan line clearance.',
 'Packaging','Packaging Manager','IN_PROGRESS','HIGH',3,5,15,
 'Verifikasi label masih berbasis visual tanpa pemindaian kode dan independent check.',
 'Tahan material label aktif, lakukan rekonsiliasi, dan ulangi line clearance.',
 'Pasang barcode verification, revisi WI line clearance, dan kualifikasi ulang operator.',
 'Audit efektivitas tiga batch dan tiga changeover tanpa deviasi.',
 '{}','2026-07-16',NULL);
