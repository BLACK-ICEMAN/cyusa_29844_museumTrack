# MuseumTrack — Museum Artwork Loan, Exhibition & Conservation Management System

**Student:** Cyusa Bruno | **Student ID:** 29844 | **Group:** D | **Course:** INSY 8311 — Database Development with PL/SQL (AUCA)  
**Pluggable Database (PDB):** `D_29844_CYUSA_MUSEUMTRACK_DB` 

---

## 1. Problem Statement & Objectives

### Problem Statement
Museums managing high-value collections across rotating exhibitions and inter-institutional loans face three operational risks: accidental double-booking of artworks, lending fragile pieces beyond safe conservation durations, and unlogged administrative changes during maintenance windows. **MuseumTrack** solves this with a normalized Oracle 21c Pluggable Database (`D_29844_CYUSA_MUSEUMTRACK_DB`), PL/SQL business-rule enforcement, autonomous security auditing, and a role-based live operations console.

### Main Objective
Design, implement, and secure a centralized Oracle 21c PL/SQL database and interactive web interface that automates museum artwork loans, exhibition scheduling, conservation quarantines, and compliance auditing.

### Specific Objectives
1. Model the end-to-end museum loan lifecycle in BPMN and normalize collection data to Third Normal Form (3NF).
2. Provision a dedicated Oracle 21c PDB (`D_29844_CYUSA_MUSEUMTRACK_DB`) with separated data, index, and temporary tablespaces, enforced constraints, and indexed views.
3. Implement modular PL/SQL functions, procedures, packages, and window analytics to enforce loan eligibility, material-based duration caps, and 21-day post-return conservation quarantines.
4. Enforce weekday/holiday DML restrictions and autonomous security auditing (`SECURITY_AUDIT_LOG`) with least-privilege roles and bind-variable SQL injection protection.
5. Connect a live Python Flask + `python-oracledb` operations console that executes PL/SQL procedures directly against the real PDB.

---

