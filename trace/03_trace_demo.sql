-- 03_trace_demo.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;
SET SERVEROUTPUT ON;
SHOW CON_NAME;

-- Enable SQL Trace for two MuseumTrack transactions
ALTER SESSION SET tracefile_identifier = 'MUSEUMTRACK_P6';
ALTER SESSION SET sql_trace = TRUE;

-- Transaction 1: Department circulation utilization query
SELECT d.department_name,
       COUNT(a.artwork_id) AS total_artworks,
       pkg_museum_ops.fn_dept_utilization_pct(d.department_id) AS utilization_pct
FROM   departments d
JOIN   artworks a ON a.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_artworks DESC;

-- Transaction 2: Reporting view + function lookup
SELECT loan_id, artwork_title, borrower_institution, loan_status,
       fn_calc_loan_duration(loan_id) AS calc_days
FROM   vw_loan_operations_report
ORDER BY loan_id;

ALTER SESSION SET sql_trace = FALSE;

-- Show exact trace file path for TKPROF
SELECT value AS trace_file_path
FROM   v$diag_info
WHERE  name = 'Default Trace File';
