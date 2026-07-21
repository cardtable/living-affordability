import express from "express";
import cors from "cors";
import mysql from "mysql2/promise";

const app = express();
app.use(cors());
app.use(express.json());

const pool = mysql.createPool({
  host: "localhost",
  user: "root",
  password: "pineapple123",
  database: "lae",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});


// === Example routes ===

// 1️⃣ Combined cost index by state
app.get("/api/combined-cost", async (req, res) => {
  const [rows] = await pool.query(`
    SELECT s.name AS state_name,
           ROUND(AVG(i.total_premium),2) AS avg_ins_premium,
           ROUND(AVG(p.effective_property_tax_rate)*100,2) AS avg_tax_percent,
           ROUND(AVG(i.total_premium)+(AVG(p.effective_property_tax_rate)*1000),2)
              AS combined_cost_index
    FROM STATE s
    JOIN STATE_INSURANCE_TOTALS i ON i.state_id = s.state_id
    JOIN STATE_PROPERTY_TAX_RATE p ON p.state_id = s.state_id
    GROUP BY s.name
    ORDER BY combined_cost_index DESC
    LIMIT 15;
  `);
  res.json(rows);
});

// 2️⃣ Affordable metros per user
app.get("/api/affordable", async (req, res) => {
  const [rows] = await pool.query(`
    SELECT u.display_name,
           sc.scenario_id,
           m.name AS metro_name,
           ROUND(AVG(r.piti),2) AS avg_piti,
           ROUND(AVG(r.pti)*100,2) AS pti_percent
    FROM SCENARIO sc
    JOIN USER u ON sc.user_id = u.user_id
    JOIN SCENARIO_METRO_RESULT r ON sc.scenario_id = r.scenario_id
    JOIN METRO m ON r.metro_id = m.metro_id
    GROUP BY u.display_name, sc.scenario_id, m.name
    HAVING AVG(r.pti) < 0.3
    ORDER BY pti_percent ASC
    LIMIT 15;
  `);
  res.json(rows);
});

app.post("/api/scenario", async (req, res) => {
  const { user_id, annual_income, down_payment_rate, mortgage_rate, loan_term_months, period_begin } = req.body;
  try {
    const [result] = await pool.query(
      `INSERT INTO SCENARIO (user_id, annual_income, down_payment_rate, mortgage_rate, loan_term_months, period_begin)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [user_id, annual_income, down_payment_rate, mortgage_rate, loan_term_months, period_begin]
    );
    res.status(201).json({ scenario_id: result.insertId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to create scenario" });
  }
});

// New: GET /api/scenarios/:user_id  → List presets for a user
app.get("/api/scenarios/:user_id", async (req, res) => {
  const { user_id } = req.params;
  try {
    const [rows] = await pool.query(
      `SELECT scenario_id, annual_income, down_payment_rate, mortgage_rate, loan_term_months, period_begin
       FROM SCENARIO
       WHERE user_id = ?
       ORDER BY created_at DESC`,
      [user_id]
    );
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to fetch scenarios" });
  }
});

// 3️⃣ Health check
app.get("/", (req, res) => res.send("LAE API running ✅"));

app.listen(5000, () => console.log("Server running on http://localhost:5000"));
