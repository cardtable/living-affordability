import express from "express";
import { pool } from "../db.js";

const router = express.Router();

router.get("/:state_id", async (req, res) => {
  const [rows] = await pool.query(
    `
    SELECT monthly_insurance_premium
    FROM STATE_INSURANCE_PREMIUM
    WHERE state_id = ?
    `,
    [req.params.state_id]
  );
  res.json(rows[0]);
});

export default router;
