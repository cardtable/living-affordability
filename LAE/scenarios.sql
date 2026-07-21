USE lae;

-- =====================================================
-- 1️⃣ Drop & recreate SCENARIO table
-- =====================================================
DROP TABLE IF EXISTS SCENARIO_METRO_RESULT;
DROP TABLE IF EXISTS SCENARIO;

CREATE TABLE SCENARIO (
  scenario_id INT PRIMARY KEY,
  user_id INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  annual_income DECIMAL(12,2) NOT NULL,
  down_payment_rate DECIMAL(5,4) NOT NULL,
  mortgage_rate DECIMAL(5,4) NOT NULL,
  loan_term_months INT NOT NULL DEFAULT 360,
  period_begin DATE,
  CONSTRAINT fk_scn_user FOREIGN KEY (user_id) REFERENCES USER(user_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_scn_dpr CHECK (down_payment_rate >= 0 AND down_payment_rate <= 1),
  CONSTRAINT ck_scn_mr CHECK (mortgage_rate >= 0 AND mortgage_rate <= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 2️⃣ Drop & recreate SCENARIO_METRO_RESULT table
-- =====================================================
DROP TABLE IF EXISTS SCENARIO_METRO_RESULT;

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
  computed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (scenario_id, metro_id, period_begin),
  CONSTRAINT fk_smr_scn FOREIGN KEY (scenario_id) REFERENCES SCENARIO(scenario_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_smr_mmp FOREIGN KEY (metro_id, period_begin)
    REFERENCES METRO_MONTHLY_PRICE(metro_id, period_begin)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 3️⃣ Populate SCENARIO table (200 synthetic cases)
-- =====================================================
DELIMITER $$

CREATE PROCEDURE populate_scenarios()
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE uid INT;
  WHILE i <= 200 DO
    SET uid = FLOOR(1 + (RAND() * 1000));  -- random user from USER table
    INSERT INTO SCENARIO (scenario_id, user_id, annual_income, down_payment_rate, mortgage_rate, loan_term_months, period_begin)
    VALUES (
      i,
      uid,
      ROUND(50000 + RAND() * 150000, 2),              -- income between 50K–200K
      ROUND(0.05 + RAND() * 0.25, 4),                 -- down payment 5%–30%
      ROUND(0.025 + RAND() * 0.03, 4),                -- mortgage rate 2.5%–5.5%
      360,
      (SELECT MIN(period_begin) FROM METRO_MONTHLY_PRICE)
    );
    SET i = i + 1;
  END WHILE;
END$$

DELIMITER ;

CALL populate_scenarios();
DROP PROCEDURE populate_scenarios;

-- =====================================================
-- 4️⃣ Populate SCENARIO_METRO_RESULT using data joins
-- =====================================================
USE lae;

-- First, clear old data
DELETE FROM SCENARIO_METRO_RESULT;

-- Repopulate with multiple metros and random scenarios
INSERT INTO SCENARIO_METRO_RESULT (
  scenario_id, metro_id, period_begin,
  pi, tax_monthly, ins_monthly, piti, pti, affordable_flag
)
SELECT 
  s.scenario_id,
  mmp.metro_id,
  mmp.period_begin,

  -- Principal + Interest
  ROUND(
    (mmp.median_sale_price * (1 - s.down_payment_rate) * (s.mortgage_rate / 12)) /
    (1 - POW(1 + s.mortgage_rate / 12, -s.loan_term_months)),
    2
  ) AS pi,

  -- Property tax (state-level)
  ROUND(mmp.median_sale_price * sptr.effective_property_tax_rate / 12, 2) AS tax_monthly,

  -- Insurance (state-level)
  ROUND(SIT.total_premium / 12, 2) AS ins_monthly,

  -- Total monthly cost (PITI)
  ROUND(
    (
      (mmp.median_sale_price * (1 - s.down_payment_rate) * (s.mortgage_rate / 12)) /
      (1 - POW(1 + s.mortgage_rate / 12, -s.loan_term_months))
    ) + 
    (mmp.median_sale_price * sptr.effective_property_tax_rate / 12) +
    (SIT.total_premium / 12),
    2
  ) AS piti,

  -- Payment-to-income ratio
  ROUND(
    (
      (
        (mmp.median_sale_price * (1 - s.down_payment_rate) * (s.mortgage_rate / 12)) /
        (1 - POW(1 + s.mortgage_rate / 12, -s.loan_term_months))
      ) + 
      (mmp.median_sale_price * sptr.effective_property_tax_rate / 12) +
      (SIT.total_premium / 12)
    ) / (s.annual_income / 12),
    4
  ) AS pti,

  -- Affordable flag
  (
    (
      (
        (mmp.median_sale_price * (1 - s.down_payment_rate) * (s.mortgage_rate / 12)) /
        (1 - POW(1 + s.mortgage_rate / 12, -s.loan_term_months))
      ) + 
      (mmp.median_sale_price * sptr.effective_property_tax_rate / 12) +
      (SIT.total_premium / 12)
    ) / (s.annual_income / 12)
  ) <= 0.3 AS affordable_flag

FROM SCENARIO s
JOIN METRO m ON m.state_id IN (SELECT state_id FROM STATE)
JOIN METRO_MONTHLY_PRICE mmp 
     ON mmp.metro_id = m.metro_id
JOIN STATE_PROPERTY_TAX_RATE sptr 
     ON sptr.state_id = m.state_id
JOIN STATE_INSURANCE_TOTALS SIT 
     ON SIT.state_id = m.state_id

-- ✅ NEW: randomize & diversify metros and scenarios
WHERE mmp.period_begin >= '2023-01-01'
  AND RAND() < 0.05   -- use 5% random sample of rows for coverage
ORDER BY RAND()
LIMIT 50000;


-- =====================================================
-- 5️⃣ Verify
-- =====================================================
SELECT COUNT(*) AS scenario_count FROM SCENARIO;
SELECT COUNT(*) AS result_count FROM SCENARIO_METRO_RESULT;

SELECT * FROM SCENARIO LIMIT 5;
SELECT * FROM SCENARIO_METRO_RESULT LIMIT 5;
