
BEGIN;


-- ============================================================================
-- 1. saga.task_definitions
-- (nama task dari sample user, dilengkapi kolom lain sesuai DDL)
-- ============================================================================

INSERT INTO saga.task_definitions
    (domain_context, task_code, task_name, sequence_order, task_type, assigned_role,
     trigger_event, completion_event, timeout_hours, is_required, can_skip, retry_count)
VALUES
    ('PAYROLL', 'RUN_PAYROLL',          'Run Payroll',                     1, 'AUTO',        'SYSTEM',
        'payroll.schedule.triggered',   'payroll.run.started',              2, TRUE,  FALSE, 3),
    ('PAYROLL', 'CALC_ATTENDANCE',      'Calculate Absensi',               2, 'AUTO',        'SYSTEM',
        'payroll.run.started',          'payroll.attendance.calculated',    4, TRUE,  FALSE, 3),
    ('PAYROLL', 'CALC_BIZTRIP',         'Calculate Business Trip',         3, 'AUTO',        'SYSTEM',
        'payroll.attendance.calculated','payroll.biztrip.calculated',       4, TRUE,  TRUE,  3),
    ('PAYROLL', 'CALC_OVERTIME',        'Calcaulate overtime',             4, 'AUTO',        'SYSTEM',
        'payroll.biztrip.calculated',   'payroll.overtime.calculated',      4, TRUE,  FALSE, 3),
    ('PAYROLL', 'CALC_HEALTH_INS',      'Calcaulate Health Insurance',     5, 'AUTO',        'SYSTEM',
        'payroll.overtime.calculated',  'payroll.healthinsurance.calculated', 4, TRUE, FALSE, 3),
    ('PAYROLL', 'GEN_PAYROLL_EMP',      'Generate Payroll Employee',       6, 'AUTO',        'SYSTEM',
        'payroll.healthinsurance.calculated', 'payroll.employee.generated', 4, TRUE,  FALSE, 3),
    ('PAYROLL', 'APPROVAL_DIR_FINANCE', 'Approval from Director Finance',  7, 'MANUAL',      'DIRECTOR_FINANCE',
        'payroll.employee.generated',   'payroll.approved.finance',        48, TRUE,  FALSE, 0),
    ('PAYROLL', 'APPROVAL_DIR_UTAMA',   'Approval from Director Utama',    8, 'MANUAL',      'DIRECTOR_UTAMA',
        'payroll.approved.finance',     'payroll.approved.utama',          48, TRUE,  FALSE, 0),
    ('PAYROLL', 'KLIRING_BANK',         'Kliring To Bank',                 9, 'INTEGRATION', 'FINANCE_STAFF',
        'payroll.approved.utama',       'payroll.transfer.sent',            6, TRUE,  FALSE, 5),
    ('PAYROLL', 'CALLBACK_BANK',        'Callback From Bank',             10, 'INTEGRATION', 'SYSTEM',
        'payroll.transfer.sent',        'payroll.transfer.callback_received', 24, TRUE, FALSE, 5),
    ('PAYROLL', 'NOTIF_EMPLOYEE',       'Send Notif To Employee',         11, 'NOTIF',       'SYSTEM',
        'payroll.transfer.callback_received', 'payroll.notif.sent',        4, TRUE,  FALSE, 3),
    ('PAYROLL', 'SYSTEM_CLOSED',        'System Closed',                  12, 'AUTO',        'SYSTEM',
        'payroll.notif.sent',           'payroll.run.closed',               2, TRUE,  FALSE, 0)
ON CONFLICT (domain_context, task_code) DO NOTHING;

-- ============================================================================
-- 2. saga.saga_instances (3 periode, id fixed biar gampang dilink manual)
-- ============================================================================

