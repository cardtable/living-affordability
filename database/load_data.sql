USE lae;

SET GLOBAL local_infile = 1;

-- -----------------------------------------
-- 1. STATE
-- -----------------------------------------
LOAD DATA LOCAL INFILE 'database/csv/STATE.csv'
INTO TABLE STATE
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(state_id, name, abbr);

-- -----------------------------------------
-- 2. INSURANCE_RANGE
-- -----------------------------------------
LOAD DATA LOCAL INFILE 'database/csv/INSURANCE_RANGE.csv'
INTO TABLE INSURANCE_RANGE
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(range_id, label, min_val, max_val);

-- -----------------------------------------
-- 3. METRO
-- -----------------------------------------
LOAD DATA LOCAL INFILE 'database/csv/COUNTY.csv'
INTO TABLE METRO
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@county_id, @county_name, @region_type, @region_id_source, @state_abbr)
SET
  metro_id = @county_id,
  name = @county_name,
  region_type = @region_type,
  region_id_source = @region_id_source,
  state_id = (SELECT state_id FROM STATE WHERE abbr = @state_abbr);

-- -----------------------------------------
-- 4. METRO_MONTHLY_PRICE
-- -----------------------------------------
LOAD DATA LOCAL INFILE 'database/csv/COUNTY_MONTHLY_PRICE.csv'
INTO TABLE METRO_MONTHLY_PRICE
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(metro_id, period_begin, median_sale_price, median_days_on_market,
 median_sale_ppsf, last_updated);

-- -----------------------------------------
-- 5. PROPERTY TAX staging
-- -----------------------------------------
TRUNCATE TABLE PROPERTY_TAX_RATE_RAW;

LOAD DATA LOCAL INFILE 'database/csv/PROPERTY_TAX_RATES_COUNTY_ID.csv'
INTO TABLE PROPERTY_TAX_RATE_RAW
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(county_id, state_name, county_name, 
 median_housing_value, median_property_taxes_paid, effective_property_tax_rate);

INSERT INTO METRO_PROPERTY_TAX_RATE (
  metro_id, year, median_housing_value,
  median_property_taxes_paid, effective_property_tax_rate
)
SELECT
  r.county_id,
  2023,
  r.median_housing_value,
  r.median_property_taxes_paid,
  r.effective_property_tax_rate / 100
FROM PROPERTY_TAX_RATE_RAW r
JOIN METRO m ON m.metro_id = r.county_id;

-- -----------------------------------------
-- 6. STATE_INSURANCE_PREMIUM
-- -----------------------------------------
LOAD DATA LOCAL INFILE 'database/csv/Cleaned_Average_Premiums_By_State.csv'
INTO TABLE STATE_INSURANCE_PREMIUM
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@state_name, homeowners_premium, renters_premium)
SET 
  state_id = (SELECT state_id FROM STATE WHERE name = @state_name),
  monthly_insurance_premium = homeowners_premium / 12;
