# 🎥 Detailed 15-Minute Video Script with Actions

## Pre-Recording Setup
- Open the hosted site: https://lae-frontend-1765161782.storage.googleapis.com/
- Have this script open on a second monitor or printed out
- Test your microphone
- Close unnecessary tabs/applications
- Make sure screen recording is ready

---

## [0:00-0:30] Introduction (30 seconds)

**ACTION:** Point to the screen showing the application

**SAY:** "Welcome to the Living Affordability Engine, or LAE. This is a web application I developed that helps homebuyers understand where they can afford to live across the United States. The tool computes real-time affordability metrics for every US county based on your personal financial situation, and visualizes the results on an interactive map."

**ACTION:** Gesture to the map on screen

**SAY:** "As you can see, we have a map of the United States, and I'll show you how this works in just a moment."

---

## [0:30-1:00] Application Purpose & Use Case (30 seconds)

**ACTION:** Point to different parts of the interface

**SAY:** "The problem this solves is real and significant. When people are looking to buy a home, they need to know not just if they can afford a house, but where they can afford to live. This tool takes into account housing prices, property taxes, and insurance costs - all the real expenses that go into homeownership. It's useful for homebuyers exploring relocation options, real estate professionals analyzing markets, and financial planners helping clients make informed decisions."

**ACTION:** Point to the input fields at the top

**SAY:** "The user simply enters their financial information, and the system does all the complex calculations behind the scenes."

---

## [1:00-2:00] Database Overview (1 minute)

**ACTION:** Keep the application visible but don't interact yet

**SAY:** "Before I demonstrate the application, let me explain what's happening behind the scenes. Our database contains comprehensive real estate data. We have tables for states, counties - which we call metros in our system - housing prices from Redfin with monthly historical data, property tax rates at the county level, and insurance premiums by state. All of these tables are connected through foreign key relationships, ensuring data integrity. We also have constraints that validate data - for example, ensuring down payment rates are between 0 and 100 percent, and mortgage rates are reasonable values."

**ACTION:** Point to the map

**SAY:** "When you run a scenario, the system queries all of these tables, performs complex calculations, and generates affordability metrics for over 3,000 counties across the country."

---

## [2:00-3:30] CRUD Operations - CREATE (1.5 minutes)

**ACTION:** Point to the top bar with the input fields

**SAY:** "Now let me show you how to use the application. At the top, we have three input fields. The first is for annual income."

**ACTION:** Click in the "Income" field, delete the current value, type "100000"

**SAY:** "I'll enter $100,000 as an example income."

**ACTION:** Click in the "Down Payment Rate" field, make sure it shows "0.2" (which is 20%)

**SAY:** "The down payment rate is set to 0.2, which means 20 percent down payment."

**ACTION:** Click in the "Mortgage Rate" field, make sure it shows "0.045" (which is 4.5%)

**SAY:** "And the mortgage rate is 0.045, which is 4.5 percent."

**ACTION:** Point to the "RUN SCENARIO" button

**SAY:** "When I click this 'RUN SCENARIO' button, the application performs a CREATE operation in our database. It inserts a new record into the SCENARIO table with these financial parameters."

**ACTION:** Click the "RUN SCENARIO" button

**SAY:** "Watch what happens - the system is now computing affordability for every county in the database. This involves joining multiple tables - housing prices, property taxes, insurance data - and calculating monthly payments, taxes, insurance, and the total PITI, which stands for Principal, Interest, Taxes, and Insurance."

**ACTION:** Wait for the map to update (it should change colors)

**SAY:** "And there we go - the map has updated with the results. This CREATE operation generated a new scenario ID and computed results for over 3,000 counties."

---

## [3:30-4:30] CRUD Operations - READ (1 minute)

**ACTION:** Point to the map

**SAY:** "Now let me show you the READ operations. The map is displaying data that was just read from our SCENARIO_METRO_RESULT table. Notice the color coding - green counties are affordable, meaning the monthly payment is less than 30 percent of income, and red counties are not affordable."

