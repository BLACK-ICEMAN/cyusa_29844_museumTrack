# Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack
"""
MuseumTrack Role-Based Operations Console (Phase VII Innovation)
Enforces Phase V & VI business rules per user role:
  - ADMIN: Full access + Super Admin user creation (SP_CREATE_APP_USER) + Approve PENDING loans + Audit Log
  - CURATOR: Request Loan (SP_REQUEST_LOAN), Approve PENDING loans, Renew ACTIVE loans (SP_RENEW_LOAN), Overdue Scan
  - CONSERVATOR: Return ACTIVE/OVERDUE loans (SP_RETURN_LOAN -> 21-day quarantine) & Conservation Checks
  - CLERK: Read-only VW_AVAILABLE_ARTWORKS_RO + Request Loan (SP_REQUEST_LOAN)
  - BORROWER: View own institution's loans + Request Loan (SP_REQUEST_LOAN)
"""
import os
from datetime import date, timedelta
from functools import wraps
import oracledb
from flask import Flask, render_template, request, redirect, url_for, flash, session
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", "museumtrack-session-key")

DB_USER = os.getenv("MUSEUMTRACK_DB_USER", "CYUSA_ADMIN")
DB_PASS = os.getenv("MUSEUMTRACK_DB_PASSWORD", "")
DB_DSN = os.getenv("MUSEUMTRACK_DB_DSN", "localhost:1521/d_29844_cyusa_museumtrack_db")

ROLES = [
    ("ADMIN", "Museum Admin / Registrar (Super Admin)"),
    ("CURATOR", "Curator (Exhibitions, Approvals & Renewals)"),
    ("CONSERVATOR", "Conservator (Inspections & Quarantine Returns)"),
    ("CLERK", "Museum Clerk (Read-Only Catalog & Loan Requests)"),
    ("BORROWER", "External Borrower Institution (View & Request Loans)"),
]


def get_connection():
    if not DB_PASS:
        raise RuntimeError("MUSEUMTRACK_DB_PASSWORD is not set in innovation/.env")
    return oracledb.connect(user=DB_USER, password=DB_PASS, dsn=DB_DSN)


def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if "username" not in session or "role_code" not in session:
            return redirect(url_for("login"))
        return f(*args, **kwargs)
    return decorated


def roles_required(*allowed_roles):
    def wrapper(f):
        @wraps(f)
        def decorated(*args, **kwargs):
            if session.get("role_code") not in allowed_roles:
                flash("Access denied for your role.", "error")
                return redirect(url_for("dashboard"))
            return f(*args, **kwargs)
        return decorated
    return wrapper


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        role_code = request.form.get("role_code", "").strip().upper()
        username = request.form.get("username", "").strip().lower()
        password = request.form.get("password", "")
        try:
            with get_connection() as conn:
                with conn.cursor() as cur:
                    auth_ok = cur.callfunc("fn_authenticate_user", str, [role_code, username, password])
                    if auth_ok == "Y":
                        cur.execute(
                            "SELECT full_name, borrower_id FROM app_users WHERE LOWER(username) = :u",
                            {"u": username},
                        )
                        row = cur.fetchone()
                        session["username"] = username
                        session["role_code"] = role_code
                        session["full_name"] = row[0] if row else username
                        session["borrower_id"] = row[1] if row else None
                        return redirect(url_for("dashboard"))
                    flash("Invalid role, username, or password (attempt logged to SECURITY_AUDIT_LOG).", "error")
        except Exception as exc:
            flash(f"Login error: {exc}", "error")
    return render_template("login.html", roles=ROLES, dsn=DB_DSN)


@app.route("/logout")
def logout():
    session.clear()
    flash("Signed out safely.", "success")
    return redirect(url_for("login"))


