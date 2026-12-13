-- queries_phase4.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

-- 1. Multi-table JOIN: active and overdue loans with borrower and fragility cap
SELECT l.loan_id,
       a.title,
       c.material_family,
       c.max_loan_days,
       b.institution_name,
       l.start_date,
       l.end_date,
       l.status
FROM loans l
JOIN artworks a        ON l.artwork_id = a.artwork_id
JOIN classifications c ON a.classification_id = c.classification_id
JOIN borrowers b       ON l.borrower_id = b.borrower_id
WHERE l.status IN ('ACTIVE', 'OVERDUE')
ORDER BY l.end_date;

-- 2. GROUP BY: artwork count and fragility split by department
SELECT d.department_name,
       COUNT(a.artwork_id) AS artwork_count,
       SUM(CASE WHEN c.max_loan_days = 90 THEN 1 ELSE 0 END) AS fragile_90d_count,
       SUM(CASE WHEN c.max_loan_days = 365 THEN 1 ELSE 0 END) AS durable_365d_count
FROM departments d
JOIN artworks a        ON d.department_id = a.department_id
JOIN classifications c ON a.classification_id = c.classification_id
GROUP BY d.department_name
ORDER BY artwork_count DESC;

-- 3. Subquery: borrowers that currently have an OVERDUE loan (BR-08 freeze list)
SELECT borrower_id, institution_name, country, contact_email
FROM borrowers
WHERE borrower_id IN (
    SELECT borrower_id
    FROM loans
    WHERE status = 'OVERDUE'
);

-- 4. Query all three Phase IV views
SELECT * FROM vw_loan_operations_report FETCH FIRST 5 ROWS ONLY;
SELECT * FROM vw_dept_collection_summary ORDER BY total_artworks DESC FETCH FIRST 5 ROWS ONLY;
SELECT * FROM vw_available_artworks_ro FETCH FIRST 5 ROWS ONLY;