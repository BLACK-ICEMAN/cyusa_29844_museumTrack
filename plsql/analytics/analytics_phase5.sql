-- analytics_phase5.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;
SET LINESIZE 180;
SET PAGESIZE 50;

-- Q1 (DENSE_RANK): Which departments have the highest active circulation rate?
-- Decision: Helps curators balance outgoing loans and gallery rotations across departments.
SELECT d.department_name,
       COUNT(a.artwork_id) AS total_artworks,
       SUM(CASE WHEN a.status IN ('ON_LOAN', 'ON_EXHIBITION') THEN 1 ELSE 0 END) AS active_count,
       ROUND(
           SUM(CASE WHEN a.status IN ('ON_LOAN', 'ON_EXHIBITION') THEN 1 ELSE 0 END) * 100.0
           / NULLIF(COUNT(a.artwork_id), 0), 2
       ) AS utilization_pct,
       DENSE_RANK() OVER (
           ORDER BY SUM(CASE WHEN a.status IN ('ON_LOAN', 'ON_EXHIBITION') THEN 1 ELSE 0 END) DESC,
                    COUNT(a.artwork_id) DESC
       ) AS circulation_rank
FROM   departments d
JOIN   artworks a ON a.department_id = d.department_id
GROUP BY d.department_name
ORDER BY circulation_rank, d.department_name;

-- Q2 (ROW_NUMBER): What is the single most recent conservation check for each checked artwork?
-- Decision: Gives conservators immediate visibility into current condition without self-joins.
SELECT artwork_id,
       title,
       check_id,
       check_date,
       inspector_name,
       result
FROM (
    SELECT a.artwork_id,
           SUBSTR(a.title, 1, 45) AS title,
           c.check_id,
           c.check_date,
           c.inspector_name,
           c.result,
           ROW_NUMBER() OVER (PARTITION BY c.artwork_id ORDER BY c.check_date DESC, c.check_id DESC) AS rn
    FROM   conservation_checks c
    JOIN   artworks a ON a.artwork_id = c.artwork_id
)
WHERE rn = 1
ORDER BY check_date DESC;

-- Q3 (Running SUM): How has cumulative outward loan volume grown chronologically?
-- Decision: Tracks seasonal lending demand and registrar workload over time.
SELECT loan_id,
       start_date,
       status,
       COUNT(*) OVER (ORDER BY start_date, loan_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_loans
FROM   loans
ORDER BY start_date, loan_id;

-- Q4 (LAG): How many days elapsed between consecutive conservation checks for the same artwork?
-- Decision: Flags pieces undergoing frequent repeat inspections so conservation can investigate root causes.
SELECT c.artwork_id,
       c.check_id,
       c.check_date,
       LAG(c.check_date) OVER (PARTITION BY c.artwork_id ORDER BY c.check_date, c.check_id) AS prev_check_date,
       TRUNC(c.check_date) - TRUNC(LAG(c.check_date) OVER (PARTITION BY c.artwork_id ORDER BY c.check_date, c.check_id)) AS days_since_prev_check,
       c.result
FROM   conservation_checks c
ORDER BY c.artwork_id, c.check_date;
