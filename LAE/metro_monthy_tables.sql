-- ==============================
-- 1️⃣ Prepare environment
-- ==============================
USE lae;
SET GLOBAL local_infile = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- ==============================
-- 2️⃣ Create a staging table matching your CSV
-- ==============================
DROP TABLE IF EXISTS tmp_housing_raw;

CREATE TABLE tmp_housing_raw (
    PERIOD_BEGIN VARCHAR(20),
    PERIOD_END VARCHAR(20),
    REGION_TYPE VARCHAR(50),
    REGION_TYPE_ID INT,
    REGION_NAME VARCHAR(200),
    REGION_ID VARCHAR(64),
    DURATION VARCHAR(50),
    ADJUSTED_MEDIAN_SALE_PRICE DECIMAL(12,2),
    MEDIAN_DAYS_ON_MARKET DECIMAL(6,1),
    MEDIAN_SALE_PPSF DECIMAL(10,2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==============================
-- 3️⃣ Load data from CSV
--    ⚠️ replace path below with your actual local path
-- ==============================
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/LAE/weekly_housing_market_data_most_recent.csv'
INTO TABLE tmp_housing_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(PERIOD_BEGIN, PERIOD_END, REGION_TYPE, REGION_TYPE_ID,
 REGION_NAME, REGION_ID, DURATION,
 ADJUSTED_MEDIAN_SALE_PRICE, MEDIAN_DAYS_ON_MARKET, MEDIAN_SALE_PPSF);

-- Verify load
SELECT COUNT(*) AS rows_loaded FROM tmp_housing_raw;

-- ==============================
-- 4️⃣ Populate METRO (unique regions only)
-- ==============================
INSERT IGNORE INTO METRO (name, region_type, region_id_source, state_id)
SELECT DISTINCT REGION_NAME, REGION_TYPE, REGION_ID, 1  -- use correct state_id later
FROM tmp_housing_raw
WHERE REGION_NAME IS NOT NULL;

-- Verify
SELECT COUNT(*) AS metros_inserted FROM METRO;

-- ==============================
-- 5️⃣ Populate METRO_MONTHLY_PRICE
-- ==============================
INSERT IGNORE INTO METRO_MONTHLY_PRICE (
    metro_id,
    period_begin,
    median_sale_price,
    median_days_on_market,
    median_sale_ppsf
)
SELECT 
    m.metro_id,
    STR_TO_DATE(t.PERIOD_BEGIN, '%m/%d/%y'),
    t.ADJUSTED_MEDIAN_SALE_PRICE,
    t.MEDIAN_DAYS_ON_MARKET,
    t.MEDIAN_SALE_PPSF
FROM tmp_housing_raw t
JOIN METRO m ON m.region_id_source = t.REGION_ID
WHERE t.PERIOD_BEGIN IS NOT NULL;

-- Verify
SELECT COUNT(*) AS prices_inserted FROM METRO_MONTHLY_PRICE;

-- ==============================
-- 6️⃣ Cleanup
-- ==============================
DROP TABLE tmp_housing_raw;
