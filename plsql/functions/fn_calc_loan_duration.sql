-- fn_calc_loan_duration.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE FUNCTION fn_calc_loan_duration (
    p_loan_id IN loans.loan_id%TYPE
) RETURN NUMBER
IS
    v_start   loans.start_date%TYPE;
    v_end     loans.end_date%TYPE;
    v_return  loans.return_date%TYPE;
    v_days    NUMBER;
BEGIN
    SELECT start_date, end_date, return_date
    INTO   v_start, v_end, v_return
    FROM   loans
    WHERE  loan_id = p_loan_id;

    -- Use actual return date if returned, otherwise planned end_date
    v_days := GREATEST(1, TRUNC(NVL(v_return, v_end)) - TRUNC(v_start));
    RETURN v_days;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Loan ID ' || p_loan_id || ' not found.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error calculating loan duration: ' || SQLERRM);
END fn_calc_loan_duration;
/
