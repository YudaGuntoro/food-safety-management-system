-- Productized FSMS operational workspaces.
-- These records provide representative data for sanitation/EMP, allergen/label,
-- and laboratory/release modules while preserving the shared action backbone.

INSERT IGNORE INTO qms_register_items
(category,reference_number,title,description,department,owner,status,priority,likelihood,severity,risk_score,root_cause,correction,corrective_action,verification,metadata_json,due_date,closed_at)
VALUES
('SANITATION','SAN-2026-041','Pre-op filler line 2',
 'Visual inspection and ATP verification after CIP; one gasket required reclean before line release.',
 'Sanitation','Sanitation Leader','VERIFICATION','HIGH',2,4,8,
 'The gasket was not fully exposed during the routine cycle.',
 'Dismantle gasket, reclean, repeat ATP, and keep the line on hold.',
 'Add the dismantling point to the illustrated SSOP and pre-op standard.',
 'QA releases the line only after visual and ATP acceptance.',
 '{"area":"Filler Line 2","program":"PRE_OP","method":"ATP","initialResult":"FAIL","retestResult":"PASS"}',
 DATE_ADD(UTC_TIMESTAMP(), INTERVAL 1 DAY),NULL),

('SANITATION','EMP-2026-027','Zone 3 drain trend alert',
 'Three consecutive elevated indicator counts triggered vector sampling and intensified cleaning.',
 'Quality Assurance','Microbiology Manager','IN_PROGRESS','HIGH',3,4,12,
 'Moisture accumulation and an inaccessible drain cover created a potential harborage point.',
 'Cordon area, deep clean, sanitize, and collect vector swabs before restart.',
 'Improve drain design, update zoning map, and increase temporary sampling frequency.',
 'Three consecutive satisfactory sampling rounds and QA trend approval.',
 '{"area":"Packing Line 1","program":"EMP","zone":3,"organism":"Enterobacteriaceae","vectorSwabs":8}',
 DATE_ADD(UTC_TIMESTAMP(), INTERVAL 7 DAY),NULL),

('ALLERGEN','ALG-2026-014','Milk to non-milk changeover - line 1',
 'Line clearance, validated cleaning, allergen swab, artwork verification, barcode challenge, and reconciliation.',
 'Quality Assurance','Allergen Coordinator','APPROVED','CRITICAL',1,5,5,
 '','','Maintain the validated cleaning matrix and independent label verification.',
 'Allergen swab negative; barcode challenge passed; label reconciliation 100 percent.',
 '{"fromAllergen":"MILK","toClaim":"NON_MILK","line":"Line 1","swab":"NEGATIVE","barcodeChallenge":"PASS"}',
 UTC_TIMESTAMP(),UTC_TIMESTAMP()),

('ALLERGEN','LBL-2026-032','First-off artwork verification - cream sauce',
 'First-off label was checked against approved artwork, formulation, legal text, allergen declaration, lot, and expiry.',
 'Packaging','Line QC','CLOSED','CRITICAL',1,5,5,
 '','','Retain first, middle, and last-off label samples with the batch record.',
 'Independent check complete; issued and returned quantities reconciled.',
 '{"sku":"CRM-500","artworkRevision":"07","allergens":["MILK"],"reconciliation":100}',
 UTC_TIMESTAMP(),UTC_TIMESTAMP()),

('LAB_RELEASE','REL-2026-188','Release batch SCE-260704-A',
 'Review of pH, viscosity, microbiology, net content, seal integrity, and complete CCP records.',
 'Laboratory','Authorized Releaser','APPROVED','HIGH',1,4,4,
 '','','',
 'All acceptance criteria passed and the QC Manager approved electronic release.',
 '{"batch":"SCE-260704-A","disposition":"RELEASED","coa":"COA-260704-188","testsPassed":8,"testsTotal":8}',
 UTC_TIMESTAMP(),UTC_TIMESTAMP()),

('LAB_RELEASE','OOS-2026-006','Finished product viscosity above specification',
 'Initial result exceeded the approved finished-product specification and the batch remains on hold.',
 'Laboratory','Laboratory Manager','IN_PROGRESS','HIGH',3,3,9,
 'Investigation in progress; analyst, instrument, sample, method, and manufacturing causes are being assessed.',
 'Place batch and related WIP on electronic hold; preserve sample and raw data.',
 'Complete phase I laboratory review before any justified retest; escalate confirmed OOS to production investigation.',
 'Independent QA review of investigation, disposition, and any CAPA.',
 '{"batch":"CRM-260704-B","test":"Viscosity","result":4850,"upperLimit":4500,"unit":"cP","hold":true}',
 DATE_ADD(UTC_TIMESTAMP(), INTERVAL 5 DAY),NULL);
