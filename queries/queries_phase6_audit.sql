-- queries_phase6_audit.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;
SET LINESIZE 180;
SHOW CON_NAME;

-- 1. Recent security audit log entries (both ALLOWED and DENIED)
SELECT audit_id,
       username,
       TO_CHAR(attempt_time, 'YYYY-MM-DD HH24:MI:SS') AS attempt_time,
       table_name,
       operation,
       status,
       SUBSTR(reason, 1, 65) AS reason
FROM   security_audit_log
ORDER BY audit_id DESC;

-- 2. Summary of ALLOWED vs DENIED attempts by table
SELECT table_name,
       operation,
       status,
       COUNT(*) AS attempt_count
FROM   security_audit_log
GROUP BY table_name, operation, status
ORDER BY table_name, operation, status;

-- 3. Active upcoming holidays
SELECT holiday_id,
       TO_CHAR(holiday_date, 'YYYY-MM-DD (DY)') AS holiday_date,
       holiday_name,
       is_active
FROM   holidays
ORDER BY holiday_date;
