import geopandas as gpd
import pandas as pd
import zipfile
from pathlib import Path

# --------------------------------------------
# CONFIG
# --------------------------------------------
SHAPEFILE_ZIP = Path("database/shapes/tl_2023_us_county.zip")
COUNTY_CSV = Path("database/csv/COUNTY.csv")
STATE_CSV = Path("database/csv/STATE.csv")
OUTPUT_FILE = Path("metros.geojson")

# Mapping state FIPS → abbreviations
STATE_FIPS_TO_ABBR = {
    "01": "AL", "02": "AK", "04": "AZ", "05": "AR", "06": "CA",
    "08": "CO", "09": "CT", "10": "DE", "12": "FL", "13": "GA",
    "15": "HI", "16": "ID", "17": "IL", "18": "IN", "19": "IA",
    "20": "KS", "21": "KY", "22": "LA", "23": "ME", "24": "MD",
    "25": "MA", "26": "MI", "27": "MN", "28": "MS", "29": "MO",
    "30": "MT", "31": "NE", "32": "NV", "33": "NH", "34": "NJ",
    "35": "NM", "36": "NY", "37": "NC", "38": "ND", "39": "OH",
    "40": "OK", "41": "OR", "42": "PA", "44": "RI", "45": "SC",
    "46": "SD", "47": "TN", "48": "TX", "49": "UT", "50": "VT",
    "51": "VA", "53": "WA", "54": "WV", "55": "WI", "56": "WY"
}

# --------------------------------------------
# STEP 1: Load TIGER county shapes
# --------------------------------------------
with zipfile.ZipFile(SHAPEFILE_ZIP, "r") as zip_ref:
    zip_ref.extractall("database/shapes/unzipped")

shp_path = list(Path("database/shapes/unzipped").glob("*.shp"))[0]
gdf = gpd.read_file(shp_path)

gdf = gdf.rename(columns={
    "STATEFP": "state_fips",
    "NAME": "county_name"
})

# Convert to state_abbr
gdf["state_abbr"] = gdf["state_fips"].map(STATE_FIPS_TO_ABBR)

# Drop rows where state_abbr is missing (= ignore PR, VI, GU, MP, AS)
gdf = gdf[gdf["state_abbr"].notna()]

# Normalize county name
gdf["county_norm"] = gdf["county_name"].str.replace(" County", "", regex=False).str.strip()

# --------------------------------------------
# STEP 2: Load STATE.csv (truth source for allowed states)
# --------------------------------------------
state_df = pd.read_csv(STATE_CSV)   # columns: state_id, name, abbr
state_df = state_df.rename(columns={"abbr": "state_abbr"})

valid_states = set(state_df["state_abbr"])

# --------------------------------------------
# STEP 3: Load COUNTY.csv (your METRO table)
# --------------------------------------------

df = pd.read_csv(COUNTY_CSV)  # columns: county_id, county_name, region_type, region_id_source, state_abbr

# Normalize county
df["county_norm"] = df["county_name"].str.replace(" County", "", regex=False).str.strip()

# Filter OUT any counties whose state_abbr is not recognized
df = df[df["state_abbr"].isin(valid_states)]

# Map to state_id
df = df.merge(state_df[["state_id", "state_abbr"]], on="state_abbr", how="left")

# Safety check
if df["state_id"].isna().any():
    missing = df[df["state_id"].isna()]["state_abbr"].unique()
    raise ValueError(f"Unexpected error: some state_abbr not in STATE.csv: {missing}")

# --------------------------------------------
# STEP 4: Merge shapes ↔ COUNTY.csv
# --------------------------------------------
merged = gdf.merge(
    df,
    on=["state_abbr", "county_norm"],
    how="left"
)

# We *also* drop shapes whose state_abbr not in valid state list
merged = merged[merged["state_abbr"].isin(valid_states)]

missing = merged["county_id"].isna().sum()
print(f"Merged polygons: {len(merged)} | Missing county_id for {missing} counties.")

# --------------------------------------------
# STEP 5: Save output
# --------------------------------------------
merged.to_file(OUTPUT_FILE, driver="GeoJSON")
print("Saved:", OUTPUT_FILE)
