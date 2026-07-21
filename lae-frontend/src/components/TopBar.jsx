import React, { useState } from "react";
import { Box, Button, TextField } from "@mui/material";

export default function TopBar({ onSelectScenario }) {
  const [income, setIncome] = useState(100000);
  const [dpRate, setDpRate] = useState(0.2);
  const [mortgageRate, setMortgageRate] = useState(0.045);

  const handleRunScenario = async () => {
    try {
      const payload = {
        income: Number(income),
        down_payment_rate: Number(dpRate),
        mortgage_rate: Number(mortgageRate),
        loan_term_months: 360
      };

      console.log("Running scenario with payload:", payload);

      const res = await fetch("http://localhost:3001/scenario", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });

      const data = await res.json();
      console.log("Scenario result:", data);

      if (!res.ok) {
        alert("Backend error — scenario could not be computed.");
        console.error("Backend ERROR:", data);
        return;
      }

      if (!data.scenario_id) {
        console.error("Backend returned no scenario_id!", data);
        return;
      }

      // Notify App.jsx to re-render the map
      if (typeof onSelectScenario === "function") {
        console.log("Updating scenario to:", data.scenario_id);
        onSelectScenario(data.scenario_id);
      } else {
        console.warn("onSelectScenario is not a function:", onSelectScenario);
      }

    } catch (err) {
      alert("Could not reach backend.");
      console.error("Scenario request ERROR:", err);
    }
  };

  return (
    <Box display="flex" alignItems="center" gap={3} p={2}>
      <TextField
        label="Income"
        type="number"
        value={income}
        onChange={(e) => setIncome(e.target.value)}
      />

      <TextField
        label="Down Payment Rate"
        type="number"
        value={dpRate}
        onChange={(e) => setDpRate(e.target.value)}
      />

      <TextField
        label="Mortgage Rate"
        type="number"
        value={mortgageRate}
        onChange={(e) => setMortgageRate(e.target.value)}
      />

      <Button
        variant="contained"
        color="primary"
        sx={{ height: "56px" }}
        onClick={handleRunScenario}
      >
        RUN SCENARIO
      </Button>
    </Box>
  );
}
