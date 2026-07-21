import React from "react";
import { Box, Typography, TextField, MenuItem } from "@mui/material";

export default function PresetPanel() {
  return (
    <Box sx={{ mb: 4 }}>
      <Typography variant="h6" sx={{ mb: 1 }}>
        Presets
      </Typography>
      <TextField select label="Select County" size="small" fullWidth sx={{ mb: 2 }}>
        <MenuItem value="LA County">LA County</MenuItem>
        <MenuItem value="Cook County">Cook County</MenuItem>
      </TextField>
    </Box>
  );
}