INSERT INTO saga.saga_instances (saga_id, domain_context, reference_id, status, current_step_code, created_at, updated_at) VALUES
    ('a1111111-1111-1111-1111-111111111101', 'PAYROLL', 'PAYROLL-2026-06', 'COMPLETED',   'SYSTEM_CLOSED',      '2026-06-25 08:00:00', '2026-06-25 10:00:00'),
    ('a1111111-1111-1111-1111-111111111102', 'PAYROLL', 'PAYROLL-2026-07', 'COMPLETED',   'SYSTEM_CLOSED',      '2026-07-25 08:00:00', '2026-07-25 11:30:00'),
    ('a1111111-1111-1111-1111-111111111103', 'PAYROLL', 'PAYROLL-2026-08', 'IN_PROGRESS', 'CALC_HEALTH_INS',    '2026-08-25 08:00:00', '2026-08-25 08:45:00')
ON CONFLICT (saga_id) DO NOTHING;

-- ============================================================================
-- 3. fin.payroll_runs (link ke saga_instances di atas)
-- ============================================================================

INSERT INTO fin.payroll_runs
    (run_id, run_code, period_month, period_year, description, department_id, run_type, status,
     total_employees, total_gross, total_deduction, total_net, total_paid, saga_id,
     started_at, completed_at, approved_at, paid_at, generated_by, approved_by)
VALUES
    ('b2222222-2222-2222-2222-222222222201', 'PR-2026-06', 6, 2026, 'Payroll reguler Juni 2026', NULL, 'REGULAR', 'PAID',
        20, 210000000.00, 16800000.00, 214200000.00, 20, 'a1111111-1111-1111-1111-111111111101',
        '2026-06-25 08:00:00', '2026-06-25 10:00:00', '2026-06-25 09:00:00', '2026-06-25 10:00:00', 9, 9),
    ('b2222222-2222-2222-2222-222222222202', 'PR-2026-07', 7, 2026, 'Payroll reguler Juli 2026', NULL, 'REGULAR', 'PAID_WITH_EXCEPTION',
        20, 210000000.00, 16800000.00, 214200000.00, 19, 'a1111111-1111-1111-1111-111111111102',
        '2026-07-25 08:00:00', '2026-07-25 11:30:00', '2026-07-25 09:15:00', '2026-07-25 11:00:00', 9, 9),
    ('b2222222-2222-2222-2222-222222222203', 'PR-2026-08', 8, 2026, 'Payroll reguler Agustus 2026 (sedang berjalan)', NULL, 'REGULAR', 'PROCESSING',
        0, 0, 0, 0, 0, 'a1111111-1111-1111-1111-111111111103',
        '2026-08-25 08:00:00', NULL, NULL, NULL, 9, NULL)
ON CONFLICT (run_id) DO NOTHING;

-- ============================================================================
-- 4. fin.payroll_history (per employee, untuk run 06 & 07 = Paid/Failed;
--    run 08 belum digenerate history-nya karena saga masih di step awal)
-- ============================================================================

INSERT INTO fin.payroll_history
    (employee_id, run_id, period_month, period_year, base_salary, total_allowance, total_deduction, net_salary,
     payment_date, status)
SELECT
    e.employee_id,
    pr.run_id,
    pr.period_month,
    pr.period_year,
    e.salary AS base_salary,
    ROUND(e.salary * 0.10, 2) AS total_allowance,
    ROUND(e.salary * 0.08, 2) AS total_deduction,
    ROUND(e.salary + e.salary * 0.10 - e.salary * 0.08, 2) AS net_salary,
    CASE
        WHEN pr.run_code = 'PR-2026-06' THEN DATE '2026-06-28'
        WHEN pr.run_code = 'PR-2026-07' AND e.employee_id <> 20 THEN DATE '2026-07-28'
        ELSE NULL
    END AS payment_date,
    CASE
        WHEN pr.run_code = 'PR-2026-06' THEN 'Paid'
        WHEN pr.run_code = 'PR-2026-07' AND e.employee_id = 20 THEN 'Failed'
        WHEN pr.run_code = 'PR-2026-07' THEN 'Paid'
    END AS status
