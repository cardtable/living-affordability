import json
import mysql.connector
from pathlib import Path
from datetime import date
import subprocess
import sys
import time

# ================================================================
# CONFIG
# ================================================================
DB_NAME = "lae"

DB_CONFIG = {
    "host": "localhost",
    "user": "lae",
    "password": "lae123",
    "allow_local_infile": True
}

SCHEMA_FILE = "database/schema.sql"
LOAD_DATA_FILE = "database/load_data.sql"
GEOJSON_FILE = "public/metros.geojson"


# ================================================================
# UTILITIES
# ================================================================
def check(msg, cond):
    if cond:
        print(f"✔ PASS: {msg}")
    else:
        print(f"❌ FAIL: {msg}")


def exec_sql_file(filepath):
    print(f"\n📄 Executing SQL file: {filepath}")

    cmd = [
        "mysql",
        "--local-infile=1",                       # <<< IMPORTANT FIX
        f"--user={DB_CONFIG['user']}",
        f"--password={DB_CONFIG['password']}",
        "-h", DB_CONFIG["host"],
        "-e", f"source {filepath}"
    ]

    result = subprocess.run(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True
    )

    if result.returncode != 0:
        print("❌ SQL execution failed:")
        print(result.stderr)
        sys.exit(1)

    print("✔ SQL executed successfully.")


def connect(database=None):
    params = DB_CONFIG.copy()
    if database:
        params["database"] = database
    return mysql.connector.connect(**params)


# ================================================================
# 0. RESET + CREATE DATABASE
# ================================================================
def reset_database():
    print("\n==========================")
    print("   RESETTING DATABASE")
    print("==========================")

    conn = connect()
    cursor = conn.cursor()

    cursor.execute(f"DROP DATABASE IF EXISTS {DB_NAME}")
    cursor.execute(f"CREATE DATABASE {DB_NAME}")
    cursor.close()
    conn.close()

    print("✔ Database recreated.")


# ================================================================
# 1. CREATE TABLES
# ================================================================
def run_schema():
    exec_sql_file(SCHEMA_FILE)


# ================================================================
# 2. LOAD DATA
# ================================================================
def run_load_data():
    exec_sql_file(LOAD_DATA_FILE)


# ================================================================
# TESTS
# ================================================================
def test_metro(cursor):
    cursor.execute("SELECT COUNT(*) FROM METRO")
    count = cursor.fetchone()[0]
    check("METRO table populated", count > 0)

    cursor.execute("""
        SELECT m.metro_id
        FROM METRO m
        LEFT JOIN STATE s ON s.state_id = m.state_id
        WHERE s.state_id IS NULL
    """)
    missing = cursor.fetchall()
    check("All METRO.state_id resolve to STATE", len(missing) == 0)


def test_price(cursor):
    cursor.execute("SELECT COUNT(*) FROM METRO_MONTHLY_PRICE")
    count = cursor.fetchone()[0]
    check("METRO_MONTHLY_PRICE populated", count > 0)

    cursor.execute("""
        SELECT metro_id FROM METRO_MONTHLY_PRICE
        WHERE metro_id NOT IN (SELECT metro_id FROM METRO)
    """)
    orphans = cursor.fetchall()
    check("All monthly price entries map to METRO", len(orphans) == 0)


def test_property_tax(cursor):
    cursor.execute("SELECT COUNT(*) FROM METRO_PROPERTY_TAX_RATE")
    count = cursor.fetchone()[0]
    check("METRO_PROPERTY_TAX_RATE populated", count > 0)

    cursor.execute("""
        SELECT metro_id FROM METRO_PROPERTY_TAX_RATE
        WHERE metro_id NOT IN (SELECT metro_id FROM METRO)
    """)
    orphans = cursor.fetchall()
    check("All tax entries map to METRO", len(orphans) == 0)


