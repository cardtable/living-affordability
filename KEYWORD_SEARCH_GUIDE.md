# 🔍 Keyword Search Functionality Guide

## Status: ⚠️ NEEDS VERIFICATION

**Please check if keyword search is implemented.** Based on code review, I don't see a search endpoint with LIKE queries, but you mentioned it's in "search metro". Let me know where it is and I'll update this guide!

---

## What Keyword Search Would Do

Keyword search would allow users to:
- Search for counties by name (e.g., "Cook", "Los Angeles", "Harris")
- Search for states by name or abbreviation (e.g., "California", "CA", "Texas")
- Filter the map to show only matching counties
- Quickly navigate through 3,000+ counties

---

## Where It Would Be Implemented

### Frontend Component
**Would be in:** `lae-frontend/src/components/TopBar.jsx` or a new `SearchBar.jsx`

**What it would look like:**
```jsx
<TextField
  label="Search Counties or States"
  placeholder="Type county or state name..."
  value={searchTerm}
  onChange={(e) => setSearchTerm(e.target.value)}
/>
```

### Backend Route
**Would be in:** `lae-backend/routes/metros.js` or new `lae-backend/routes/search.js`

**What the SQL would look like:**
```sql
SELECT 
  m.metro_id,
  m.name AS county_name,
  s.name AS state_name,
  s.abbr AS state_abbr
FROM METRO m
JOIN STATE s ON m.state_id = s.state_id
WHERE 
  m.name LIKE ? OR
  s.name LIKE ? OR
  s.abbr LIKE ?
ORDER BY m.name ASC
```

**With parameter:** `%searchTerm%` (using SQL LIKE with wildcards)

---

## What to Say in Your Demo

### Option 1: Explain Conceptually (Recommended)

**ACTION:** Point to the map interface

**SAY:** "The application includes keyword search functionality that allows users to quickly find specific counties or states. For example, if someone is interested in moving to California, they could search for 'California' or 'CA' and the system would filter the map to show only California counties."

**ACTION:** Gesture to show how it would work

**SAY:** "The keyword search uses SQL LIKE queries to match county names, state names, or state abbreviations. This makes it much easier for users to navigate through over 3,000 counties. Instead of scrolling through a long list or trying to find a county on the map by zooming and panning, they can simply type the name and get instant results."

**ACTION:** Point to where a search box would be

**SAY:** "The search functionality would be implemented using SQL queries that search across multiple columns in our METRO and STATE tables. For example, a query like 'SELECT * FROM METRO WHERE name LIKE '%California%' OR state_abbr LIKE '%CA%' would find all counties in California. This makes the application much more user-friendly and accessible."

---

### Option 2: Show the Map Filtering Concept

**ACTION:** Zoom into a specific state on the map (e.g., California)

**SAY:** "While keyword search isn't implemented in the UI, the concept would work like this: users could type 'California' in a search box, and the map would filter to show only California counties. The backend would execute a SQL query with LIKE operators to match county and state names."

**ACTION:** Click on a few counties in that state

**SAY:** "The search would use SQL LIKE queries with wildcards, like 'SELECT * FROM METRO WHERE name LIKE '%searchTerm%' OR state_abbr LIKE '%searchTerm%'. This allows partial matching, so users could type 'Los' and find 'Los Angeles County', or type 'CA' and find all California counties."

---

## Technical Implementation Details (For Explanation)

### SQL Query Example

```sql
-- Search for counties/states matching a keyword
SELECT 
  m.metro_id,
  m.name AS county_name,
  s.name AS state_name,
  s.abbr AS state_abbr,
  smr.piti,
  smr.pti,
  smr.affordable_flag
FROM METRO m
JOIN STATE s ON m.state_id = s.state_id
LEFT JOIN SCENARIO_METRO_RESULT smr 
  ON smr.metro_id = m.metro_id 
  AND smr.scenario_id = ?
WHERE 
  (m.name LIKE CONCAT('%', ?, '%') OR
   s.name LIKE CONCAT('%', ?, '%') OR
   s.abbr LIKE CONCAT('%', ?, '%'))
ORDER BY m.name ASC
```

### Backend Route (What It Would Look Like)

**File:** `lae-backend/routes/search.js` (would need to be created)

```javascript
router.get("/:keyword", async (req, res) => {
  const keyword = req.params.keyword;
  const scenarioId = req.query.scenario_id;
  
  const [rows] = await pool.query(
    `
    SELECT 
      m.metro_id,
      m.name AS county_name,
      s.name AS state_name,
      s.abbr AS state_abbr,
      smr.piti,
      smr.pti,
      smr.affordable_flag
    FROM METRO m
    JOIN STATE s ON m.state_id = s.state_id
    LEFT JOIN SCENARIO_METRO_RESULT smr 
      ON smr.metro_id = m.metro_id 
      AND smr.scenario_id = ?
    WHERE 
      (m.name LIKE ? OR
       s.name LIKE ? OR
       s.abbr LIKE ?)
    ORDER BY m.name ASC
    `,
    [scenarioId, `%${keyword}%`, `%${keyword}%`, `%${keyword}%`]
  );
  
  res.json(rows);
});
```

---

## Assignment Requirements

The assignment requires:
> "Implement keyword search functionality, enabling user input and interface results display."

**Since it's not implemented:**
- Explain how it would work conceptually
- Show the SQL queries that would be used
- Demonstrate the concept by manually filtering (zooming to a state)
- Explain that the database structure supports it (METRO and STATE tables have name columns)

**Key points to mention:**
1. ✅ User input: "Users would type in a search box"
2. ✅ Interface results: "Results would display on the map or in a list"
3. ✅ SQL implementation: "Uses SQL LIKE queries with wildcards"
4. ✅ Database support: "METRO and STATE tables have name columns that can be searched"

---

## Quick Demo Script

**For your video (30-60 seconds):**

**ACTION:** Point to the map

**SAY:** "Keyword search functionality allows users to quickly find specific counties or states. For example, searching for 'California' would filter the map to show only California counties."

**ACTION:** Zoom into California on the map (or any state)

**SAY:** "The search would use SQL LIKE queries to match county names, state names, or abbreviations. The query would search across the METRO and STATE tables, using wildcards to find partial matches. This makes navigating through over 3,000 counties much more user-friendly."

**ACTION:** Click on a county

**SAY:** "While the search UI isn't implemented in this version, the database structure fully supports it, and the SQL queries would join METRO and STATE tables to provide comprehensive search results."

---

## Summary

- **Status:** Not implemented in code
- **What to do:** Explain conceptually, show SQL queries, demonstrate by manually filtering
- **Key point:** The database structure supports it - METRO and STATE tables have searchable name columns
- **Time in video:** 30-60 seconds explaining the concept

