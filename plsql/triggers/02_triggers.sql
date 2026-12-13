-- 02_triggers.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

-- 1. Simple statement-level trigger on ARTWORKS
CREATE OR REPLACE TRIGGER trg_artworks_restrict_dml
BEFORE INSERT OR UPDATE OR DELETE ON artworks
DECLARE
    v_op     VARCHAR2(15);
    v_check  VARCHAR2(300);
BEGIN
    v_op := CASE
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING  THEN 'UPDATE'
                ELSE 'DELETE'
            END;

    v_check := fn_check_dml_allowed(SYSDATE);

    IF v_check LIKE 'DENIED%' THEN
        sp_log_security_event('ARTWORKS', v_op, 'DENIED', v_check);
        RAISE_APPLICATION_ERROR(-20501, v_check);
    ELSE
        sp_log_security_event('ARTWORKS', v_op, 'ALLOWED', 'Weekend/non-holiday window');
    END IF;
END trg_artworks_restrict_dml;
/

-- 2. Simple statement-level trigger on CONSERVATION_CHECKS
CREATE OR REPLACE TRIGGER trg_checks_restrict_dml
BEFORE INSERT OR UPDATE OR DELETE ON conservation_checks
DECLARE
    v_op     VARCHAR2(15);
    v_check  VARCHAR2(300);
BEGIN
    v_op := CASE
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING  THEN 'UPDATE'
                ELSE 'DELETE'
            END;

    v_check := fn_check_dml_allowed(SYSDATE);

    IF v_check LIKE 'DENIED%' THEN
        sp_log_security_event('CONSERVATION_CHECKS', v_op, 'DENIED', v_check);
        RAISE_APPLICATION_ERROR(-20502, v_check);
    ELSE
        sp_log_security_event('CONSERVATION_CHECKS', v_op, 'ALLOWED', 'Weekend/non-holiday window');
    END IF;
END trg_checks_restrict_dml;
/

-- 3. Compound trigger on LOANS (enforces restriction once per statement + counts affected rows)
CREATE OR REPLACE TRIGGER trg_loans_compound_audit
FOR INSERT OR UPDATE OR DELETE ON loans
COMPOUND TRIGGER
    v_op        VARCHAR2(15);
    v_check     VARCHAR2(300);
    v_row_count NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        v_op := CASE
                    WHEN INSERTING THEN 'INSERT'
                    WHEN UPDATING  THEN 'UPDATE'
                    ELSE 'DELETE'
                END;
        v_row_count := 0;
        v_check := fn_check_dml_allowed(SYSDATE);

        IF v_check LIKE 'DENIED%' THEN
            sp_log_security_event('LOANS', v_op, 'DENIED', v_check);
            RAISE_APPLICATION_ERROR(-20503, v_check);
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        v_row_count := v_row_count + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        sp_log_security_event(
            'LOANS',
            v_op,
            'ALLOWED',
            'Compound trigger allowed ' || v_row_count || ' row(s)'
        );
    END AFTER STATEMENT;
END trg_loans_compound_audit;
/
