import express from "express";
import { pool } from "../db.js";
const router = express.Router();

router.get("/:metro_id", async (req, res) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM METRO_PROPERTY_TAX_RATE
    WHERE metro_id = ?
    ORDER BY year DESC
    LIMIT 1
    `,
    [req.params.metro_id]
  );
  res.json(rows[0]);
});

export default router;
