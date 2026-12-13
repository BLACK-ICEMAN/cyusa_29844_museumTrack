-- 04_views.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

-- Reporting view joining loans, artworks, borrowers, departments, and classifications
CREATE OR REPLACE VIEW vw_loan_operations_report AS
SELECT l.loan_id,
       a.object_number,
       a.title AS artwork_title,
       d.department_name,
       c.material_family,
       c.max_loan_days,
       b.institution_name AS borrower_institution,
       b.country AS borrower_country,
       l.start_date,
       l.end_date,
       l.return_date,
       l.duration_days,
       l.status AS loan_status,
       l.renewal_count
FROM loans l
JOIN artworks a        ON l.artwork_id = a.artwork_id
JOIN departments d     ON a.department_id = d.department_id
JOIN classifications c ON a.classification_id = c.classification_id
JOIN borrowers b       ON l.borrower_id = b.borrower_id;

-- Department summary view using GROUP BY
CREATE OR REPLACE VIEW vw_dept_collection_summary AS
SELECT d.department_name,
       COUNT(a.artwork_id) AS total_artworks,
       SUM(CASE WHEN a.status = 'AVAILABLE' THEN 1 ELSE 0 END) AS available_count,
       SUM(CASE WHEN a.status = 'ON_LOAN' THEN 1 ELSE 0 END) AS on_loan_count,
       SUM(CASE WHEN a.status = 'ON_EXHIBITION' THEN 1 ELSE 0 END) AS on_exhibition_count,
       SUM(CASE WHEN a.status = 'UNDER_CONSERVATION' THEN 1 ELSE 0 END) AS under_conservation_count,
       ROUND(AVG(c.max_loan_days), 1) AS avg_max_loan_days
FROM departments d
LEFT JOIN artworks a        ON d.department_id = a.department_id
LEFT JOIN classifications c ON a.classification_id = c.classification_id
GROUP BY d.department_name;

-- Protected view (WITH READ ONLY)
-- Chosen WITH READ ONLY (instead of WITH CHECK OPTION) so curators and registrars
-- can browse lendable artworks without risking direct INSERT/UPDATE/DELETE through
-- the joined view, ensuring all bookings go through MuseumTrack's PL/SQL rules.
CREATE OR REPLACE VIEW vw_available_artworks_ro AS
SELECT a.artwork_id,
       a.met_object_id,
       a.object_number,
       a.title,
       a.artist_name,
       d.department_name,
       c.classification_name,
       c.material_family,
       c.max_loan_days,
       a.quarantine_until
FROM artworks a
JOIN departments d     ON a.department_id = d.department_id
JOIN classifications c ON a.classification_id = c.classification_id
WHERE a.status = 'AVAILABLE'
  AND (a.quarantine_until IS NULL OR a.quarantine_until < TRUNC(SYSDATE))
WITH READ ONLY;

-- Query each view to verify results
SELECT * FROM vw_loan_operations_report FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_dept_collection_summary ORDER BY total_artworks DESC;
SELECT * FROM vw_available_artworks_ro FETCH FIRST 10 ROWS ONLY;