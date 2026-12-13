-- fn_is_artwork_loanable.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

CREATE OR REPLACE FUNCTION fn_is_artwork_loanable (
    p_artwork_id     IN artworks.artwork_id%TYPE,
    p_requested_days IN NUMBER
) RETURN CHAR
IS
    v_status      artworks.status%TYPE;
    v_quarantine  artworks.quarantine_until%TYPE;
    v_max_days    classifications.max_loan_days%TYPE;
BEGIN
    IF p_requested_days IS NULL OR p_requested_days <= 0 THEN
        RETURN 'N';
    END IF;

    SELECT a.status, a.quarantine_until, c.max_loan_days
    INTO   v_status, v_quarantine, v_max_days
    FROM   artworks a
    JOIN   classifications c ON c.classification_id = a.classification_id
    WHERE  a.artwork_id = p_artwork_id;

    IF v_status <> 'AVAILABLE' THEN
        RETURN 'N';
    END IF;

    IF v_quarantine IS NOT NULL AND v_quarantine > TRUNC(SYSDATE) THEN
        RETURN 'N';
    END IF;

    IF p_requested_days > v_max_days THEN
        RETURN 'N';
    END IF;

    RETURN 'Y';
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Artwork ID ' || p_artwork_id || ' does not exist.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Validation failed: ' || SQLERRM);
END fn_is_artwork_loanable;
/
