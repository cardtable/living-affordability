# team094

## Basic Information

|   Info      |        Description     |
| ----------- | ---------------------- |
| TeamID      |        Team-094        |
| TeamName    |         DrinkWater     |
| Captain     |       Tejaswi Tripathi |
| Captain     |  tejaswi7@illinois.edu  |
| Member1     |        Daniel Ryu       |
| Member1     |   dryu4@illinois.edu  |
| Member2     |  Siddhi Jhunjhunwala   |
| Member2     |  siddhij2@illinois.edu |
| Member3     | Damon Kim                       |
| Member3     |          dk45@illinois.edu              |

## Project Information

|   Info      |        Description     |
| ----------- | ---------------------- |
|  Title      |       Living Affordability Engine     |
| System URL  |      link_to_system    |
| Video Link  |      link_to_video     |

## Project Summary

The Living Affordability Engine (LAE) is a web app that helps users see where they can realistically afford to live as mortgage rates and income change. Users drag a mortgage-rate slider (e.g., 2%–10%), enter salary and down payment, and instantly see an interactive map and ranked list of U.S. metros color-coded by affordability. For each city, the app computes monthly housing cost using the mortgage payment formula plus estimated taxes and insurance, then compares that PITI to the user’s monthly income to flag places under a 30% threshold. Users can save “what-if” scenarios, compare them side-by-side (e.g., 5% vs 7% rates), and explore sensitivity to assumptions.

Under the hood, it’s a database-first project that showcases solid relational design and real queries. A normalized schema stores metros, monthly median home prices, mortgage rates, median incomes, state tax rates, and insurance estimates; SQL does the heavy lifting to compute PITI and affordability on demand. Materialized views or stored procedures can precompute “latest affordability” for fast map loads, and indexes keep the experience snappy. Data can be seeded from well-known public sources (e.g., metro prices, incomes, rates), with clear attribution.
