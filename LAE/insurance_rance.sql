USE lae;
SET GLOBAL local_infile = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- ==========================================
-- 1️⃣ Drop and recreate the INSURANCE_RANGE table (if needed)
-- ==========================================
DROP TABLE IF EXISTS STATE_INSURANCE_TOTALS;
DROP TABLE IF EXISTS INSURANCE_RANGE;

CREATE TABLE INSURANCE_RANGE (
  range_id INT PRIMARY KEY,
  label VARCHAR(64) NOT NULL,
  min_val DECIMAL(12,2) NOT NULL,
  max_val DECIMAL(12,2) NOT NULL,
  CONSTRAINT ck_ins_range CHECK (min_val < max_val)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- 2️⃣ Temporary staging table
-- ==========================================
DROP TABLE IF EXISTS tmp_insurance_range;

CREATE TABLE tmp_insurance_range (
  range_id INT,
  label VARCHAR(64),
  min_val DECIMAL(12,2),
  max_val DECIMAL(12,2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- 3️⃣ Load your CSV into the staging table
-- ⚠️ Replace with the actual file path on your computer
-- ==========================================
LOAD DATA LOCAL INFILE '/Users/tejastripathi/Documents/GitHub/DrinkWater/LAE/INSURANCE_RANGE.csv'
INTO TABLE tmp_insurance_range
FIELDS TERMINATED BY ',' ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(range_id, label, min_val, max_val);

-- ==========================================
-- 4️⃣ Insert cleanly into final table
-- ==========================================
INSERT INTO INSURANCE_RANGE (range_id, label, min_val, max_val)
SELECT 
  range_id,
  TRIM(label),
  min_val,
  max_val
FROM tmp_insurance_range
WHERE range_id IS NOT NULL
  AND min_val IS NOT NULL
  AND max_val IS NOT NULL
  AND min_val < max_val;

-- ==========================================
-- 5️⃣ Verify contents
-- ==========================================
SELECT * FROM INSURANCE_RANGE ORDER BY range_id;

-- ==========================================
-- 6️⃣ Cleanup temporary table
-- ==========================================
DROP TABLE tmp_insurance_range;
