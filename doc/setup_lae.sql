-- =====================================================
-- DATABASE: Living Affordability Engine (LAE)
-- =====================================================
DROP DATABASE IF EXISTS lae;
CREATE DATABASE lae;
USE lae;

SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET GLOBAL local_infile = 1;

-- =====================================================
-- 1️⃣ USER TABLE
-- =====================================================
CREATE TABLE USER (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(100) NOT NULL UNIQUE,
  display_name VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Generate 1000 fake users for testing
DROP TABLE IF EXISTS tmp_user_seed;

CREATE TABLE tmp_user_seed (
  email VARCHAR(100),
  display_name VARCHAR(100),
  created_at TIMESTAMP
);

-- MySQL 8.0+ recursive generation
WITH RECURSIVE seq AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM seq WHERE n < 1000
)
SELECT 
  CONCAT('user', n, '@example.com') AS email,
  CONCAT('User ', n) AS display_name,
  DATE_ADD('2023-01-01', INTERVAL FLOOR(RAND() * 700) DAY) AS created_at
INTO OUTFILE '/tmp/users_seed.csv'
FIELDS TERMINATED BY ',' 
LINES TERMINATED BY '\n'
FROM seq;

LOAD DATA LOCAL INFILE '/tmp/users_seed.csv'
INTO TABLE tmp_user_seed
FIELDS TERMINATED BY ',' 
LINES TERMINATED BY '\n'
(email, display_name, created_at);

INSERT INTO USER (email, display_name, created_at)
SELECT email, display_name, created_at FROM tmp_user_seed;

DROP TABLE tmp_user_seed;

-- =====================================================
-- 2️⃣ STATE TABLE
-- =====================================================
CREATE TABLE STATE (
  state_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  abbr CHAR(2) NOT NULL UNIQUE
);

-- Load state data
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/STATE.csv'
INTO TABLE STATE
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(name, abbr);

-- =====================================================
-- 3️⃣ METRO TABLE
-- =====================================================
CREATE TABLE METRO (
  metro_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  region_type VARCHAR(50),
  state_id INT,
  FOREIGN KEY (state_id) REFERENCES STATE(state_id)
);

-- Load COUNTY.csv
-- Columns: county_id, county_name, region_type, state_abbr
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/COUNTY.csv'
INTO TABLE METRO
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@county_id, @county_name, @region_type, @state_abbr)
SET
  metro_id = @county_id,
  name = @county_name,
  region_type = @region_type,
  state_id = (SELECT s.state_id FROM STATE s WHERE s.abbr = @state_abbr LIMIT 1);

-- =====================================================
-- 4️⃣ METRO_MONTHLY_PRICE TABLE
-- =====================================================
CREATE TABLE METRO_MONTHLY_PRICE (
  metro_id INT,
  period_begin DATE,
  median_sale_price DECIMAL(12,2),
  median_days_on_market DECIMAL(6,1),
  median_sale_ppsf DECIMAL(10,2),
  last_updated TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (metro_id, period_begin),
  FOREIGN KEY (metro_id) REFERENCES METRO(metro_id)
);

-- Load COUNTY_MONTHLY_PRICE.csv
-- Columns: REGION_ID, PERIOD_BEGIN, MEDIAN_SALE_PRICE, MEDIAN_DAYS_ON_MARKET, MEDIAN_SALE_PPSF, LAST_UPDATED, extras...
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/COUNTY_MONTHLY_PRICE.csv'
INTO TABLE METRO_MONTHLY_PRICE
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@REGION_ID, @PERIOD_BEGIN, @MEDIAN_SALE_PRICE, @MEDIAN_DAYS_ON_MARKET, @MEDIAN_SALE_PPSF, @LAST_UPDATED, @extra1, @extra2, @extra3)
SET
  metro_id = @REGION_ID,
  period_begin = STR_TO_DATE(@PERIOD_BEGIN, '%m/%d/%Y'),
  median_sale_price = NULLIF(@MEDIAN_SALE_PRICE, ''),
  median_days_on_market = NULLIF(@MEDIAN_DAYS_ON_MARKET, ''),
  median_sale_ppsf = NULLIF(@MEDIAN_SALE_PPSF, ''),
  last_updated = STR_TO_DATE(@LAST_UPDATED, '%m/%d/%Y %H:%i:%s');

