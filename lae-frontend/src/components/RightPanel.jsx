import React from "react";
import { Card, CardContent, Typography } from "@mui/material";

// Safe formatter
function safeFixed(value, digits = 2) {
  return typeof value === "number" && Number.isFinite(value)
    ? value.toFixed(digits)
    : "N/A";
}

export default function RightPanel({ county }) {
  if (!county) {
    return (
      <Card sx={{ width: 350, height: 400 }}>
        <CardContent>
          <Typography variant="h6">County Details</Typography>
          <Typography>Click a county on the map</Typography>
        </CardContent>
      </Card>
    );
  }

  const piti = safeFixed(county.piti, 0);
  const pti = safeFixed(county.pti * 100, 1);

  return (
    <Card sx={{ width: 350, height: 400 }}>
      <CardContent>
        <Typography variant="h6">{county.NAMELSAD}</Typography>

        <Typography sx={{ mt: 2 }}>
          <b>PITI:</b> {piti !== "N/A" ? `$${piti}` : "N/A"}
        </Typography>

        <Typography sx={{ mt: 1 }}>
          <b>PTI:</b> {pti !== "N/A" ? `${pti}%` : "N/A"}
        </Typography>

        <Typography sx={{ mt: 1 }}>
          <b>Affordable:</b>{" "}
          {county.affordable_flag === 1 ? "Yes" : "No"}
        </Typography>
      </CardContent>
    </Card>
  );
}
