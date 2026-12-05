import express from "express";
import cors from "cors";
import { pool } from "./config/db";

export const app = express();

app.use(cors());
app.use(express.json());

app.get("/health", async (_req, res) => {
  const { rows } = await pool.query("SELECT now() AS server_time");
  res.json({ status: "ok", dbTime: rows[0].server_time });
});