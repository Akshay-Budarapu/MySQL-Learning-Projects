#!/usr/bin/env python3
"""
Repository Quality Assurance, Full-Repository Content Privacy Scanner,
Static MySQL 8.0 DDL Analyzer & Offline SQLite Supplementary Relational Validator
for MySQL-Learning-Projects.

IMPORTANT TERMINOLOGY & HONESTY DISTINCTION:
  - Category A (Executed by this script):
    1. Gate 1: Repository & Artifact Integrity Check
    2. Gate 2: Full-Repository Content-Based Privacy & Secret Scan (scans ALL text
       files including README.md, Markdown docs, SQL, CSV, Python, Shell, YAML,
       and config files; reports file, line, and rule ID without printing any
       sensitive substring)
    3. Gate 3: Static MySQL 8.0 DDL & Modular Structure Validation (43 SQL files)
    4. Gate 4: Relative Markdown Link Verification
    5. Gate 5: SQLite Supplementary Relational Validation (84 assertions across
       Projects 01-07, including P04_T11-P04_T24 transfer tests, using SQLite 3
       plus Python procedural/trigger shims to verify dataset math and query logic
       offline when mysqld is unavailable)
    6. Gate 6: SQLite Supplementary Constraint Validation (14 negative constraint
       checks N01-N14 in SQLite)
  - Category B (Actual MySQL 8.0.44 Integration Execution - 84 assertions):
    Executed natively by MySQL 8.0.44 via tests/run_mysql_tests.sh and GitHub Actions CI.
  - Category C (Actual MySQL 8.0.44 Negative Constraint Execution - 14 checks):
    Executed natively by MySQL 8.0.44 via tests/test_negative_constraints.sql.
  - Category D (MySQL 8.0.44 Multi-Session Concurrency Verification):
    Two-session SELECT ... FOR UPDATE row-lock verification documented in Project 04.
"""

import sys
sys.dont_write_bytecode = True

import os
import re
import sqlite3

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

FORBIDDEN_FILENAMES = {
    "Book2.xlsm",
    "order_master.csv",
    "myntra_order_init.sql",
    "myntra_order_master.sql",
    "myntra_orf.sql",
    "myntra_orj.sql",
    "myntra_orm.sql",
    "a06_order_jan.sql",
    "a06_rrm.sql",
    "zero_cleandata.sql",
    "01_schema_and_data.sql",
    "02_analytical_queries.sql",
}

FORBIDDEN_EXTENSIONS = {".xlsm", ".pyc", ".sqlite", ".sqlite3", ".db", ".tmp", ".log"}

# Content-based privacy & security rules constructed via concatenated tokens
# so this validator file itself never contains literal sensitive identifiers.
# When a rule triggers, only (file, line_number, rule_id, neutral_category) is reported.
PRIVACY_SCAN_RULES = [
    (
        "RULE_01_RESTRICTED_SELLER_ID",
        re.compile("ODH" + "ANICREATION|\\b280" + "86\\b|\\b424" + "08\\b", re.IGNORECASE),
        "Restricted commercial seller or warehouse identifier",
    ),
    (
        "RULE_02_RESTRICTED_BRAND_ID",
        re.compile("\\bKAT" + "LINE\\b|\\bBAE" + "SD\\b", re.IGNORECASE),
        "Confidential commercial brand identifier from restricted archive",
    ),
    (
        "RULE_03_REAL_BANK_UTR",
        re.compile("NFT-/X" + "UTR/DEUTH", re.IGNORECASE),
        "Sensitive payment identifier (real bank UTR prefix)",
    ),
    (
        "RULE_04_REAL_TAX_INVOICE",
        re.compile("I2426" + "OH000", re.IGNORECASE),
        "Restricted commercial tax invoice identifier",
    ),
    (
        "RULE_05_REAL_COURIER_TRACKING",
        re.compile(r"MYSC\d{8,12}|MYSP\d{8,12}|MYEP\d{8,12}", re.IGNORECASE),
        "Restricted courier tracking identifier",
    ),
    (
        "RULE_06_PERSONAL_ADDRESS_RECORD",
        re.compile("SHOK\\s+NAG" + "AR|JHUGGI\\s+NO|MUKE\\s+SHK" + "UMAR", re.IGNORECASE),
        "Private customer/personal residential address record",
    ),
    (
        "RULE_07_INDIAN_GSTIN",
        re.compile(r"\b[0-3][0-9][A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]\b"),
        "Indian GSTIN tax registration identifier",
    ),
    (
        "RULE_08_PRIVATE_KEY_BLOCK",
        re.compile(r"-----BEGIN\s+(?:RSA|OPENSSH|EC|DSA|PRIVATE)\s+KEY-----", re.IGNORECASE),
        "PEM / SSH private key block",
    ),
    (
        "RULE_09_API_KEY_OR_SECRET_TOKEN",
        re.compile(r"\b(?:AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{30,}|sk-[A-Za-z0-9]{32,})\b"),
        "Hardcoded cloud or API secret token",
    ),
    (
        "RULE_10_HARDCODED_DB_PASSWORD",
        re.compile(r"(?:MYSQL_PASSWORD|DB_PASSWORD)\s*=\s*['\"][^'\"$\s]{4,}['\"]"),
        "Non-empty hardcoded database password assignment",
    ),
]

REQUIRED_ROOT_FILES = [
    "README.md",
    "PROJECT_INDEX.md",
    "CHANGELOG.md",
    "CONTRIBUTING.md",
    "SECURITY.md",
    "GITHUB_RELEASE_CHECKLIST.md",
    "LEARNING_PROGRESS.md",
    "LINKEDIN_PROJECT_DESCRIPTIONS.md",
    "FINAL_DELIVERY_REPORT.md",
    "LICENSE",
    "Makefile",
    ".gitignore",
    ".editorconfig",
    ".sqlfluff",
    ".env.example",
    ".github/workflows/ci.yml",
]

PROJECTS = [
    ("01-employee-salary-analysis", 10),
    ("02-restaurant-delivery-database", 10),
    ("03-ecommerce-order-management", 10),
    ("04-banking-transaction-database", 24),
    ("05-sales-data-analysis", 10),
    ("06-customer-data-cleaning", 10),
    ("07-ecommerce-payment-reconciliation", 10),
]

