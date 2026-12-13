-- 03_indexes.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

-- Execution plan BEFORE adding idx_loans_artwork_status
EXPLAIN PLAN FOR
SELECT loan_id, borrower_id, start_date, end_date
FROM loans
WHERE artwork_id = 10 AND status = 'ACTIVE';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Foreign key indexes (prevent full child-table scans/locks on parent deletes and speed up joins)
CREATE INDEX idx_artworks_dept_id
    ON artworks (department_id) TABLESPACE museumtrack_idx;
-- speeds up department-level collection queries and parent delete checks on DEPARTMENTS.

CREATE INDEX idx_artworks_class_id
    ON artworks (classification_id) TABLESPACE museumtrack_idx;
-- speeds up BR-05 fragility cap joins between ARTWORKS and CLASSIFICATIONS.

CREATE INDEX idx_exh_artworks_exh_id
    ON exhibition_artworks (exhibition_id) TABLESPACE museumtrack_idx;
-- prevents full-table lock/scan during ON DELETE CASCADE from EXHIBITIONS.

CREATE INDEX idx_exh_artworks_art_id
    ON exhibition_artworks (artwork_id) TABLESPACE museumtrack_idx;
-- speeds up BR-01 cross-channel availability checks for an artwork in exhibitions.

CREATE INDEX idx_loans_artwork_id
    ON loans (artwork_id) TABLESPACE museumtrack_idx;
-- speeds up loan history lookups and parent delete checks on ARTWORKS.

CREATE INDEX idx_loans_borrower_id
    ON loans (borrower_id) TABLESPACE museumtrack_idx;
-- speeds up BR-08 overdue borrower freeze checks and borrower loan reports.

CREATE INDEX idx_checks_artwork_id
    ON conservation_checks (artwork_id) TABLESPACE museumtrack_idx;
-- speeds up BR-03 180-day conservation clearance lookups per artwork.

CREATE INDEX idx_checks_loan_id
    ON conservation_checks (loan_id) TABLESPACE museumtrack_idx;
-- prevents full-table scan when ON DELETE SET NULL runs on LOANS.

-- Composite index (frequently filtered together in availability & overdue checks)
CREATE INDEX idx_loans_artwork_status
    ON loans (artwork_id, status) TABLESPACE museumtrack_idx;
-- optimizes BR-01 overlap checks filtering LOANS by artwork_id and active/pending status.

-- Function-based index (case-insensitive artwork title search in APEX Interactive Grid)
CREATE INDEX idx_artworks_upper_title
    ON artworks (UPPER(title)) TABLESPACE museumtrack_idx;
-- supports fast case-insensitive title searches without full table scan.

-- Frequent filter index on audit_log
CREATE INDEX idx_audit_log_table_rec
    ON audit_log (table_name, record_id) TABLESPACE museumtrack_idx;
-- speeds up audit trail lookups for a specific loan or artwork record.

-- Execution plan AFTER adding idx_loans_artwork_status
EXPLAIN PLAN FOR
SELECT loan_id, borrower_id, start_date, end_date
FROM loans
WHERE artwork_id = 10 AND status = 'ACTIVE';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Verify all indexes are stored in MUSEUMTRACK_IDX
SELECT index_name, table_name, tablespace_name, uniqueness, status
FROM user_indexes
WHERE index_name LIKE 'IDX_%'
ORDER BY table_name, index_name;