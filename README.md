# MuseumTrack: Museum Collection, Exhibition and Loan Tracker

**Student Name:** Cyusa Bruno | **Student ID:** 29844 | **Group:** D  
**Course:** INSY 8311 – Database Development with PL/SQL | **Instructor:** Eric Maniraguha  
**PDB Name:** `d_29844_cyusa_museumtrack_db`

**MuseumTrack** is an Oracle 21c PL/SQL and Oracle APEX database application that replaces fragmented museum spreadsheets with automated, database-enforced rules for managing artwork collections, internal exhibitions, outward loans, and conservation clearances.

---

## Problem Statement & Objectives

**Problem Statement:** Museums lending artworks to external institutions or scheduling them for internal galleries with disconnected spreadsheets risk double-booking pieces, missing return deadlines, lending fragile works without valid condition checks, and losing track of record modifications. MuseumTrack centralizes collection records and enforces scheduling, conservation, and auditing rules directly at the database layer.

- **Main Objective:** Build a normalized (3NF) Oracle PL/SQL database and Oracle APEX interface that manages a museum's collection, exhibitions, and loans while automatically preventing conflicting bookings and custodial rule violations.
- **Specific Objectives:**
  1. Normalize 1,500 curated Metropolitan Museum of Art records into a 3NF 9-table relational schema (`departments`, `classifications`, `artworks`, `exhibitions`, `exhibition_artworks`, `borrowers`, `loans`, `conservation_checks`, `audit_log`).
  2. Enforce booking, conservation clearance (180-day), post-loan quarantine (30-day), fragility duration caps (90/365 days), and overdue borrower freezes directly in PL/SQL packages, functions, cursors, and triggers.
  3. Enforce 6-role separation of duties and maintain a tamper-evident, append-only `audit_log` across all transactions.

---

## Key Database Features & Business Rules (BR-01 to BR-10)

1. **BR-01 — Cross-Channel Overlap Block:** `is_artwork_available` blocks any loan or exhibition booking whose dates overlap an existing loan or exhibition placement.
2. **BR-02 — Artwork Status Lock:** Blocks bookings for artworks with status `ON_LOAN`, `ON_EXHIBITION`, `UNDER_CONSERVATION`, `MISSING`, or `DEACCESSIONED`.
3. **BR-03 — 180-Day Conservation Clearance:** Requires a `'CLEARED'` inspection in `conservation_checks` within the last 180 days before loan approval or exhibition assignment.
4. **BR-04 — Post-Return Inspection & 30-Day Quarantine:** Locks returned artworks for 30 days (`UNDER_CONSERVATION`) and requires a new `'CLEARED'` inspection before returning to `AVAILABLE`.
5. **BR-05 — Fragility-Based Duration Caps:** Caps loans and displays at **90 days** for light-sensitive material families (Works on Paper & Prints, Textiles & Costumes, Paintings & Works on Panel, Wood & Organic Materials) and **365 days** for durable families (Metal & Arms/Armor, Stone & Sculpture, Ceramics & Glass, Other / Mixed Media).
6. **BR-06 — Chronological & Exhibition Date Integrity:** Enforces `start_date < end_date`, `return_date >= start_date`, no backdated loans (outside `G_SEED_MODE`), and exhibition display dates within parent exhibition bounds.
7. **BR-07 — Duration Calculation & Overdue Flagging:** Cursor-based procedure `flag_overdue_loans` computes loan duration in days and marks active loans past `end_date` as `OVERDUE`.
8. **BR-08 — Overdue Borrower Freeze:** Blocks any borrowing institution with at least one `OVERDUE` loan from starting or receiving approval for a new loan.
9. **BR-09 — Six Roles & Separation of Duties:** Enforces `ROLE_ADMIN`, `ROLE_CHIEF_REGISTRAR`, `ROLE_REGISTRAR`, `ROLE_CONSERVATOR`, `ROLE_CURATOR`, and `ROLE_AUDITOR` in both APEX Authorization Schemes and PL/SQL packages (registrars cannot approve inspections; conservators cannot approve loans).
10. **BR-10 — Append-Only Audit Trail & Soft Lifecycle:** Logs every mutation on `loans` and `artworks` with `COALESCE(SYS_CONTEXT('APEX$SESSION', 'APP_USER'), USER)`, timestamp, action, and old/new values; blocks edits/deletes on `audit_log` and uses `DEACCESSIONED` instead of hard-deleting referenced artworks.

---

## Data Source

