-- 02_constraints.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

-- Primary Keys
ALTER TABLE departments          ADD CONSTRAINT pk_departments          PRIMARY KEY (department_id);
ALTER TABLE classifications      ADD CONSTRAINT pk_classifications      PRIMARY KEY (classification_id);
ALTER TABLE exhibitions          ADD CONSTRAINT pk_exhibitions          PRIMARY KEY (exhibition_id);
ALTER TABLE borrowers            ADD CONSTRAINT pk_borrowers            PRIMARY KEY (borrower_id);
ALTER TABLE artworks             ADD CONSTRAINT pk_artworks             PRIMARY KEY (artwork_id);
ALTER TABLE exhibition_artworks  ADD CONSTRAINT pk_exhibition_artworks  PRIMARY KEY (exhibition_id, artwork_id);
ALTER TABLE loans                ADD CONSTRAINT pk_loans                PRIMARY KEY (loan_id);
ALTER TABLE conservation_checks  ADD CONSTRAINT pk_conservation_checks  PRIMARY KEY (check_id);
ALTER TABLE audit_log            ADD CONSTRAINT pk_audit_log            PRIMARY KEY (log_id);

-- Unique Constraints
ALTER TABLE departments      ADD CONSTRAINT uq_departments_name       UNIQUE (department_name);
ALTER TABLE classifications  ADD CONSTRAINT uq_classifications_name   UNIQUE (classification_name);
ALTER TABLE artworks         ADD CONSTRAINT uq_artworks_met_obj_id    UNIQUE (met_object_id);
ALTER TABLE borrowers        ADD CONSTRAINT uq_borrowers_name         UNIQUE (institution_name);
ALTER TABLE borrowers        ADD CONSTRAINT uq_borrowers_email        UNIQUE (contact_email);

-- Check Constraints
ALTER TABLE classifications ADD CONSTRAINT ck_classifications_max_days
    CHECK (max_loan_days IN (90, 365));

ALTER TABLE artworks ADD CONSTRAINT ck_artworks_date_range
    CHECK (object_end_date >= object_begin_date);

ALTER TABLE artworks ADD CONSTRAINT ck_artworks_acc_year
    CHECK (accession_year IS NULL OR accession_year BETWEEN 1870 AND 2030);

ALTER TABLE artworks ADD CONSTRAINT ck_artworks_status
    CHECK (status IN ('AVAILABLE', 'ON_LOAN', 'ON_EXHIBITION', 'UNDER_CONSERVATION', 'MISSING', 'DEACCESSIONED'));

ALTER TABLE exhibitions ADD CONSTRAINT ck_exhibitions_dates
    CHECK (end_date >= start_date);

ALTER TABLE exhibition_artworks ADD CONSTRAINT ck_exh_artworks_dates
    CHECK (display_end >= display_start);

ALTER TABLE borrowers ADD CONSTRAINT ck_borrowers_accredited
    CHECK (is_accredited IN ('Y', 'N'));

ALTER TABLE loans ADD CONSTRAINT ck_loans_dates
    CHECK (end_date >= start_date);

ALTER TABLE loans ADD CONSTRAINT ck_loans_return_date
    CHECK (return_date IS NULL OR return_date >= start_date);

ALTER TABLE loans ADD CONSTRAINT ck_loans_duration
    CHECK (duration_days IS NULL OR duration_days > 0);

ALTER TABLE loans ADD CONSTRAINT ck_loans_status
    CHECK (status IN ('PENDING', 'APPROVED', 'ACTIVE', 'OVERDUE', 'RETURNED', 'REJECTED'));

ALTER TABLE loans ADD CONSTRAINT ck_loans_renewal
    CHECK (renewal_count IN (0, 1));

ALTER TABLE conservation_checks ADD CONSTRAINT ck_checks_result
    CHECK (result IN ('CLEARED', 'NEEDS_REPAIR'));

ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_action
    CHECK (action IN ('INSERT', 'UPDATE', 'DELETE'));

-- Foreign Keys (with explicit referential delete rules)
ALTER TABLE artworks ADD CONSTRAINT fk_artworks_department
    FOREIGN KEY (department_id) REFERENCES departments (department_id);

ALTER TABLE artworks ADD CONSTRAINT fk_artworks_classification
    FOREIGN KEY (classification_id) REFERENCES classifications (classification_id);

ALTER TABLE exhibition_artworks ADD CONSTRAINT fk_exh_artworks_exhibition
    FOREIGN KEY (exhibition_id) REFERENCES exhibitions (exhibition_id) ON DELETE CASCADE;

ALTER TABLE exhibition_artworks ADD CONSTRAINT fk_exh_artworks_artwork
    FOREIGN KEY (artwork_id) REFERENCES artworks (artwork_id);

ALTER TABLE loans ADD CONSTRAINT fk_loans_artwork
    FOREIGN KEY (artwork_id) REFERENCES artworks (artwork_id);

ALTER TABLE loans ADD CONSTRAINT fk_loans_borrower
    FOREIGN KEY (borrower_id) REFERENCES borrowers (borrower_id);

ALTER TABLE conservation_checks ADD CONSTRAINT fk_checks_artwork
    FOREIGN KEY (artwork_id) REFERENCES artworks (artwork_id);

ALTER TABLE conservation_checks ADD CONSTRAINT fk_checks_loan
    FOREIGN KEY (loan_id) REFERENCES loans (loan_id) ON DELETE SET NULL;

-- Verify all named constraints are ENABLED and VALIDATED
SELECT constraint_name,
       constraint_type,
       table_name,
       delete_rule,
       status,
       validated
FROM user_constraints
WHERE constraint_name NOT LIKE 'SYS_%'
ORDER BY table_name, constraint_type, constraint_name;