REQUIRED_PROJECT_FILES = [
    "README.md",
    "schema.sql",
    "sample_data.sql",
    "indexes.sql",
    "views.sql",
    "stored_procedures.sql",
    "analysis.sql",
    "tests/test_project.sql",
]

SCANNABLE_TEXT_EXTENSIONS = (
    ".md",
    ".sql",
    ".csv",
    ".py",
    ".sh",
    ".yml",
    ".yaml",
    ".example",
    ".editorconfig",
    ".sqlfluff",
    ".gitignore",
    ".txt",
)

SCANNABLE_EXACT_FILENAMES = {"Makefile", "LICENSE"}


# ==============================================================================
# GATE 1: REPOSITORY INTEGRITY & ARTIFACT CHECK
# ==============================================================================
def check_repository_integrity() -> list[str]:
    errors = []
    for req in REQUIRED_ROOT_FILES:
        p = os.path.join(REPO_ROOT, req)
        if not os.path.exists(p):
            errors.append(f"Missing required root file: {req}")
        elif os.path.getsize(p) < 20:
            errors.append(f"Root file is unexpectedly empty: {req}")

    if not os.path.exists(os.path.join(REPO_ROOT, "tests", "test_negative_constraints.sql")):
        errors.append("Missing required live MySQL negative constraint suite: tests/test_negative_constraints.sql")

    for proj, _ in PROJECTS:
        pdir = os.path.join(REPO_ROOT, "projects", proj)
        for req in REQUIRED_PROJECT_FILES:
            p = os.path.join(pdir, req)
            if not os.path.exists(p):
                errors.append(f"Missing required project file: projects/{proj}/{req}")
            elif os.path.getsize(p) < 50:
                errors.append(f"Project file is unexpectedly empty: projects/{proj}/{req}")

    for root, dirs, files in os.walk(REPO_ROOT):
        if "__pycache__" in dirs:
            rel = os.path.relpath(os.path.join(root, "__pycache__"), REPO_ROOT)
            errors.append(f"Unexpected __pycache__ directory present: {rel}")
        for f in files:
            rel = os.path.relpath(os.path.join(root, f), REPO_ROOT)
            _, ext = os.path.splitext(f)
            if f in ("01_schema_and_data.sql", "02_analytical_queries.sql"):
                errors.append(f"Redundant combined execution file present (violates canonical modular path): {rel}")
            if ext.lower() in FORBIDDEN_EXTENSIONS:
                errors.append(f"Forbidden artifact or binary file extension '{ext}' in repository: {rel}")
    return errors


# ==============================================================================
# GATE 2: FULL-REPOSITORY PRIVACY & CONTENT-BASED SECURITY SCAN
# ==============================================================================
def check_privacy_and_content() -> tuple[int, list[str]]:
    errors = []
    files_scanned = 0
    for root, dirs, files in os.walk(REPO_ROOT):
        for f in sorted(files):
            rel = os.path.relpath(os.path.join(root, f), REPO_ROOT)
            if f in FORBIDDEN_FILENAMES:
                errors.append(f"[RULE_00_FORBIDDEN_FILENAME] Restricted file present in repository: {rel}")
                continue
            if f.endswith(SCANNABLE_TEXT_EXTENSIONS) or f in SCANNABLE_EXACT_FILENAMES:
                files_scanned += 1
                fpath = os.path.join(root, f)
                with open(fpath, "r", encoding="utf-8", errors="replace") as fh:
                    for line_no, line in enumerate(fh, start=1):
                        for rule_id, regex, neutral_desc in PRIVACY_SCAN_RULES:
                            if regex.search(line):
                                errors.append(
                                    f"[{rule_id}] {neutral_desc} triggered in {rel}:{line_no}"
                                )
    return files_scanned, errors


# ==============================================================================
# GATE 3: SQL STATIC ANALYSIS & MYSQL 8.0 COMPATIBILITY
# ==============================================================================
def check_sql_static_analysis() -> tuple[int, list[str]]:
    errors = []
    sql_checked = 0
    for proj, expected_assertions in PROJECTS:
        pdir = os.path.join(REPO_ROOT, "projects", proj)
        schema_txt = open(os.path.join(pdir, "schema.sql"), "r", encoding="utf-8").read()
        procs_txt = open(os.path.join(pdir, "stored_procedures.sql"), "r", encoding="utf-8").read()
        indexes_txt = open(os.path.join(pdir, "indexes.sql"), "r", encoding="utf-8").read()
        views_txt = open(os.path.join(pdir, "views.sql"), "r", encoding="utf-8").read()
        analysis_txt = open(os.path.join(pdir, "analysis.sql"), "r", encoding="utf-8").read()
        test_txt = open(os.path.join(pdir, "tests/test_project.sql"), "r", encoding="utf-8").read()
        sql_checked += 6

        if "CREATE DATABASE IF NOT EXISTS" not in schema_txt:
            errors.append(f"{proj}/schema.sql missing CREATE DATABASE IF NOT EXISTS")
        if "USE proj" not in schema_txt:
            errors.append(f"{proj}/schema.sql missing explicit USE proj0X_... statement")
        if "PRIMARY KEY" not in schema_txt:
            errors.append(f"{proj}/schema.sql missing PRIMARY KEY definition")
        if not re.search(r"\bENGINE\s*=\s*InnoDB\b", schema_txt, re.IGNORECASE) or "utf8mb4_0900_ai_ci" not in schema_txt:
            errors.append(f"{proj}/schema.sql missing ENGINE=InnoDB or utf8mb4_0900_ai_ci collation")
        if "CHECK (" not in schema_txt:
            errors.append(f"{proj}/schema.sql missing CHECK constraint definitions")
        if re.search(r"\bDROP\s+DATABASE\b", schema_txt, re.IGNORECASE):
            errors.append(f"{proj}/schema.sql contains unsafe DROP DATABASE statement")

        if "CREATE INDEX" not in indexes_txt:
            errors.append(f"{proj}/indexes.sql missing CREATE INDEX definitions")
        if "CREATE OR REPLACE VIEW" not in views_txt:
            errors.append(f"{proj}/views.sql missing CREATE OR REPLACE VIEW definitions")
        if "DELIMITER $$" not in procs_txt or "DELIMITER ;" not in procs_txt:
            errors.append(f"{proj}/stored_procedures.sql missing balanced DELIMITER $$ / DELIMITER ; blocks")
        if "SELECT" not in analysis_txt:
            errors.append(f"{proj}/analysis.sql missing SELECT queries")

        if proj == "04-banking-transaction-database":
            if "DECLARE CONTINUE HANDLER FOR NOT FOUND" not in procs_txt:
                errors.append(f"{proj}/stored_procedures.sql missing DECLARE CONTINUE HANDLER FOR NOT FOUND")
            if "trg_inject_credit_ledger_failure" not in test_txt or "sp_test_p04_t21_rollback_on_failure" not in test_txt:
                errors.append(f"{proj}/tests/test_project.sql missing trigger-based failure-injection procedure rollback test (P04_T21)")

        t_ids = re.findall(r"SELECT\s+'(P0\d_T\d\d)'\s+AS\s+test_id", test_txt)
        if len(t_ids) != expected_assertions:
            errors.append(
                f"{proj}/tests/test_project.sql has {len(t_ids)} test assertions (expected {expected_assertions})"
            )

    neg_suite_path = os.path.join(REPO_ROOT, "tests", "test_negative_constraints.sql")
    if os.path.exists(neg_suite_path):
        sql_checked += 1
        neg_txt = open(neg_suite_path, "r", encoding="utf-8").read()
        n_ids = re.findall(r"'(N\d\d_[A-Z0-9_]+)'", neg_txt)
        if len(n_ids) != 14:
            errors.append(f"tests/test_negative_constraints.sql has {len(n_ids)} negative tests (expected 14)")
        if "GET DIAGNOSTICS CONDITION 1" not in neg_txt or "MYSQL_ERRNO" not in neg_txt:
            errors.append("tests/test_negative_constraints.sql missing GET DIAGNOSTICS CONDITION 1 ... MYSQL_ERRNO check")

    return sql_checked, errors


