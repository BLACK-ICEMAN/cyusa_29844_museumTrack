-- pkg_museum_ops.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE PACKAGE pkg_museum_ops AS
    -- Bulk-flag ACTIVE loans past end_date using explicit cursor + BULK COLLECT + FORALL
    PROCEDURE sp_flag_overdue_loans (
        p_as_of_date    IN  DATE DEFAULT TRUNC(SYSDATE),
        p_updated_count OUT NUMBER
    );

    -- Place an AVAILABLE artwork into an exhibition
    PROCEDURE sp_assign_to_exhibition (
        p_exhibition_id IN exhibition_artworks.exhibition_id%TYPE,
        p_artwork_id    IN exhibition_artworks.artwork_id%TYPE,
        p_display_start IN exhibition_artworks.display_start%TYPE,
        p_display_end   IN exhibition_artworks.display_end%TYPE
    );

    -- Percentage of department artworks currently ON_LOAN or ON_EXHIBITION
    FUNCTION fn_dept_utilization_pct (
        p_department_id IN departments.department_id%TYPE
    ) RETURN NUMBER;
END pkg_museum_ops;
/

CREATE OR REPLACE PACKAGE BODY pkg_museum_ops AS

    -- Private helper: centralized audit logging
    PROCEDURE p_write_audit (
        p_table_name IN audit_log.table_name%TYPE,
        p_record_id  IN audit_log.record_id%TYPE,
        p_action     IN audit_log.action%TYPE,
        p_old_val    IN audit_log.old_value%TYPE,
        p_new_val    IN audit_log.new_value%TYPE
    ) IS
    BEGIN
        INSERT INTO audit_log (table_name, record_id, action, old_value, new_value)
        VALUES (p_table_name, p_record_id, p_action, p_old_val, p_new_val);
    END p_write_audit;

    PROCEDURE sp_flag_overdue_loans (
        p_as_of_date    IN  DATE DEFAULT TRUNC(SYSDATE),
        p_updated_count OUT NUMBER
    ) IS
        CURSOR c_overdue IS
            SELECT loan_id
            FROM   loans
            WHERE  status = 'ACTIVE'
              AND  end_date < TRUNC(p_as_of_date);

        TYPE t_loan_id_tab IS TABLE OF loans.loan_id%TYPE;
        v_loan_ids t_loan_id_tab;
    BEGIN
        p_updated_count := 0;

        OPEN c_overdue;
        LOOP
            FETCH c_overdue BULK COLLECT INTO v_loan_ids LIMIT 100;
            EXIT WHEN v_loan_ids.COUNT = 0;

            FORALL i IN 1 .. v_loan_ids.COUNT
                UPDATE loans
                SET    status = 'OVERDUE'
                WHERE  loan_id = v_loan_ids(i);

            FORALL i IN 1 .. v_loan_ids.COUNT
                INSERT INTO audit_log (table_name, record_id, action, old_value, new_value)
                VALUES ('LOANS', v_loan_ids(i), 'UPDATE', 'ACTIVE', 'OVERDUE');

            p_updated_count := p_updated_count + v_loan_ids.COUNT;
        END LOOP;
        CLOSE c_overdue;
    EXCEPTION
        WHEN OTHERS THEN
            IF c_overdue%ISOPEN THEN
                CLOSE c_overdue;
            END IF;
            RAISE_APPLICATION_ERROR(-20040, 'sp_flag_overdue_loans failed: ' || SQLERRM);
    END sp_flag_overdue_loans;

    PROCEDURE sp_assign_to_exhibition (
        p_exhibition_id IN exhibition_artworks.exhibition_id%TYPE,
        p_artwork_id    IN exhibition_artworks.artwork_id%TYPE,
        p_display_start IN exhibition_artworks.display_start%TYPE,
        p_display_end   IN exhibition_artworks.display_end%TYPE
    ) IS
        v_status artworks.status%TYPE;
        e_not_available EXCEPTION;
    BEGIN
        IF p_display_end < p_display_start THEN
            RAISE_APPLICATION_ERROR(-20041, 'Display end date cannot precede start date.');
        END IF;

        SELECT status INTO v_status
        FROM   artworks
        WHERE  artwork_id = p_artwork_id;

        IF v_status <> 'AVAILABLE' THEN
            RAISE e_not_available;
        END IF;

        INSERT INTO exhibition_artworks (exhibition_id, artwork_id, display_start, display_end)
        VALUES (p_exhibition_id, p_artwork_id, TRUNC(p_display_start), TRUNC(p_display_end));

        UPDATE artworks
        SET    status = 'ON_EXHIBITION'
        WHERE  artwork_id = p_artwork_id;

        p_write_audit('EXHIBITION_ARTWORKS', p_artwork_id, 'INSERT', 'AVAILABLE', 'ON_EXHIBITION (exh=' || p_exhibition_id || ')');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20042, 'Artwork ID ' || p_artwork_id || ' not found.');
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20043, 'Artwork ' || p_artwork_id || ' is already assigned to exhibition ' || p_exhibition_id || '.');
        WHEN e_not_available THEN
            RAISE_APPLICATION_ERROR(-20044, 'Artwork ' || p_artwork_id || ' is not AVAILABLE (status: ' || v_status || ').');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'sp_assign_to_exhibition failed: ' || SQLERRM);
    END sp_assign_to_exhibition;

    FUNCTION fn_dept_utilization_pct (
        p_department_id IN departments.department_id%TYPE
    ) RETURN NUMBER
    IS
        v_total  NUMBER;
        v_in_use NUMBER;
    BEGIN
        SELECT COUNT(*),
               SUM(CASE WHEN status IN ('ON_LOAN', 'ON_EXHIBITION') THEN 1 ELSE 0 END)
        INTO   v_total, v_in_use
        FROM   artworks
        WHERE  department_id = p_department_id;

        IF v_total = 0 THEN
            RETURN 0;
        END IF;

        RETURN ROUND((v_in_use / v_total) * 100, 2);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'fn_dept_utilization_pct failed: ' || SQLERRM);
    END fn_dept_utilization_pct;

END pkg_museum_ops;
/
