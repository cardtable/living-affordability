SET sql_mode = "STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION";
USE lae;
CREATE TABLE STATE (
  state_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  abbr CHAR(2) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE METRO (
  metro_id INT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  region_type VARCHAR(50),
  region_id_source VARCHAR(64) UNIQUE,
  state_id INT NOT NULL,
  CONSTRAINT fk_metro_state
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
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
CREATE TABLE INSURANCE_RANGE (
  range_id INT PRIMARY KEY,
  label VARCHAR(64) NOT NULL,
  min_val DECIMAL(12,2) NOT NULL,
  max_val DECIMAL(12,2) NOT NULL,
  CONSTRAINT ck_ins_range CHECK (min_val < max_val)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE STATE_INSURANCE_TOTALS (
  state_id INT NOT NULL,
  range_id INT NOT NULL,
  year INT NOT NULL,
  exposure DECIMAL(18,2),
  total_premium DECIMAL(18,2),
  PRIMARY KEY (state_id, range_id, year),
  CONSTRAINT fk_sit_state FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_sit_range FOREIGN KEY (range_id) REFERENCES INSURANCE_RANGE(range_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE STATE_PROPERTY_TAX_RATE (
  state_id INT NOT NULL,
  year INT NOT NULL,
  effective_property_tax_rate DECIMAL(6,5) NOT NULL,
  PRIMARY KEY (state_id, year),
  CONSTRAINT fk_sptr_state FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_sptr_rate CHECK (effective_property_tax_rate >= 0 AND effective_property_tax_rate <= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE USER (
  user_id INT PRIMARY KEY,
  email VARCHAR(320) NOT NULL UNIQUE,
  display_name VARCHAR(120),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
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
'@
