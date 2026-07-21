CREATE DATABASE IF NOT EXISTS LAE;
USE LAE;

-- ----------------------------
-- Table definitions
-- ----------------------------

CREATE TABLE STATE (
    state_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    abbr CHAR(2) NOT NULL UNIQUE
);

CREATE TABLE METRO (
    metro_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    region_type VARCHAR(50),
    region_id_source VARCHAR(64) NOT NULL UNIQUE,
    state_id INT,
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
);

CREATE TABLE METRO_MONTHLY_PRICE (
    metro_id INT NOT NULL,
    period_begin DATE NOT NULL,
    median_sale_price DECIMAL(12,2),
    median_days_on_market DECIMAL(6,1),
    median_sale_ppsf DECIMAL(10,2),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (metro_id, period_begin),
    FOREIGN KEY (metro_id) REFERENCES METRO(metro_id)
);

CREATE TABLE INSURANCE_RANGE (
    range_id INT PRIMARY KEY AUTO_INCREMENT,
    label VARCHAR(64) NOT NULL,
    min_val DECIMAL(12,2) NOT NULL,
    max_val DECIMAL(12,2) NOT NULL,
    CHECK (min_val < max_val)
);

CREATE TABLE STATE_INSURANCE_TOTALS (
    state_id INT NOT NULL,
    range_id INT DEFAULT 1,
    year INT DEFAULT 2022,
    exposure DECIMAL(18,2) DEFAULT NULL,
    total_premium DECIMAL(18,2) DEFAULT NULL,
    PRIMARY KEY (state_id, range_id, year),
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
);

CREATE TABLE STATE_PROPERTY_TAX_RATE (
    state_id INT NOT NULL,
    year INT DEFAULT 2025,
    effective_property_tax_rate DECIMAL(6,5),
    PRIMARY KEY (state_id, year),
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
);

CREATE TABLE USER (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(320) UNIQUE,
    display_name VARCHAR(120),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE SCENARIO (
    scenario_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    annual_income DECIMAL(12,2),
    down_payment_rate DECIMAL(5,4),
    mortgage_rate DECIMAL(5,4),
    loan_term_months INT DEFAULT 360,
    period_begin DATE,
    FOREIGN KEY (user_id) REFERENCES USER(user_id)
);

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
    FOREIGN KEY (scenario_id) REFERENCES SCENARIO(scenario_id),
    FOREIGN KEY (metro_id) REFERENCES METRO(metro_id)
);


-- ==============================
-- Load States from Insurance Data
-- ==============================
-- Create a temporary table to stage the state data before inserting.
CREATE TEMPORARY TABLE tmp_state_insurance (
    state_name VARCHAR(100),
    homeowners_premium DECIMAL(18,2),
    renters_exposure DECIMAL(18,2)
);

-- Note: For standard MySQL, you'd use a local file path.
-- If using a managed service like Cloud SQL, ensure it's configured to access GCS.
-- The 'gs://' path is a placeholder for where your CSV is located.
LOAD DATA INFILE '/path/to/your/local/Cleaned_Average_Premiums_By_State.csv'
INTO TABLE tmp_state_insurance
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
IGNORE 1 ROWS
(state_name, homeowners_premium, renters_exposure);

-- Insert new states from the temporary table.
INSERT INTO STATE (name, abbr)
SELECT 
    t.state_name, 
    LEFT(t.state_name, 2) -- Placeholder for abbreviation, might need adjustment
FROM tmp_state_insurance t
LEFT JOIN STATE s ON s.name = t.state_name
WHERE s.state_id IS NULL;

-- ==============================
-- Load State Insurance Totals
-- ==============================
INSERT INTO STATE_INSURANCE_TOTALS (state_id, total_premium, exposure)
SELECT s.state_id, t.homeowners_premium, t.renters_exposure
FROM tmp_state_insurance t
JOIN STATE s ON s.name = t.state_name;

DROP TEMPORARY TABLE tmp_state_insurance;

-- ==============================
-- Load Weekly Housing Data
-- ==============================
-- Create a temporary table to stage the combined metro and pricing data.
CREATE TEMPORARY TABLE tmp_weekly_housing (
    period_begin DATE,
    region_type VARCHAR(50),
    region_id VARCHAR(64),
    region_name VARCHAR(200),
    median_sale_price DECIMAL(12,2),
    median_days_on_market DECIMAL(6,1),
    median_sale_ppsf DECIMAL(10,2)
);

LOAD DATA INFILE '/path/to/your/local/weekly_housing_market_data_most_recent.csv'
INTO TABLE tmp_weekly_housing
FIELDS TERMINATED BY ',' 
IGNORE 1 ROWS
(@period_begin, @region_type, @region_id, @region_name, @median_sale_price, @median_days_on_market, @median_sale_ppsf);

-- Insert unique metro areas into the METRO table
INSERT INTO METRO (name, region_type, region_id_source, state_id)
SELECT DISTINCT
    t.region_name,
    t.region_type,
    t.region_id,
    s.state_id
FROM tmp_weekly_housing t
JOIN STATE s ON s.abbr = TRIM(SUBSTRING_INDEX(t.region_name, ',', -1))
ON DUPLICATE KEY UPDATE name = VALUES(name); -- In case a region_id is re-used with a new name

-- Insert pricing data into METRO_MONTHLY_PRICE
INSERT INTO METRO_MONTHLY_PRICE (metro_id, period_begin, median_sale_price, median_days_on_market, median_sale_ppsf)
SELECT
    m.metro_id,
    t.period_begin,
    t.median_sale_price,
    t.median_days_on_market,
    t.median_sale_ppsf
FROM tmp_weekly_housing t
JOIN METRO m ON m.region_id_source = t.region_id
ON DUPLICATE KEY UPDATE median_sale_price = VALUES(median_sale_price); -- Update if data for same period exists

DROP TEMPORARY TABLE tmp_weekly_housing;

-- ==============================
-- Load County Property Taxes
-- ==============================
CREATE TEMPORARY TABLE tmp_property_tax (
  state_name VARCHAR(100),
  effective_property_tax_rate DECIMAL(6,5)
);

LOAD DATA INFILE '/path/to/your/local/property_taxes_county.csv'
INTO TABLE tmp_property_tax
FIELDS TERMINATED BY ',' 
IGNORE 1 ROWS
(@state, @county, @property_tax_rate)
SET state_name = @state,
    effective_property_tax_rate = @property_tax_rate;

-- Aggregate by state
INSERT INTO STATE_PROPERTY_TAX_RATE (state_id, effective_property_tax_rate)
SELECT s.state_id, AVG(t.effective_property_tax_rate)
FROM tmp_property_tax t
JOIN STATE s ON s.name = t.state_name
GROUP BY s.state_id;

DROP TEMPORARY TABLE tmp_property_tax;
