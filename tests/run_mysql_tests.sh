#!/usr/bin/env bash
# =============================================================================
# Safe Live MySQL 8.0.44 Integration & Negative Constraint Test Runner
# for MySQL-Learning-Projects
#
# SAFETY ARCHITECTURE (Protects Developer Working Databases):
#   1. Preferred Mode (--docker-disposable):
#      Launches an isolated, disposable mysql:8.0.44 Docker container on a
#      dedicated host port (default 33306), executes all 7 projects + 81
#      functional assertions + 14 live MySQL negative constraint tests inside
#      the container, and destroys the disposable container automatically via
#      an EXIT trap (even if a test fails).
#   2. Direct Server Mode (CI Service Container or Dedicated Test Instance):
#      - Requires explicit opt-in: ALLOW_DISPOSABLE_MYSQL_TEST=1
#      - Inspects target server pre-existing schemas BEFORE running any DDL.
#      - Refuses to run if any of the 7 project schemas (proj01_... to proj07_...)
#        already exist on the server unless ALLOW_OVERWRITE_TEST_SCHEMAS=1 is set.
#      - Never executes broad or wildcard DROP DATABASE commands.
#      - Cleans up only the 7 known disposable project schemas that this run
#        created when ALLOW_DESTRUCTIVE_CLEANUP=1 is explicitly enabled, using
#        an EXIT trap so cleanup occurs reliably even after a test failure.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "$REPO_ROOT"

USE_DOCKER_DISPOSABLE=0
if [[ "${1:-}" == "--docker-disposable" ]]; then
    USE_DOCKER_DISPOSABLE=1
fi

MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-root}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
ALLOW_DISPOSABLE_MYSQL_TEST="${ALLOW_DISPOSABLE_MYSQL_TEST:-0}"
ALLOW_OVERWRITE_TEST_SCHEMAS="${ALLOW_OVERWRITE_TEST_SCHEMAS:-0}"
ALLOW_DESTRUCTIVE_CLEANUP="${ALLOW_DESTRUCTIVE_CLEANUP:-${CLEANUP_TEST_DBS:-0}}"

DOCKER_CONTAINER_NAME="mysql_portfolio_disposable_test_$$"
DOCKER_HOST_PORT="${DOCKER_HOST_PORT:-33306}"
CREATED_SCHEMAS=()

PROJECTS=(
    "01-employee-salary-analysis:proj01_employee_analysis:10"
    "02-restaurant-delivery-database:proj02_restaurant_delivery:10"
    "03-ecommerce-order-management:proj03_ecommerce_orders:10"
    "04-banking-transaction-database:proj04_banking_ledger:24"
    "05-sales-data-analysis:proj05_sales_analytics:10"
    "06-customer-data-cleaning:proj06_data_cleaning_churn:10"
    "07-ecommerce-payment-reconciliation:proj07_ecommerce_reconciliation:10"
)

cleanup_on_exit() {
    local exit_code=$?
    if [[ "$USE_DOCKER_DISPOSABLE" == "1" ]]; then
        if command -v docker >/dev/null 2>&1; then
            echo ""
            echo "=== [SAFE CLEANUP] Removing disposable Docker container ${DOCKER_CONTAINER_NAME} ==="
            docker rm -f "$DOCKER_CONTAINER_NAME" >/dev/null 2>&1 || true
        fi
    elif [[ "$ALLOW_DESTRUCTIVE_CLEANUP" == "1" ]] && [[ "${#CREATED_SCHEMAS[@]}" -gt 0 ]]; then
        echo ""
        echo "=== [SAFE CLEANUP] Dropping disposable test schemas created during this test run ==="
        for s in "${CREATED_SCHEMAS[@]}"; do
            case "$s" in
                proj01_employee_analysis|proj02_restaurant_delivery|proj03_ecommerce_orders|proj04_banking_ledger|proj05_sales_analytics|proj06_data_cleaning_churn|proj07_ecommerce_reconciliation)
                    echo "  [CLEANUP] DROP DATABASE IF EXISTS ${s};"
                    mysql "${AUTH_ARGS[@]}" -e "DROP DATABASE IF EXISTS \`${s}\`;" >/dev/null 2>&1 || true
                    ;;
                *)
                    echo "  [SKIP] Refusing to drop unrecognized schema name: ${s}"
                    ;;
            esac
        done
    fi
    exit "$exit_code"
}
trap cleanup_on_exit EXIT

