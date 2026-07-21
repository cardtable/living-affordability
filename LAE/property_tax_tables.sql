USE lae;
SET GLOBAL local_infile = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- =====================================================
-- 1️⃣ Drop and recreate the final STATE_PROPERTY_TAX_RATE table
-- =====================================================
DROP TABLE IF EXISTS STATE_PROPERTY_TAX_RATE;

CREATE TABLE STATE_PROPERTY_TAX_RATE (
  state_id INT NOT NULL,
  year INT NOT NULL,
  effective_property_tax_rate DECIMAL(10,6) NOT NULL,
  PRIMARY KEY (state_id, year),
  CONSTRAINT fk_sptr_state FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_sptr_rate CHECK (effective_property_tax_rate >= 0 AND effective_property_tax_rate <= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 2️⃣ Create temporary staging table
-- =====================================================
DROP TABLE IF EXISTS tmp_property_tax_raw;

CREATE TABLE tmp_property_tax_raw (
  STATE_NAME VARCHAR(100),
  COUNTY_NAME VARCHAR(150),
  MEDIAN_HOUSING_VALUE DECIMAL(14,2),
  MEDIAN_PROPERTY_TAXES_PAID DECIMAL(14,2),
  EFFECTIVE_PROPERTY_TAX_RATE DECIMAL(10,6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 3️⃣ Load CSV file (⚠️ update file path below)
-- =====================================================
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/LAE/property_taxes_county_cleaned.csv'
INTO TABLE tmp_property_tax_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@STATE, @COUNTY, @VALUE, @TAXES, @RATE)
SET
  STATE_NAME = TRIM(@STATE),
  COUNTY_NAME = TRIM(@COUNTY),
  MEDIAN_HOUSING_VALUE = NULLIF(@VALUE, ''),
  MEDIAN_PROPERTY_TAXES_PAID = NULLIF(@TAXES, ''),
  EFFECTIVE_PROPERTY_TAX_RATE = NULLIF(@RATE, '');

-- =====================================================
-- 4️⃣ Ensure all states exist in STATE table
-- =====================================================
INSERT IGNORE INTO STATE (state_id, name, abbr)
SELECT 
  ROW_NUMBER() OVER () + COALESCE((SELECT MAX(state_id) FROM STATE), 0),
  TRIM(STATE_NAME),
  LEFT(TRIM(STATE_NAME), 2)
FROM tmp_property_tax_raw
GROUP BY STATE_NAME;

-- =====================================================
-- 5️⃣ Aggregate county-level rates → state-level averages
-- =====================================================
INSERT INTO STATE_PROPERTY_TAX_RATE (state_id, year, effective_property_tax_rate)
SELECT 
    s.state_id,
    2025 AS year,
    ROUND(AVG(t.EFFECTIVE_PROPERTY_TAX_RATE), 6) AS avg_state_tax_rate
FROM tmp_property_tax_raw t
JOIN STATE s ON s.name = t.STATE_NAME
WHERE t.EFFECTIVE_PROPERTY_TAX_RATE IS NOT NULL
  AND t.EFFECTIVE_PROPERTY_TAX_RATE BETWEEN 0 AND 1
GROUP BY s.state_id;

-- =====================================================
-- 6️⃣ Validation checks
-- =====================================================
-- Check number of rows inserted and basic stats
SELECT COUNT(*) AS states_inserted,
       MIN(effective_property_tax_rate) AS min_rate,
       MAX(effective_property_tax_rate) AS max_rate
FROM STATE_PROPERTY_TAX_RATE;

-- Preview top 15 states by property tax rate
SELECT s.name AS state_name, p.effective_property_tax_rate
FROM STATE_PROPERTY_TAX_RATE p
JOIN STATE s ON s.state_id = p.state_id
ORDER BY p.effective_property_tax_rate DESC
LIMIT 15;

-- =====================================================
-- 7️⃣ Cleanup
-- =====================================================
DROP TABLE tmp_property_tax_raw;