FROM hr.employees e
CROSS JOIN fin.payroll_runs pr
WHERE pr.run_code IN ('PR-2026-06', 'PR-2026-07')
ON CONFLICT (employee_id, period_month, period_year) DO NOTHING;

-- ============================================================================
-- 5. fin.payroll_details (3 komponen per payroll_history: gaji pokok,
--    tunjangan, potongan)
-- ============================================================================

INSERT INTO fin.payroll_details (payroll_id, component_name, amount, component_type, description)
SELECT ph.payroll_id, 'Gaji Pokok', ph.base_salary, 'Earning', 'Gaji pokok bulanan'
FROM fin.payroll_history ph
JOIN fin.payroll_runs pr ON pr.run_id = ph.run_id
WHERE pr.run_code IN ('PR-2026-06', 'PR-2026-07');

INSERT INTO fin.payroll_details (payroll_id, component_name, amount, component_type, description)
SELECT ph.payroll_id, 'Tunjangan Transport & Makan', ph.total_allowance, 'Earning', 'Tunjangan transport & makan (10% gaji pokok)'
FROM fin.payroll_history ph
JOIN fin.payroll_runs pr ON pr.run_id = ph.run_id
WHERE pr.run_code IN ('PR-2026-06', 'PR-2026-07');

INSERT INTO fin.payroll_details (payroll_id, component_name, amount, component_type, description)
SELECT ph.payroll_id, 'BPJS & PPh21', ph.total_deduction, 'Deduction', 'Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)'
FROM fin.payroll_history ph
JOIN fin.payroll_runs pr ON pr.run_id = ph.run_id
WHERE pr.run_code IN ('PR-2026-06', 'PR-2026-07');

-- ============================================================================
-- 6. fin.employee_bank_accounts (1 rekening utama per employee)
--    employee_id 20 (RESIGNED) sengaja is_active = FALSE -> penyebab transfer gagal
-- ============================================================================

INSERT INTO fin.employee_bank_accounts
    (employee_id, bank_code, bank_name, account_no, account_name, is_primary, is_active, verified_at)
SELECT
    e.employee_id,
    (ARRAY['BCA', 'MANDIRI', 'BNI', 'BRI'])[1 + (e.employee_id % 4)],
    (ARRAY['Bank Central Asia', 'Bank Mandiri', 'Bank Negara Indonesia', 'Bank Rakyat Indonesia'])[1 + (e.employee_id % 4)],
    LPAD((1000000000 + e.employee_id * 7919)::text, 12, '0'),
    e.first_name || ' ' || e.last_name,
    TRUE,
    CASE WHEN e.employee_id = 20 THEN FALSE ELSE TRUE END,
    CASE WHEN e.employee_id = 20 THEN NULL ELSE TIMESTAMP '2026-01-10 09:00:00' END
FROM hr.employees e;

-- ============================================================================
-- 7. fin.company_disbursement_accounts
-- ============================================================================

INSERT INTO fin.company_disbursement_accounts
    (department_id, bank_code, account_no, account_name, is_default, is_active)
VALUES
    (NULL, 'BCA',     '2019283746', 'PT Company Indonesia - Payroll', TRUE,  TRUE),
    (NULL, 'MANDIRI', '1234567890', 'PT Company Indonesia - Payroll Cadangan', FALSE, TRUE);

-- ============================================================================
-- 8. fin.bank_api_credentials
-- ============================================================================

INSERT INTO fin.bank_api_credentials
    (provider_name, base_url, client_key, client_secret_encrypted, webhook_signing_secret, is_active)
