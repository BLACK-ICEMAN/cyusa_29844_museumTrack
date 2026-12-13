-- 06_clean.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET SERVEROUTPUT ON;

DECLARE
    v_count NUMBER;
BEGIN
    -- Step 1: Trim leading and trailing whitespace from key text columns
    UPDATE stg_met_objects
    SET object_number       = TRIM(object_number),
        department          = TRIM(department),
        title               = TRIM(title),
        artist_display_name = TRIM(artist_display_name),
        medium              = TRIM(medium),
        dimensions          = TRIM(dimensions),
        credit_line         = TRIM(credit_line),
        classification      = TRIM(classification),
        object_id           = TRIM(object_id),
        object_begin_date   = TRIM(object_begin_date),
        object_end_date     = TRIM(object_end_date),
        accession_year      = TRIM(accession_year)
    WHERE object_number       != TRIM(object_number)
       OR department          != TRIM(department)
       OR title               != TRIM(title)
       OR artist_display_name != TRIM(artist_display_name)
       OR medium              != TRIM(medium)
       OR dimensions          != TRIM(dimensions)
       OR credit_line         != TRIM(credit_line)
       OR classification      != TRIM(classification);
    v_count := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 1 (Trim whitespace): ' || v_count || ' rows updated.');

    -- Step 2: Collapse multiple internal spaces in department and classification
    UPDATE stg_met_objects
    SET department     = REGEXP_REPLACE(department, '\s+', ' '),
        classification = REGEXP_REPLACE(classification, '\s+', ' ')
    WHERE REGEXP_LIKE(department, '\s{2,}')
       OR REGEXP_LIKE(classification, '\s{2,}');
    v_count := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 2 (Normalize internal spaces): ' || v_count || ' rows updated.');

    -- Step 3: Convert blank or invalid accession_year strings to NULL
    UPDATE stg_met_objects
    SET accession_year = NULL
    WHERE TRIM(accession_year) IS NULL
       OR VALIDATE_CONVERSION(accession_year AS NUMBER) = 0;
    v_count := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 3 (Blank/invalid accession_year -> NULL): ' || v_count || ' rows updated.');

    -- Step 4: Fix inverted date ranges where object_end_date < object_begin_date
    UPDATE stg_met_objects
    SET object_end_date = object_begin_date
    WHERE VALIDATE_CONVERSION(object_begin_date AS NUMBER) = 1
      AND VALIDATE_CONVERSION(object_end_date AS NUMBER) = 1
      AND TO_NUMBER(object_end_date) < TO_NUMBER(object_begin_date);
    v_count := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 4 (Fix inverted object_end_date): ' || v_count || ' rows updated.');

    -- Step 5: Remove duplicate rows sharing the same object_id (keep earliest ROWID)
    DELETE FROM stg_met_objects s
    WHERE s.ROWID > (
        SELECT MIN(s2.ROWID)
        FROM stg_met_objects s2
        WHERE s2.object_id = s.object_id
    );
    v_count := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Step 5 (Remove duplicate object_id rows): ' || v_count || ' rows deleted.');

    COMMIT;
END;
/

-- Confirm staging row count after cleaning
SELECT COUNT(*) AS staging_rows_after_clean FROM stg_met_objects;