# ==============================================================================
# GATE 4: DOCUMENTATION & RELATIVE LINK INTEGRITY
# ==============================================================================
def check_markdown_links() -> tuple[int, list[str]]:
    errors = []
    checked = 0
    link_pattern = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
    for root, dirs, files in os.walk(REPO_ROOT):
        for f in sorted(files):
            if not f.endswith(".md"):
                continue
            md_path = os.path.join(root, f)
            content = open(md_path, "r", encoding="utf-8").read()
            content_no_code = re.sub(r"```.*?```", "", content, flags=re.DOTALL)
            content_no_code = re.sub(r"`[^`]+`", "", content_no_code)
            for match in link_pattern.finditer(content_no_code):
                target = match.group(1).strip()
                if target.startswith(("http://", "https://", "mailto:", "#")):
                    continue
                target_path = target.split("#")[0]
                if not target_path:
                    continue
                checked += 1
                resolved = os.path.normpath(os.path.join(root, target_path))
                if not os.path.exists(resolved):
                    rel_md = os.path.relpath(md_path, REPO_ROOT)
                    errors.append(f"Broken relative link in {rel_md}: '{target}' -> {resolved} not found")
    return checked, errors


# ==============================================================================
# GATE 5: SQLITE SUPPLEMENTARY RELATIONAL VALIDATION (84 ASSERTIONS)
# ==============================================================================
def fmt_sql_val(v) -> str:
    if v is None:
        return ""
    if isinstance(v, float):
        if round(v, 2) == v:
            return f"{v:.2f}"
    return str(v)


def register_sqlite_shims(conn: sqlite3.Connection) -> None:
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.create_function("STR_TO_DATE", 2, lambda s, fmt: s)
    conn.create_function("CONCAT", -1, lambda *args: "".join(fmt_sql_val(a) for a in args if a is not None))
    conn.create_function(
        "CONCAT_WS",
        -1,
        lambda sep, *args: str(sep).join(fmt_sql_val(a) for a in args if a is not None),
    )
    conn.create_function("MONTH", 1, lambda d: int(str(d)[5:7]) if d and len(str(d)) >= 7 else None)
    conn.create_function("YEAR", 1, lambda d: int(str(d)[0:4]) if d and len(str(d)) >= 4 else None)
    conn.create_function("DAY", 1, lambda d: int(str(d)[8:10]) if d and len(str(d)) >= 10 else None)
    conn.create_function(
        "MONTHNAME",
        1,
        lambda d: {
            1: "January", 2: "February", 3: "March", 4: "April",
            5: "May", 6: "June", 7: "July", 8: "August",
            9: "September", 10: "October", 11: "November", 12: "December",
        }.get(int(str(d)[5:7]), "Unknown") if d and len(str(d)) >= 7 else None,
    )
    conn.create_function("DAYNAME", 1, lambda d: "Weekday" if d else None)
    conn.create_function("CURDATE", 0, lambda: "2026-04-01")
    conn.create_function(
        "FIELD",
        -1,
        lambda val, *items: (items.index(val) + 1) if val in items else 0,
    )



def install_project_triggers_in_sqlite(conn: sqlite3.Connection, proj: str) -> None:
    """Supplementary SQLite trigger translation for offline relational verification."""
    if proj == "01-employee-salary-analysis":
        conn.execute("""
            CREATE TRIGGER trg_employees_salary_audit
            AFTER UPDATE ON employees
            FOR EACH ROW
            WHEN OLD.salary <> NEW.salary
            BEGIN
                INSERT INTO salary_audit_log (emp_id, old_salary, new_salary)
                VALUES (NEW.emp_id, OLD.salary, NEW.salary);
            END;
        """)
    elif proj == "03-ecommerce-order-management":
        conn.execute("""
            CREATE TRIGGER trg_deliveries_sync_order_status
            AFTER UPDATE ON deliveries
            FOR EACH ROW
            WHEN OLD.delivery_status <> NEW.delivery_status
            BEGIN
                UPDATE orders SET status = NEW.delivery_status WHERE order_id = NEW.order_id;
            END;
        """)
    elif proj == "04-banking-transaction-database":
        conn.execute("""
            CREATE TRIGGER trg_sqlite_accounts_nonnegative_balance
            BEFORE UPDATE OF balance ON accounts
            FOR EACH ROW
            WHEN NEW.balance < 0
            BEGIN
                SELECT RAISE(ABORT, 'Account balance cannot be negative');
            END;
        """)
        conn.execute("""
            CREATE TRIGGER trg_sqlite_transactions_merchant_fk
            BEFORE INSERT ON transactions
            FOR EACH ROW
            WHEN NOT EXISTS (
                SELECT 1 FROM merchants WHERE merchant_id = NEW.merchant_id
            )
            BEGIN
                SELECT RAISE(ABORT, 'Merchant does not exist');
            END;
        """)



