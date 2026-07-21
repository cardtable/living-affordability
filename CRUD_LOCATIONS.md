# 📍 CRUD Operations Location Guide for Demo

This document shows exactly where each CRUD operation happens in your code, so you can point to it during your video demo.

---

## ✅ CREATE Operations

### 1. Creating a Scenario (Main CREATE)
**File:** `lae-backend/index.js`  
**Lines:** 70-92  
**What it does:** Inserts a new record into the `SCENARIO` table

```javascript
// Lines 70-92 in lae-backend/index.js
const [scenarioResult] = await conn.query(
  `
  INSERT INTO SCENARIO (
    user_id,
    annual_income,
    down_payment_rate,
    mortgage_rate,
    loan_term_months,
    period_begin
  )
  VALUES (
    ?, ?, ?, ?, ?,
    (SELECT MAX(period_begin) FROM METRO_MONTHLY_PRICE)
  )
  `,
  [userId, annual_income, down_payment_rate, mortgage_rate, loan_term_months]
);
```

**When it happens:** When user clicks "RUN SCENARIO" button  
**What to say in demo:** "This INSERT statement creates a new scenario record in the SCENARIO table with the user's financial parameters."

---

### 2. Creating Scenario Results (Bulk CREATE)
**File:** `lae-backend/index.js`  
**Lines:** 98-198  
**What it does:** Inserts thousands of records into `SCENARIO_METRO_RESULT` table (one for each county)

```javascript
// Lines 98-198 in lae-backend/index.js
const [insertRes] = await conn.query(
  `
  INSERT INTO SCENARIO_METRO_RESULT (
    scenario_id, metro_id,
    pi, tax_monthly, ins_monthly,
    piti, pti, affordable_flag
  )
  SELECT
    ?,
    m.metro_id,
    -- [complex calculations for PI, tax, insurance, PITI, PTI]
  FROM METRO m
  JOIN METRO_MONTHLY_PRICE mmp ON mmp.metro_id = m.metro_id
  JOIN METRO_PROPERTY_TAX_RATE mptr ON mptr.metro_id = m.metro_id
  JOIN STATE_INSURANCE_PREMIUM sip ON sip.state_id = m.state_id
  `,
  [scenarioId, ...many parameters...]
);
```

**When it happens:** Right after creating the scenario, computes results for all counties  
**What to say in demo:** "This INSERT...SELECT statement creates over 3,000 result records, one for each county, by joining multiple tables and performing complex calculations."

---

### 3. Creating a User (if needed)
**File:** `lae-backend/index.js`  
**Lines:** 57-63  
**What it does:** Creates a demo user if one doesn't exist

```javascript
// Lines 57-63 in lae-backend/index.js
const [insertUser] = await conn.query(
  `
  INSERT INTO USER (email, display_name)
  VALUES ('demo@example.com', 'Demo User')
  `
);
```

**When it happens:** Automatically on first scenario creation if no demo user exists  
**What to say in demo:** "The system automatically creates a demo user if needed, using this INSERT statement."

---

## 📖 READ Operations

### 1. Reading Scenario Results for Map
**File:** `lae-backend/index.js`  
**Lines:** 234-250  
**What it does:** Retrieves all scenario results to display on the map

```javascript
// Lines 234-250 in lae-backend/index.js
const [rows] = await conn.query(
  `
  SELECT 
    m.name AS county_name,
    s.abbr AS state_abbr,
    smr.tax_monthly,
    smr.ins_monthly,
    smr.piti,
    smr.pti,
    smr.affordable_flag
  FROM SCENARIO_METRO_RESULT smr
  JOIN METRO m ON smr.metro_id = m.metro_id
  JOIN STATE s ON m.state_id = s.state_id
  WHERE smr.scenario_id = ?
  `,
  [scenarioId]
);
```

**When it happens:** Every time the map needs to display data (when scenario is selected)  
**What to say in demo:** "This SELECT query with JOINs reads the scenario results from the database. It joins SCENARIO_METRO_RESULT with METRO and STATE tables to get county names and state abbreviations along with the affordability metrics."

**Frontend trigger:** `lae-frontend/src/components/MapView.jsx` line 23 - fetches from `/scenario/:id/geojson`

---

### 2. Reading States
**File:** `lae-backend/routes/states.js`  
**Lines:** 6-7  
**What it does:** Gets all states from the database

```javascript
// lae-backend/routes/states.js lines 6-7
const [rows] = await pool.query(`SELECT * FROM STATE ORDER BY name ASC`);
```

**When it happens:** When frontend needs state data  
**What to say in demo:** "We have simple SELECT queries like this one that read state data from the STATE table."

---

### 3. Reading Metros/Counties
**File:** `lae-backend/routes/metros.js`  
**Lines:** 6-9  
**What it does:** Gets counties for a specific state

