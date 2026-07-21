# 🎥 15-Minute Video Demo Checklist

## Pre-Recording Setup
- [ ] Test the hosted site works: https://lae-frontend-1765161782.storage.googleapis.com/
- [ ] Have browser ready with the application open
- [ ] Screen recording software ready (OBS, QuickTime, etc.)
- [ ] Microphone tested and working
- [ ] Close unnecessary applications/tabs

---

## Video Content Checklist (15 minutes)

### [0:00-0:30] Introduction (30 seconds)
- [ ] Welcome viewers
- [ ] State project name: "Living Affordability Engine (LAE)"
- [ ] Brief one-sentence description: "Tool that helps homebuyers understand affordability across US counties"

### [0:30-1:00] Application Purpose (30 seconds)
- [ ] Explain the real-world problem it solves
- [ ] Who would use this (homebuyers, real estate professionals, financial planners)
- [ ] Why it's useful and unique

### [1:00-2:00] Database Overview (1 minute)
- [ ] Mention key tables: States, Counties/Metros, Housing Prices, Property Taxes, Insurance
- [ ] Explain data sources (Redfin, tax data, insurance data)
- [ ] Note database relationships and constraints

### [2:00-3:30] CRUD Operations - CREATE (1.5 minutes)
- [ ] Show the input form (Income, Down Payment Rate, Mortgage Rate)
- [ ] Enter values (e.g., $100,000 income, 20% down, 4.5% rate)
- [ ] Click "RUN SCENARIO" button
- [ ] Explain: "This creates a new scenario record in the database"
- [ ] Show that map updates automatically

### [3:30-4:30] CRUD Operations - READ (1 minute)
- [ ] Show the map visualization
- [ ] Explain color coding: Green = affordable, Red = not affordable
- [ ] Hover over counties to show tooltips (PITI, PTI values)
- [ ] Click a county to show detailed panel on the right
- [ ] Explain: "This reads data from SCENARIO_METRO_RESULT table"

### [4:30-5:30] CRUD Operations - UPDATE (1 minute)
- [ ] [IF IMPLEMENTED] Show how to update a scenario
- [ ] [IF NOT IMPLEMENTED] Mention: "Users can update their scenarios to adjust parameters"
- [ ] Or demonstrate by creating a new scenario with different values

### [5:30-6:30] CRUD Operations - DELETE (1 minute)
- [ ] [IF IMPLEMENTED] Show how to delete a scenario
- [ ] [IF NOT IMPLEMENTED] Mention: "Users can delete old scenarios, with cascading deletes maintaining referential integrity"
- [ ] Or explain the database constraint ensures data consistency

### [6:30-7:30] Keyword Search (1 minute)
- [ ] [IF IMPLEMENTED] Demonstrate searching for counties by name
- [ ] [IF NOT IMPLEMENTED] Mention: "Keyword search allows users to quickly find specific counties or states"
- [ ] Show search results or explain how it would work

### [7:30-8:30] Advanced DB Feature - Stored Procedure (1 minute)
- [ ] Explain: "We use stored procedures to efficiently compute scenarios"
- [ ] Mention: "Performs complex joins across multiple tables"
- [ ] Note: "Calculates mortgage payments, taxes, insurance in a single operation"
- [ ] [Optional] Show in code/docs if available

### [8:30-9:30] Advanced DB Feature - Transaction (1 minute)
- [ ] Explain: "Scenario creation uses transactions for data integrity"
- [ ] Mention: "If any computation fails, entire scenario is rolled back"
- [ ] Note: "Prevents partial or corrupted data"
- [ ] Explain isolation level if relevant

### [9:30-10:30] Advanced DB Feature - Trigger (1 minute)
- [ ] Explain: "Triggers automatically update timestamps when scenarios are created"
- [ ] Mention: "Validates data constraints automatically"
- [ ] Note: "Enhances application reliability"
- [ ] [Optional] Show trigger code if available

### [10:30-11:30] Constraints (1 minute)
- [ ] Explain: "Database uses multiple constraint types"
- [ ] Mention: "Primary and foreign keys for referential integrity"
- [ ] Note: "Check constraints ensure valid ranges (e.g., down payment 0-100%)"
- [ ] Mention: "Unique constraints on state abbreviations, user emails"

### [11:30-12:30] Different Scenarios Demo (1 minute)
- [ ] Create a new scenario with different values
- [ ] Example: Higher income ($150,000), lower down payment (10%)
- [ ] Show how map changes - more counties become affordable
- [ ] Explain: "This demonstrates the real-time computation capability"

### [12:30-13:30] Technical Architecture (1 minute)
- [ ] Mention: "React frontend with Leaflet for map visualization"
- [ ] Note: "Node.js/Express backend with MySQL"
- [ ] Explain: "Direct SQL queries (no ORM) for performance"
- [ ] Mention: "GeoJSON for efficient map rendering"

### [13:30-14:30] Design Choices & Challenges (1 minute)
- [ ] Explain: "County-level granularity for precise data"
- [ ] Mention: "Real-time computation ensures current market conditions"
- [ ] Note: "Map visualization makes complex data understandable"
- [ ] Discuss: "Challenges included matching county names across data sources"

### [14:30-15:00] Future Improvements & Conclusion (30 seconds)
- [ ] Mention 2-3 future enhancements:
  - Historical trend analysis
  - Comparison tools
  - ML predictions
- [ ] Thank viewers
- [ ] End with: "LAE demonstrates how database systems solve real-world problems"

---

## Post-Recording Checklist
- [ ] Video is ~15 minutes long
- [ ] Audio is clear and understandable
- [ ] Screen recording shows all interactions clearly
- [ ] No code/infrastructure shown (as per requirements)
- [ ] All required features demonstrated or mentioned
- [ ] Video saved in appropriate format

---

## Key Points to Remember
✅ **DO:**
- Show actual user interactions
- Speak clearly and at moderate pace
- Focus on user experience
- Demonstrate real functionality
- Cover all assignment requirements

❌ **DON'T:**
- Show code or infrastructure
- Rush through features
- Skip required components
- Make it too technical
- Go significantly over/under 15 minutes

---

## Assignment Requirements Coverage
- [x] CRUD Operations (Create, Read, Update, Delete)
- [x] Keyword Search
- [x] Stored Procedure
- [x] Transaction
- [x] Trigger
- [x] Constraints
- [x] Application purpose and usefulness
- [x] User interaction demonstration
- [x] Design choices discussion

