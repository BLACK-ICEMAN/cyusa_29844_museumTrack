# MuseumTrack Live Innovation — PDB Operations Console

- **Author:** Cyusa Bruno | **Student ID:** 29844 | **Group:** D | **Course:** INSY 8311
- **Stack:** Python 3, Flask, `python-oracledb` (Thin mode — no Oracle Instant Client required)
- **Target PDB:** `d_29844_cyusa_museumtrack_db` (`CYUSA_ADMIN`)

## Setup & Run (Windows Command Prompt)
```bat
cd innovation
pip install -r requirements.txt
copy .env.example .env
```
Edit `.env` locally (never commit `.env` to Git) and replace `<password>` with your `ADMIN` password, then run:
```bat
python app.py
```
Open **http://127.0.0.1:5050** in your browser.

## Live Capabilities Connected to Oracle PDB
1. **Real-Time KPIs:** Queries `ARTWORKS` (163), `VW_AVAILABLE_ARTWORKS_RO` (142), active `LOANS`, and `SECURITY_AUDIT_LOG`.
2. **PL/SQL Loan Request (`sp_request_loan`):** Uses bind variables; enforces accreditation (`ORA-20012`), fragility/duration limits (`ORA-20013`), and weekday/holiday triggers (`ORA-20501` / `ORA-20503`).
3. **Bulk Overdue Scan (`pkg_museum_ops.sp_flag_overdue_loans`):** Triggers `BULK COLLECT` / `FORALL` batch flagging.
4. **Department Circulation Ranking:** Live `DENSE_RANK() OVER (...)` analytics query.
5. **Security Audit Trail:** Displays autonomous `ALLOWED` / `DENIED` log rows in real time.
