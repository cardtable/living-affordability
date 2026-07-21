USE lae;
SET GLOBAL local_infile = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- =====================================================
-- 1️⃣ Drop and recreate METRO table (no region_id_source)
-- =====================================================
DROP TABLE IF EXISTS METRO;

CREATE TABLE METRO (
  metro_id INT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  region_type VARCHAR(50),
  state_id INT NOT NULL,
  CONSTRAINT fk_metro_state
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 2️⃣ Create temporary staging table for COUNTY.csv
-- =====================================================
DROP TABLE IF EXISTS tmp_metro;

CREATE TABLE tmp_metro (
  county_id INT,
  county_name VARCHAR(200),
  region_type VARCHAR(50),
  region_id_source VARCHAR(64),  -- still read but will be ignored
  state_abbr CHAR(2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 3️⃣ Load COUNTY.csv into staging table
-- =====================================================
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/doc/COUNTY.csv'
INTO TABLE tmp_metro
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(county_id, county_name, region_type, region_id_source, state_abbr);

-- =====================================================
-- 4️⃣ Insert cleaned data into METRO
-- =====================================================
INSERT INTO METRO (metro_id, name, region_type, state_id)
SELECT 
  t.county_id AS metro_id,
  TRIM(t.county_name) AS name,
  TRIM(t.region_type) AS region_type,
  s.state_id
FROM tmp_metro t
JOIN STATE s ON s.abbr = t.state_abbr
WHERE t.county_id IS NOT NULL
  AND t.county_name IS NOT NULL
  AND t.state_abbr IS NOT NULL;

-- =====================================================
-- 5️⃣ Verify import
-- =====================================================
SELECT COUNT(*) AS total_rows FROM METRO;

SELECT m.metro_id, m.name, m.region_type, s.name AS state_name, s.abbr
FROM METRO m
JOIN STATE s ON m.state_id = s.state_id
LIMIT 10;

-- =====================================================
-- 6️⃣ Cleanup
-- =====================================================
DROP TABLE tmp_metro;
