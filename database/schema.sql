SET sql_mode = "STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION";

DROP DATABASE IF EXISTS lae;
CREATE DATABASE lae;
USE lae;

-- -----------------------------------------
-- 1. STATE
-- -----------------------------------------
CREATE TABLE STATE (
  state_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  abbr CHAR(2) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------
-- 2. INSURANCE_RANGE
-- -----------------------------------------
CREATE TABLE INSURANCE_RANGE (
  range_id INT PRIMARY KEY,
  label VARCHAR(64) NOT NULL,
  min_val DECIMAL(12,2) NOT NULL,
  max_val DECIMAL(12,2) NOT NULL,
  CONSTRAINT ck_ins_range CHECK (min_val < max_val)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------
-- 3. METRO (COUNTY-based)
-- -----------------------------------------
CREATE TABLE METRO (
  metro_id INT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  region_type VARCHAR(50),
  region_id_source VARCHAR(100),
  state_id INT NOT NULL,
  CONSTRAINT fk_metro_state
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------
-- 4. METRO_MONTHLY_PRICE
-- -----------------------------------------
CREATE TABLE METRO_MONTHLY_PRICE (
  metro_id INT NOT NULL,
  period_begin DATE NOT NULL,
  median_sale_price DECIMAL(12,2),
  median_days_on_market DECIMAL(6,1),
  median_sale_ppsf DECIMAL(10,2),
  last_updated TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (metro_id, period_begin),
  CONSTRAINT fk_mmp_metro FOREIGN KEY (metro_id)
    REFERENCES METRO(metro_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------
-- 5. PROPERTY TAX staging
-- -----------------------------------------
CREATE TABLE PROPERTY_TAX_RATE_RAW (
  county_id INT,
  state_name VARCHAR(200),
  county_name VARCHAR(200),
  median_housing_value DECIMAL(14,2),
  median_property_taxes_paid DECIMAL(14,2),
  effective_property_tax_rate DECIMAL(6,5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE METRO_PROPERTY_TAX_RATE (
  metro_id INT NOT NULL,
  year INT NOT NULL,
  median_housing_value DECIMAL(14,2),
  median_property_taxes_paid DECIMAL(14,2),
  effective_property_tax_rate DECIMAL(6,5),
  PRIMARY KEY (metro_id, year),
  CONSTRAINT fk_mptr_metro FOREIGN KEY (metro_id)
    REFERENCES METRO(metro_id)
    ON UPDATE CASCADE ON DELETE CASCADE
);

-- -----------------------------------------
-- 6. STATE_INSURANCE_PREMIUM
-- -----------------------------------------
CREATE TABLE STATE_INSURANCE_PREMIUM (
  state_id INT PRIMARY KEY,
  homeowners_premium DECIMAL(12,2),
  renters_premium DECIMAL(12,2),
  monthly_insurance_premium DECIMAL(12,2),
  CONSTRAINT fk_sip_state FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------
-- 7. USER
-- -----------------------------------------
CREATE TABLE USER (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(320) NOT NULL UNIQUE,
  display_name VARCHAR(120),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------
-- 8. SCENARIO
-- -----------------------------------------
CREATE TABLE SCENARIO (
  scenario_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  annual_income DECIMAL(12,2) NOT NULL,
  down_payment_rate DECIMAL(5,4) NOT NULL,
  mortgage_rate DECIMAL(5,4) NOT NULL,
  loan_term_months INT NOT NULL DEFAULT 360,
  period_begin DATE,
  FOREIGN KEY (user_id) REFERENCES USER(user_id)
    ON UPDATE CASCADE ON DELETE CASCADE
);

-- -----------------------------------------
-- 9. SCENARIO_METRO_RESULT  (NO period_begin)
-- -----------------------------------------
CREATE TABLE SCENARIO_METRO_RESULT (
  scenario_id INT NOT NULL,
  metro_id INT NOT NULL,
  pi DECIMAL(12,2),
  tax_monthly DECIMAL(12,2),
  ins_monthly DECIMAL(12,2),
  piti DECIMAL(12,2),
  pti DECIMAL(6,4),
  affordable_flag BOOLEAN,
  computed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (scenario_id, metro_id),
  CONSTRAINT fk_smr_scn FOREIGN KEY (scenario_id)
    REFERENCES SCENARIO(scenario_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_smr_metro FOREIGN KEY (metro_id)
    REFERENCES METRO(metro_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
