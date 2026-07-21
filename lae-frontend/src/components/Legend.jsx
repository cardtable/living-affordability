import React from "react";
import { Box, Typography } from "@mui/material";

export default function Legend() {
  return (
    <Box sx={{ p: 2, border: "1px solid #ddd", borderRadius: 2, mt: 3 }}>
      <Typography variant="subtitle1">Legend</Typography>

      <Box sx={{ display: "flex", alignItems: "center", mt: 1 }}>
        <div
          style={{
            width: 20,
            height: 20,
            background: "#3fbf3f",
            marginRight: 8,
          }}
        />
        Affordable (PTI ≤ 30%)
      </Box>

      <Box sx={{ display: "flex", alignItems: "center", mt: 1 }}>
        <div
          style={{
            width: 20,
            height: 20,
            background: "#e63946",
            marginRight: 8,
          }}
        />
        Not Affordable
      </Box>
    </Box>
  );
}
