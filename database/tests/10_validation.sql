-- 10_validation.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SHOW CON_NAME;

-- 1. Staging vs Target row counts (ARTWORKS should match cleaned STG_MET_OBJECTS)
SELECT 'STG_MET_OBJECTS' AS table_name, COUNT(*) AS row_count FROM stg_met_objects
UNION ALL SELECT 'DEPARTMENTS',         COUNT(*) FROM departments
UNION ALL SELECT 'CLASSIFICATIONS',     COUNT(*) FROM classifications
UNION ALL SELECT 'ARTWORKS',            COUNT(*) FROM artworks
UNION ALL SELECT 'EXHIBITIONS',         COUNT(*) FROM exhibitions
UNION ALL SELECT 'EXHIBITION_ARTWORKS', COUNT(*) FROM exhibition_artworks
UNION ALL SELECT 'BORROWERS',           COUNT(*) FROM borrowers
UNION ALL SELECT 'LOANS',               COUNT(*) FROM loans
UNION ALL SELECT 'CONSERVATION_CHECKS', COUNT(*) FROM conservation_checks
UNION ALL SELECT 'AUDIT_LOG',           COUNT(*) FROM audit_log;

-- 2. Orphan check across all foreign keys (every count must be 0)
SELECT 'artworks -> departments' AS fk_check, COUNT(*) AS orphan_count
FROM artworks a LEFT JOIN departments d ON a.department_id = d.department_id WHERE d.department_id IS NULL
UNION ALL
SELECT 'artworks -> classifications', COUNT(*)
FROM artworks a LEFT JOIN classifications c ON a.classification_id = c.classification_id WHERE c.classification_id IS NULL
UNION ALL
SELECT 'exhibition_artworks -> exhibitions', COUNT(*)
FROM exhibition_artworks ea LEFT JOIN exhibitions e ON ea.exhibition_id = e.exhibition_id WHERE e.exhibition_id IS NULL
UNION ALL
SELECT 'exhibition_artworks -> artworks', COUNT(*)
FROM exhibition_artworks ea LEFT JOIN artworks a ON ea.artwork_id = a.artwork_id WHERE a.artwork_id IS NULL
UNION ALL
SELECT 'loans -> artworks', COUNT(*)
FROM loans l LEFT JOIN artworks a ON l.artwork_id = a.artwork_id WHERE a.artwork_id IS NULL
UNION ALL
SELECT 'loans -> borrowers', COUNT(*)
FROM loans l LEFT JOIN borrowers b ON l.borrower_id = b.borrower_id WHERE b.borrower_id IS NULL
UNION ALL
SELECT 'conservation_checks -> artworks', COUNT(*)
FROM conservation_checks cc LEFT JOIN artworks a ON cc.artwork_id = a.artwork_id WHERE a.artwork_id IS NULL
UNION ALL
SELECT 'conservation_checks -> loans (non-null)', COUNT(*)
FROM conservation_checks cc LEFT JOIN loans l ON cc.loan_id = l.loan_id WHERE cc.loan_id IS NOT NULL AND l.loan_id IS NULL;

-- 3. Verify all constraints are ENABLED and VALIDATED
SELECT status, validated, COUNT(*) AS constraint_count
FROM user_constraints
GROUP BY status, validated;