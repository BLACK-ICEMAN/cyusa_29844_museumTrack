-- test_phase6_triggers_and_security.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;
SET SERVEROUTPUT ON;
SHOW CON_NAME;

-- Part A: Weekend (ALLOWED), Weekday (DENIED), Holiday (DENIED) tests
DECLARE
    v_art_id artworks.artwork_id%TYPE;
BEGIN
    SELECT MIN(artwork_id) INTO v_art_id FROM artworks WHERE status = 'AVAILABLE';

    -- 1. Weekend test (Sunday 2026-12-13) -> ALLOWED
    pkg_audit_control.g_test_date := DATE '2026-12-13';
    SAVEPOINT sp_weekend;
    UPDATE artworks SET status = 'AVAILABLE' WHERE artwork_id = v_art_id;
    ROLLBACK TO sp_weekend;
    DBMS_OUTPUT.PUT_LINE('1. Weekend (2026-12-13 Sun) -> ALLOWED');

    -- 2. Weekday test (Monday 2026-12-14) -> DENIED
    pkg_audit_control.g_test_date := DATE '2026-12-14';
    BEGIN
        UPDATE artworks SET status = 'AVAILABLE' WHERE artwork_id = v_art_id;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('2. Weekday (2026-12-14 Mon) -> BLOCKED: ' || SQLERRM);
    END;

    -- 3. Upcoming-month Holiday test (Christmas 2026-12-25) -> DENIED
    pkg_audit_control.g_test_date := DATE '2026-12-25';
    BEGIN
        INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, status)
        VALUES (v_art_id, 1, DATE '2027-03-01', DATE '2027-03-20', 'PENDING');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('3. Holiday (2026-12-25) -> BLOCKED: ' || SQLERRM);
    END;

    -- Reset test date override
    pkg_audit_control.g_test_date := NULL;
END;
/

-- Part B: SQL Injection Prevention (Bind variables vs malicious input)
CREATE OR REPLACE PROCEDURE sp_safe_artwork_lookup (
    p_object_number IN VARCHAR2
)
IS
    v_sql   VARCHAR2(500);
    v_count NUMBER;
BEGIN
    v_sql := 'SELECT COUNT(*) FROM artworks WHERE object_number = :obj_num';
    EXECUTE IMMEDIATE v_sql INTO v_count USING p_object_number;
    DBMS_OUTPUT.PUT_LINE('4. Bind variable lookup for [' || p_object_number || '] -> rows = ' || v_count);
END sp_safe_artwork_lookup;
/

BEGIN
    -- Normal input
    sp_safe_artwork_lookup('5.43');
    -- SQL injection payload treated strictly as literal string
    sp_safe_artwork_lookup('5.43'' OR ''1''=''1');
END;
/

-- Part C: Least-privilege user & role verification
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM dba_users WHERE username = 'MUSEUM_CLERK';
    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER museum_clerk IDENTIFIED BY clerk123 DEFAULT TABLESPACE museumtrack_data';
    END IF;
END;
/

GRANT CREATE SESSION TO museum_clerk;
GRANT SELECT ON cyusa_admin.vw_available_artworks_ro TO museum_clerk;
GRANT SELECT ON cyusa_admin.vw_loan_operations_report TO museum_clerk;
GRANT EXECUTE ON cyusa_admin.sp_request_loan TO museum_clerk;

-- Verify museum_clerk has NO direct delete/drop on base tables
SELECT grantee, table_name, privilege
FROM   dba_tab_privs
WHERE  grantee = 'MUSEUM_CLERK'
ORDER BY table_name, privilege;