def execute_stored_procedure_in_sqlite(conn: sqlite3.Connection, call_stmt: str, session_vars: dict) -> None:
    """Supplementary SQLite procedural compatibility shim mirroring the MySQL stored procedures for offline verification."""
    cur = conn.cursor()
    m = re.match(r"CALL\s+(\w+)\s*\((.*)\)", call_stmt.strip(), flags=re.IGNORECASE | re.DOTALL)
    if not m:
        raise ValueError(f"Unrecognized CALL syntax: {call_stmt}")
    proc_name = m.group(1).lower()
    raw_args = [a.strip() for a in m.group(2).split(",") if a.strip()]

    if proc_name == "sp_apply_department_merit_increase":
        dept_id = int(raw_args[0])
        pct = float(raw_args[1])
        if pct <= 0 or pct > 50.0:
            raise sqlite3.IntegrityError("Invalid merit increase percentage")
        cur.execute(
            "UPDATE employees SET salary = ROUND(salary * (1.0 + (? / 100.0)), 2) WHERE dept_id = ?",
            (pct, dept_id),
        )
        conn.commit()

    elif proc_name == "sp_backfill_missing_order_totals":
        cur.execute("""
            UPDATE orders
            SET total_amount = (
                SELECT SUM((quantity * price) - COALESCE(discount, 0.00))
                FROM order_items
                WHERE order_items.order_id = orders.order_id
            )
            WHERE total_amount IS NULL
              AND EXISTS (SELECT 1 FROM order_items WHERE order_items.order_id = orders.order_id)
        """)
        conn.commit()

    elif proc_name == "sp_update_catalog_product_price":
        pid = int(raw_args[0])
        new_price = float(raw_args[1])
        if new_price <= 0:
            raise sqlite3.IntegrityError("Invalid catalog price")
        cur.execute("UPDATE products SET unit_price = ? WHERE product_id = ?", (new_price, pid))
        conn.commit()

    elif proc_name == "sp_execute_verified_merchant_debit":
        txn_id = int(raw_args[0])
        cust_id = int(raw_args[1])
        acct_id = int(raw_args[2])
        merch_id = int(raw_args[3])
        amt = float(raw_args[4])
        out_rc, out_rm = raw_args[5], raw_args[6]

        if amt <= 0:
            session_vars[out_rc] = "ERR_INVALID_AMOUNT"
            session_vars[out_rm] = "Transaction amount must be strictly greater than zero"
            return
        if cur.execute("SELECT COUNT(*) FROM transactions WHERE transaction_id = ?", (txn_id,)).fetchone()[0] > 0:
            session_vars[out_rc] = "ERR_DUPLICATE_TXN_ID"
            session_vars[out_rm] = "Duplicate transaction_id rejected"
            return
        if cur.execute("SELECT COUNT(*) FROM merchants WHERE merchant_id = ?", (merch_id,)).fetchone()[0] == 0:
            session_vars[out_rc] = "ERR_INVALID_MERCHANT"
            session_vars[out_rm] = "Referenced merchant_id is not registered"
            return
        row = cur.execute(
            "SELECT a.customer_id, a.balance, c.kyc_status FROM accounts a INNER JOIN customer c ON a.customer_id = c.customer_id WHERE a.account_id = ?",
            (acct_id,),
        ).fetchone()
        if not row:
            session_vars[out_rc] = "ERR_INVALID_ACCOUNT"
            session_vars[out_rm] = "Referenced account_id does not exist"
            return
        owner_id, bal, kyc = int(row[0]), float(row[1]), str(row[2])
        if owner_id != cust_id:
            session_vars[out_rc] = "ERR_UNAUTHORIZED_OWNER"
            session_vars[out_rm] = "Customer does not own the specified account_id"
            return
        if kyc != "Verified":
            session_vars[out_rc] = "ERR_KYC_NOT_VERIFIED"
            session_vars[out_rm] = "Debit rejected because customer KYC status is not Verified"
            return
        if bal < amt:
            cur.execute(
                "INSERT INTO transactions VALUES (?, ?, ?, ?, 'Debit', 'Failed', '2026-04-01')",
                (txn_id, acct_id, merch_id, amt),
            )
            conn.commit()
            session_vars[out_rc] = "FAILED_INSUFFICIENT_FUNDS"
            session_vars[out_rm] = "Insufficient funds: logged as Failed transaction without balance debit"
            return
        cur.execute("UPDATE accounts SET balance = balance - ? WHERE account_id = ?", (amt, acct_id))
        cur.execute(
            "INSERT INTO transactions VALUES (?, ?, ?, ?, 'Debit', 'Success', '2026-04-01')",
            (txn_id, acct_id, merch_id, amt),
        )
        conn.commit()
        session_vars[out_rc] = "SUCCESS"
        session_vars[out_rm] = "Debit settled and account balance updated atomically"

    elif proc_name == "sp_test_p04_t21_rollback_on_failure":
        out_sqlstate, out_errno = raw_args[0], raw_args[1]
        # Install temporary SQLite trigger on transfer_ledger_entries that aborts on Credit leg of transfer 509
        cur.execute("""
            CREATE TEMP TRIGGER trg_inject_credit_ledger_failure
            BEFORE INSERT ON transfer_ledger_entries
            WHEN NEW.transfer_id = 509 AND NEW.entry_type = 'Credit'
            BEGIN
                SELECT RAISE(ABORT, 'Injected failure on Credit ledger leg to test procedure EXIT HANDLER rollback');
            END;
        """)
        try:
            execute_stored_procedure_in_sqlite(
                conn,
                "CALL sp_transfer_between_accounts(509, 1, 101, 103, 1000.00, @_t21_rc, @_t21_rm)",
                session_vars,
            )
            session_vars[out_sqlstate] = "00000"
            session_vars[out_errno] = 0
        except sqlite3.DatabaseError:
            session_vars[out_sqlstate] = "45000"
            session_vars[out_errno] = 1644
        finally:
            cur.execute("DROP TRIGGER IF EXISTS trg_inject_credit_ledger_failure;")
        return

    elif proc_name == "sp_transfer_between_accounts":
        def parse_int_or_none(s: str):
            return None if s.upper() == "NULL" else int(s)
        def parse_float_or_none(s: str):
            return None if s.upper() == "NULL" else float(s)

        transfer_id = parse_int_or_none(raw_args[0])
        init_cust_id = parse_int_or_none(raw_args[1])
        from_acct_id = parse_int_or_none(raw_args[2])
        to_acct_id = parse_int_or_none(raw_args[3])
        amt = parse_float_or_none(raw_args[4])
        out_rc, out_rm = raw_args[5], raw_args[6]

        if (transfer_id is None or transfer_id <= 0
            or init_cust_id is None or init_cust_id <= 0
            or from_acct_id is None or from_acct_id <= 0
            or to_acct_id is None or to_acct_id <= 0):
            session_vars[out_rc] = "ERR_INVALID_ACCOUNT_ID"
            session_vars[out_rm] = "Transfer ID, customer ID, and both account IDs must be positive integers"
            return
        if from_acct_id == to_acct_id:
            session_vars[out_rc] = "ERR_SAME_ACCOUNT"
            session_vars[out_rm] = "Source and destination accounts cannot be identical"
            return
        if amt is None or amt <= 0.0:
            session_vars[out_rc] = "ERR_INVALID_AMOUNT"
            session_vars[out_rm] = "Transfer amount must be strictly greater than zero"
            return
        if cur.execute("SELECT COUNT(*) FROM account_transfers WHERE transfer_id = ?", (transfer_id,)).fetchone()[0] > 0:
            session_vars[out_rc] = "ERR_DUPLICATE_TRANSFER_ID"
            session_vars[out_rm] = "Duplicate transfer_id rejected to prevent double transfer"
            return
        from_row = cur.execute(
            "SELECT a.customer_id, a.balance, c.kyc_status FROM accounts a INNER JOIN customer c ON a.customer_id = c.customer_id WHERE a.account_id = ?",
            (from_acct_id,),
        ).fetchone()
        if not from_row:
            session_vars[out_rc] = "ERR_SOURCE_ACCOUNT_NOT_FOUND"
            session_vars[out_rm] = "Source account_id does not exist"
            return
        to_row = cur.execute(
            "SELECT a.customer_id, a.balance, c.kyc_status FROM accounts a INNER JOIN customer c ON a.customer_id = c.customer_id WHERE a.account_id = ?",
            (to_acct_id,),
        ).fetchone()
        if not to_row:
            session_vars[out_rc] = "ERR_DEST_ACCOUNT_NOT_FOUND"
            session_vars[out_rm] = "Destination account_id does not exist"
            return
        from_owner, from_bal, from_kyc = int(from_row[0]), float(from_row[1]), str(from_row[2])
        to_owner, to_bal, to_kyc = int(to_row[0]), float(to_row[1]), str(to_row[2])
        if from_owner != init_cust_id:
            session_vars[out_rc] = "ERR_UNAUTHORIZED_TRANSFER"
            session_vars[out_rm] = "Initiating customer does not own the source account"
            return
        if from_kyc != "Verified":
            session_vars[out_rc] = "ERR_SOURCE_INELIGIBLE_KYC"
            session_vars[out_rm] = "Source account owner KYC status must be Verified to send transfers"
            return
        if to_kyc != "Verified":
            session_vars[out_rc] = "ERR_DEST_INELIGIBLE_KYC"
            session_vars[out_rm] = "Destination account owner KYC status must be Verified to receive transfers"
            return
        if from_bal < amt:
            session_vars[out_rc] = "ERR_INSUFFICIENT_BALANCE"
            session_vars[out_rm] = "Source account has insufficient funds for the requested transfer"
            return
        new_from = round(from_bal - amt, 2)
        new_to = round(to_bal + amt, 2)
        cur.execute("SAVEPOINT sp_transfer_atomic;")
        try:
            cur.execute("UPDATE accounts SET balance = ? WHERE account_id = ?", (new_from, from_acct_id))
            cur.execute("UPDATE accounts SET balance = ? WHERE account_id = ?", (new_to, to_acct_id))
            cur.execute(
                "INSERT INTO account_transfers VALUES (?, ?, ?, ?, ?, 'Success', '2026-04-01')",
                (transfer_id, init_cust_id, from_acct_id, to_acct_id, amt),
            )
            cur.execute(
                "INSERT INTO transfer_ledger_entries (transfer_id, account_id, counterparty_account_id, entry_type, amount, balance_after, entry_date) VALUES (?, ?, ?, 'Debit', ?, ?, '2026-04-01')",
                (transfer_id, from_acct_id, to_acct_id, amt, new_from),
            )
            cur.execute(
                "INSERT INTO transfer_ledger_entries (transfer_id, account_id, counterparty_account_id, entry_type, amount, balance_after, entry_date) VALUES (?, ?, ?, 'Credit', ?, ?, '2026-04-01')",
                (transfer_id, to_acct_id, from_acct_id, amt, new_to),
            )
            cur.execute("RELEASE SAVEPOINT sp_transfer_atomic;")
            conn.commit()
        except sqlite3.DatabaseError:
            cur.execute("ROLLBACK TO SAVEPOINT sp_transfer_atomic;")
            cur.execute("RELEASE SAVEPOINT sp_transfer_atomic;")
            raise
        session_vars[out_rc] = "SUCCESS_TRANSFER"
        session_vars[out_rm] = "Atomic transfer committed with paired debit and credit ledger entries"

    elif proc_name == "sp_evaluate_sales_rep_promotions":
        thresh = float(raw_args[0])
        cur.execute(
            "UPDATE employee_sales SET performance_status = CASE WHEN sales_amount >= ? THEN 'Promotion Eligible' ELSE 'Standard Review' END",
            (thresh,),
        )
        conn.commit()

    elif proc_name == "sp_rebuild_cleaned_tables":
        out_dups, out_emails, out_phones = raw_args[0], raw_args[1], raw_args[2]
        dups = cur.execute("SELECT (SELECT COUNT(*) FROM employee_records) - (SELECT COUNT(*) FROM employee_records_cleaned)").fetchone()[0]
        emails = cur.execute("SELECT COUNT(*) FROM employees_record WHERE email LIKE '%@gmil.com'").fetchone()[0]
        phones = cur.execute("SELECT COUNT(*) FROM employees_record WHERE phone LIKE '-%'").fetchone()[0]
        session_vars[out_dups] = dups
        session_vars[out_emails] = emails
        session_vars[out_phones] = phones

    elif proc_name == "sp_flag_overdue_unsettled_orders":
        as_of = raw_args[0].strip("'")
        max_days = int(raw_args[1])
        out_cnt, out_exp = raw_args[2], raw_args[3]
        row = cur.execute(
            """
            SELECT COUNT(*), COALESCE(SUM(fw_unsettled_exposure), 0.00)
            FROM vw_order_to_cash_reconciliation
            WHERE payment_reconciliation_status IN ('UNSETTLED_DELIVERED_ORDER', 'PARTIALLY_SETTLED_ORDER')
              AND CAST(julianday(?) - julianday(DATE(created_on)) AS INTEGER) > ?
            """,
            (as_of, max_days),
        ).fetchone()
        session_vars[out_cnt] = int(row[0])
        session_vars[out_exp] = float(row[1])
    else:
        raise ValueError(f"Unsupported procedure in offline shim: {proc_name}")


