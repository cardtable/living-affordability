import express from "express";
import { pool } from "../db.js";
const router = express.Router();

router.get("/:scenario_id", async (req, res) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM SCENARIO_METRO_RESULT
    WHERE scenario_id = ?
    ORDER BY metro_id ASC
    `,
    [req.params.scenario_id]
  );
  res.json(rows);
});

export default router;