VALUES
    ('BCA_HOST_TO_HOST', 'https://sandbox.bca.example.com/api/v1', 'client_key_bca_dummy', 'ENC(dummy_secret_bca)', 'whsec_dummy_bca', TRUE),
    ('MANDIRI_CASH_MGMT', 'https://sandbox.mandiri.example.com/api/v1', 'client_key_mandiri_dummy', 'ENC(dummy_secret_mandiri)', 'whsec_dummy_mandiri', TRUE);

-- ============================================================================
-- 9. fin.payroll_transfer_batches (untuk run 06 = COMPLETED, run 07 = PARTIALLY_COMPLETED)
-- ============================================================================

INSERT INTO fin.payroll_transfer_batches
    (transfer_batch_id, run_id, saga_id, external_ref_no, bank_batch_id, source_account_no,
     file_checksum, total_records, total_amount, success_records, failed_records, status,
     failure_reason, sent_at, last_status_check_at, completed_at)
VALUES
    ('c3333333-3333-3333-3333-333333333301',
     'b2222222-2222-2222-2222-222222222201',
     'a1111111-1111-1111-1111-111111111101',
     'TRF-2026-06-001', 'd4444444-4444-4444-4444-444444444401', '2019283746',
     'checksum_dummy_202606', 20, 214200000.00, 20, 0, 'COMPLETED',
     NULL, '2026-06-25 09:30:00', '2026-06-25 10:00:00', '2026-06-25 10:00:00'),
    ('c3333333-3333-3333-3333-333333333302',
     'b2222222-2222-2222-2222-222222222202',
     'a1111111-1111-1111-1111-111111111102',
     'TRF-2026-07-001', 'd4444444-4444-4444-4444-444444444402', '2019283746',
     'checksum_dummy_202607', 20, 214200000.00, 19, 1, 'PARTIALLY_COMPLETED',
     '1 rekening tujuan tidak aktif (employee resigned)', '2026-07-25 10:00:00', '2026-07-25 11:30:00', '2026-07-25 11:30:00')
ON CONFLICT (transfer_batch_id) DO NOTHING;

-- ============================================================================
-- 10. fin.payroll_transfer_details
-- ============================================================================

INSERT INTO fin.payroll_transfer_details
    (transfer_batch_id, payroll_id, employee_id, dest_bank_code, dest_account_no, dest_account_name,
     amount, status, response_code, response_message, bank_transaction_ref, processed_at)
SELECT
    tb.transfer_batch_id,
    ph.payroll_id,
    e.employee_id,
    ba.bank_code,
    ba.account_no,
    ba.account_name,
    ph.net_salary,
    CASE WHEN e.employee_id = 20 AND pr.run_code = 'PR-2026-07' THEN 'FAILED' ELSE 'SUCCESS' END,
    CASE WHEN e.employee_id = 20 AND pr.run_code = 'PR-2026-07' THEN 'RC_INACTIVE_ACCOUNT' ELSE 'RC_00' END,
    CASE WHEN e.employee_id = 20 AND pr.run_code = 'PR-2026-07' THEN 'Rekening tujuan tidak aktif' ELSE 'Transfer berhasil' END,
    CASE WHEN e.employee_id = 20 AND pr.run_code = 'PR-2026-07' THEN NULL ELSE 'BANKTRX' || pr.run_code || '-' || e.employee_id END,
    CASE WHEN pr.run_code = 'PR-2026-06' THEN TIMESTAMP '2026-06-25 09:45:00' ELSE TIMESTAMP '2026-07-25 11:15:00' END
FROM fin.payroll_history ph
JOIN fin.payroll_runs pr ON pr.run_id = ph.run_id
JOIN hr.employees e ON e.employee_id = ph.employee_id
JOIN fin.employee_bank_accounts ba ON ba.employee_id = e.employee_id
JOIN fin.payroll_transfer_batches tb ON tb.run_id = pr.run_id
WHERE pr.run_code IN ('PR-2026-06', 'PR-2026-07')
ON CONFLICT (transfer_batch_id, payroll_id) DO NOTHING;

