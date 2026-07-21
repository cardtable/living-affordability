import express from "express";
import { pool } from "../db.js";
import { computeScenarioForAllMetros } from "../services/computeScenario.js";

const router = express.Router();

router.post("/", async (req, res) => {
  const {
    user_id,
    annual_income,
    down_payment_rate,
    mortgage_rate,
    loan_term_months,
    period_begin
  } = req.body;

  const [result] = await pool.query(
    `
    INSERT INTO SCENARIO (user_id, annual_income, down_payment_rate, mortgage_rate, loan_term_months, period_begin)
    VALUES (?, ?, ?, ?, ?, ?)
    `,
    [
      user_id,
      annual_income,
      down_payment_rate,
      mortgage_rate,
      loan_term_months,
      period_begin
    ]
  );

  const scenario_id = result.insertId;

  await computeScenarioForAllMetros(scenario_id);

  res.json({ scenario_id });
});

export default router;