@app.route("/", methods=["GET"])
@login_required
def dashboard():
    role = session["role_code"]
    borrower_id = session.get("borrower_id")
    error = None
    kpis = {"total_artworks": 0, "available_artworks": 0, "active_loans": 0, "audit_events": 0}
    available_artworks, borrowers, loans = [], [], []
    returnable_loans, renewable_loans, pending_loans = [], [], []
    checks, users, audit_logs, utilization = [], [], [], []

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) FROM ARTWORKS")
                kpis["total_artworks"] = cur.fetchone()[0]
                cur.execute("SELECT COUNT(*) FROM VW_AVAILABLE_ARTWORKS_RO")
                kpis["available_artworks"] = cur.fetchone()[0]
                cur.execute("SELECT COUNT(*) FROM LOANS WHERE STATUS IN ('ACTIVE','PENDING','OVERDUE')")
                kpis["active_loans"] = cur.fetchone()[0]
                cur.execute("SELECT COUNT(*) FROM SECURITY_AUDIT_LOG")
                kpis["audit_events"] = cur.fetchone()[0]

                cur.execute("""
                    SELECT artwork_id, SUBSTR(title, 1, 48), department_name, classification_name, max_loan_days
                    FROM VW_AVAILABLE_ARTWORKS_RO ORDER BY artwork_id FETCH FIRST 25 ROWS ONLY
                """)
                available_artworks = cur.fetchall()

                if role == "BORROWER" and borrower_id:
                    cur.execute("SELECT borrower_id, institution_name, is_accredited FROM BORROWERS WHERE borrower_id = :b", {"b": borrower_id})
                    borrowers = cur.fetchall()
                    cur.execute("""
                        SELECT l.loan_id, SUBSTR(a.title,1,36), b.institution_name, l.status, l.duration_days,
                               TO_CHAR(l.end_date,'YYYY-MM-DD'), l.renewal_count
                        FROM LOANS l
                        JOIN ARTWORKS a ON l.artwork_id = a.artwork_id
                        JOIN BORROWERS b ON l.borrower_id = b.borrower_id
                        WHERE l.borrower_id = :b
                        ORDER BY l.loan_id DESC
                    """, {"b": borrower_id})
                    loans = cur.fetchall()
                else:
                    cur.execute("SELECT borrower_id, institution_name, is_accredited FROM BORROWERS ORDER BY borrower_id")
                    borrowers = cur.fetchall()
                    cur.execute("""
                        SELECT l.loan_id, SUBSTR(a.title,1,36), b.institution_name, l.status, l.duration_days,
                               TO_CHAR(l.end_date,'YYYY-MM-DD'), l.renewal_count
                        FROM LOANS l
                        JOIN ARTWORKS a ON l.artwork_id = a.artwork_id
                        JOIN BORROWERS b ON l.borrower_id = b.borrower_id
                        ORDER BY l.loan_id DESC FETCH FIRST 20 ROWS ONLY
                    """)
                    loans = cur.fetchall()

                # Business-rule filtered loan lists
                returnable_loans = [l for l in loans if l[3] in ("ACTIVE", "OVERDUE")]
                renewable_loans = [l for l in loans if l[3] == "ACTIVE" and (l[6] or 0) == 0]
                pending_loans = [l for l in loans if l[3] == "PENDING"]

                if role in ("ADMIN", "CURATOR"):
                    cur.execute("""
                        SELECT d.department_name, COUNT(a.artwork_id),
                               SUM(CASE WHEN a.status IN ('ON_LOAN','ON_EXHIBITION') THEN 1 ELSE 0 END),
                               ROUND(100*SUM(CASE WHEN a.status IN ('ON_LOAN','ON_EXHIBITION') THEN 1 ELSE 0 END)/NULLIF(COUNT(a.artwork_id),0),2),
                               DENSE_RANK() OVER (ORDER BY SUM(CASE WHEN a.status IN ('ON_LOAN','ON_EXHIBITION') THEN 1 ELSE 0 END) DESC)
                        FROM DEPARTMENTS d LEFT JOIN ARTWORKS a ON d.department_id = a.department_id
                        GROUP BY d.department_name ORDER BY 5, 1 FETCH FIRST 8 ROWS ONLY
                    """)
                    utilization = cur.fetchall()

                if role in ("ADMIN", "CONSERVATOR"):
                    cur.execute("""
                        SELECT c.check_id, SUBSTR(a.title,1,36), c.inspector_name, c.result, TO_CHAR(c.check_date,'YYYY-MM-DD')
                        FROM CONSERVATION_CHECKS c JOIN ARTWORKS a ON c.artwork_id = a.artwork_id
                        ORDER BY c.check_id DESC FETCH FIRST 10 ROWS ONLY
                    """)
                    checks = cur.fetchall()

                if role == "ADMIN":
                    cur.execute("SELECT user_id, username, full_name, role_code, is_active, created_by FROM app_users ORDER BY user_id")
                    users = cur.fetchall()
                    cur.execute("""
                        SELECT audit_id, username, TO_CHAR(attempt_time,'YYYY-MM-DD HH24:MI:SS'),
                               table_name, operation, status, reason
                        FROM SECURITY_AUDIT_LOG ORDER BY audit_id DESC FETCH FIRST 12 ROWS ONLY
                    """)
                    audit_logs = cur.fetchall()
    except Exception as exc:
        error = str(exc)

    return render_template(
        "dashboard.html",
        error=error, dsn=DB_DSN, role=role, full_name=session["full_name"],
        username=session["username"], roles=ROLES, kpis=kpis,
        available_artworks=available_artworks, borrowers=borrowers, loans=loans,
        returnable_loans=returnable_loans, renewable_loans=renewable_loans, pending_loans=pending_loans,
        checks=checks, users=users, audit_logs=audit_logs, utilization=utilization,
        today_str=date.today().isoformat(),
    )


@app.route("/request-loan", methods=["POST"])
@login_required
def request_loan():
    artwork_id = int(request.form["artwork_id"])
    borrower_id = session["borrower_id"] if session["role_code"] == "BORROWER" else int(request.form["borrower_id"])
    duration_days = int(request.form["duration_days"])
    start_dt = date.today()
    end_dt = start_dt + timedelta(days=duration_days)
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                loan_id_out = cur.var(oracledb.NUMBER)
                msg_out = cur.var(str)
                cur.callproc("sp_request_loan", [artwork_id, borrower_id, start_dt, end_dt, loan_id_out, msg_out])
                conn.commit()
                flash(f"Loan #{int(loan_id_out.getvalue())}: {msg_out.getvalue()}", "success")
    except Exception as exc:
        flash(f"Blocked by PL/SQL / Trigger rule: {exc}", "error")
    return redirect(url_for("dashboard"))


