-- 09_cascade_tests.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET SERVEROUTPUT ON;

DECLARE
    v_exh_id    NUMBER;
    v_loan_id   NUMBER;
    v_check_id  NUMBER;
    v_cnt       NUMBER;
    v_null_fk   NUMBER;
BEGIN
    SAVEPOINT before_cascade_demo;

    -- 1. ON DELETE CASCADE: deleting a parent EXHIBITION removes child EXHIBITION_ARTWORKS
    INSERT INTO exhibitions (title, gallery_room, start_date, end_date)
    VALUES ('Temp Cascade Demo Exhibition', 'Gallery Z1', DATE '2027-05-01', DATE '2027-06-01')
    RETURNING exhibition_id INTO v_exh_id;

    INSERT INTO exhibition_artworks (exhibition_id, artwork_id, display_start, display_end)
    VALUES (v_exh_id, 50, DATE '2027-05-02', DATE '2027-05-30');

    DELETE FROM exhibitions WHERE exhibition_id = v_exh_id;

    SELECT COUNT(*) INTO v_cnt FROM exhibition_artworks WHERE exhibition_id = v_exh_id;
    DBMS_OUTPUT.PUT_LINE('1. ON DELETE CASCADE: child rows remaining after parent delete = ' || v_cnt);

    -- 2. ON DELETE SET NULL: deleting a parent LOAN sets CONSERVATION_CHECKS.loan_id to NULL
    INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, status)
    VALUES (51, 1, DATE '2027-05-01', DATE '2027-06-01', 'PENDING')
    RETURNING loan_id INTO v_loan_id;

    INSERT INTO conservation_checks (artwork_id, loan_id, inspector_name, result, notes)
    VALUES (51, v_loan_id, 'A. Uwimana', 'CLEARED', 'Temp SET NULL demo check')
    RETURNING check_id INTO v_check_id;

    DELETE FROM loans WHERE loan_id = v_loan_id;

    SELECT loan_id INTO v_null_fk FROM conservation_checks WHERE check_id = v_check_id;
    DBMS_OUTPUT.PUT_LINE('2. ON DELETE SET NULL: check_id=' || v_check_id || ' still exists with loan_id=' || NVL(TO_CHAR(v_null_fk), 'NULL'));

    -- 3. NO ACTION: deleting a parent DEPARTMENT with artworks is rejected (ORA-02292)
    DECLARE
        v_dept_id NUMBER;
    BEGIN
        SELECT MIN(department_id) INTO v_dept_id FROM artworks;
        DELETE FROM departments WHERE department_id = v_dept_id;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('3. NO ACTION: parent delete blocked -> ' || SQLERRM);
    END;

    ROLLBACK TO before_cascade_demo;
    DBMS_OUTPUT.PUT_LINE('Demo rolled back cleanly; seed data unchanged.');
END;
/