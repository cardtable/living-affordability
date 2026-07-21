USE lae;
SET GLOBAL local_infile = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- =====================================================
-- 0️⃣ Create METRO_MONTHLY_PRICE if it doesn't exist
-- =====================================================
DROP TABLE IF EXISTS METRO_MONTHLY_PRICE;

CREATE TABLE METRO_MONTHLY_PRICE (
  metro_id INT NOT NULL,
  period_begin DATE NOT NULL,
  median_sale_price DECIMAL(12,2),
  median_days_on_market DECIMAL(6,1),
  median_sale_ppsf DECIMAL(10,2),
  last_updated TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (metro_id, period_begin),
  CONSTRAINT fk_mmp_metro
    FOREIGN KEY (metro_id) REFERENCES METRO(metro_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 1️⃣ Drop and recreate staging table
-- =====================================================
DROP TABLE IF EXISTS tmp_monthly_price;

CREATE TABLE tmp_monthly_price (
  REGION_ID INT,
  PERIOD_BEGIN DATE,
  MEDIAN_SALE_PRICE DECIMAL(12,2),
  MEDIAN_DAYS_ON_MARKET DECIMAL(6,1),
  MEDIAN_SALE_PPSF DECIMAL(10,2),
  LAST_UPDATED TIMESTAMP NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 2️⃣ Load COUNTY_MONTHLY_PRICE.csv (ignore extra columns)
-- ⚠️ Update the path if necessary
-- =====================================================
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/COUNTY_MONTHLY_PRICE.csv'
INTO TABLE tmp_monthly_price
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@REGION_ID, @PERIOD_BEGIN, @MEDIAN_SALE_PRICE, @MEDIAN_DAYS_ON_MARKET, @MEDIAN_SALE_PPSF, @LAST_UPDATED, @extra1, @extra2, @extra3)
SET
  REGION_ID = NULLIF(@REGION_ID, ''),
  PERIOD_BEGIN = STR_TO_DATE(@PERIOD_BEGIN, '%m/%d/%Y'),
  MEDIAN_SALE_PRICE = NULLIF(@MEDIAN_SALE_PRICE, ''),
  MEDIAN_DAYS_ON_MARKET = NULLIF(@MEDIAN_DAYS_ON_MARKET, ''),
  MEDIAN_SALE_PPSF = NULLIF(@MEDIAN_SALE_PPSF, ''),
  LAST_UPDATED = STR_TO_DATE(@LAST_UPDATED, '%m/%d/%Y %H:%i:%s');

-- =====================================================
-- 3️⃣ Insert into METRO_MONTHLY_PRICE
-- =====================================================
INSERT IGNORE INTO METRO_MONTHLY_PRICE (
  metro_id,
  period_begin,
  median_sale_price,
  median_days_on_market,
  median_sale_ppsf,
  last_updated
)
SELECT 
    m.metro_id,
    t.PERIOD_BEGIN,
    t.MEDIAN_SALE_PRICE,
    t.MEDIAN_DAYS_ON_MARKET,
    t.MEDIAN_SALE_PPSF,
    t.LAST_UPDATED
FROM tmp_monthly_price t
JOIN METRO m ON m.metro_id = t.REGION_ID
WHERE t.PERIOD_BEGIN IS NOT NULL
  AND t.MEDIAN_SALE_PRICE IS NOT NULL;

-- =====================================================
-- 4️⃣ Verify inserts
-- =====================================================
SELECT COUNT(*) AS rows_inserted FROM METRO_MONTHLY_PRICE;

-- Show sample rows
SELECT m.name AS metro_name,
       p.period_begin,
       p.median_sale_price,
       p.median_days_on_market,
       p.median_sale_ppsf
FROM METRO_MONTHLY_PRICE p
JOIN METRO m ON p.metro_id = m.metro_id
ORDER BY p.period_begin DESC
LIMIT 15;

-- =====================================================
-- 5️⃣ Cleanup
-- =====================================================
DROP TABLE tmp_monthly_price;