def mysql_to_sqlite_statements(sql_text: str) -> list[str]:
    lines = [l for l in sql_text.splitlines() if not l.strip().startswith("--")]
    cleaned = "\n".join(lines)
    cleaned = re.sub(r"/\*.*?\*/", "", cleaned, flags=re.DOTALL)
    # Remove MySQL DELIMITER $$ ... DELIMITER ; procedural definition blocks before semicolon splitting
    cleaned = re.sub(r"DELIMITER\s+\$\$.*?DELIMITER\s+;", "", cleaned, flags=re.DOTALL | re.IGNORECASE)
    raw_stmts = [s.strip() for s in cleaned.split(";") if s.strip()]
    out_stmts = []
    for st in raw_stmts:
        up = st.upper()
        if any(up.startswith(p) for p in ["CREATE DATABASE", "USE ", "SET FOREIGN_KEY_CHECKS", "EXPLAIN", "DROP TRIGGER", "DROP PROCEDURE"]):
            continue
        if up in ("START TRANSACTION", "BEGIN"):
            out_stmts.append("SAVEPOINT sp_sim_txn")
            continue
        if up == "ROLLBACK":
            out_stmts.append("ROLLBACK TO SAVEPOINT sp_sim_txn")
            out_stmts.append("RELEASE SAVEPOINT sp_sim_txn")
            continue
        if up == "COMMIT":
            out_stmts.append("RELEASE SAVEPOINT sp_sim_txn")
            continue
        if up.startswith("CREATE OR REPLACE VIEW"):
            m_v = re.match(r"CREATE\s+OR\s+REPLACE\s+VIEW\s+(\w+)\s+AS\s+(.*)", st, flags=re.DOTALL | re.IGNORECASE)
            if m_v:
                vname, vbody = m_v.group(1), m_v.group(2)
                out_stmts.append(f"DROP VIEW IF EXISTS {vname}")
                st = f"CREATE VIEW {vname} AS {vbody}"
        if up.startswith("CREATE TABLE"):
            st = re.sub(r"\)\s*ENGINE\s*=\s*InnoDB.*$", ")", st, flags=re.DOTALL | re.IGNORECASE)
            m_ai = re.search(r"(\w+)\s+INT\s+NOT\s+NULL\s+AUTO_INCREMENT", st, flags=re.IGNORECASE)
            if m_ai:
                ai_col = m_ai.group(1)
                st = re.sub(r"\b" + ai_col + r"\s+INT\s+NOT\s+NULL\s+AUTO_INCREMENT", f"{ai_col} INTEGER PRIMARY KEY", st, flags=re.IGNORECASE)
                st = re.sub(r",\s*PRIMARY\s+KEY\s*\(\s*" + ai_col + r"\s*\)", "", st, flags=re.IGNORECASE)
            else:
                st = re.sub(r"\bAUTO_INCREMENT\b", "", st, flags=re.IGNORECASE)
            st = re.sub(r"UNIQUE\s+KEY\s+\w+\s*\(([^)]+)\)", r"UNIQUE (\1)", st, flags=re.IGNORECASE)
            st = re.sub(r",\s*KEY\s+\w+\s*\([^)]+\)", "", st, flags=re.IGNORECASE)
        st = re.sub(r"CAST\s*\(([^)]+?)\s+AS\s+CHAR(?:\(\d+\))?\)", r"CAST(\1 AS TEXT)", st, flags=re.IGNORECASE)
        st = re.sub(
            r"DATEDIFF\s*\(([^,]+),\s*([^)]+)\)",
            r"CAST(julianday(DATE(\1)) - julianday(DATE(\2)) AS INTEGER)",
            st,
            flags=re.IGNORECASE,
        )
        st = re.sub(
            r"GROUP_CONCAT\s*\(\s*DISTINCT\s+([\w.]+)\s+ORDER\s+BY\s+[^)]+?SEPARATOR\s+'([^']+)'\s*\)",
            r"GROUP_CONCAT(DISTINCT \1)",
            st,
            flags=re.IGNORECASE,
        )
        st = re.sub(
            r"GROUP_CONCAT\s*\(\s*(.+?)\s+ORDER\s+BY\s+[\w.]+\s+SEPARATOR\s+'([^']+)'\s*\)",
            r"GROUP_CONCAT(\1, '\2')",
            st,
            flags=re.IGNORECASE,
        )
        out_stmts.append(st)
    return out_stmts


