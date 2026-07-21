import express from "express";
import { pool } from "../db.js";

const router = express.Router();

router.get("/:metro_id", async (req, res) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM METRO_MONTHLY_PRICE
    WHERE metro_id = ?
    ORDER BY period_begin ASC
    `,
    [req.params.metro_id]
  );
  res.json(rows);
});

export default router;