```javascript
// lae-backend/routes/metros.js lines 6-9
const [rows] = await pool.query(
  `SELECT * FROM METRO WHERE state_id = ? ORDER BY name ASC`,
  [req.params.state_id]
);
```

**When it happens:** When frontend needs county data for a state  
**What to say in demo:** "This SELECT query with a WHERE clause filters counties by state."

---

## ✏️ UPDATE Operations

**Status:** ❌ NOT IMPLEMENTED in current codebase

**What exists:** The database schema supports UPDATE through foreign key constraints with `ON UPDATE CASCADE`, but there's no API endpoint or frontend UI for updating scenarios.

**Where it would be:**
- Would need a new route: `PUT /scenario/:id` or `PATCH /scenario/:id`
- Would use SQL: `UPDATE SCENARIO SET annual_income = ?, ... WHERE scenario_id = ?`

**What to say in demo:** "While UPDATE functionality isn't implemented in the current version, the database schema supports it. An UPDATE operation would modify existing scenario records using an SQL UPDATE statement, and our foreign key constraints with ON UPDATE CASCADE ensure related records are automatically updated."

**Schema support:** `database/schema.sql` line 115-116 shows `ON UPDATE CASCADE` on foreign keys

---

## 🗑️ DELETE Operations

**Status:** ❌ NOT IMPLEMENTED in current codebase

**What exists:** The database schema supports DELETE through cascading deletes, but there's no API endpoint or frontend UI for deleting scenarios.

**Where it would be:**
- Would need a new route: `DELETE /scenario/:id`
- Would use SQL: `DELETE FROM SCENARIO WHERE scenario_id = ?`

**What to say in demo:** "DELETE operations aren't implemented in the UI, but the database schema supports cascading deletes. When a scenario is deleted, all related records in SCENARIO_METRO_RESULT are automatically deleted too, thanks to our foreign key constraint with ON DELETE CASCADE."

**Schema support:** 
- `database/schema.sql` line 116: `ON DELETE CASCADE` on SCENARIO foreign key
- `database/schema.sql` line 135: `ON DELETE CASCADE` on SCENARIO_METRO_RESULT foreign key

---

## 🎯 For Your Video Demo

### What You CAN Demonstrate:

1. **CREATE** ✅
   - Show clicking "RUN SCENARIO" button
   - Explain: "This triggers the INSERT statements in `lae-backend/index.js` lines 70-92 and 98-198"
   - Point to the code if you have it open, or explain what's happening

2. **READ** ✅
   - Show the map displaying data
   - Show clicking a county to see details
   - Explain: "The map data comes from the SELECT query in `lae-backend/index.js` lines 234-250"
   - Explain: "This READ operation joins multiple tables to get county names, state abbreviations, and affordability metrics"

### What You Should EXPLAIN (not demonstrate):

3. **UPDATE** ⚠️
   - Say: "UPDATE operations would modify existing scenarios. While not implemented in the UI, the database schema supports it with ON UPDATE CASCADE constraints."
   - Point to schema file if you have it open: `database/schema.sql` line 115-116

4. **DELETE** ⚠️
   - Say: "DELETE operations would remove scenarios. The database uses cascading deletes - when a scenario is deleted, all related results are automatically deleted too."
   - Point to schema file: `database/schema.sql` lines 116 and 135 showing `ON DELETE CASCADE`

---

## 📂 File Locations Summary

| Operation | File | Lines | Status |
|-----------|------|-------|--------|
| **CREATE Scenario** | `lae-backend/index.js` | 70-92 | ✅ Implemented |
| **CREATE Results** | `lae-backend/index.js` | 98-198 | ✅ Implemented |
| **CREATE User** | `lae-backend/index.js` | 57-63 | ✅ Implemented |
| **READ Results** | `lae-backend/index.js` | 234-250 | ✅ Implemented |
| **READ States** | `lae-backend/routes/states.js` | 6-7 | ✅ Implemented |
| **READ Metros** | `lae-backend/routes/metros.js` | 6-9 | ✅ Implemented |
| **UPDATE** | N/A | N/A | ❌ Not implemented |
| **DELETE** | N/A | N/A | ❌ Not implemented |

---

## 💡 Quick Demo Script Points

**When demonstrating CREATE:**
- "When I click RUN SCENARIO, the backend executes INSERT statements in `lae-backend/index.js` starting at line 70. First it creates a scenario record, then it creates over 3,000 result records for all counties."

**When demonstrating READ:**
- "The map displays data from a SELECT query in `lae-backend/index.js` at line 234. This query joins SCENARIO_METRO_RESULT with METRO and STATE tables to get all the information displayed on the map."

**When explaining UPDATE:**
- "UPDATE operations would use SQL UPDATE statements to modify scenario parameters. While not implemented in the UI, the database schema supports this through ON UPDATE CASCADE constraints."

**When explaining DELETE:**
- "DELETE operations would remove scenarios. The database schema includes ON DELETE CASCADE constraints, so deleting a scenario automatically removes all related results, maintaining referential integrity."