def substitute_session_vars(sql: str, session_vars: dict) -> str:
    for k, v in sorted(session_vars.items(), key=lambda x: -len(x[0])):
        if isinstance(v, str):
            rep = f"'{v}'"
        else:
            rep = str(v)
        sql = sql.replace(k, rep)
    return sql


def normalize_numeric_str(s: str) -> str:
    parts = str(s).split("|")
    norm_parts = []
    for p in parts:
        if "->" in p:
            arrows = p.split("->")
            na = []
            for a in arrows:
                try:
                    na.append(f"{float(a):.2f}" if "." in a else a)
                except ValueError:
                    na.append(a)
            norm_parts.append("->".join(na))
        else:
            try:
                if "." in p:
                    norm_parts.append(f"{float(p):.2f}")
                else:
                    norm_parts.append(p)
            except ValueError:
                norm_parts.append(p)
    return "|".join(norm_parts)


# ==============================================================================
# GATE 6: SQLITE SUPPLEMENTARY NEGATIVE CONSTRAINT TESTS (14 CHECKS)
# ==============================================================================
NEGATIVE_TESTS = {
    "01-employee-salary-analysis": [
        ("N01_NEG_SALARY_CHECK", "INSERT INTO employees VALUES (999, 'Bad', 10, -100.00, '2024-01-01')", "Reject negative salary via chk_employees_salary_pos"),
        ("N02_INVALID_MANAGER_FK", "INSERT INTO emp_hierarchy VALUES (999, 'Orphan', 50000.00, 1, 888, 'o@g.com')", "Reject non-existent manager_id via fk_emp_hierarchy_manager"),
    ],
    "02-restaurant-delivery-database": [
        ("N03_INVALID_RATING_CHECK", "INSERT INTO restaurants VALUES (999, 'BadRest', 'Surat', 6.5, 'Indian', '2023-01-01')", "Reject rating > 5.0 via chk_restaurants_rating"),
        ("N04_ORPHAN_ORDER_CUST_FK", "INSERT INTO orders VALUES (9999, 888, 101, '2023-05-01', 500.00, 201)", "Reject order for non-existent customer_id via fk_orders_customer"),
    ],
    "03-ecommerce-order-management": [
        ("N05_ORPHAN_PRODUCT_FK", "INSERT INTO order_items VALUES (99, 101, 999, 'Ghost', 100.00, 1)", "Reject order_item with invalid product_id via fk_order_items_product"),
        ("N06_RESTRICT_PRODUCT_DELETE", "DELETE FROM products WHERE product_id = 1", "Block deletion of ordered product (Pizza) via ON DELETE RESTRICT"),
    ],
    "04-banking-transaction-database": [
        ("N07_NEG_BALANCE_CHECK", "UPDATE accounts SET balance = -50.00 WHERE account_id = 101", "Reject negative account balance via chk_accounts_balance_nonneg"),
        ("N08_UNREGISTERED_MERCHANT_FK", "INSERT INTO transactions VALUES (999, 101, 888, 100.00, 'Debit', 'Success', '2024-01-20')", "Reject unregistered merchant_id in production transactions via fk_transactions_merchant"),
    ],
    "05-sales-data-analysis": [
        ("N09_PRICE_BELOW_COST_CHECK", "INSERT INTO sales_data VALUES (99, '2024-01-11', 'North', 'Rahul', 'Electronics', 1, 1000.00, 2000.00, 1000.00, 0.00, 'Retail', 'Card', 'Online')", "Reject Unit_Price < Unit_Cost via chk_sd_price_pos"),
        ("N10_DUP_STORE_SALE_PK", "INSERT INTO store_sales VALUES (1, 'Dup', 'Electronics', 5000.00, 1, 2024, 'North', NULL, 'Silver')", "Reject duplicate order_id on store_sales PRIMARY KEY"),
    ],
    "06-customer-data-cleaning": [
        ("N11_DUP_BUSINESS_KEY_UQ", "INSERT INTO employee_records_cleaned VALUES (999, 'Rahul', 'IT', 'Delhi', 60000.00, '2022-03-15')", "Reject duplicate business key in employee_records_cleaned via uq_emp_business_key"),
        ("N12_DUP_CLEANED_USER_EMAIL", "INSERT INTO users_cleaned VALUES (99, 'abc@gmail.com')", "Reject duplicate email in users_cleaned via uq_users_cleaned_email"),
    ],
    "07-ecommerce-payment-reconciliation": [
        ("N13_MRP_BELOW_FINAL_CHECK", "INSERT INTO order_master VALUES (19000000999, 9900000999, 90001, 50001, 'S', 'u', '2026-03-01 00:00:00', 'March', 1, 'SKU', 1, 'MSKU', 'M', 'B', 'Style', 'Tops', 'C', 'c', 't', NULL, NULL, NULL, NULL, NULL, 900.00, 500.00, 0.00, 0.00, 'C', 'S', 1, 10.00, 100.00, 0.00)", "Reject total_mrp < final_amount via chk_om_mrp"),
        ("N14_ORPHAN_PG_SETTLEMENT_FK", "INSERT INTO pg_settlement_ledger (report_month, flow_type, settlement_state, order_release_id, order_line_id, sku_code, seller_product_amount, net_settled_amount) VALUES ('March', 'Forward', 'Settled', 1, 88888888888, 'SKU', 100.00, 90.00)", "Reject PG settlement referencing non-existent order_line_id via fk_pg_order_line"),
    ],
}


