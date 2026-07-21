import React, { useEffect, useState, useRef } from "react";
import { MapContainer, TileLayer, GeoJSON } from "react-leaflet";
import "leaflet/dist/leaflet.css";
import "leaflet-defaulticon-compatibility";

function safeFixed(value, digits = 2) {
  const num = Number(value);
  return Number.isFinite(num) ? num.toFixed(digits) : "N/A";
}

export default function MapView({ scenario, onSelectCounty }) {
  const [geo, setGeo] = useState(null);

  // NEW: ref to GeoJSON layer
  const geoRef = useRef(null);

  // Fetch full merged GeoJSON directly from backend
  useEffect(() => {
    if (!scenario) return;

    console.log("Fetching GeoJSON for scenario", scenario);

    fetch(`http://localhost:3001/scenario/${scenario}/geojson`)
      .then((r) => r.json())
      .then((data) => {
        console.log("Received features for scenario", scenario, data.features.length);
        setGeo(data);
      });
  }, [scenario]);

  const style = (feature) => ({
    fillColor: feature.properties.affordable_flag ? "#3fbf3f" : "#e63946",
    fillOpacity: 0.55,
    color: "#1d3557",
    weight: 1,
  });

  const onEachFeature = (feature, layer) => {
    const p = feature.properties;

    const piti = safeFixed(p.piti, 0);
    const pti = p.pti != null ? safeFixed(Number(p.pti) * 100, 1) : "N/A";

    layer.bindTooltip(
      `
        <b>${p.NAMELSAD}</b><br/>
        PITI: ${piti !== "N/A" ? "$"+piti : "N/A"}<br/>
        PTI: ${pti !== "N/A" ? pti+"%" : "N/A"}
      `,
      { sticky: true }
    );

    layer.on("click", () => onSelectCounty(p));
  };

  // NEW: force GeoJSON layer to reload whenever `geo` changes
  useEffect(() => {
    if (!geoRef.current || !geo) return;

    const layer = geoRef.current;

    // Remove all old shapes
    layer.clearLayers();

    // Add new shapes
    layer.addData(geo);

  }, [geo]);

  return (
    <div style={{ height: "700px", width: "900px" }}>
      <MapContainer
        center={[37.8, -96]}
        zoom={4}
        zoomControl={true}
        scrollWheelZoom={false}
        doubleClickZoom={false}
        dragging={false}
        touchZoom={true}
        style={{ height: "100%", width: "100%" }}
      >
        <TileLayer url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" />

        {/* GeoJSON layer with ref */}
        <GeoJSON
          ref={geoRef}
          data={geo}
          style={style}
          onEachFeature={onEachFeature}
        />
      </MapContainer>
    </div>
  );
}