@app.route("/approve-loan", methods=["POST"])
@login_required
@roles_required("ADMIN", "CURATOR")
def approve_loan():
    loan_id = int(request.form["loan_id"])
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT artwork_id FROM LOANS WHERE loan_id = :l AND status = 'PENDING'", {"l": loan_id})
                row = cur.fetchone()
                if not row:
                    raise ValueError(f"Loan #{loan_id} is not PENDING.")
                cur.execute("UPDATE LOANS SET status = 'ACTIVE' WHERE loan_id = :l", {"l": loan_id})
                cur.execute("UPDATE ARTWORKS SET status = 'ON_LOAN' WHERE artwork_id = :a", {"a": row[0]})
                conn.commit()
                flash(f"Loan #{loan_id} approved & activated (status = ACTIVE, artwork = ON_LOAN).", "success")
    except Exception as exc:
        flash(f"Approval blocked by trigger/rule: {exc}", "error")
    return redirect(url_for("dashboard"))


@app.route("/return-loan", methods=["POST"])
@login_required
@roles_required("ADMIN", "CONSERVATOR")
def return_loan():
    loan_id = int(request.form["loan_id"])
    inspector = request.form.get("inspector_name", session["full_name"]).strip() or session["full_name"]
    check_result = request.form.get("check_result", "CLEARED").strip().upper()
    notes = request.form.get("notes", "Returned via MuseumTrack console.").strip()
    quarantine_days = int(request.form.get("quarantine_days", 21))
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                q_var = cur.var(oracledb.NUMBER)
                q_var.setvalue(0, quarantine_days)
                cur.callproc("sp_return_loan", [loan_id, date.today(), inspector, check_result, notes, q_var])
                conn.commit()
                flash(f"Loan #{loan_id} returned ({check_result}); quarantine set to {int(q_var.getvalue())} days.", "success")
    except Exception as exc:
        flash(f"Return blocked: {exc}", "error")
    return redirect(url_for("dashboard"))


@app.route("/renew-loan", methods=["POST"])
@login_required
@roles_required("ADMIN", "CURATOR")
def renew_loan():
    loan_id = int(request.form["loan_id"])
    extra_days = int(request.form["extra_days"])
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                new_end_var = cur.var(oracledb.DB_TYPE_DATE)
                status_msg_var = cur.var(str)
                cur.callproc("sp_renew_loan", [loan_id, extra_days, new_end_var, status_msg_var])
                conn.commit()
                new_dt = new_end_var.getvalue()
                dt_str = new_dt.strftime("%Y-%m-%d") if new_dt else "updated"
                flash(f"Loan #{loan_id} renewed to {dt_str}: {status_msg_var.getvalue()}", "success")
    except Exception as exc:
        flash(f"Renewal blocked: {exc}", "error")
    return redirect(url_for("dashboard"))


@app.route("/flag-overdue", methods=["POST"])
@login_required
@roles_required("ADMIN", "CURATOR")
def flag_overdue():
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT argument_name, data_type, in_out
                    FROM user_arguments
                    WHERE package_name = 'PKG_MUSEUM_OPS'
                      AND object_name = 'SP_FLAG_OVERDUE_LOANS'
                    ORDER BY position
                """)
                args_meta = cur.fetchall()
                call_args = []
                out_vars = []
                for arg_name, data_type, in_out in args_meta:
                    if in_out == "IN":
                        call_args.append(date.today() if data_type == "DATE" else 0)
                    else:
                        v = cur.var(str if "CHAR" in data_type else oracledb.NUMBER)
                        call_args.append(v)
                        out_vars.append((arg_name, v))
                cur.callproc("pkg_museum_ops.sp_flag_overdue_loans", call_args)
                conn.commit()
                summary = ", ".join(f"{v.getvalue()}" for _, v in out_vars if v.getvalue() is not None)
                flash(f"BULK COLLECT/FORALL overdue scan complete{': ' + summary if summary else '.'}", "success")
    except Exception as exc:
        flash(f"Overdue scan error: {exc}", "error")
    return redirect(url_for("dashboard"))


@app.route("/create-user", methods=["POST"])
@login_required
@roles_required("ADMIN")
def create_user():
    new_user = request.form["new_username"].strip()
    full_name = request.form["full_name"].strip()
    role_code = request.form["role_code"].strip().upper()
    raw_pw = request.form["raw_password"]
    bor_id = request.form.get("borrower_id", "").strip()
    bor_val = int(bor_id) if bor_id else None
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_create_app_user", [session["username"], new_user, full_name, role_code, raw_pw, bor_val])
                flash(f"User '{new_user}' ({role_code}) created by Super Admin.", "success")
    except Exception as exc:
        flash(f"User creation error: {exc}", "error")
    return redirect(url_for("dashboard"))


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5050, debug=False)