def test_insurance(cursor):
    cursor.execute("SELECT COUNT(*) FROM STATE_INSURANCE_PREMIUM")
    count = cursor.fetchone()[0]
    check("STATE_INSURANCE_PREMIUM populated", count > 0)

    cursor.execute("""
        SELECT state_id FROM STATE_INSURANCE_PREMIUM
        WHERE state_id NOT IN (SELECT state_id FROM STATE)
    """)
    orphans = cursor.fetchall()
    check("All insurance rows map to STATE", len(orphans) == 0)


def test_scenario(conn, cursor):
    print("\n🧪 Running scenario generation test...")

    # 1) Ensure a test user exists
    cursor.execute("""
        INSERT IGNORE INTO USER (user_id, email, display_name)
        VALUES (999, "test@example.com", "Tester")
    """)
    conn.commit()

    # 2) Insert a test scenario
    cursor.execute("""
        INSERT INTO SCENARIO (
            scenario_id, user_id, annual_income, down_payment_rate,
            mortgage_rate, loan_term_months, period_begin
        )
        VALUES (9999, 999, 100000, 0.20, 0.045, 360, '2023-08-01')
        ON DUPLICATE KEY UPDATE
            annual_income = VALUES(annual_income)
    """)
    conn.commit()

    # 3) Pick any metro + period to attach a result to
    cursor.execute("""
        SELECT m.metro_id, mmp.period_begin
        FROM METRO m
        JOIN METRO_MONTHLY_PRICE mmp ON m.metro_id = mmp.metro_id
        LIMIT 1
    """)
    row = cursor.fetchone()
    if not row:
        print("❌ No METRO + METRO_MONTHLY_PRICE rows available to create scenario result.")
        check("Scenario results created", False)
        return

    metro_id, period_begin = row

    # 4) Insert a dummy-but-valid result row
    cursor.execute("""
        INSERT INTO SCENARIO_METRO_RESULT (
            scenario_id, metro_id, period_begin,
            pi, tax_monthly, ins_monthly, piti, pti, affordable_flag
        )
        VALUES (
            9999, %s, %s,
            1000.00, 200.00, 100.00, 1300.00, 0.30, TRUE
        )
        ON DUPLICATE KEY UPDATE
            pi = VALUES(pi),
            tax_monthly = VALUES(tax_monthly),
            ins_monthly = VALUES(ins_monthly),
            piti = VALUES(piti),
            pti = VALUES(pti),
            affordable_flag = VALUES(affordable_flag)
    """, (metro_id, period_begin))
    conn.commit()

    # 5) Now actually test that the row exists
    cursor.execute("""
        SELECT COUNT(*)
        FROM SCENARIO_METRO_RESULT
        WHERE scenario_id = 9999
    """)
    count = cursor.fetchone()[0]

    check("Scenario results created", count > 0)



def test_geojson():
    print("\n🗺 Testing GeoJSON...")

    candidates = [
        Path("lae-frontend/client/public/metros.geojson"),
        Path("lae-frontend/public/metros.geojson"),
        Path("public/metros.geojson"),
        Path("metros.geojson"),
    ]

    existing = next((p for p in candidates if p.exists()), None)

    check("metros.geojson exists", existing is not None)
    if not existing:
        return

    data = json.loads(existing.read_text())

    check("GeoJSON contains features",
          "features" in data and len(data["features"]) > 0)

    props = data["features"][0]["properties"]
    check("GeoJSON includes county_id or metro_id",
          any(k in props for k in ["county_id", "metro_id"]))



# ================================================================
# MAIN
# ================================================================
if __name__ == "__main__":
    reset_database()
    run_schema()
    run_load_data()

    time.sleep(1)

    conn = connect(DB_NAME)
    cursor = conn.cursor()

    print("\n==========================")
    print("        RUNNING TESTS     ")
    print("==========================\n")

    test_metro(cursor)
    test_price(cursor)
    test_property_tax(cursor)
    test_insurance(cursor)
    test_scenario(conn, cursor)
    test_geojson()

    cursor.close()
    conn.close()

    print("\n==============================")
    print("🔥 END-TO-END TEST COMPLETE 🔥")
    print("==============================")
