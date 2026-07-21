import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import { pool } from "./db.js";

// ROUTES
import stateRoutes from "./routes/states.js";
import metroRoutes from "./routes/metros.js";
import priceRoutes from "./routes/price.js";
import taxRoutes from "./routes/tax.js";
import insuranceRoutes from "./routes/insurance.js";
import scenarioRoutes from "./routes/scenario.js";
import scenarioResultRoutes from "./routes/scenarioResult.js";

dotenv.config();

const app = express();
app.use(cors());
app.use(express.json());

// REGISTER ROUTES
app.use("/states", stateRoutes);
app.use("/metros", metroRoutes);
app.use("/price", priceRoutes);
app.use("/tax", taxRoutes);
app.use("/insurance", insuranceRoutes);
app.use("/scenario", scenarioRoutes);
app.use("/scenarioResult", scenarioResultRoutes);

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => console.log(`Backend running on port ${PORT}`));
