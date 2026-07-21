import React, { useState } from "react";
import TopBar from "./components/TopBar";
import MapView from "./components/MapView";
import RightPanel from "./components/RightPanel";
import { Box } from "@mui/material";

export default function App() {
  const [scenario, setScenario] = useState(null);
  const [selectedCounty, setSelectedCounty] = useState(null);

  return (
    <Box>
      <TopBar onSelectScenario={setScenario} />

      <Box display="flex" gap={3}>
        <MapView
          scenario={scenario}             // 👈 This updates whenever TopBar runs a new scenario
          onSelectCounty={setSelectedCounty}
        />

        <RightPanel county={selectedCounty} />
      </Box>
    </Box>
  );
}