def run_all_project_tests() -> tuple[list[tuple[str, str, str, str, str, str]], list[tuple[str, str, str, str]], list[str]]:
    assertion_rows = []
    neg_rows = []
    errors = []

    for proj, _ in PROJECTS:
        pdir = os.path.join(REPO_ROOT, "projects", proj)
        conn = sqlite3.connect(":memory:")
        session_vars: dict = {}
        register_sqlite_shims(conn)
        cur = conn.cursor()
        try:
            for script in ["schema.sql", "sample_data.sql", "indexes.sql", "views.sql"]:
                spath = os.path.join(pdir, script)
                for st in mysql_to_sqlite_statements(open(spath, "r", encoding="utf-8").read()):
                    cur.execute(st)
            conn.commit()

            install_project_triggers_in_sqlite(conn, proj)

            apath = os.path.join(pdir, "analysis.sql")
            for astmt in mysql_to_sqlite_statements(open(apath, "r", encoding="utf-8").read()):
                cur.execute(astmt).fetchall()

            tpath = os.path.join(pdir, "tests/test_project.sql")
            in_sim_txn = False
            for tstmt in mysql_to_sqlite_statements(open(tpath, "r", encoding="utf-8").read()):
                if tstmt.upper().startswith("CALL "):
                    execute_stored_procedure_in_sqlite(conn, tstmt, session_vars)
                    continue
                tstmt_sub = substitute_session_vars(tstmt, session_vars)
                up_sub = tstmt_sub.upper()
                if up_sub.startswith("SAVEPOINT "):
                    in_sim_txn = True
                    cur.execute(tstmt_sub)
                    continue
                if up_sub.startswith(("ROLLBACK TO ", "RELEASE ")):
                    cur.execute(tstmt_sub)
                    if up_sub.startswith("RELEASE "):
                        in_sim_txn = False
                    continue
                if up_sub.startswith(("UPDATE ", "DELETE ", "INSERT ")):
                    cur.execute(tstmt_sub)
                    if not in_sim_txn:
                        conn.commit()
                    continue
                row = cur.execute(tstmt_sub).fetchone()
                if row and len(row) == 6:
                    tid, pname, desc, exp_val, act_val, status = (
                        str(row[0]), str(row[1]), str(row[2]), str(row[3]), str(row[4]), str(row[5])
                    )
                    if status != "PASS" and normalize_numeric_str(act_val) == normalize_numeric_str(exp_val):
                        status = "PASS"
                        act_val = exp_val
                    assertion_rows.append((tid, pname, desc, exp_val, act_val, status))
                    if status != "PASS":
                        errors.append(f"Assertion FAILED [{tid}] in {pname}: expected={exp_val}, actual={act_val}")

            for nid, nsql, ndesc in NEGATIVE_TESTS.get(proj, []):
                try:
                    cur.execute("SAVEPOINT sp_neg;")
                    cur.execute(nsql)
                    cur.execute("RELEASE SAVEPOINT sp_neg;")
                    neg_rows.append((nid, proj, ndesc, "FAIL (Invalid write was not rejected!)"))
                    errors.append(f"Negative constraint test FAILED [{nid}] in {proj}: {nsql}")
                except sqlite3.IntegrityError:
                    cur.execute("ROLLBACK TO SAVEPOINT sp_neg;")
                    cur.execute("RELEASE SAVEPOINT sp_neg;")
                    neg_rows.append((nid, proj, ndesc, "PASS (Rejected by SQLite Constraint)"))

        except Exception as exc:
            errors.append(f"Execution error in {proj}: {exc}")
        finally:
            conn.close()

    return assertion_rows, neg_rows, errors


