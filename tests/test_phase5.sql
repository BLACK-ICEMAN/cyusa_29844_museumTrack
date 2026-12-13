-- test_phase5.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;
SET SERVEROUTPUT ON;

SHOW CON_NAME;

DECLARE
    v_avail_art_id   artworks.artwork_id%TYPE;
    v_fragile_art_id artworks.artwork_id%TYPE;
    v_unacc_bor_id   borrowers.borrower_id%TYPE;
    v_acc_bor_id     borrowers.borrower_id%TYPE;
    v_active_loan_id loans.loan_id%TYPE;
    v_new_loan_id    loans.loan_id%TYPE;
    v_msg            VARCHAR2(300);
    v_end_date       DATE;
    v_quarantine     NUMBER := 21;
    v_overdue_cnt    NUMBER;
    v_dept_id        departments.department_id%TYPE;
BEGIN
    SAVEPOINT before_phase5_tests;

    -- Pick real IDs dynamically from the loaded PDB
    SELECT MIN(a.artwork_id) INTO v_avail_art_id
    FROM   artworks a
    JOIN   classifications c ON c.classification_id = a.classification_id
    WHERE  a.status = 'AVAILABLE' AND c.max_loan_days = 365;

    SELECT MIN(a.artwork_id) INTO v_fragile_art_id
    FROM   artworks a
    JOIN   classifications c ON c.classification_id = a.classification_id
    WHERE  a.status = 'AVAILABLE' AND c.max_loan_days = 90;

    SELECT MIN(borrower_id) INTO v_acc_bor_id   FROM borrowers WHERE is_accredited = 'Y';
    SELECT MIN(borrower_id) INTO v_unacc_bor_id FROM borrowers WHERE is_accredited = 'N';
    SELECT MIN(loan_id)     INTO v_active_loan_id FROM loans WHERE status = 'ACTIVE';
    SELECT MIN(department_id) INTO v_dept_id FROM departments;

    -- 1. NORMAL: Functions (calculation, validation, lookup)
    DBMS_OUTPUT.PUT_LINE('1. fn_calc_loan_duration(loan 1) = ' || fn_calc_loan_duration(1) || ' days');
    DBMS_OUTPUT.PUT_LINE('2. fn_is_artwork_loanable(fragile=' || v_fragile_art_id || ', 90d) = ' || fn_is_artwork_loanable(v_fragile_art_id, 90));
    DBMS_OUTPUT.PUT_LINE('3. fn_get_borrower_active_loans(bor ' || v_acc_bor_id || ') = ' || fn_get_borrower_active_loans(v_acc_bor_id));
    DBMS_OUTPUT.PUT_LINE('4. pkg_museum_ops.fn_dept_utilization_pct(dept ' || v_dept_id || ') = ' || pkg_museum_ops.fn_dept_utilization_pct(v_dept_id) || '%');

    -- 2. EDGE CASE: Fragile artwork at 91 days (exceeds 90-day BR-05 cap)
    DBMS_OUTPUT.PUT_LINE('5. Edge test (fragile 91d loanable?) = ' || fn_is_artwork_loanable(v_fragile_art_id, 91));

    -- 3. NORMAL: sp_request_loan (IN + OUT)
    sp_request_loan(v_avail_art_id, v_acc_bor_id, TRUNC(SYSDATE) + 5, TRUNC(SYSDATE) + 35, v_new_loan_id, v_msg);
    DBMS_OUTPUT.PUT_LINE('6. Normal sp_request_loan -> ' || v_msg);

    -- 4. NORMAL: sp_return_loan (IN + IN OUT) on active loan
    sp_return_loan(v_active_loan_id, TRUNC(SYSDATE), 'M. Mukamana', 'NEEDS_REPAIR', 'Minor frame crack', v_quarantine);
    DBMS_OUTPUT.PUT_LINE('7. Normal sp_return_loan -> quarantine set to ' || v_quarantine || ' days');

    -- 5. NORMAL: Package bulk cursor procedure
    pkg_museum_ops.sp_flag_overdue_loans(TRUNC(SYSDATE) + 500, v_overdue_cnt);
    DBMS_OUTPUT.PUT_LINE('8. Package BULK COLLECT/FORALL flagged overdue loans = ' || v_overdue_cnt);

    -- 6. INVALID INPUTS: Verify custom exceptions fire
    BEGIN
        sp_request_loan(v_avail_art_id, v_unacc_bor_id, TRUNC(SYSDATE) + 1, TRUNC(SYSDATE) + 20, v_new_loan_id, v_msg);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('9. Invalid unaccredited borrower blocked -> ' || SQLERRM);
    END;

    BEGIN
        sp_request_loan(v_fragile_art_id, v_acc_bor_id, TRUNC(SYSDATE) + 1, TRUNC(SYSDATE) + 120, v_new_loan_id, v_msg);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('10. Invalid 120d fragile loan blocked -> ' || SQLERRM);
    END;

    BEGIN
        v_end_date := NULL;
        sp_renew_loan(999999, 10, v_end_date, v_msg);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('11. Missing loan ID blocked -> ' || SQLERRM);
    END;

    -- 7. SAVEPOINT / ROLLBACK proof
    ROLLBACK TO before_phase5_tests;
    DBMS_OUTPUT.PUT_LINE('12. Rolled back to SAVEPOINT before_phase5_tests; seed data unchanged.');
END;
/
