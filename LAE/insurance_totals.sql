USE lae;
SET GLOBAL local_infile = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- =====================================================
-- 1️⃣ Drop and recreate staging table
-- =====================================================
DROP TABLE IF EXISTS tmp_avg_premiums;

CREATE TABLE tmp_avg_premiums (
  STATE_NAME VARCHAR(100),
  HOMEOWNERS_PREMIUM DECIMAL(12,2),
  RENTERS_PREMIUM DECIMAL(12,2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 2️⃣ Load CSV (update path to your project folder)
-- =====================================================
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/LAE/Cleaned_Average_Premiums_By_State.csv'
INTO TABLE tmp_avg_premiums
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@STATE, @HOME, @RENT)
SET
  STATE_NAME = TRIM(@STATE),
  HOMEOWNERS_PREMIUM = NULLIF(@HOME, ''),
  RENTERS_PREMIUM = NULLIF(@RENT, '');

-- =====================================================
-- 3️⃣ Ensure all states exist in STATE table
-- =====================================================
INSERT IGNORE INTO STATE (state_id, name, abbr)
SELECT 
  ROW_NUMBER() OVER () + COALESCE((SELECT MAX(state_id) FROM STATE), 0),
  TRIM(STATE_NAME),
  LEFT(TRIM(STATE_NAME), 2)
FROM tmp_avg_premiums
GROUP BY STATE_NAME;

-- =====================================================
-- 4️⃣ Insert homeowners premiums (duplicate-safe)
-- =====================================================
INSERT INTO STATE_INSURANCE_TOTALS (state_id, range_id, year, total_premium)
SELECT 
    s.state_id,
    r.range_id,
    2022 AS year,
    ROUND(AVG(t.HOMEOWNERS_PREMIUM), 2) AS avg_premium
FROM tmp_avg_premiums t
JOIN STATE s ON s.name = t.STATE_NAME
JOIN INSURANCE_RANGE r 
  ON t.HOMEOWNERS_PREMIUM BETWEEN r.min_val AND r.max_val
WHERE t.HOMEOWNERS_PREMIUM IS NOT NULL
GROUP BY s.state_id, r.range_id;

-- =====================================================
-- 5️⃣ Verify inserts
-- =====================================================
SELECT COUNT(*) AS homeowners_rows_inserted FROM STATE_INSURANCE_TOTALS;

SELECT s.name AS state_name, i.label AS premium_range, t.total_premium
FROM STATE_INSURANCE_TOTALS t
JOIN STATE s ON s.state_id = t.state_id
JOIN INSURANCE_RANGE i ON i.range_id = t.range_id
ORDER BY t.total_premium DESC
LIMIT 15;

-- =====================================================
-- 6️⃣ Cleanup
-- =====================================================
DROP TABLE tmp_avg_premiums;