-- =====================================================
-- 5️⃣ STATE_PROPERTY_TAX_RATE TABLE
-- =====================================================
CREATE TABLE STATE_PROPERTY_TAX_RATE (
  state_id INT,
  year INT,
  effective_property_tax_rate DECIMAL(6,5),
  PRIMARY KEY (state_id, year),
  FOREIGN KEY (state_id) REFERENCES STATE(state_id)
);

-- Load STATE_TAX.csv
-- Columns: State, County, Median_Housing_Value, Median_Property_Taxes_Paid, Effective_Property_Tax_Rate
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/STATE_TAX.csv'
INTO TABLE STATE_PROPERTY_TAX_RATE
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@state_name, @county_name, @med_val, @med_tax, @eff_rate)
SET
  state_id = (SELECT s.state_id FROM STATE s WHERE s.name = @state_name LIMIT 1),
  year = 2025,
  effective_property_tax_rate = CAST(REPLACE(@eff_rate, '%', '') AS DECIMAL(6,5)) / 100;

-- =====================================================
-- 6️⃣ STATE_INSURANCE_TOTALS TABLE
-- =====================================================
CREATE TABLE STATE_INSURANCE_TOTALS (
  state_id INT,
  year INT,
  total_premium DECIMAL(12,2),
  PRIMARY KEY (state_id, year),
  FOREIGN KEY (state_id) REFERENCES STATE(state_id)
);

-- Load STATE_INSURANCE.csv
-- Columns: State, Homeowners_Premium, Renters_Premium
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/STATE_INSURANCE.csv'
INTO TABLE STATE_INSURANCE_TOTALS
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@state_name, @homeowners, @renters)
SET
  state_id = (SELECT s.state_id FROM STATE s WHERE s.name = @state_name LIMIT 1),
  year = 2022,
  total_premium = @homeowners;

-- =====================================================
-- 7️⃣ SCENARIO TABLE
-- =====================================================
CREATE TABLE SCENARIO (
  scenario_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  annual_income DECIMAL(12,2) NOT NULL,
  down_payment_rate DECIMAL(5,4) NOT NULL,
  mortgage_rate DECIMAL(5,4) NOT NULL,
  loan_term_months INT DEFAULT 360,
  period_begin DATE,
  FOREIGN KEY (user_id) REFERENCES USER(user_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CHECK (down_payment_rate BETWEEN 0 AND 1),
  CHECK (mortgage_rate BETWEEN 0 AND 1)
);

-- =====================================================
-- 8️⃣ SCENARIO_METRO_RESULT TABLE
-- =====================================================
CREATE TABLE SCENARIO_METRO_RESULT (
  scenario_id INT NOT NULL,
  metro_id INT NOT NULL,
  period_begin DATE NOT NULL,
  pi DECIMAL(12,2),
  tax_monthly DECIMAL(12,2),
  ins_monthly DECIMAL(12,2),
  piti DECIMAL(12,2),
  pti DECIMAL(6,4),
  affordable_flag BOOLEAN,
  computed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (scenario_id, metro_id, period_begin),
  FOREIGN KEY (scenario_id) REFERENCES SCENARIO(scenario_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (metro_id, period_begin)
    REFERENCES METRO_MONTHLY_PRICE(metro_id, period_begin)
    ON UPDATE CASCADE ON DELETE CASCADE
);

-- =====================================================
-- 9️⃣ INDEXES
-- =====================================================
CREATE INDEX idx_metro_state ON METRO(state_id);
CREATE INDEX idx_scn_user ON SCENARIO(user_id);
CREATE INDEX idx_smr_metro ON SCENARIO_METRO_RESULT(metro_id);
CREATE INDEX idx_ins_state ON STATE_INSURANCE_TOTALS(state_id);
CREATE INDEX idx_tax_state ON STATE_PROPERTY_TAX_RATE(state_id);

-- =====================================================
-- ✅ VERIFY DATA
-- =====================================================
SELECT COUNT(*) AS user_count FROM USER;
SELECT COUNT(*) AS state_count FROM STATE;
SELECT COUNT(*) AS metro_count FROM METRO;
SELECT COUNT(*) AS price_rows FROM METRO_MONTHLY_PRICE;
SELECT COUNT(*) AS tax_rows FROM STATE_PROPERTY_TAX_RATE;
SELECT COUNT(*) AS ins_rows FROM STATE_INSURANCE_TOTALS;
