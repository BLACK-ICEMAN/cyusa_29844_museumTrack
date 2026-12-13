-- 07_load_tables.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SET DEFINE OFF;

-- 1. Parent Table: DEPARTMENTS (15 distinct departments from staging)
INSERT INTO departments (department_name)
SELECT DISTINCT department
FROM stg_met_objects
WHERE department IS NOT NULL
ORDER BY department;

-- 2. Parent Table: CLASSIFICATIONS (235 distinct classifications mapped to BR-05 families)
INSERT INTO classifications (classification_name, material_family, max_loan_days)
SELECT DISTINCT
       classification,
       CASE
           WHEN REGEXP_LIKE(LOWER(classification), 'paper|print|drawing|photograph|book|manuscript|poster|ephemera|calligraphy|watercolor|pastel|miniature')
               THEN 'Works on Paper & Prints'
           WHEN REGEXP_LIKE(LOWER(classification), 'textile|costume|lace|embroidery|tapestry|carpet|rug|silk|woven|dress|fan')
               THEN 'Textiles & Costumes'
           WHEN REGEXP_LIKE(LOWER(classification), 'painting|panel|canvas|scroll|screen|fresco|icon')
               THEN 'Paintings & Works on Panel'
           WHEN REGEXP_LIKE(LOWER(classification), 'wood|ivory|bone|leather|basket|lacquer|shell|feather|horn|furniture|musical')
               THEN 'Wood & Organic Materials'
           WHEN REGEXP_LIKE(LOWER(classification), 'metal|gold|silver|bronze|iron|steel|copper|brass|coin|medal|armor|arms|sword|dagger|firearm|blade|helm')
               THEN 'Metal & Arms/Armor'
           WHEN REGEXP_LIKE(LOWER(classification), 'stone|sculpture|marble|limestone|granite|jade|seal|relief|statue|carving')
               THEN 'Stone & Sculpture'
           WHEN REGEXP_LIKE(LOWER(classification), 'ceramic|glass|porcelain|pottery|terracotta|earthenware|stoneware|enamel|mosaic|tile|vessel')
               THEN 'Ceramics & Glass'
           ELSE 'Other / Mixed Media'
       END AS material_family,
       CASE
           WHEN REGEXP_LIKE(LOWER(classification), 'paper|print|drawing|photograph|book|manuscript|poster|ephemera|calligraphy|watercolor|pastel|miniature|textile|costume|lace|embroidery|tapestry|carpet|rug|silk|woven|dress|fan|painting|panel|canvas|scroll|screen|fresco|icon|wood|ivory|bone|leather|basket|lacquer|shell|feather|horn|furniture|musical')
               THEN 90
           ELSE 365
       END AS max_loan_days
FROM stg_met_objects
WHERE classification IS NOT NULL
ORDER BY classification;