# -----------------------------------------------------------------------------
# Mode 1: Launch Isolated Disposable MySQL 8.0.44 Docker Container
# -----------------------------------------------------------------------------
if [[ "$USE_DOCKER_DISPOSABLE" == "1" ]]; then
    if ! command -v docker >/dev/null 2>&1; then
        echo "ERROR: 'docker' is not installed or not on PATH."
        echo "Install Docker to use '--docker-disposable', or run via GitHub Actions CI."
        exit 1
    fi
    echo "=== Launching Isolated Disposable MySQL 8.0.44 Container (${DOCKER_CONTAINER_NAME} on 127.0.0.1:${DOCKER_HOST_PORT}) ==="
    docker run -d --name "$DOCKER_CONTAINER_NAME"         -e MYSQL_ALLOW_EMPTY_PASSWORD=yes         -e MYSQL_ROOT_PASSWORD=""         -p "127.0.0.1:${DOCKER_HOST_PORT}:3306"         mysql:8.0.44 >/dev/null

    MYSQL_HOST="127.0.0.1"
    MYSQL_PORT="$DOCKER_HOST_PORT"
    MYSQL_USER="root"
    MYSQL_PASSWORD=""
    ALLOW_DISPOSABLE_MYSQL_TEST="1"
    ALLOW_DESTRUCTIVE_CLEANUP="1"

    echo "=== Waiting for Disposable MySQL 8.0.44 Container Readiness ==="
    for i in {1..30}; do
        if docker exec "$DOCKER_CONTAINER_NAME" mysqladmin ping -h 127.0.0.1 -u root --silent >/dev/null 2>&1; then
            echo "Disposable MySQL 8.0.44 container is healthy."
            break
        fi
        sleep 2
    done
fi

# -----------------------------------------------------------------------------
# Mode 2: Direct MySQL Client Connection & Pre-Flight Safety Gate
# -----------------------------------------------------------------------------
if ! command -v mysql >/dev/null 2>&1; then
    echo "ERROR: 'mysql' client binary is not installed in this environment."
    echo "Use 'make test' for offline static & SQLite supplementary validation, 'make test-mysql-docker' with Docker, or GitHub Actions CI."
    exit 1
fi

if [[ "$ALLOW_DISPOSABLE_MYSQL_TEST" != "1" ]]; then
    echo "SAFETY ABORT: Direct MySQL execution requires explicit opt-in so developer databases are never modified accidentally."
    echo "  Preferred safe local method (isolated disposable container):"
    echo "    bash tests/run_mysql_tests.sh --docker-disposable"
    echo "  Or opt in against a dedicated test MySQL 8.0 instance:"
    echo "    ALLOW_DISPOSABLE_MYSQL_TEST=1 ALLOW_DESTRUCTIVE_CLEANUP=1 bash tests/run_mysql_tests.sh"
    exit 1
fi

