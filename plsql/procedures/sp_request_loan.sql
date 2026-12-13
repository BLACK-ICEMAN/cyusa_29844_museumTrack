-- sp_request_loan.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE PROCEDURE sp_request_loan (
    p_artwork_id  IN  loans.artwork_id%TYPE,
    p_borrower_id IN  loans.borrower_id%TYPE,
    p_start_date  IN  loans.start_date%TYPE,
    p_end_date    IN  loans.end_date%TYPE,
    p_loan_id     OUT loans.loan_id%TYPE,
    p_message     OUT VARCHAR2
)
IS
    v_accredited   borrowers.is_accredited%TYPE;
    v_req_days     NUMBER;
    v_loanable     CHAR(1);

    e_unaccredited EXCEPTION;
    e_bad_dates    EXCEPTION;
    e_not_loanable EXCEPTION;
BEGIN
    IF p_start_date IS NULL OR p_end_date IS NULL OR p_end_date <= p_start_date THEN
        RAISE e_bad_dates;
    END IF;

    SELECT is_accredited
    INTO   v_accredited
    FROM   borrowers
    WHERE  borrower_id = p_borrower_id;

    IF v_accredited <> 'Y' THEN
        RAISE e_unaccredited;
    END IF;

    v_req_days := TRUNC(p_end_date) - TRUNC(p_start_date);
    v_loanable := fn_is_artwork_loanable(p_artwork_id, v_req_days);

    IF v_loanable <> 'Y' THEN
        RAISE e_not_loanable;
    END IF;

    INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, duration_days, status, renewal_count)
    VALUES (p_artwork_id, p_borrower_id, TRUNC(p_start_date), TRUNC(p_end_date), v_req_days, 'PENDING', 0)
    RETURNING loan_id INTO p_loan_id;

    INSERT INTO audit_log (table_name, record_id, action, old_value, new_value)
    VALUES ('LOANS', p_loan_id, 'INSERT', NULL, 'PENDING loan for artwork_id=' || p_artwork_id);

    p_message := 'Loan request ' || p_loan_id || ' created (PENDING) for ' || v_req_days || ' days.';
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20010, 'Borrower ID ' || p_borrower_id || ' does not exist.');
    WHEN e_bad_dates THEN
        RAISE_APPLICATION_ERROR(-20011, 'End date must be strictly after start date.');
    WHEN e_unaccredited THEN
        RAISE_APPLICATION_ERROR(-20012, 'Borrower ' || p_borrower_id || ' is not accredited.');
    WHEN e_not_loanable THEN
        RAISE_APPLICATION_ERROR(-20013, 'Artwork ' || p_artwork_id || ' is unavailable, quarantined, or exceeds max_loan_days.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'sp_request_loan failed: ' || SQLERRM);
END sp_request_loan;
/
