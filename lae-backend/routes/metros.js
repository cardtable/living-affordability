import express from "express";
import { pool } from "../db.js";
const router = express.Router();

router.get("/:state_id", async (req, res) => {
  const [rows] = await pool.query(
    `SELECT * FROM METRO WHERE state_id = ? ORDER BY name ASC`,
    [req.params.state_id]
  );
  res.json(rows);
});

export default router;