-- ============================================================================
-- 11. fin.inbound_webhook_log (callback dari bank untuk 2 batch di atas)
-- ============================================================================

INSERT INTO fin.inbound_webhook_log
    (transfer_batch_id, external_event_id, event_type, payload, signature_received, is_signature_valid,
     processing_status, received_at, processed_at)
VALUES
    ('c3333333-3333-3333-3333-333333333301', 'evt-bca-2026-06-001', 'transfer.batch.completed',
     '{"batch_id": "TRF-2026-06-001", "status": "COMPLETED", "success": 20, "failed": 0}'::jsonb,
     'sig_dummy_202606', TRUE, 'PROCESSED', '2026-06-25 09:55:00', '2026-06-25 10:00:00'),
    ('c3333333-3333-3333-3333-333333333302', 'evt-bca-2026-07-001', 'transfer.batch.partially_completed',
     '{"batch_id": "TRF-2026-07-001", "status": "PARTIALLY_COMPLETED", "success": 19, "failed": 1}'::jsonb,
     'sig_dummy_202607', TRUE, 'PROCESSED', '2026-07-25 11:20:00', '2026-07-25 11:30:00')
ON CONFLICT (external_event_id) DO NOTHING;

-- ============================================================================
-- 12. fin.attendances (Juli 2026, hari kerja Senin-Jumat saja)
-- ============================================================================

WITH attendance_calc AS (
    SELECT
        e.employee_id,
        d::date AS attendance_date,
        CASE
            WHEN (e.employee_id + EXTRACT(DAY FROM d)::int) % 23 = 0 THEN 'Sick'
            WHEN (e.employee_id + EXTRACT(DAY FROM d)::int) % 29 = 0 THEN 'Leave'
            WHEN (e.employee_id + EXTRACT(DAY FROM d)::int) % 31 = 0 THEN 'Alpha'
            ELSE 'Present'
        END AS status
    FROM hr.employees e
    CROSS JOIN generate_series('2026-07-01'::date, '2026-07-31'::date, interval '1 day') AS d
    WHERE EXTRACT(ISODOW FROM d) BETWEEN 1 AND 5
)
INSERT INTO fin.attendances (employee_id, attendance_date, check_in, check_out, status, notes)
SELECT
    employee_id,
    attendance_date,
    CASE WHEN status = 'Present' THEN attendance_date + interval '8 hour' ELSE NULL END,
    CASE WHEN status = 'Present' THEN attendance_date + interval '17 hour' ELSE NULL END,
    status,
    CASE WHEN status <> 'Present' THEN status || ' - auto seed' ELSE NULL END
FROM attendance_calc
ON CONFLICT (employee_id, attendance_date) DO NOTHING;

-- ============================================================================
-- 13. fin.overtime (beberapa contoh, approved_by = manager Engineering/Finance)
-- ============================================================================

INSERT INTO fin.overtime (employee_id, overtime_date, hours, reason, status, approved_by) VALUES
    (3,  '2026-07-10', 3.00, 'Deploy production menjelang deadline', 'Approved', 1),
    (5,  '2026-07-14', 2.50, 'Bugfix production incident',           'Approved', 1),
    (11, '2026-07-15', 4.00, 'Tutup buku akhir bulan',                'Approved', 9),
    (13, '2026-07-22', 2.00, 'Rekonsiliasi laporan keuangan',         'Pending',  NULL),
    (7,  '2026-07-23', 1.50, 'Code review rilis mayor',               'Rejected', 1);

-- ============================================================================
-- 14. fin.business_trip
-- ============================================================================

