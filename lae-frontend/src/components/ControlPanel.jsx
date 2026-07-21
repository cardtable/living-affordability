import React, { useState } from "react";
import { Box, TextField, Slider, Button, Typography } from "@mui/material";

export default function ControlPanel() {
  const [income, setIncome] = useState(75000);
  const [downPayment, setDownPayment] = useState(20);
  const [mortgageRate, setMortgageRate] = useState(5);

  return (
    <Box sx={{ display: "flex", alignItems: "center", gap: 2 }}>
      <TextField
        label="Income ($)"
        type="number"
        size="small"
        value={income}
        onChange={(e) => setIncome(e.target.value)}
      />
      <TextField
        label="Down Payment (%)"
        type="number"
        size="small"
        value={downPayment}
        onChange={(e) => setDownPayment(e.target.value)}
      />
      <Box sx={{ width: 200 }}>
        <Typography variant="body2" sx={{ mb: 1 }}>
          Mortgage Rate: {mortgageRate.toFixed(1)}%
        </Typography>
        <Slider
          min={2}
          max={10}
          step={0.1}
          value={mortgageRate}
          onChange={(_, v) => setMortgageRate(v)}
        />
      </Box>
      <Button variant="outlined" color="primary">
        Save Preset
      </Button>
      <Button variant="contained" color="secondary">
        Select Preset ▼
      </Button>
    </Box>
  );
}