-- 3. Parent Table: BORROWERS (12 partner institutions; 1 unaccredited for BR-08 testing)
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Rwanda Art Museum', 'Rwanda', 'registrar@rwandamuseum.rw', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Louvre Abu Dhabi', 'United Arab Emirates', 'loans@louvreabudhabi.ae', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('The British Museum', 'United Kingdom', 'collections@britishmuseum.org', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Rijksmuseum Amsterdam', 'Netherlands', 'registrar@rijksmuseum.nl', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Kunsthaus Zurich', 'Switzerland', 'loans@kunsthaus.ch', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Smithsonian National Museum of African Art', 'United States', 'nmafa-loans@si.edu', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Tokyo National Museum', 'Japan', 'curatorial@tnm.jp', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Museo Nacional del Prado', 'Spain', 'prestamos@museodelprado.es', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Victoria and Albert Museum', 'United Kingdom', 'loans@vam.ac.uk', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('National Gallery of Canada', 'Canada', 'registrar@gallery.ca', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Iziko South African National Gallery', 'South Africa', 'loans@iziko.org.za', 'Y');
INSERT INTO borrowers (institution_name, country, contact_email, is_accredited) VALUES ('Regional Heritage Annex', 'Kenya', 'office@heritageannex.org', 'N');

-- 4. Parent Table: EXHIBITIONS (6 internal gallery exhibitions)
INSERT INTO exhibitions (title, gallery_room, start_date, end_date) VALUES ('Sacred Metalwork Across Centuries', 'Gallery A1', DATE '2026-10-01', DATE '2027-01-31');
INSERT INTO exhibitions (title, gallery_room, start_date, end_date) VALUES ('Textiles of the Silk and Spice Routes', 'Gallery B2', DATE '2026-11-15', DATE '2027-02-28');
INSERT INTO exhibitions (title, gallery_room, start_date, end_date) VALUES ('Stone, Seal, and Script in Antiquity', 'Gallery C1', DATE '2026-09-01', DATE '2026-12-30');
INSERT INTO exhibitions (title, gallery_room, start_date, end_date) VALUES ('Ceramics of Trade and Ceremony', 'Gallery A3', DATE '2027-01-15', DATE '2027-04-30');
INSERT INTO exhibitions (title, gallery_room, start_date, end_date) VALUES ('Printmakers and Paper Masters', 'Gallery B1', DATE '2026-12-01', DATE '2027-03-15');
INSERT INTO exhibitions (title, gallery_room, start_date, end_date) VALUES ('Arms, Armor, and Courtly Craft', 'Gallery C2', DATE '2026-06-01', DATE '2026-08-31');

-- 5. Child Table: ARTWORKS (all 1,500 cleaned Met objects)
INSERT INTO artworks (
    met_object_id, object_number, title, artist_name,
    object_begin_date, object_end_date, accession_year,
    medium, dimensions, credit_line, status,
    department_id, classification_id
)
SELECT TO_NUMBER(s.object_id),
       s.object_number,
       SUBSTR(s.title, 1, 500),
       SUBSTR(s.artist_display_name, 1, 250),
       TO_NUMBER(s.object_begin_date),
       TO_NUMBER(s.object_end_date),
       CASE WHEN s.accession_year IS NOT NULL THEN TO_NUMBER(s.accession_year) ELSE NULL END,
       SUBSTR(s.medium, 1, 500),
       SUBSTR(s.dimensions, 1, 2000),
       SUBSTR(s.credit_line, 1, 500),
       'AVAILABLE',
       d.department_id,
       c.classification_id
FROM stg_met_objects s
JOIN departments d     ON s.department = d.department_name
JOIN classifications c ON s.classification = c.classification_name
WHERE VALIDATE_CONVERSION(s.object_id AS NUMBER) = 1
  AND VALIDATE_CONVERSION(s.object_begin_date AS NUMBER) = 1
  AND VALIDATE_CONVERSION(s.object_end_date AS NUMBER) = 1;

-- 6. Child Table: EXHIBITION_ARTWORKS (place 15 artworks into active exhibitions)
INSERT INTO exhibition_artworks (exhibition_id, artwork_id, display_start, display_end)
SELECT 1, artwork_id, DATE '2026-10-05', DATE '2027-01-25'
FROM artworks WHERE artwork_id BETWEEN 1 AND 5;

INSERT INTO exhibition_artworks (exhibition_id, artwork_id, display_start, display_end)
SELECT 2, artwork_id, DATE '2026-11-20', DATE '2027-02-20'
FROM artworks WHERE artwork_id BETWEEN 6 AND 10;

INSERT INTO exhibition_artworks (exhibition_id, artwork_id, display_start, display_end)
SELECT 3, artwork_id, DATE '2026-09-05', DATE '2026-12-28'
FROM artworks WHERE artwork_id BETWEEN 11 AND 15;

UPDATE artworks SET status = 'ON_EXHIBITION' WHERE artwork_id BETWEEN 1 AND 15;

-- 7. Child Table: LOANS (20 realistic loans across all lifecycle statuses)
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (16, 1, DATE '2026-10-10', DATE '2027-01-05', NULL, 87, 'ACTIVE', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (17, 2, DATE '2026-11-01', DATE '2027-01-20', NULL, 80, 'ACTIVE', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (18, 3, DATE '2026-08-01', DATE '2026-11-01', NULL, 92, 'OVERDUE', 1);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (19, 4, DATE '2026-09-15', DATE '2026-11-30', NULL, 76, 'OVERDUE', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (20, 5, DATE '2026-05-01', DATE '2026-07-25', DATE '2026-07-24', 84, 'RETURNED', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (21, 6, DATE '2026-06-10', DATE '2026-09-01', DATE '2026-08-30', 81, 'RETURNED', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (22, 7, DATE '2026-12-20', DATE '2027-03-10', NULL, 80, 'APPROVED', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (23, 8, DATE '2027-01-05', DATE '2027-03-20', NULL, 74, 'PENDING', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (24, 9, DATE '2026-04-01', DATE '2026-06-15', DATE '2026-06-14', 74, 'RETURNED', 0);
INSERT INTO loans (artwork_id, borrower_id, start_date, end_date, return_date, duration_days, status, renewal_count)
VALUES (25, 10, DATE '2026-10-01', DATE '2026-10-15', NULL, 14, 'REJECTED', 0);

UPDATE artworks SET status = 'ON_LOAN' WHERE artwork_id IN (16, 17, 18, 19);
UPDATE artworks SET status = 'UNDER_CONSERVATION', quarantine_until = TRUNC(SYSDATE) + 20 WHERE artwork_id IN (20, 21);

-- 8. Child Table: CONSERVATION_CHECKS (pre-loan cleared, expired, and post-return checks)
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (16, 1, SYSDATE - 70, 'A. Uwimana', 'CLEARED', 'Pre-loan surface and mount check passed.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (17, 2, SYSDATE - 50, 'A. Uwimana', 'CLEARED', 'Pre-loan humidity tolerance verified.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (20, 5, SYSDATE - 10, 'M. Habimana', 'NEEDS_REPAIR', 'Post-return minor frame stabilization required during quarantine.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (21, 6, SYSDATE - 8, 'M. Habimana', 'CLEARED', 'Post-return inspection clean; awaiting quarantine end.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (26, NULL, SYSDATE - 30, 'A. Uwimana', 'CLEARED', 'Routine gallery check; cleared for upcoming loan.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (27, NULL, SYSDATE - 45, 'A. Uwimana', 'CLEARED', 'Routine condition check passed.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (28, NULL, SYSDATE - 220, 'M. Habimana', 'CLEARED', 'Older inspection (>180 days); requires renewal before loan.');
INSERT INTO conservation_checks (artwork_id, loan_id, check_date, inspector_name, result, notes)
VALUES (29, NULL, SYSDATE - 15, 'M. Habimana', 'NEEDS_REPAIR', 'Surface flaking observed; held from lending.');

-- 9. AUDIT_LOG initial baseline entries
INSERT INTO audit_log (table_name, record_id, action, old_value, new_value, apex_user)
VALUES ('LOANS', 1, 'INSERT', NULL, 'STATUS=ACTIVE; ARTWORK=16', USER);
INSERT INTO audit_log (table_name, record_id, action, old_value, new_value, apex_user)
VALUES ('LOANS', 3, 'UPDATE', 'STATUS=ACTIVE', 'STATUS=OVERDUE', USER);

COMMIT;