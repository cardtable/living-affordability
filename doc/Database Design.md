# Database Design
## DDL Statements
```
CREATE TABLE METRO (
  metro_id INT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  region_type VARCHAR(50),
  state_id INT NOT NULL,
  CONSTRAINT fk_metro_state
    FOREIGN KEY (state_id) REFERENCES STATE(state_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
)
```
Table METRO has 1240 rows from COUNTY.csv.
```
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
)
```
Table METRO_MONTHLY_PRICE also has 1240 rows, from COUNTY_MONTHLY_PRICE.csv.
```
CREATE TABLE `STATE` (
  `state_id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `abbr` char(2) NOT NULL,
  PRIMARY KEY (`state_id`),
  UNIQUE KEY `abbr` (`abbr`)
)
CREATE TABLE `STATE_INSURANCE_TOTALS` (
  `state_id` int NOT NULL,
  `range_id` int NOT NULL,
  `year` int NOT NULL,
  `total_premium` decimal(18,2) DEFAULT NULL,
  PRIMARY KEY (`state_id`,`range_id`,`year`),
  KEY `fk_sit_range` (`range_id`),
  CONSTRAINT `fk_sit_range` FOREIGN KEY (`range_id`) REFERENCES `INSURANCE_RANGE` (`range_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_sit_state` FOREIGN KEY (`state_id`) REFERENCES `STATE` (`state_id`) ON DELETE RESTRICT ON UPDATE CASCADE
)
CREATE TABLE `STATE_PROPERTY_TAX_RATE` (
  `state_id` int NOT NULL,
  `year` int NOT NULL,
  `effective_property_tax_rate` decimal(10,6) NOT NULL,
  PRIMARY KEY (`state_id`,`year`),
  CONSTRAINT `fk_sptr_state` FOREIGN KEY (`state_id`) REFERENCES `STATE` (`state_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_sptr_rate` CHECK (((`effective_property_tax_rate` >= 0) and (`effective_property_tax_rate` <= 1)))
)
CREATE TABLE `INSURANCE_RANGE` (
  `range_id` int NOT NULL,
  `label` varchar(64) NOT NULL,
  `min_val` decimal(12,2) NOT NULL,
  `max_val` decimal(12,2) NOT NULL,
  PRIMARY KEY (`range_id`),
  CONSTRAINT `ck_ins_range` CHECK ((`min_val` < `max_val`))
)
CREATE TABLE `USER` (
  `user_id` int NOT NULL,
  `email` varchar(320) NOT NULL,
  `display_name` varchar(120) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
)
```
Table USER has 1000 randomly generated entries.
```
CREATE TABLE `SCENARIO` (
  `scenario_id` int NOT NULL,
  `user_id` int NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `annual_income` decimal(12,2) NOT NULL,
  `down_payment_rate` decimal(5,4) NOT NULL,
  `mortgage_rate` decimal(5,4) NOT NULL,
  `loan_term_months` int NOT NULL DEFAULT '360',
  `period_begin` date DEFAULT NULL,
  PRIMARY KEY (`scenario_id`),
  KEY `idx_scn_user` (`user_id`),
  CONSTRAINT `fk_scn_user` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `ck_scn_dpr` CHECK (((`down_payment_rate` >= 0) and (`down_payment_rate` <= 1))),
  CONSTRAINT `ck_scn_mr` CHECK (((`mortgage_rate` >= 0) and (`mortgage_rate` <= 1)))
)
CREATE TABLE `SCENARIO_METRO_RESULT` (
  `scenario_id` int NOT NULL,
  `metro_id` int NOT NULL,
  `period_begin` date NOT NULL,
  `pi` decimal(12,2) DEFAULT NULL,
  `tax_monthly` decimal(12,2) DEFAULT NULL,
  `ins_monthly` decimal(12,2) DEFAULT NULL,
  `piti` decimal(12,2) DEFAULT NULL,
  `pti` decimal(6,4) DEFAULT NULL,
  `affordable_flag` tinyint(1) DEFAULT NULL,
  `computed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`scenario_id`,`metro_id`,`period_begin`),
  KEY `fk_smr_mmp` (`metro_id`,`period_begin`),
  KEY `idx_smr_scn` (`scenario_id`),
  CONSTRAINT `fk_smr_mmp` FOREIGN KEY (`metro_id`, `period_begin`) REFERENCES `METRO_MONTHLY_PRICE` (`metro_id`, `period_begin`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_smr_scn` FOREIGN KEY (`scenario_id`) REFERENCES `SCENARIO` (`scenario_id`) ON DELETE CASCADE ON UPDATE CASCADE
)
```


## 4 Advanced Queries
### 1. Computing Average Monthly PITI & Average PTI Ratio Per County
```
SELECT s.name AS state_name,
       m.name AS metro_name,
       ROUND(AVG(r.piti), 2) AS avg_monthly_piti,
       ROUND(AVG(r.pti), 4) AS avg_pti_ratio
FROM SCENARIO_METRO_RESULT r
JOIN METRO m ON r.metro_id = m.metro_id
JOIN STATE s ON m.state_id = s.state_id
GROUP BY s.name, m.name
ORDER BY avg_pti_ratio ASC
LIMIT 15;
```
![First 15 rows](img/1.png){width=40%}

### 2. Computing Average Homeowner Premium by State
```
SELECT s.name AS state_name,
       ROUND(AVG(i.total_premium),2) AS avg_ins_premium,
       ROUND(AVG(p.effective_property_tax_rate) * 100,2) AS avg_tax_percent,
       ROUND(AVG(i.total_premium) + (AVG(p.effective_property_tax_rate) * 1000),2)
           AS combined_cost_index
FROM STATE s
JOIN STATE_INSURANCE_TOTALS i ON i.state_id = s.state_id
JOIN STATE_PROPERTY_TAX_RATE p ON p.state_id = s.state_id
GROUP BY s.name
ORDER BY combined_cost_index DESC
LIMIT 15;
```
![First 15 rows](img/2.png){width=50%}

### 3. Finding Counties Where Average PITI is Less Than 30% of Income
```
SELECT 
    u.display_name,
    sc.scenario_id,
    m.name AS metro_name,
    ROUND(AVG(r.piti), 2) AS avg_piti,
    ROUND(AVG(r.pti) * 100, 2) AS pti_percent
FROM SCENARIO sc
JOIN USER u ON sc.user_id = u.user_id
JOIN SCENARIO_METRO_RESULT r ON sc.scenario_id = r.scenario_id
JOIN METRO m ON r.metro_id = m.metro_id
GROUP BY u.display_name, sc.scenario_id, m.name
HAVING AVG(r.pti) < 0.3   -- affordability threshold (30%)
ORDER BY pti_percent ASC
LIMIT 15;
```
![First 15 rows](img/3.png){width=50%}

### 4. Finding the county with the highest effective property tax rate in each state
```
SELECT
    s.name AS state_name,
    c.county_name,
    c.effective_property_tax_rate
FROM (
    SELECT state_abbr, MAX(effective_property_tax_rate) AS max_rate
    FROM COUNTY_TAX
    GROUP BY state_abbr
) m
JOIN COUNTY_TAX c ON c.state_abbr = m.state_abbr AND c.effective_property_tax_rate = m.max_rate
JOIN STATE s ON s.abbr = c.state_abbr
ORDER BY c.effective_property_tax_rate DESC
LIMIT 15;
```
<img width="926" height="527" alt="image" src="https://github.com/user-attachments/assets/673a69f6-2f09-4a14-815a-cf2c01a36b9e" />


# Part 2
### Query 1
Cost before indexing: 994
```
'-> Limit: 15 row(s)  (actual time=41.3..41.3 rows=15 loops=1)\n    
-> Sort: avg_pti_ratio, limit input to 15 row(s) per chunk  (actual time=41.3..41.3 rows=15 loops=1)\n        
-> Table scan on <temporary>  (actual time=40.8..41 rows=1236 loops=1)\n            
-> Aggregate using temporary table  (actual time=40.8..40.8 rows=1236 loops=1)\n                
-> Nested loop inner join  (cost=994 rows=1240) (actual time=0.251..25.8 rows=12537 loops=1)\n                    
-> Nested loop inner join  (cost=560 rows=1240) (actual time=0.127..1.07 rows=1240 loops=1)\n                        
-> Table scan on m  (cost=126 rows=1240) (actual time=0.108..0.561 rows=1240 loops=1)\n                       
-> Single-row index lookup on s using PRIMARY (state_id = m.state_id)  (cost=0.25 rows=1) (actual time=193e-6..228e-6 rows=1 loops=1240)\n                  -> Index lookup on r using fk_smr_mmp (metro_id = m.metro_id)  (cost=0.25 rows=1) (actual time=0.0145..0.0191 rows=10.1 loops=1240)
```
We add the following indexes:
```
CREATE INDEX idx_smr_metro ON SCENARIO_METRO_RESULT(metro_id);
CREATE INDEX idx_metro_state ON METRO(state_id);
```
New cost: 5077
```
'-> Limit: 15 row(s)  (actual time=22.9..22.9 rows=15 loops=1)\n    
-> Sort: avg_pti_ratio, limit input to 15 row(s) per chunk  (actual time=22.9..22.9 rows=15 loops=1)\n        
-> Table scan on <temporary>  (actual time=22.5..22.7 rows=1236 loops=1)\n            
-> Aggregate using temporary table  (actual time=22.5..22.5 rows=1236 loops=1)\n                
-> Nested loop inner join  (cost=5077 rows=12907) (actual time=0.0763..14.1 rows=12537 loops=1)\n                    
-> Nested loop inner join  (cost=560 rows=1240) (actual time=0.0337..0.568 rows=1240 loops=1)\n                        
-> Table scan on m  (cost=126 rows=1240) (actual time=0.0266..0.261 rows=1240 loops=1)\n                        
-> Single-row index lookup on s using PRIMARY (state_id = m.state_id)  (cost=0.25 rows=1) (actual time=88e-6..116e-6 rows=1 loops=1240)\n         -> Index lookup on r using fk_smr_mmp (metro_id = m.metro_id)  (cost=2.6 rows=10.4) (actual time=0.00903..0.0103 rows=10.1 loops=1240)\n'
```

### Query 2
Cost before indexing: 28.2
```
'-> Limit: 15 row(s)  (actual time=0.191..0.193 rows=15 loops=1)\n    
-> Sort: combined_cost_index DESC, limit input to 15 row(s) per chunk  (actual time=0.19..0.192 rows=15 loops=1)\n        
-> Table scan on <temporary>  (actual time=0.155..0.159 rows=33 loops=1)\n            
-> Aggregate using temporary table  (actual time=0.154..0.154 rows=33 loops=1)\n                
-> Nested loop inner join  (cost=28.2 rows=35) (actual time=0.0343..0.112 rows=33 loops=1)\n                    
-> Nested loop inner join  (cost=16 rows=35) (actual time=0.0299..0.0771 rows=33 loops=1)\n                        
-> Table scan on i  (cost=3.75 rows=35) (actual time=0.0222..0.0261 rows=35 loops=1)\n                        
-> Index lookup on p using PRIMARY (state_id = i.state_id)  (cost=0.253 rows=1) (actual time=0.001..0.00132 rows=0.943 loops=35)\n                -> Single-row index lookup on s using PRIMARY (state_id = i.state_id)  (cost=0.253 rows=1) (actual time=903e-6..928e-6 rows=1 loops=33)\n'
```
We add the following indexes:
```
CREATE INDEX idx_ins_state ON STATE_INSURANCE_TOTALS(state_id);
CREATE INDEX idx_tax_state ON STATE_PROPERTY_TAX_RATE(state_id);
```
New cost: 28.2
```
'-> Limit: 15 row(s)  (actual time=0.257..0.26 rows=15 loops=1)\n    
-> Sort: combined_cost_index DESC, limit input to 15 row(s) per chunk  (actual time=0.256..0.258 rows=15 loops=1)\n        
-> Table scan on <temporary>  (actual time=0.2..0.205 rows=33 loops=1)\n            
-> Aggregate using temporary table  (actual time=0.199..0.199 rows=33 loops=1)\n                
-> Nested loop inner join  (cost=28.2 rows=35) (actual time=0.0421..0.135 rows=33 loops=1)\n                    
-> Nested loop inner join  (cost=16 rows=35) (actual time=0.0334..0.0904 rows=33 loops=1)\n                        
-> Table scan on i  (cost=3.75 rows=35) (actual time=0.0224..0.0277 rows=35 loops=1)\n                       
-> Index lookup on p using PRIMARY (state_id = i.state_id)  (cost=0.253 rows=1) (actual time=0.00123..0.00162 rows=0.943 loops=35)\n              -> Single-row index lookup on s using PRIMARY (state_id = i.state_id)  (cost=0.253 rows=1) (actual time=0.00115..0.00118 rows=1 loops=33)\n'
```

## Query 3
Cost before indexing: 5584
```
'-> Limit: 15 row(s)  (actual time=43.9..43.9 rows=15 loops=1)\n    
-> Sort: pti_percent  (actual time=43.8..43.9 rows=15 loops=1)\n        
-> Filter: (??? < 0.3)  (actual time=42.1..43.5 rows=1407 loops=1)\n            
-> Table scan on <temporary>  (actual time=42.1..42.9 rows=11997 loops=1)\n                
-> Aggregate using temporary table  (actual time=42.1..42.1 rows=11997 loops=1)\n                    
-> Nested loop inner join  (cost=5584 rows=12080) (actual time=0.208..23.7 rows=12537 loops=1)\n                        
-> Nested loop inner join  (cost=1356 rows=12080) (actual time=0.195..6.91 rows=12537 loops=1)\n                            
-> Nested loop inner join  (cost=90.2 rows=200) (actual time=0.138..0.52 rows=200 loops=1)\n                                
-> Covering index scan on sc using fk_scn_user  (cost=20.2 rows=200) (actual time=0.102..0.134 rows=200 loops=1)\n                                
-> Single-row index lookup on u using PRIMARY (user_id = sc.user_id)  (cost=0.251 rows=1) (actual time=0.00173..0.00176 rows=1 loops=200)\n       
-> Index lookup on r using PRIMARY (scenario_id = sc.scenario_id)  (cost=0.319 rows=60.4) (actual time=0.0188..0.0275 rows=62.7 loops=200)\n      
-> Single-row index lookup on m using PRIMARY (metro_id = r.metro_id)  (cost=0.25 rows=1) (actual time=0.00115..0.00118 rows=1 loops=12537)\n'
```
We add the following indexes:
```
CREATE INDEX idx_smr_scn ON SCENARIO_METRO_RESULT(scenario_id);
CREATE INDEX idx_scn_user ON SCENARIO(user_id);
```
New cost: 5584
```
'-> Limit: 15 row(s)  (actual time=48.9..48.9 rows=15 loops=1)\n    
-> Sort: pti_percent  (actual time=48.9..48.9 rows=15 loops=1)\n        
-> Filter: (??? < 0.3)  (actual time=45.7..48.3 rows=1407 loops=1)\n            
-> Table scan on <temporary>  (actual time=45.7..47 rows=11997 loops=1)\n                
-> Aggregate using temporary table  (actual time=45.7..45.7 rows=11997 loops=1)\n                    
-> Nested loop inner join  (cost=5584 rows=12080) (actual time=0.211..26.5 rows=12537 loops=1)\n                        
-> Nested loop inner join  (cost=1356 rows=12080) (actual time=0.196..6.94 rows=12537 loops=1)\n                            
-> Nested loop inner join  (cost=90.2 rows=200) (actual time=0.139..0.544 rows=200 loops=1)\n                                
-> Covering index scan on sc using idx_scn_user  (cost=20.2 rows=200) (actual time=0.108..0.144 rows=200 loops=1)\n                             
-> Single-row index lookup on u using PRIMARY (user_id = sc.user_id)  (cost=0.251 rows=1) (actual time=0.00178..0.00182 rows=1 loops=200)\n       
-> Index lookup on r using PRIMARY (scenario_id = sc.scenario_id)  (cost=0.319 rows=60.4) (actual time=0.019..0.0278 rows=62.7 loops=200)\n       
-> Single-row index lookup on m using PRIMARY (metro_id = r.metro_id)  (cost=0.25 rows=1) (actual time=0.00136..0.00139 rows=1 loops=12537)\n'
```


## Query 4
Cost before indexing: 24805
```
'-> Limit: 15 row(s)  (cost=24805 rows=0) (actual time=2.87..3.09 rows=15 loops=1)
-> Nested loop inner join  (cost=24805 rows=0) (actual time=2.87..3.09 rows=15 loops=1)
-> Nested loop inner join  (cost=1380 rows=3061) (actual time=1.78..1.92 rows=159 loops=1)
-> Sort: c.effective_property_tax_rate DESC  (cost=309 rows=3061) (actual time=1.75..1.76 rows=159 loops=1)
-> Table scan on c  (cost=309 rows=3061) (actual time=0.323..1.04 rows=3061 loops=1)
-> Single-row index lookup on s using abbr (abbr=c.state_abbr)  (cost=0.25 rows=1) (actual time=860e-6..876e-6 rows=1 loops=159)
-> Covering index lookup on m using <auto_key0> (state_abbr=c.state_abbr, max_rate=c.effective_property_tax_rate)  (cost=0.25..7.65 rows=30.6) (actual time=0.00722..0.00723 rows=0.0943 loops=159)
-> Materialize  (cost=0..0 rows=0) (actual time=1.08..1.08 rows=49 loops=1)
-> Table scan on <temporary>  (actual time=0.988..0.992 rows=49 loops=1)
-> Aggregate using temporary table  (actual time=0.987..0.987 rows=49 loops=1)
-> Table scan on COUNTY_TAX  (cost=309 rows=3061) (actual time=0.0713..0.398 rows=3061 loops=1)'
```
We add the following indexes:
```
CREATE INDEX idx_ct_state_rate ON COUNTY_TAX(state_abbr, effective_property_tax_rate);
```
New cost: 57.2
```
'-> Stream results  (cost=57.2 rows=90.2) (actual time=0.23..0.435 rows=53 loops=1)
-> Nested loop inner join  (cost=57.2 rows=90.2) (actual time=0.226..0.42 rows=53 loops=1)
-> Nested loop inner join  (cost=25.6 rows=50) (actual time=0.218..0.292 rows=49 loops=1)
-> Filter: (m.max_rate is not null)  (cost=26.4..8.12 rows=50) (actual time=0.203..0.21 rows=49 loops=1)
-> Table scan on m  (cost=26.9..29.9 rows=50) (actual time=0.202..0.207 rows=49 loops=1)
-> Materialize  (cost=26.8..26.8 rows=50) (actual time=0.201..0.201 rows=49 loops=1)
-> Covering index skip scan for grouping on COUNTY_TAX using idx_ct_state_rate  (cost=21.8 rows=50) (actual time=0.0568..0.159 rows=49 loops=1)
-> Single-row index lookup on s using abbr (abbr=m.state_abbr)  (cost=0.252 rows=1) (actual time=0.00151..0.00153 rows=1 loops=49)
-> Index lookup on c using idx_ct_state_rate (state_abbr=m.state_abbr, effective_property_tax_rate=m.max_rate)  (cost=0.455 rows=1.8) (actual time=0.00219..0.00246 rows=1.08 loops=49)'
```
It makes sense why creating this index drastically reduced the cost: there are over 1000 counties in our database, so indexing on them when trying to access each one's tax rate would be a big help. Our final database design will include this index because of this reduced cost.
