-- 08_constraint_tests.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET SERVEROUTPUT ON;

-- 1. PRIMARY KEY violation (duplicate department_id = 1)
BEGIN
    INSERT INTO departments (department_id, department_name)
    VALUES (1, 'Duplicate PK Department');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('1. PK Test PASSED -> ' || SQLERRM);
END;
/

-- 2. UNIQUE violation (duplicate institution_name in BORROWERS)
BEGIN
    INSERT INTO borrowers (institution_name, country, contact_email, is_accredited)
    VALUES ('Rwanda Art Museum', 'Rwanda', 'newemail@rwandamuseum.rw', 'Y');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('2. UQ Test PASSED -> ' || SQLERRM);
END;
/

-- 3. FOREIGN KEY violation (non-existent department_id = 99999 in ARTWORKS)
BEGIN
    INSERT INTO artworks (
        met_object_id, object_number, title, object_begin_date,
        object_end_date, medium, department_id, classification_id
    ) VALUES (
        9999999, 'TEST.999', 'Orphan Test Artwork', 1900,
        1905, 'Bronze', 99999, 1
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('3. FK Test PASSED -> ' || SQLERRM);
END;
/

-- 4. CHECK violation (invalid artwork status and invalid renewal_count = 2)
BEGIN
    INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, status, renewal_count)
    VALUES (30, 1, DATE '2027-01-10', DATE '2027-02-10', 'ACTIVE', 2);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('4. CK Test PASSED -> ' || SQLERRM);
END;
/

-- 5. NOT NULL violation (NULL title in EXHIBITIONS)
BEGIN
    INSERT INTO exhibitions (title, gallery_room, start_date, end_date)
    VALUES (NULL, 'Gallery A1', DATE '2027-02-01', DATE '2027-03-01');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('5. NOT NULL Test PASSED -> ' || SQLERRM);
END;
/

-- Confirm all named constraints are ENABLED and VALIDATED
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE constraint_name NOT LIKE 'SYS_%'
ORDER BY table_name, constraint_type;