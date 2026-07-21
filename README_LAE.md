# 🏡 Living Affordability Engine (LAE)

The **Living Affordability Engine** computes real-time affordability metrics (PITI, PTI, tax, insurance, and affordability flags) for **every U.S. county**, based on user-defined financial scenarios — and visualizes the results on an interactive nationwide map.

This document assumes you have the **same folder structure** as this project:

```
DrinkWater/
│
├── lae-backend/
│   ├── index.js
│   ├── .env
│   └── ...
│
├── lae-frontend/
│   ├── public/
│   │   ├── metros_simplified.geojson
│   ├── src/
│   └── ...
│
└── database/
    ├── schema.sql
    ├── load_data.sql
    └── csv/
        ├── STATE.csv
        ├── INSURANCE_RANGE.csv
        ├── COUNTY.csv
        ├── COUNTY_MONTHLY_PRICE.csv
        ├── PROPERTY_TAX_RATES_COUNTY_ID.csv
        ├── Cleaned_Average_Premiums_By_State.csv
        └── ...
```

---

# 🚀 Quick Start Guide

## 1. Install Dependencies

### Backend
```bash
cd lae-backend
npm install
```

### Frontend
```bash
cd lae-frontend
npm install
```

### MySQL
Make sure MySQL 8+ is installed and running locally.

---

# 🗄️ 2. Set Up the Database

Open the MySQL CLI:

```bash
mysql -u root -p
```

Run the full schema + data load:

```sql
SOURCE database/schema.sql;
SOURCE database/load_data.sql;
```

This will:

- Create the `lae` database  
- Define all tables  
- Load all CSVs  
- Normalize county data  
- Load Redfin monthly price history  
- Load insurance/tax/state metadata  

---

# 🔧 3. Configure Backend Environment Variables

Create this file:

```
lae-backend/.env
```

Add:

```
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=YOUR_PASSWORD
DB_NAME=lae
```

---

# ▶️ 4. Start the Backend API

```bash
cd lae-backend
node index.js
```

Expected output:

```
🚀 LAE backend running on port 3001
🟦 Created scenario: <id>
🟩 Inserted SCENARIO_METRO_RESULT rows: 3061
🟨 Scenario <id> rows returned from DB: 3061
```

---

# 🖥️ 5. Start the Frontend (React + Vite)

```bash
cd lae-frontend
npm run dev
```

Access the app at:

```
http://localhost:5173/
```

---

# 🗺️ How the App Works

1. **User inputs their financial scenario**  
   - Income  
   - Down payment rate  
   - Mortgage rate  

2. **Backend creates a new scenario:**
   - Inserts into `SCENARIO`  
   - Computes PI, taxes, insurance, PITI, PTI  
   - Inserts ~3,000 rows into `SCENARIO_METRO_RESULT`  

3. **Frontend requests merged GeoJSON:**

```
GET /scenario/:id/geojson
```

4. The map updates instantly **without refreshing** thanks to a dynamic GeoJSON-layer refresh.

---

# 📁 Key Files

### Backend (Node.js)
| File | Description |
|------|-------------|
| `index.js` | Full API implementation |
| `.env` | DB connection settings |
| `schema.sql` | Table definitions |
| `load_data.sql` | CSV imports |

### Frontend (React)
| File | Description |
|------|-------------|
| `MapView.jsx` | Leaflet map + scenario-based merging |
| `TopBar.jsx` | Scenario inputs |
| `RightPanel.jsx` | County-level detail panel |
| `public/metros_simplified.geojson` | Pre-simplified nationwide county boundaries |

---

# 🧪 Testing the API

### Create a scenario:

```
POST http://localhost:3001/scenario
{
  "income": 100000,
  "down_payment_rate": 0.20,
  "mortgage_rate": 0.045,
  "loan_term_months": 360
}
```

### Get merged GeoJSON:

```
GET http://localhost:3001/scenario/1/geojson
```

---

# ✔️ Expected Behavior

- Every scenario generates a **new scenario_id**
- Map updates **immediately** with fresh colors  
- No need to refresh the page  
- All counties display:  
  - PITI  
  - PTI  
  - Insurance  
  - Property tax  
  - Affordability flag  

---

# 🙌 Notes

- The map layer refresh fix ensures every scenario re-renders cleanly.
- The simplified GeoJSON greatly improves performance.
- The county matching is robust using:  
  ```
  NAMELSAD + state_abbr
  ```

---

# 📣 Need more?

I can generate:
- A **class deliverable README**  
- A **system architecture diagram**  
- A **deployment guide** (Vercel + Railway/Render)  
- A **résumé entry** for this project  

Just ask!