AUTH_ARGS=(-h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER")
if [[ -n "$MYSQL_PASSWORD" ]]; then
    export MYSQL_PWD="$MYSQL_PASSWORD"
fi

echo "=== Verifying Target MySQL Server Environment (${MYSQL_HOST}:${MYSQL_PORT}) ==="
mysql "${AUTH_ARGS[@]}" -e "SELECT VERSION() AS mysql_version, @@hostname AS server_host, @@port AS server_port, @@sql_mode AS sql_mode;"

# Pre-flight collision check: ensure none of the 7 project schemas already exist on the server
EXISTING_CONFLICTS=()
for entry in "${PROJECTS[@]}"; do
    IFS=':' read -r proj dbname expected_cnt <<< "$entry"
    EXISTS=$(mysql "${AUTH_ARGS[@]}" --batch --skip-column-names -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = '${dbname}';")
    if [[ -n "$EXISTS" ]]; then
        EXISTING_CONFLICTS+=("$dbname")
    fi
done

if [[ "${#EXISTING_CONFLICTS[@]}" -gt 0 ]] && [[ "$ALLOW_OVERWRITE_TEST_SCHEMAS" != "1" ]]; then
    echo "SAFETY ABORT: The target MySQL server already contains schema(s): ${EXISTING_CONFLICTS[*]}"
    echo "Refusing to overwrite existing schemas. Use '--docker-disposable' or set ALLOW_OVERWRITE_TEST_SCHEMAS=1 on a dedicated test instance."
    exit 1
fi

# -----------------------------------------------------------------------------
# Category B: Execute All 7 Projects & 84 Functional/Behavioral Assertions
# -----------------------------------------------------------------------------
TOTAL_EXPECTED=0
TOTAL_PASSED=0
FAILURES=0

for entry in "${PROJECTS[@]}"; do
    IFS=':' read -r proj dbname expected_cnt <<< "$entry"
    PDIR="projects/${proj}"
    TOTAL_EXPECTED=$((TOTAL_EXPECTED + expected_cnt))

    echo ""
    echo "=================================================================="
    echo "Executing Project: ${proj} (Disposable Test Schema: ${dbname})"
    echo "=================================================================="

    CREATED_SCHEMAS+=("$dbname")

    for script in schema.sql sample_data.sql indexes.sql views.sql stored_procedures.sql analysis.sql; do
        echo "  [RUN] ${PDIR}/${script}"
        mysql "${AUTH_ARGS[@]}" < "${PDIR}/${script}" > /dev/null
    done

    echo "  [TEST] ${PDIR}/tests/test_project.sql (${expected_cnt} functional & behavioral assertions)"
    OUT=$(mysql "${AUTH_ARGS[@]}" --batch --raw < "${PDIR}/tests/test_project.sql")
    echo "$OUT"

    if echo "$OUT" | grep -q -E "(^|	)FAIL($|	)"; then
        echo "  [FAIL] One or more assertions failed in ${proj}!"
        FAILURES=$((FAILURES + 1))
    else
        PASS_CNT=$(echo "$OUT" | grep -c -E "(^|	)PASS($|	)" || true)
        if [[ "$PASS_CNT" -ne "$expected_cnt" ]]; then
            echo "  [FAIL] Expected ${expected_cnt} PASS rows in ${proj}, got ${PASS_CNT}!"
            FAILURES=$((FAILURES + 1))
        else
            TOTAL_PASSED=$((TOTAL_PASSED + PASS_CNT))
            echo "  [PASS] ${PASS_CNT}/${expected_cnt} assertions succeeded for ${proj}."
        fi
    fi
done

# -----------------------------------------------------------------------------
# Category C: Execute 14 Dedicated Live MySQL Negative Constraint Tests
# -----------------------------------------------------------------------------
echo ""
echo "=================================================================="
echo "Executing Dedicated Live MySQL Negative Constraint Suite (N01-N14)"
echo "=================================================================="
NEG_OUT=$(mysql "${AUTH_ARGS[@]}" --batch --raw < "tests/test_negative_constraints.sql")
echo "$NEG_OUT"

NEG_PASSED=0
if echo "$NEG_OUT" | grep -q -E "(^|	)FAIL($|	)"; then
    echo "  [FAIL] One or more negative constraint tests failed to reject invalid writes!"
    FAILURES=$((FAILURES + 1))
else
    NEG_PASSED=$(echo "$NEG_OUT" | grep -c -E "(^|	)PASS($|	)" || true)
    if [[ "$NEG_PASSED" -ne 14 ]]; then
        echo "  [FAIL] Expected 14 negative constraint PASS rows, got ${NEG_PASSED}!"
        FAILURES=$((FAILURES + 1))
    else
        echo "  [PASS] 14/14 invalid operations were rejected by live MySQL 8.0 constraints."
    fi
fi

echo ""
echo "=================================================================="
echo "LIVE MYSQL 8.0.44 EXECUTION SUMMARY (SEPARATE CATEGORIES)"
echo "=================================================================="
echo "  Category B (Actual MySQL Integration Assertions):     ${TOTAL_PASSED}/${TOTAL_EXPECTED} PASS (includes 14 Project 04 transfer integrity assertions P04_T11-P04_T24)"
echo "  Category C (Actual MySQL Negative Constraint Tests):  ${NEG_PASSED}/14 PASS (N01-N14 rejected by MySQL 8.0 InnoDB)"
echo "  Total Failures:                                       ${FAILURES}"
echo "=================================================================="

if [[ "$FAILURES" -gt 0 ]] || [[ "$TOTAL_PASSED" -ne "$TOTAL_EXPECTED" ]] || [[ "$NEG_PASSED" -ne 14 ]]; then
    exit 1
fi