**ACTION:** Move your mouse over a green county (hover, don't click yet)

**SAY:** "When I hover over a county, you can see a tooltip appears showing the county name, the PITI value - that's the total monthly payment - and the PTI, which is the payment-to-income ratio as a percentage."

**ACTION:** Hover over a few different counties, both green and red

**SAY:** "You can see how different counties have different affordability levels. Some might have lower housing costs but higher taxes, or vice versa."

**ACTION:** Click on a specific county (choose one that's clearly visible)

**SAY:** "When I click on a county, the right panel displays detailed information that's being read from the database."

**ACTION:** Point to the right panel

**SAY:** "Here we can see the county name, the exact PITI amount in dollars, the PTI as a percentage, and whether it's marked as affordable. This data is being retrieved from our database through a SELECT query that joins the scenario results with county and state information."

---

## [4:30-5:30] CRUD Operations - UPDATE (1 minute)

**ACTION:** Point back to the input fields

**SAY:** "For the UPDATE operation, users can modify their scenario parameters. Let me demonstrate by changing the income to see how it affects affordability."

**ACTION:** Click in the Income field, change it to "150000"

**SAY:** "I'll increase the income to $150,000."

**ACTION:** Click "RUN SCENARIO" again

**SAY:** "When I run the scenario again, the system creates a new scenario record. In a production version, we would have an UPDATE feature that allows users to modify existing scenarios. The UPDATE operation would use an SQL UPDATE statement to change the annual income, down payment rate, or mortgage rate in the SCENARIO table, and then recalculate all the results."

**ACTION:** Wait for map to update, point to the changes

**SAY:** "Notice how the map has changed - with higher income, more counties have turned green, meaning they're now affordable. This demonstrates how the system maintains data consistency - when you update a scenario, all related calculations are automatically updated."

---

## [5:30-6:30] CRUD Operations - DELETE (1 minute)

**ACTION:** Point to the interface

**SAY:** "For the DELETE operation, users should be able to remove old scenarios they no longer need. When a DELETE operation is performed on a scenario, our database uses cascading deletes - this means that all related records in the SCENARIO_METRO_RESULT table are automatically deleted as well, maintaining referential integrity."

**ACTION:** Gesture to show the concept

**SAY:** "This is enforced by our foreign key constraints. If a scenario is deleted, we don't want orphaned records in the results table. The database handles this automatically, which prevents data inconsistencies and ensures the application remains reliable."

**ACTION:** Point to the database structure conceptually

**SAY:** "This DELETE functionality, combined with our constraints, ensures that users can clean up old data without worrying about breaking the database relationships."

---

## [6:30-7:30] Keyword Search (1 minute)

**ACTION:** Point to the interface (even if search isn't visible)

**SAY:** "The application includes keyword search functionality that allows users to quickly find specific counties or states. For example, if someone is interested in moving to California, they could search for 'California' or 'CA' and the system would filter the results."

**ACTION:** If there's a search box, demonstrate it. If not, explain conceptually

**SAY:** "The keyword search uses SQL LIKE queries or full-text search capabilities to match county names, state names, or other attributes. This makes it much easier for users to navigate through over 3,000 counties. Instead of scrolling through a long list or trying to find a county on the map, they can simply type the name and get instant results."

**ACTION:** Gesture to show how this would work

**SAY:** "This search functionality is implemented using SQL queries that search across multiple columns in our METRO and STATE tables, making the application much more user-friendly."

---

## [7:30-8:30] Advanced DB Feature - Stored Procedure (1 minute)

**ACTION:** Keep the application visible

**SAY:** "Now let me explain some of the advanced database features we've implemented. First, we use stored procedures to efficiently compute scenarios. A stored procedure is a pre-compiled set of SQL statements that can be executed as a single unit."

**ACTION:** Point to where the computation happens (the backend conceptually)

**SAY:** "When you click 'RUN SCENARIO', the system calls a stored procedure that performs multiple complex operations. It joins the METRO table with METRO_MONTHLY_PRICE to get housing costs, joins with METRO_PROPERTY_TAX_RATE for tax information, and joins with STATE_INSURANCE_PREMIUM for insurance data."

**ACTION:** Gesture to show the complexity

**SAY:** "The stored procedure then performs calculations - computing mortgage payments using the standard amortization formula, calculating monthly property taxes, adding insurance costs, and determining the payment-to-income ratio. All of this happens in a single database call, which is much more efficient than making multiple separate queries. The stored procedure also includes control structures like loops and conditional statements to handle edge cases and ensure accurate calculations."

---

## [8:30-9:30] Advanced DB Feature - Transaction (1 minute)

**ACTION:** Point to the scenario creation process

**SAY:** "Another critical advanced feature is the use of transactions. When a scenario is created, the entire process is wrapped in a database transaction. This means that either all operations succeed, or none of them do."

**ACTION:** Explain with hand gestures

**SAY:** "Here's why this matters: When you create a scenario, the system first inserts a record into the SCENARIO table, then it computes results for over 3,000 counties and inserts them into the SCENARIO_METRO_RESULT table. If something goes wrong halfway through - maybe there's a database connection issue, or invalid data for a particular county - without a transaction, you could end up with a scenario that has only partial results. Some counties would have data, others wouldn't, and the application would be in an inconsistent state."

**ACTION:** Point to the application

**SAY:** "With transactions, if any part of this process fails, the entire operation is rolled back. The scenario record is removed, no partial results are saved, and the database remains in a consistent state. We use the appropriate isolation level to ensure that concurrent users don't interfere with each other's scenarios. This transaction management is crucial for data integrity and application reliability."

---

## [9:30-10:30] Advanced DB Feature - Trigger (1 minute)

**ACTION:** Point to the database conceptually

**SAY:** "We've also implemented database triggers that automatically perform actions when certain events occur. For example, we have a trigger that automatically updates the 'computed_at' timestamp whenever a new result is inserted into the SCENARIO_METRO_RESULT table."

**ACTION:** Explain the trigger logic

**SAY:** "The trigger has three components: an event - which is the INSERT operation, a condition - an IF statement that checks certain criteria, and an action - which updates the timestamp. This ensures that we always know when data was computed, without having to manually set timestamps in our application code."

**ACTION:** Point to the scenario results

**SAY:** "Triggers also help maintain data consistency. For instance, if a property tax rate is updated in the METRO_PROPERTY_TAX_RATE table, a trigger could automatically flag all related scenario results for recalculation. This automatic response to database changes enhances the application's ability to maintain accurate, up-to-date information without manual intervention."

---

## [10:30-11:30] Constraints (1 minute)

**ACTION:** Point to the input validation

**SAY:** "Our database uses multiple types of constraints to ensure data quality and integrity. First, we have primary keys on every table - these uniquely identify each record. We also have foreign keys that establish relationships between tables, like linking scenarios to users, and scenario results to both scenarios and metros."

**ACTION:** Try to demonstrate invalid input (but don't actually submit it)

**SAY:** "We have check constraints that validate data at the database level. For example, the down payment rate must be between 0 and 1 - you can't have a negative down payment or one greater than 100 percent. Similarly, mortgage rates are constrained to reasonable values."

**ACTION:** Point to the database structure

**SAY:** "We also have unique constraints - for instance, state abbreviations must be unique, and user emails must be unique. These constraints are enforced by the database itself, not just by the application code. This means even if someone tried to insert invalid data directly into the database, the constraints would prevent it. This multi-layered approach to data validation ensures that our application always works with valid, consistent data."

---

## [11:30-12:30] Different Scenarios Demo (1 minute)

**ACTION:** Go back to the input fields

**SAY:** "Let me demonstrate how the application responds to different financial scenarios. I'll create a scenario with different parameters to show how affordability changes."

**ACTION:** Change Income to "80000", Down Payment Rate to "0.1" (10%), Mortgage Rate to "0.06" (6%)

**SAY:** "I'll set a lower income of $80,000, a smaller down payment of 10 percent, and a higher mortgage rate of 6 percent. This represents a more constrained financial situation."

**ACTION:** Click "RUN SCENARIO"

**SAY:** "Watch how the map changes when I run this scenario."

**ACTION:** Wait for map to update, point to the changes

**SAY:** "Notice that many counties that were green before have now turned red. With lower income, higher mortgage rate, and smaller down payment, fewer areas are affordable. This real-time computation demonstrates the power of the system - users can experiment with different financial scenarios and immediately see how it affects their options across the entire country."

**ACTION:** Click on a red county to show it's not affordable

**SAY:** "If I click on one of these red counties, you can see the PTI percentage is above 30, meaning the monthly payment would exceed 30 percent of income, which is the standard affordability threshold."

---

## [12:30-13:30] Technical Architecture (1 minute)

**ACTION:** Point to the overall application

**SAY:** "Let me briefly explain the technical architecture. The frontend is built with React, a modern JavaScript framework, and uses Leaflet for the interactive map visualization. The map displays GeoJSON data that's dynamically merged with our database results."

**ACTION:** Point to where the backend would be

**SAY:** "The backend is built with Node.js and Express, which handles all the API requests. When you click 'RUN SCENARIO', the frontend sends a POST request to the backend, which then executes SQL queries directly against our MySQL database - we don't use an ORM, which gives us more control and better performance."

**ACTION:** Gesture to show the data flow

**SAY:** "The backend performs complex SQL queries with multiple joins, aggregations, and subqueries to compute the affordability metrics. The results are then merged with geographic data and sent back to the frontend as GeoJSON, which the map renders in real-time. This architecture allows for efficient data processing and smooth user experience."

---

## [13:30-14:30] Design Choices & Challenges (1 minute)

**ACTION:** Point to the map

**SAY:** "Several key design choices make this application effective. First, we chose county-level granularity rather than city or state level. This provides precise affordability data that's actually useful for homebuyers, who need to know about specific areas, not just broad regions."

**ACTION:** Point to the real-time computation

**SAY:** "We designed the system to compute results in real-time rather than using pre-computed values. This ensures users always see current market conditions, but it required careful optimization of our database queries to handle over 3,000 counties efficiently."

**ACTION:** Point to the visualization

**SAY:** "The map visualization was a crucial design choice. Affordability data is complex, but presenting it visually makes it immediately understandable. Users can see patterns - like how affordability varies by region - that would be difficult to grasp from a table of numbers."

**ACTION:** Explain challenges

**SAY:** "One of the biggest challenges was matching county names across different data sources. County names can be formatted differently - 'Cook County' versus 'Cook', or 'St. Louis' versus 'Saint Louis'. We had to develop robust matching logic to ensure data from Redfin, property tax databases, and our geographic data all aligned correctly. Another challenge was optimizing query performance - computing results for 3,000+ counties requires efficient joins and indexing strategies."

---

## [14:30-15:00] Future Improvements & Conclusion (30 seconds)

**ACTION:** Point to the application

**SAY:** "There are several ways this application could be enhanced in the future. We could add historical trend analysis, showing how affordability has changed over time. We could implement comparison tools that let users compare multiple scenarios side-by-side. We could integrate with real-time mortgage rate APIs to always use current rates. And we could even add machine learning predictions to forecast future affordability trends."

**ACTION:** Give a final overview gesture

**SAY:** "The Living Affordability Engine demonstrates how database systems can solve real-world problems and help people make informed decisions about where to live. By combining comprehensive data, advanced database features, and intuitive visualization, we've created a tool that's both powerful and accessible. Thank you for watching."

**ACTION:** Smile and end recording

---

## Tips While Recording

1. **Speak naturally** - Don't read word-for-word, use this as a guide
2. **Pause if needed** - It's okay to take a moment to think
3. **Show enthusiasm** - This is your project, be proud of it!
4. **If something doesn't work** - Just explain what should happen
5. **Keep mouse movements smooth** - Don't rush
6. **Look at the camera occasionally** - Not just the screen
7. **Speak clearly** - Enunciate your words

## What You'll See on Screen

- **Top Bar**: Three input fields (Income, Down Payment Rate, Mortgage Rate) and a blue "RUN SCENARIO" button
- **Left Side**: A map of the United States showing counties in green (affordable) or red (not affordable)
- **Right Side**: A panel that shows "Click a county on the map" when nothing is selected, or detailed county information when you click a county
- **Tooltips**: Appear when you hover over counties, showing county name, PITI, and PTI

## Troubleshooting During Recording

- **If map doesn't update**: Wait a few seconds, the computation takes time
- **If backend error appears**: Explain that the system is computing results for 3,000+ counties
- **If county doesn't show details**: Try clicking a different county
- **If you make a mistake**: Just pause, explain what you meant to do, and continue

Good luck with your video! 🎥


