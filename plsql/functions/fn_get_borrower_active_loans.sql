-- fn_get_borrower_active_loans.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE FUNCTION fn_get_borrower_active_loans (
    p_borrower_id IN borrowers.borrower_id%TYPE
) RETURN NUMBER
IS
    v_exists NUMBER;
    v_count  NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_exists
    FROM   borrowers
    WHERE  borrower_id = p_borrower_id;

    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Borrower ID ' || p_borrower_id || ' not found.');
    END IF;

    SELECT COUNT(*)
    INTO   v_count
    FROM   loans
    WHERE  borrower_id = p_borrower_id
      AND  status IN ('APPROVED', 'ACTIVE', 'OVERDUE');

    RETURN v_count;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099, 'Lookup failed: ' || SQLERRM);
END fn_get_borrower_active_loans;
/
