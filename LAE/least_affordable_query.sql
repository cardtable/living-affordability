-- For each state, find the county with the highest property-tax rate
EXPLAIN ANALYZE
SELECT s.name AS state_name,
       c.county_name,
       c.effective_property_tax_rate
FROM (
  SELECT state_abbr, MAX(effective_property_tax_rate) AS max_rate
  FROM COUNTY_TAX
  GROUP BY state_abbr
) m
JOIN COUNTY_TAX c
  ON c.state_abbr = m.state_abbr
 AND c.effective_property_tax_rate = m.max_rate
JOIN STATE s
  ON s.abbr = c.state_abbr
ORDER BY c.effective_property_tax_rate DESC
LIMIT 15;

CREATE INDEX idx_ct_state_rate ON COUNTY_TAX(state_abbr, effective_property_tax_rate);

-- For each state, find the county with the highest property-tax rate
EXPLAIN ANALYZE
SELECT s.name AS state_name,
       c.county_name,
       c.effective_property_tax_rate
FROM (
  SELECT state_abbr, MAX(effective_property_tax_rate) AS max_rate
  FROM COUNTY_TAX
  GROUP BY state_abbr
) m
JOIN COUNTY_TAX c
  ON c.state_abbr = m.state_abbr
 AND c.effective_property_tax_rate = m.max_rate
JOIN STATE s
  ON s.abbr = c.state_abbr
ORDER BY c.effective_property_tax_rate DESC
LIMIT 15;;