INSERT INTO fin.business_trip (employee_id, destination, start_date, end_date, purpose, total_budget, status) VALUES
    (17, 'Surabaya', '2026-07-05', '2026-07-08', 'Kunjungan klien & presentasi produk', 8500000.00, 'Completed'),
    (18, 'Bandung',  '2026-07-18', '2026-07-19', 'Pelatihan tim sales regional',        3200000.00, 'Completed'),
    (9,  'Jakarta',  '2026-08-03', '2026-08-04', 'Rapat koordinasi keuangan pusat',     2500000.00, 'Planned'),
    (1,  'Bali',     '2026-08-20', '2026-08-24', 'Konferensi teknologi tahunan',        15000000.00, 'Planned');

-- ============================================================================
-- 15. saga.saga_tasks (digenerate dari task_definitions x saga_instances,
--     status per-task ditentukan dari "cutoff" sequence_order tiap saga)
-- ============================================================================

WITH cutoff AS (
    SELECT
        saga_id,
        status,
        CASE status
            WHEN 'COMPLETED'   THEN 12
            WHEN 'IN_PROGRESS' THEN 5   -- baru sampai step "Calculate Health Insurance"
            ELSE 0
        END AS cutoff_seq
    FROM saga.saga_instances
    WHERE domain_context = 'PAYROLL'
)
INSERT INTO saga.saga_tasks
    (saga_id, task_name, status, assigned_to_emp_id, started_at, completed_at, retry_count)
SELECT
    c.saga_id,
    td.task_name,
    CASE
        WHEN td.sequence_order < c.cutoff_seq THEN 'COMPLETED'
        WHEN td.sequence_order = c.cutoff_seq THEN 'IN_PROGRESS'
        ELSE 'PENDING'
    END,
    CASE WHEN td.task_type = 'MANUAL'
         THEN (SELECT employee_id FROM hr.employees ORDER BY employee_id LIMIT 1)
         ELSE NULL
    END,
    CASE WHEN td.sequence_order <= c.cutoff_seq
         THEN si.created_at + (interval '1 hour' * td.sequence_order)
         ELSE NULL
    END AS started_at,
    CASE WHEN td.sequence_order < c.cutoff_seq
         THEN si.created_at + (interval '1 hour' * td.sequence_order) + interval '30 minutes'
         ELSE NULL
    END AS completed_at,
    0
FROM saga.task_definitions td
CROSS JOIN cutoff c
JOIN saga.saga_instances si ON si.saga_id = c.saga_id
WHERE td.domain_context = 'PAYROLL'
ON CONFLICT (saga_id, task_name) DO NOTHING;

-- ============================================================================
-- 16. saga.saga_task_attempts (untuk task tipe INTEGRATION yang sudah COMPLETED)
-- ============================================================================

INSERT INTO saga.saga_task_attempts
    (task_id, attempt_no, status, request_payload, response_payload, http_status, started_at, finished_at)
SELECT
    st.task_id,
    1,
    'SUCCESS',
    jsonb_build_object('task_name', st.task_name, 'saga_id', st.saga_id),
    jsonb_build_object('result', 'ok'),
    200,
    st.started_at,
    st.completed_at
FROM saga.saga_tasks st
JOIN saga.task_definitions td ON td.task_name = st.task_name
WHERE td.task_type = 'INTEGRATION' AND st.status = 'COMPLETED'
ON CONFLICT (task_id, attempt_no) DO NOTHING;

-- ============================================================================
-- 17. saga.kafka_outbox_events (untuk semua task yang sudah COMPLETED)
-- ============================================================================

INSERT INTO saga.kafka_outbox_events
    (saga_id, task_id, aggregate_type, event_type, payload, status, processed_at)
SELECT
    st.saga_id,
    st.task_id,
    'PAYROLL',
    td.completion_event,
    jsonb_build_object('task_name', td.task_name, 'saga_id', st.saga_id),
    'PROCESSED',
    st.completed_at
FROM saga.saga_tasks st
JOIN saga.task_definitions td ON td.task_name = st.task_name
WHERE st.status = 'COMPLETED' AND td.completion_event IS NOT NULL
ON CONFLICT (task_id, event_type) DO NOTHING;

COMMIT;
