-- sp_renew_loan.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE PROCEDURE sp_renew_loan (
    p_loan_id      IN     loans.loan_id%TYPE,
    p_extra_days   IN     NUMBER,
    p_new_end_date IN OUT loans.end_date%TYPE,
    p_status_msg   OUT    VARCHAR2
)
IS
    v_loan     loans%ROWTYPE;
    v_max_days classifications.max_loan_days%TYPE;
    v_total    NUMBER;

    e_already_renewed EXCEPTION;
    e_not_active      EXCEPTION;
    e_cap_exceeded    EXCEPTION;
BEGIN
    IF p_extra_days IS NULL OR p_extra_days <= 0 THEN
        RAISE_APPLICATION_ERROR(-20030, 'Extra days must be positive.');
    END IF;

    SELECT *
    INTO   v_loan
    FROM   loans
    WHERE  loan_id = p_loan_id;

    IF v_loan.status <> 'ACTIVE' THEN
        RAISE e_not_active;
    END IF;

    IF v_loan.renewal_count >= 1 THEN
        RAISE e_already_renewed;
    END IF;

    SELECT c.max_loan_days
    INTO   v_max_days
    FROM   artworks a
    JOIN   classifications c ON c.classification_id = a.classification_id
    WHERE  a.artwork_id = v_loan.artwork_id;

    p_new_end_date := COALESCE(p_new_end_date, v_loan.end_date + p_extra_days);
    v_total := TRUNC(p_new_end_date) - TRUNC(v_loan.start_date);

    IF v_total > v_max_days THEN
        RAISE e_cap_exceeded;
    END IF;

    UPDATE loans
    SET    end_date      = p_new_end_date,
           duration_days = v_total,
           renewal_count = 1
    WHERE  loan_id = p_loan_id;

    INSERT INTO audit_log (table_name, record_id, action, old_value, new_value)
    VALUES ('LOANS', p_loan_id, 'UPDATE', TO_CHAR(v_loan.end_date, 'YYYY-MM-DD'), TO_CHAR(p_new_end_date, 'YYYY-MM-DD'));

    p_status_msg := 'Loan ' || p_loan_id || ' renewed until ' || TO_CHAR(p_new_end_date, 'YYYY-MM-DD') || ' (' || v_total || ' days total).';
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20031, 'Loan ID ' || p_loan_id || ' not found.');
    WHEN e_not_active THEN
        RAISE_APPLICATION_ERROR(-20032, 'Only ACTIVE loans can be renewed.');
    WHEN e_already_renewed THEN
        RAISE_APPLICATION_ERROR(-20033, 'Loan ' || p_loan_id || ' has already used its single renewal.');
    WHEN e_cap_exceeded THEN
        RAISE_APPLICATION_ERROR(-20034, 'Renewed duration (' || v_total || 'd) exceeds max_loan_days (' || v_max_days || 'd).');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'sp_renew_loan failed: ' || SQLERRM);
END sp_renew_loan;
/
