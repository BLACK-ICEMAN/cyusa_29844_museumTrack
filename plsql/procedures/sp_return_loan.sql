-- sp_return_loan.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE PROCEDURE sp_return_loan (
    p_loan_id         IN     loans.loan_id%TYPE,
    p_return_date     IN     loans.return_date%TYPE,
    p_inspector_name  IN     conservation_checks.inspector_name%TYPE,
    p_check_result    IN     conservation_checks.result%TYPE,
    p_notes           IN     conservation_checks.notes%TYPE,
    p_quarantine_days IN OUT NUMBER
)
IS
    v_loan       loans%ROWTYPE;
    v_new_status artworks.status%TYPE;
    v_q_until    artworks.quarantine_until%TYPE;
    v_duration   loans.duration_days%TYPE;

    e_invalid_state  EXCEPTION;
    e_invalid_result EXCEPTION;
BEGIN
    SELECT *
    INTO   v_loan
    FROM   loans
    WHERE  loan_id = p_loan_id;

    IF v_loan.status NOT IN ('ACTIVE', 'OVERDUE') THEN
        RAISE e_invalid_state;
    END IF;

    IF p_check_result NOT IN ('CLEARED', 'NEEDS_REPAIR') THEN
        RAISE e_invalid_result;
    END IF;

    v_duration := GREATEST(1, TRUNC(p_return_date) - TRUNC(v_loan.start_date));

    UPDATE loans
    SET    return_date   = TRUNC(p_return_date),
           duration_days = v_duration,
           status        = 'RETURNED'
    WHERE  loan_id = p_loan_id;

    INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
    VALUES (v_loan.artwork_id, p_loan_id, TRUNC(p_return_date), p_inspector_name, p_check_result, p_notes);

    IF p_check_result = 'NEEDS_REPAIR' THEN
        p_quarantine_days := GREATEST(NVL(p_quarantine_days, 14), 7);
        v_new_status := 'UNDER_CONSERVATION';
        v_q_until    := TRUNC(p_return_date) + p_quarantine_days;
    ELSE
        p_quarantine_days := 0;
        v_new_status := 'AVAILABLE';
        v_q_until    := NULL;
    END IF;

    UPDATE artworks
    SET    status           = v_new_status,
           quarantine_until = v_q_until
    WHERE  artwork_id = v_loan.artwork_id;

    INSERT INTO audit_log (table_name, record_id, action, old_value, new_value)
    VALUES ('LOANS', p_loan_id, 'UPDATE', v_loan.status, 'RETURNED (' || p_check_result || ')');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20020, 'Loan ID ' || p_loan_id || ' not found.');
    WHEN e_invalid_state THEN
        RAISE_APPLICATION_ERROR(-20021, 'Only ACTIVE or OVERDUE loans can be returned (current: ' || v_loan.status || ').');
    WHEN e_invalid_result THEN
        RAISE_APPLICATION_ERROR(-20022, 'Check result must be CLEARED or NEEDS_REPAIR.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'sp_return_loan failed: ' || SQLERRM);
END sp_return_loan;
/