## 2. Data Source & Quality Audit
- **Dataset:** [The Metropolitan Museum of Art Open Access CSV (MetObjects.csv)](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fmetmuseum%2Fopenaccess)
- **Licence:** Creative Commons Zero (CC0) — public domain, free to use for education and research
- **Size:** Full dataset contains `503,378` records (~334 MB); this repository includes an untouched random sample of `1,500` public-domain records (`927,855` bytes) in [data/raw/MetObjects\_sample\_1500.csv](https://www.google.com/search?q=data%2Fraw%2FMetObjects_sample_1500.csv), with `211` staging records loaded into `STG_MET_OBJECTS` and `163` artworks across `14` departments and `72` classifications in production tables.
- **Dataset Card:** See [Dataset Card](data/dataset_card.md) for sampling methodology, null counts, and quality checks.

---

## 3. Business Process & BPMN Diagram (Phase I)
- **Modeling Tool:** draw.io (diagrams.net)
- **Published Diagram Link:** [View MuseumTrack BPMN Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Untitled%20Diagram.drawio&dark=auto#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#%7B%22pageId%22%3A%22tqrPW_taEjpCQvYLCXWq%22%7D) 
- **Repository Files:** [Business Process Explaination](docs/business_proceess/business_process_explaination.pdf)
- Models end-to-end **Create** (loan request), **Retrieve** (availability check), **Update** (loan approval, renewal, exhibition assignment), and **Delete/Archive** (loan return with 21-day conservation quarantine).

---

## 4. Database Design & Normalization (Phase II)
- **ERD Picture:**
<img width="1532" height="1010" alt="erd" src="https://github.com/user-attachments/assets/62bb7c22-537c-4748-bfd3-83cbb598dbec" /> [ERD Picture](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=data_pipeline.drawio&dark=auto#R3Zpdc5s4FIZ/jWe6F8nwDb7EH7Td4NoN9nZ65dGCitkAYoWI7f76PQJhg3F2XG+8jjOTidHR0RHS++gIMfTUYbL5EcW4p457kt1TJP6nDoMIhRQlUIiCnjrqKUoWZTiOUnxn3eUMhRhMUJuiBFf11p1XmaURYgh+ZqIBd2wGr7tINh8pylYTEuAYLMGmiiMrRr+KHWwriyFZlSGk9c3Ie4MX/RR3IEvCWkQBzluOjJCYRVnb6JM0xT5r2RClZN12+0Hidq8ZH+ahwfNR3LV+iwK2Ela5Hhev+ISjcCW6thSzqkhQ7SxGkq9QQNYNU3ce69mkhLAXq/dTPsRx3BBV9NNTnF9vuxsmxSn77+FYxGLcDSl6ydm2nl6GN1A3WLEkBoMMlzmj5AkPSUwoWFICzKkDgDo+MKE4ClMo+hAdg33wjCmLQDhbVCRREPBuButVxLCXIZ/3uQZMwUZJkQaY363Ew5OUCfRkoy6Lm5RFue6+p6iSI5uKDfZqOM8oLsRwJkWOi2ROkf8EFZ1V1FMMlGRlQ2nmwsx6X93W4pI+jJZK39K05fD7wrOXk4U3Xkzmj/bwYTka/Cb6g4HiTWNG/12exhLFJMGMbqG8aiCrCaXXe74tS9jqbmofsYpVUURidYW7yKciAz6Cml+GKz8Ca5esvcLyCww0oGvyBQI7lmM7ww6MUCOPlT7IV9fUKUE5gEg5AlEHFvkeyo9oDf89UlC4NcWALjYInCeYgXma4RR+bN/HeQ4XQ++Phs8HSEM9hbNEsU9okF+Ij36Xj1163tRZvYWHrFyVD+V98KFwPr4WkOgYl8Qugog15A8gp+SYLX1Eg/skaNR8Kcr5aGaboMhiSI6M5xgfRs7yq7Giqm8KFvXSsIwdx3CcY7BIjja05NeBReWw8O0mSkO4cglqEuHNPy4n4/lyOvh9PJx7jRpJX+ZVq2UMbe7zv+MrZpE3RYb2PsjQOBnDGKP0ICd8ITSB5PKzue9IxtLnrhUHO/PiiwMN7sASsqqx3LEoHYvKLVdiyTLfFEv6xbckyekfZ0keq7buvA5LOmdpNhqUuYbQ8uF2z45ZppAlQ3/GOD8gCI5LUlXRU2AmJUsrd6IUbgpF19yODh5dVOmqnBgX58RxZEc5xokFnGjm63BilJzsTzjjNCzPNzscYNeVnFSwwAszSnxRnD2FDc/Bwn3gCWzqurB1CQmg8fTRdt038xBzZWzM94GNWT7EYL+g1SNvc7fih+omQXMahSGmghm7YCQlCSn4McklTYA+Td3PI/u7dxjvYfY4vd7+dPisc2WArP8BoMF4cAyggaarUv91ALI4QHaK4i2LeDppKW5nWQOLb1HKX8dBJilSn0Ukrdy5oxOj/Knh6kbP/NxU7XtwJqeo9l98fjMPONcFCAtacNB5ndolqnrZ0XqX06CMh6hFJpStSEhA0PHeevDybu/jEpIJMv7CjG0FOghyw7F3jE3SOlRqpq4b/R1jDNEQi2FU7xfOUJjiGMh5bk/QdeRSzpRLuUG51NuXSz1TLvUG5dJuXy7tTLm0G5RLv7Rcp8Sue7ApRdtGnIzUZ8vTo+zvdsZb93Y7bt/UWzuuouun4nRSfNl4lfglutVEnCZLSfpOmUuuC/3MdaHf4Lowbj+NGWfKZdygXObty2WeKZd5g3JZtyJX6fPC9xx16t1/OdP+bgdq6093qgrRYP+Jzz8=)

  
- **Normalization:** [normalization.md](docs/design/normalization.md) walks real records through `UNF -> 1NF -> 2NF -> 3NF`, eliminating transitive dependencies into `DEPARTMENTS`, `CLASSIFICATIONS`, `ARTWORKS`, `EXHIBITIONS`, `EXHIBITION_ARTWORKS`, `BORROWERS`, `LOANS`, `CONSERVATION_CHECKS`, and `AUDIT_LOG`.
- **Data Dictionary:** [data dictionary](docs/design/dictionary.md)
- **Relational Integrity:** `84` `ENABLED VALIDATED` constraints (`pk_`, `fk_`, `uq_`, `ck_`) and `0` orphan foreign keys verified in `database/tests/10_validation.sql`.



---

## 5. How to Run (Step-by-Step)

> **Security Note:** Replace `<your_password>` with your local Oracle password.

### Phase III — PDB, Users & Storage (`SYSDBA`)
Run in SQL*Plus connected as `SYS AS SYSDBA`:
1. `@database/setup/01_create_pdb.sql` — Creates and opens `D_29844_CYUSA_MUSEUMTRACK_DB` (`SAVE STATE`).
2. `@database/setup/02_create_user.sql` — Creates `CYUSA_ADMIN` (password: `<your_password>`).
3. `@database/setup/03_tablespaces.sql` — Creates `MUSEUMTRACK_DATA`, `MUSEUMTRACK_IDX`, and `MUSEUMTRACK_TEMP`.
4. `@database/setup/04_archive_log.sql` — Verifies archive logging configuration.
5. `@database/setup/05_verify.sql` — Verifies PDB, user, and tablespaces.

### Phase IV — Schema, Data Load & Validation (`CYUSA_ADMIN`)
Connect as `CYUSA_ADMIN/<your_password>@localhost:1521/d_29844_cyusa_museumtrack_db`:
1. `@database/ddl/01_create_tables.sql`
2. `@database/ddl/02_constraints.sql`
3. `@database/ddl/03_indexes.sql`
4. `@database/ddl/04_views.sql`
5. Load staging CSV via SQL*Loader (`database/dml/met_staging.ctl`), then run `@database/dml/05_staging_load.sql`, `@database/dml/06_clean.sql`, and `@database/dml/07_load_tables.sql`.
6. Verify with `@database/tests/08_constraint_tests.sql`, `@database/tests/09_cascade_tests.sql`, `@database/tests/10_validation.sql`, and `@database/queries/queries_phase4.sql`.

### Phase V — PL/SQL Logic & Analytics
1. `@00_compile_phase5.sql` — Compiles all functions, procedures, and `pkg_museum_ops`.
2. `@tests/test_phase5.sql` — Runs 12/12 PL/SQL tests with clean `SAVEPOINT` rollback.
3. `@plsql/analytics/analytics_phase5.sql` — Executes window analytics (`DENSE_RANK`, `ROW_NUMBER`, `LAG`).

### Phase VI — Triggers, Security Auditing & TKPROF
1. `@00_compile_phase6.sql` — Deploys `HOLIDAYS`, `SECURITY_AUDIT_LOG`, `sp_log_security_event`, and Phase VI triggers.
2. `@tests/test_phase6.sql` — Verifies weekday/holiday blocks, autonomous audit logging, least privilege, and bind variables.
3. `@queries/queries_phase6_audit.sql` — Audits `ALLOWED`/`DENIED` activity.
4. `@trace/03_trace_demo.sql` — Generates trace data (see [tkprof_museumtrack](trace/tkprof_museumtrack.txt) and [phase6 report](docs/phase6_report.pdf)).

### Phase VII — Live Flask Web Console
1. Run `@innovation/sql/01_app_users_auth.sql` in `D_29844_CYUSA_MUSEUMTRACK_DB`.
2. Copy `innovation/.env.example` to `innovation/.env` and set your `DB_PASSWORD=<your_password>`.
3. Install dependencies and start the app:
   ```bash
   cd innovation
   pip install -r requirements.txt
   python app.py
   ```

---

## 6. PL/SQL, Triggers & Security Summary
- **Functions ([plsql/functions/](plsql/functions)):** `fn_calc_loan_duration`, `fn_is_artwork_loanable`, `fn_get_borrower_active_loans`
- **Procedures ([plsql/procedures/](plsql/procedures)):** `sp_request_loan`, `sp_return_loan` (sets 21-day quarantine), `sp_renew_loan`
- **Package ([packages](plsql/packages/pkg_museum_ops.sql)):** Private `p_write_audit`, `BULK COLLECT`/`FORALL` cursor `sp_flag_overdue_loans`, `sp_assign_to_exhibition`, `fn_dept_utilization_pct`
- **Holiday & Maintenance Policy ([plsql/triggers/](plsql/triggers)):** `HOLIDAYS` (5 seeded dates) + `fn_check_dml_allowed` + `trg_artworks_restrict_dml`, `trg_checks_restrict_dml`, and compound trigger `trg_loans_compound_audit` block Mon–Fri maintenance and public holidays (`ORA-20501`, `ORA-20503`).
- **Autonomous Audit Trail:** `sp_log_security_event` (`PRAGMA AUTONOMOUS_TRANSACTION`) logs both `ALLOWED` and `DENIED` attempts in `SECURITY_AUDIT_LOG`.
- **Least Privilege & SQLi:** `MUSEUM_CLERK` role is restricted to views + `sp_request_loan` (`ORA-00942` on `DELETE ARTWORKS`); bind-variable lookup blocks `'5.43'' OR ''1''=''1'`.
- **SQL Trace & TKPROF:** [trace/tkprof\_museumtrack.txt](trace) confirms `INDEX RANGE SCAN IDX_ARTWORKS_DEPT_ID` (14 executes, 81 consistent-read buffers).

---

## 7. Innovation (Phase VII)
- **Live Operations Console ([innovation files.](innovation)):** Role-based Python Flask (`3.1.3`) + `python-oracledb` (`26.2.0`, Thin mode) web app connected directly to `d_29844_cyusa_museumtrack_db`. Enforces login via `APP_USERS` (`FN_AUTHENTICATE_USER`, `SP_CREATE_APP_USER` restricted to Super Admin) across `ADMIN`, `CURATOR`, `CONSERVATOR`, `CLERK`, and `BORROWER` roles while keeping all business rules and triggers in PL/SQL.
- **Why Python Flask instead of Phase 0's Oracle APEX:** While Phase 0 proposed Oracle APEX, the final system uses Python Flask + `python-oracledb` Thin mode for zero-ORDS local deployment and direct PDB connectivity, while preserving the exact same PL/SQL procedures, triggers, and `APP_USERS` authentication layer (with an APEX migration guide documented in [innovation users authentification.](innovation/sql)).

---

## 8. Data Pipeline, Challenges & Future Work
- **Pipeline Diagram:** [pipeline.png](docs/pipeline/data_pipeline.png) (editable source: [pipeline drawio](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=data_pipeline.drawio&dark=auto#R3Zpdc5s4FIZ/jWe6F8nwDb7EH7Td4NoN9nZ65dGCitkAYoWI7f76PQJhg3F2XG+8jjOTidHR0RHS++gIMfTUYbL5EcW4p457kt1TJP6nDoMIhRQlUIiCnjrqKUoWZTiOUnxn3eUMhRhMUJuiBFf11p1XmaURYgh+ZqIBd2wGr7tINh8pylYTEuAYLMGmiiMrRr+KHWwriyFZlSGk9c3Ie4MX/RR3IEvCWkQBzluOjJCYRVnb6JM0xT5r2RClZN12+0Hidq8ZH+ahwfNR3LV+iwK2Ela5Hhev+ISjcCW6thSzqkhQ7SxGkq9QQNYNU3ce69mkhLAXq/dTPsRx3BBV9NNTnF9vuxsmxSn77+FYxGLcDSl6ydm2nl6GN1A3WLEkBoMMlzmj5AkPSUwoWFICzKkDgDo+MKE4ClMo+hAdg33wjCmLQDhbVCRREPBuButVxLCXIZ/3uQZMwUZJkQaY363Ew5OUCfRkoy6Lm5RFue6+p6iSI5uKDfZqOM8oLsRwJkWOi2ROkf8EFZ1V1FMMlGRlQ2nmwsx6X93W4pI+jJZK39K05fD7wrOXk4U3Xkzmj/bwYTka/Cb6g4HiTWNG/12exhLFJMGMbqG8aiCrCaXXe74tS9jqbmofsYpVUURidYW7yKciAz6Cml+GKz8Ca5esvcLyCww0oGvyBQI7lmM7ww6MUCOPlT7IV9fUKUE5gEg5AlEHFvkeyo9oDf89UlC4NcWALjYInCeYgXma4RR+bN/HeQ4XQ++Phs8HSEM9hbNEsU9okF+Ij36Xj1163tRZvYWHrFyVD+V98KFwPr4WkOgYl8Qugog15A8gp+SYLX1Eg/skaNR8Kcr5aGaboMhiSI6M5xgfRs7yq7Giqm8KFvXSsIwdx3CcY7BIjja05NeBReWw8O0mSkO4cglqEuHNPy4n4/lyOvh9PJx7jRpJX+ZVq2UMbe7zv+MrZpE3RYb2PsjQOBnDGKP0ICd8ITSB5PKzue9IxtLnrhUHO/PiiwMN7sASsqqx3LEoHYvKLVdiyTLfFEv6xbckyekfZ0keq7buvA5LOmdpNhqUuYbQ8uF2z45ZppAlQ3/GOD8gCI5LUlXRU2AmJUsrd6IUbgpF19yODh5dVOmqnBgX58RxZEc5xokFnGjm63BilJzsTzjjNCzPNzscYNeVnFSwwAszSnxRnD2FDc/Bwn3gCWzqurB1CQmg8fTRdt038xBzZWzM94GNWT7EYL+g1SNvc7fih+omQXMahSGmghm7YCQlCSn4McklTYA+Td3PI/u7dxjvYfY4vd7+dPisc2WArP8BoMF4cAyggaarUv91ALI4QHaK4i2LeDppKW5nWQOLb1HKX8dBJilSn0Ukrdy5oxOj/Knh6kbP/NxU7XtwJqeo9l98fjMPONcFCAtacNB5ndolqnrZ0XqX06CMh6hFJpStSEhA0PHeevDybu/jEpIJMv7CjG0FOghyw7F3jE3SOlRqpq4b/R1jDNEQi2FU7xfOUJjiGMh5bk/QdeRSzpRLuUG51NuXSz1TLvUG5dJuXy7tTLm0G5RLv7Rcp8Sue7ApRdtGnIzUZ8vTo+zvdsZb93Y7bt/UWzuuouun4nRSfNl4lfglutVEnCZLSfpOmUuuC/3MdaHf4Lowbj+NGWfKZdygXObty2WeKZd5g3JZtyJX6fPC9xx16t1/OdP+bgdq6093qgrRYP+Jzz8=))
  <img width="1022" height="361" alt="data_pipeline" src="https://github.com/user-attachments/assets/b91822d7-6ba0-4e32-ab4e-50fbf6641608" />
- **Challenges:** Handling key updates without `ON UPDATE CASCADE` in Oracle; preventing mutating-table errors (`ORA-04091`) using a compound trigger; ensuring `DENIED` audit logs survive trigger rollbacks via `PRAGMA AUTONOMOUS_TRANSACTION`.
- **Future Work:** Automated email alerts for overdue institutional loans, barcode/RFID gallery check-in integration, and full Oracle APEX/ORDS deployment using the same `APP_USERS` authentication layer.

---

## 9. References (APA 7th Edition)
The Audit Office. (2005/06). *Management of heritage collections in local museums and art galleries, Part 5: Managing collection information*. Office of the Auditor-General New Zealand. https://ao.parliament.nz/2006/heritage/part5.htm

Gallery Systems. (n.d.). *TMS Collections* [Product page]. https://www.gallerysystems.com/products-tms-suite/tms-collections/

The Metropolitan Museum of Art. (n.d.). *The Met Open Access CSV* [Data set]. GitHub. https://github.com/metmuseum/openaccess

Oracle. (n.d.). Providing security through authorization. In *Oracle APEX App Builder User's Guide*. https://docs.oracle.com/en/database/oracle/apex/24.1/htmdb/creating-an-authorization-scheme.html

Taylor, J., & Spangler-Bickell, C. (2026). The costs of changing: Factors affecting museum loan specifications and their revision. *Studies in Conservation*, *71*(4), 373–388. https://doi.org/10.1080/00393630.2025.2515308

Vohland, K. (2026). The development of a coherent museum collection database management system: Some reflections on the process. *Curator: The Museum Journal*, *69*(1), 122–128. https://doi.org/10.1111/cura.70001
