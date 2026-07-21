// ======================
// LAE Backend (clean version)
// ======================

import express from "express";
import cors from "cors";
import fs from "fs";
import path from "path";
import mysql from "mysql2/promise";
import dotenv from "dotenv";

dotenv.config();

const app = express();
app.use(cors());
app.use(express.json());

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
});

// -----------------------------------------------------------------------------
// HEALTH CHECK
// -----------------------------------------------------------------------------
app.get("/", (req, res) => {
  res.send("LAE backend running.");
});

// -----------------------------------------------------------------------------
// POST /scenario  -> create scenario + compute results
// -----------------------------------------------------------------------------
app.post("/scenario", async (req, res) => {
  const {
    income,
    down_payment_rate,
    mortgage_rate,
    loan_term_months,
  } = req.body;

  const annual_income = income;

  try {
    const conn = await pool.getConnection();

    // Ensure demo user exists (AUTO_INCREMENT user_id)
    const [userRows] = await conn.query(
      `SELECT user_id FROM USER WHERE email = 'demo@example.com'`
    );

    let userId;
    if (userRows.length === 0) {
      const [insertUser] = await conn.query(
        `
        INSERT INTO USER (email, display_name)
        VALUES ('demo@example.com', 'Demo User')
        `
      );
      userId = insertUser.insertId;
      console.log("🟦 Created demo user:", userId);
    } else {
      userId = userRows[0].user_id;
    }

    // Insert new scenario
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
      [
        userId,
        annual_income,
        down_payment_rate,
        mortgage_rate,
        loan_term_months,
      ]
    );

    const scenarioId = scenarioResult.insertId;
    console.log("🟦 Created scenario:", scenarioId);

    // Compute results for EVERY county (METRO row)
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

        -- PI (monthly principal + interest)
        (
          (mmp.median_sale_price * (1 - ?)) *
          ((? / 12) * POWER(1 + (? / 12), ?)) /
          (POWER(1 + (? / 12), ?) - 1)
        ) AS pi,

        -- Property tax
        (mptr.effective_property_tax_rate * mmp.median_sale_price) / 12
          AS tax_monthly,

        -- Insurance
        sip.monthly_insurance_premium AS ins_monthly,

        -- PITI
        (
          (mmp.median_sale_price * (1 - ?)) *
          ((? / 12) * POWER(1 + (? / 12), ?)) /
          (POWER(1 + (? / 12), ?) - 1)
        )
        + (mptr.effective_property_tax_rate * mmp.median_sale_price / 12)
        + sip.monthly_insurance_premium
          AS piti,

        -- PTI
        (
          (
            (mmp.median_sale_price * (1 - ?)) *
            ((? / 12) * POWER(1 + (? / 12), ?)) /
            (POWER(1 + (? / 12), ?) - 1)
          )
          + (mptr.effective_property_tax_rate * mmp.median_sale_price / 12)
          + sip.monthly_insurance_premium
        ) / (? / 12)
          AS pti,

        -- Affordable flag
        (
          (
            (mmp.median_sale_price * (1 - ?)) *
            ((? / 12) * POWER(1 + (? / 12), ?)) /
            (POWER(1 + (? / 12), ?) - 1)
          )
          + (mptr.effective_property_tax_rate * mmp.median_sale_price / 12)
          + sip.monthly_insurance_premium
        ) / (? / 12) <= 0.30 AS affordable_flag

      FROM METRO m
      JOIN METRO_MONTHLY_PRICE mmp ON mmp.metro_id = m.metro_id
      JOIN METRO_PROPERTY_TAX_RATE mptr ON mptr.metro_id = m.metro_id
      JOIN STATE_INSURANCE_PREMIUM sip ON sip.state_id = m.state_id
      `,
      [
        scenarioId,

        // PI params
        down_payment_rate,
        mortgage_rate,
        mortgage_rate,
        loan_term_months,
        mortgage_rate,
        loan_term_months,

        // PITI params
        down_payment_rate,
        mortgage_rate,
        mortgage_rate,
        loan_term_months,
        mortgage_rate,
        loan_term_months,

        // PTI params
        down_payment_rate,
        mortgage_rate,
        mortgage_rate,
        loan_term_months,
        mortgage_rate,
        loan_term_months,
        annual_income,

        // Affordable params
        down_payment_rate,
        mortgage_rate,
        mortgage_rate,
        loan_term_months,
        mortgage_rate,
        loan_term_months,
        annual_income,
      ]
    );

    console.log(
      "🟩 Inserted SCENARIO_METRO_RESULT rows:",
      insertRes.affectedRows
    );

    conn.release();

    return res.json({ ok: true, scenario_id: scenarioId });
  } catch (err) {
    console.error("❌ Scenario SQL ERROR:", err);
    return res.status(500).json({ error: err.message });
  }
});

// -----------------------------------------------------------------------------
// GET /scenario/:id/geojson  -> merge DB results into county GeoJSON
// -----------------------------------------------------------------------------
app.get("/scenario/:id/geojson", async (req, res) => {
  const scenarioId = Number(req.params.id);

  if (!Number.isFinite(scenarioId)) {
    return res.status(400).json({ error: "Invalid scenario id" });
  }

  try {
    // 1) Load base county GeoJSON file
    const jsonPath = path.join(
      process.cwd(),
      "../lae-frontend/public/metros.geojson"
    );
    const geo = JSON.parse(fs.readFileSync(jsonPath, "utf8"));

    // 2) Load scenario results from DB
    const conn = await pool.getConnection();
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
    conn.release();

    console.log(
      `🟨 Scenario ${scenarioId} rows returned from DB:`,
      rows.length
    );

    // 3) Build lookup map: "Snohomish County|WA" -> metrics
    const resultMap = new Map();
    rows.forEach((r) => {
      const key = `${r.county_name.trim()}|${r.state_abbr}`;
      resultMap.set(key, r);
    });

    // 4) Merge into GeoJSON
    geo.features = geo.features.map((f) => {
      const countyName = String(f.properties.NAMELSAD).trim();
      const stateAbbr = f.properties.state_abbr;
      const key = `${countyName}|${stateAbbr}`;
      const match = resultMap.get(key);

      return {
        ...f,
        properties: {
          ...f.properties,
          ...(match
            ? {
                piti:
                  match.piti !== null && match.piti !== undefined
                    ? Number(match.piti)
                    : null,
                pti:
                  match.pti !== null && match.pti !== undefined
                    ? Number(match.pti)
                    : null,
                tax_monthly:
                  match.tax_monthly !== null &&
                  match.tax_monthly !== undefined
                    ? Number(match.tax_monthly)
                    : null,
                ins_monthly:
                  match.ins_monthly !== null &&
                  match.ins_monthly !== undefined
                    ? Number(match.ins_monthly)
                    : null,
                affordable_flag: match.affordable_flag,
              }
            : {}),
        },
      };
    });

    return res.json(geo);
  } catch (err) {
    console.error("❌ GeoJSON ERROR:", err);
    return res.status(500).json({ error: err.message });
  }
});

// -----------------------------------------------------------------------------
// START
// -----------------------------------------------------------------------------
app.listen(3001, () => {
  console.log("🚀 LAE backend running on port 3001");
});
