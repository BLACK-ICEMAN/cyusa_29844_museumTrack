# Phase V — PL/SQL Design & Modular Architecture (MuseumTrack)

**Name:** Cyusa Bruno | **Student ID:** 29844 | **Group:** D | **PDB:** `d_29844_cyusa_museumtrack_db`

## 1. Why move business logic into PL/SQL instead of keeping it only in SQL or the UI?
In MuseumTrack, a loan request touches four tables (`ARTWORKS`, `CLASSIFICATIONS`, `BORROWERS`, `LOANS`) and writes to `AUDIT_LOG`. SQL `CHECK` constraints can validate a single row, but they cannot verify across tables that a fragile artwork (`max_loan_days = 90`) is not booked for 120 days, or that an unaccredited borrower is blocked. Putting that logic inside stored procedures and packages guarantees every caller—SQL*Plus, APEX, or a Python script—enforces the same curatorial rules in one place.

## 2. How do your procedures use `IN`, `OUT`, and `IN OUT` parameters?
- `sp_request_loan` uses `IN` parameters for the artwork, borrower, and requested dates, and `OUT` parameters (`p_loan_id`, `p_message`) to return the generated identity key and confirmation text.
- `sp_return_loan` uses `IN` parameters for return details and an `IN OUT` parameter (`p_quarantine_days`) that defaults to 14 days when `NEEDS_REPAIR` is recorded, or resets to `0` when `CLEARED`.
- `sp_renew_loan` uses `IN` (`p_loan_id`, `p_extra_days`), `IN OUT` (`p_new_end_date`), and `OUT` (`p_status_msg`) so the caller can pass a proposed date or let the procedure compute and return the updated due date.

## 3. How are your functions divided across calculation, validation, and lookup?
- **Calculation:** `fn_calc_loan_duration` computes elapsed days between `start_date` and `return_date` (or `end_date` if still active).
- **Validation:** `fn_is_artwork_loanable` checks artwork status, quarantine expiry, and requested duration against `classifications.max_loan_days`, returning `'Y'` or `'N'`.
- **Lookup:** `fn_get_borrower_active_loans` returns the count of open (`APPROVED`, `ACTIVE`, `OVERDUE`) loans held by a borrowing institution.

## 4. Why use `%TYPE` and `%ROWTYPE` instead of hardcoded data types?
Declaring variables such as `v_status artworks.status%TYPE` and `v_art artworks%ROWTYPE` ties PL/SQL code directly to the Phase IV table definitions. If `artworks.title` or `loans.status` is widened later, the subprograms recompile cleanly without silent truncation or type-mismatch bugs.

## 5. How does `pkg_museum_ops` use encapsulation and private subprograms?
`pkg_museum_ops` exposes public entry points (`sp_flag_overdue_loans`, `sp_assign_to_exhibition`, `fn_dept_utilization_pct`) in the package specification while hiding `p_write_audit` and `p_check_artwork_status` inside the package body. External callers cannot forge arbitrary `AUDIT_LOG` entries directly; only validated business operations invoke the private logger.

## 6. Where and why did you use an explicit cursor with `BULK COLLECT` and `FORALL`?
`pkg_museum_ops.sp_flag_overdue_loans` opens an explicit cursor (`c_overdue`) over `ACTIVE` loans whose `end_date < TRUNC(SYSDATE)`, fetches them in batches of 100 using `BULK COLLECT INTO`, and updates `LOANS.status` plus inserts `AUDIT_LOG` rows using `FORALL`. This avoids row-by-row context switching between the PL/SQL and SQL engines.

## 7. How is exception handling structured across every subprogram?
Every function and procedure handles both Oracle predefined exceptions (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `DUP_VAL_ON_INDEX`, `VALUE_ERROR`) and domain-specific user-defined exceptions (`e_artwork_unavailable`, `e_unaccredited_borrower`, `e_duration_exceeded`, `e_already_renewed`) via `PRAGMA EXCEPTION_INIT` or `RAISE_APPLICATION_ERROR(-200xx, ...)`, rolling back partial changes before re-raising or returning a clean error message.

## 8. What analytical decisions do your window-function queries support?
The queries in `plsql/analytics/analytics_phase5.sql` rank departments by active loan/exhibition utilization (`DENSE_RANK`), fetch each artwork's latest conservation inspection without self-joins (`ROW_NUMBER`), track cumulative loan volume over time (`SUM() OVER`), and measure gaps between consecutive inspections (`LAG`), helping registrars spot over-circulated departments and overdue conservation reviews.
