import { pool } from "../db.js";

export async function computeScenarioForAllMetros(scenario_id) {
  const [[scenario]] = await pool.query(
    `SELECT * FROM SCENARIO WHERE scenario_id = ?`,
    [scenario_id]
  );

  const [metros] = await pool.query(`SELECT * FROM METRO`);

  for (const metro of metros) {
    const metro_id = metro.metro_id;

    const [[price]] = await pool.query(
      `
      SELECT *
      FROM METRO_MONTHLY_PRICE
      WHERE metro_id = ? AND period_begin = ?
      `,
      [metro_id, scenario.period_begin]
    );

    if (!price) continue;

    const [[tax]] = await pool.query(
      `
      SELECT *
      FROM METRO_PROPERTY_TAX_RATE
      WHERE metro_id = ?
      ORDER BY year DESC
      LIMIT 1
      `,
      [metro_id]
    );

    const [[insurance]] = await pool.query(
      `
      SELECT monthly_insurance_premium
      FROM STATE_INSURANCE_PREMIUM
      WHERE state_id = ?
      `,
      [metro.state_id]
    );

    // -------------------------------
    // Compute mortgage PI
    // -------------------------------
    const P = price.median_sale_price * (1 - scenario.down_payment_rate);
    const r = scenario.mortgage_rate / 12;
    const n = scenario.loan_term_months;

    const PI =
      P *
      ((r * Math.pow(1 + r, n)) / (Math.pow(1 + r, n) - 1));

    // Taxes
    const tax_monthly =
      (tax.effective_property_tax_rate * price.median_sale_price) / 12;

    // Insurance
    const ins_monthly = insurance.monthly_insurance_premium;

    const PITI = PI + tax_monthly + ins_monthly;
    const PTI = PITI / (scenario.annual_income / 12);

    const affordable_flag = PTI < 0.3;

    await pool.query(
      `
      INSERT INTO SCENARIO_METRO_RESULT
      (scenario_id, metro_id, period_begin, pi, tax_monthly, ins_monthly, piti, pti, affordable_flag)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
      [
        scenario_id,
        metro_id,
        scenario.period_begin,
        PI,
        tax_monthly,
        ins_monthly,
        PITI,
        PTI,
        affordable_flag
      ]
    );
  }
}