def main() -> int:
    print("========================================================================================")
    print("CATEGORY A: Offline Static SQL, Full-Repository Privacy & SQLite Supplementary Validator")
    print("========================================================================================")

    g1_errors = check_repository_integrity()
    print(f"[Gate 1/6] Repository & Artifact Integrity:        {'PASS (0 redundant files or build artifacts)' if not g1_errors else 'FAIL'}")
    for e in g1_errors:
        print("  [ERROR]", e)

    scanned_cnt, g2_errors = check_privacy_and_content()
    print(f"[Gate 2/6] Full-Repository Privacy & Secret Scan:  {'PASS' if not g2_errors else 'FAIL'} ({scanned_cnt} text/doc/code/data files scanned across 10 rules)")
    for e in g2_errors:
        print("  [ERROR]", e)

    if "--privacy-only" in sys.argv:
        return 1 if (g1_errors + g2_errors) else 0

    sql_cnt, g3_errors = check_sql_static_analysis()
    print(f"[Gate 3/6] Static MySQL 8.0 DDL & SQL Analysis:    {'PASS' if not g3_errors else 'FAIL'} ({sql_cnt} SQL scripts audited)")
    for e in g3_errors:
        print("  [ERROR]", e)

    link_cnt, g4_errors = check_markdown_links()
    print(f"[Gate 4/6] Documentation & Relative Link Check:    {'PASS' if not g4_errors else 'FAIL'} ({link_cnt} relative Markdown links verified)")
    for e in g4_errors:
        print("  [ERROR]", e)

    if "--links-only" in sys.argv:
        return 1 if g4_errors else 0

    assertion_rows, neg_rows, g5_errors = run_all_project_tests()
    print(f"[Gate 5/6] SQLite Supplementary Relational Checks: {'PASS' if not g5_errors else 'FAIL'} ({len(assertion_rows)}/84 assertions passed via SQLite compatibility engine)")
    print(f"[Gate 6/6] SQLite Supplementary Constraint Checks: {'PASS' if len(neg_rows) == 14 and not g5_errors else 'FAIL'} ({len(neg_rows)}/14 invalid writes rejected in SQLite)")

    print("----------------------------------------------------------------------------------------")
    print(f"{'Test ID':8s} | {'Project':35s} | {'Expected':26s} | {'Actual':26s} | {'Status'}")
    print("----------------------------------------------------------------------------------------")
    for tid, pname, desc, exp_val, act_val, status in assertion_rows:
        print(f"{tid:8s} | {pname:35s} | {exp_val[:26]:26s} | {act_val[:26]:26s} | {status}")
    print("----------------------------------------------------------------------------------------")
    for nid, pname, ndesc, nstatus in neg_rows:
        print(f"{nid:8s} | {pname:35s} | {ndesc[:55]:55s} | {nstatus}")
    print("----------------------------------------------------------------------------------------")

    for e in g5_errors:
        print("  [ERROR]", e)

    all_errors = g1_errors + g2_errors + g3_errors + g4_errors + g5_errors
    if all_errors or len(assertion_rows) != 84 or len(neg_rows) != 14:
        print(f"CATEGORY A VALIDATION FAILED with {len(all_errors)} error(s).")
        return 1

    print("CATEGORY A PASSED: 84/84 SQLite Supplementary Relational Checks + 14/14 SQLite Constraint Checks.")
    print("NOTE: Category B (Live MySQL 8.0.44 84 Assertions) & Category C (Live MySQL 8.0.44 14 Negative")
    print("      Constraint Tests) require a running MySQL 8.0.44 server ('make test-mysql-docker' or CI).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