- **Dataset:** The Metropolitan Museum of Art Open Access CSV (`MetObjects.csv`), released under **Creative Commons Zero (CC0)**.
- **Source Link:** [https://github.com/metmuseum/openaccess](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fmetmuseum%2Fopenaccess)
- **Sample Used:** `data/raw/MetObjects_sample_1500.csv` — **1,500 public-domain records** (927,855 bytes) drawn across **15 departments** and **235 classifications** (mapped to 8 material families) with random seed `29844`.
- **Dataset Card & Quality Report:** [data/dataset\_card.md](https://www.google.com/search?q=data%2Fdataset_card.md)

---

## Phase I – Business Process Modeling

- **Selected Process:** MuseumTrack Inter-Institutional Artwork Loan Process (request validation, conservation clearance, Chief Registrar approval, loan tracking, return inspection, and append-only compliance auditing under BR-01 to BR-10).
- **Modeling Tool:** diagrams.net (draw.io)
- **Published Diagram Link:** [View MuseumTrack BPMN Diagram](https://www.google.com/search?q=PASTE_YOUR_DRAWIO_PUBLISHED_LINK_HERE)
- **Process Diagram (PDF):** [docs/business\_process/business\_process\_diagram.pdf](https://www.google.com/search?q=docs%2Fbusiness_process%2Fbusiness_process_diagram.pdf)
- **Process Explanation (1-Page PDF):** [docs/business\_process/business\_process\_explanation.pdf](https://www.google.com/search?q=docs%2Fbusiness_process%2Fbusiness_process_explanation.pdf)

---

## Database Design & Planned PL/SQL Architecture

- **3NF Schema (9 Tables):** `departments` · `classifications` · `artworks` · `exhibitions` · `exhibition_artworks` · `borrowers` · `loans` · `conservation_checks` · `audit_log`
- **PL/SQL Components:**
  - **Packages:** `pkg_loan_mgmt`, `pkg_exhibition_mgmt`, `pkg_conservation`
  - **Procedures & Functions:** `create_loan`, `return_artwork`, `flag_overdue_loans` (explicit cursor), `is_artwork_available`
  - **Triggers & Exceptions:** Weekday/holiday enforcement compound trigger, append-only `audit_log` trigger, role-separation checks, and custom `RAISE_APPLICATION_ERROR` (`-20001` to `-20025`) messages.

---

## Innovation (Oracle APEX User Interface)

- **Option Chosen:** **User Interface** (Oracle APEX 23.2) connected live to `d_29844_cyusa_museumtrack_db`.
- **What It Does:** Six role-segmented pages (Operations Dashboard & Overdue Monitor, Collection & Availability Check, Loans/Returns/Borrowers, Exhibition Scheduler, Conservation & Condition Checks, and Immutable Audit Log) that call the PL/SQL packages directly with zero raw table DML in the UI and an APEX error handler for plain-English feedback.

---

## Tech Stack & Repository Structure

- **Database:** Oracle Database 21c Enterprise Edition (21.3.0.0.0)
- **Backend:** Oracle PL/SQL
- **Frontend:** Oracle APEX 23.2

```text
cyusa_29844_museumTrack/
├── README.md
├── data/
│   ├── raw/MetObjects_sample_1500.csv
│   └── dataset_card.md
├── docs/
│   ├── research/research_log.md
│   ├── proposal/museumtrack_proposal.md
│   ├── business_process/
│   │   ├── business_process_diagram.pdf
│   │   └── business_process_explanation.pdf
│   ├── design/                        # Phase II & IV: normalization.md, erd.png, data_dictionary.md
│   ├── pipeline/                      # Phase VII: data_pipeline.png
│   ├── presentation/                  # Phase VII: D_29844_Cyusa_MuseumTrack_presentation.pptx
│   └── phase6_report.pdf
├── database/
│   ├── setup/                         # Phase III: 01_create_pdb.sql .. 05_verify.sql
│   ├── ddl/                           # Phase IV: 01_create_tables.sql .. 04_views.sql
│   ├── dml/                           # Phase IV: 05_staging_load.sql .. 07_load_tables.sql
│   └── tests/                         # Phase IV: 08_constraint_tests.sql .. 10_validation.sql
├── plsql/
│   ├── README.md
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
├── queries/
├── tests/
├── trace/
├── innovation/
└── screenshots/
```

---

## References (APA 7th Edition)

- Full research log: [docs/research/research\_log.md](https://www.google.com/search?q=docs%2Fresearch%2Fresearch_log.md)
- The Audit Office. (2005/06). *Management of heritage collections in local museums and art galleries, Part 5: Managing collection information*. Office of the Auditor-General New Zealand. https://ao.parliament.nz/2006/heritage/part5.htm
- Gallery Systems. (n.d.). *TMS Collections* [Product page]. https://www.gallerysystems.com/products-tms-suite/tms-collections/
- The Metropolitan Museum of Art. (n.d.). *The Met Open Access CSV* [Data set]. GitHub. https://github.com/metmuseum/openaccess
- Oracle. (n.d.). Providing security through authorization. In *Oracle APEX App Builder User's Guide*. https://docs.oracle.com/en/database/oracle/apex/24.1/htmdb/creating-an-authorization-scheme.html
- Taylor, J., & Spangler-Bickell, C. (2026). The costs of changing: Factors affecting museum loan specifications and their revision. *Studies in Conservation*, *71*(4), 373–388. https://doi.org/10.1080/00393630.2025.2515308
- Vohland, K. (2026). The development of a coherent museum collection database management system: Some reflections on the process. *Curator: The Museum Journal*, *69*(1), 122–128. https://doi.org/10.1111/cura.70001
