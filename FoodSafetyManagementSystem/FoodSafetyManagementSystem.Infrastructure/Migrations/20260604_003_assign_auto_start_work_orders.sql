-- New Work Order flow: Assign immediately starts the job.
-- Existing ASSIGNED work orders are moved to IN_PROGRESS and receive server-side start timestamps.

SET @assigned_status_id := (
    SELECT id
    FROM work_order_statuses
    WHERE code = 'ASSIGNED'
    LIMIT 1
);

SET @in_progress_status_id := (
    SELECT id
    FROM work_order_statuses
    WHERE code = 'IN_PROGRESS'
    LIMIT 1
);

UPDATE work_orders
SET status_id = @in_progress_status_id,
    scheduled_at = COALESCE(scheduled_at, NOW()),
    started_at = COALESCE(started_at, NOW()),
    repair_start = COALESCE(repair_start, started_at, NOW()),
    updated_at = NOW()
WHERE @assigned_status_id IS NOT NULL
  AND @in_progress_status_id IS NOT NULL
  AND status_id = @assigned_status_id
  AND assigned_to IS NOT NULL;

UPDATE problem_reports pr
JOIN work_orders wo ON wo.problem_report_id = pr.id
SET pr.status_id = @in_progress_status_id,
    pr.updated_at = NOW()
WHERE @in_progress_status_id IS NOT NULL
  AND wo.status_id = @in_progress_status_id;
