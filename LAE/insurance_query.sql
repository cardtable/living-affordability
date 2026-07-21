-- Compute average homeowner insurance premium by state
-- and join with property-tax data for a combined burden metric
EXPLAIN ANALYZE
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

DROP INDEX idx_tax_state ON STATE_PROPERTY_TAX_RATE;
DROP INDEX idx_ins_state ON STATE_INSURANCE_TOTALS;

CREATE INDEX idx_ins_state ON STATE_INSURANCE_TOTALS(state_id);
CREATE INDEX idx_tax_state ON STATE_PROPERTY_TAX_RATE(state_id);


-- Compute average homeowner insurance premium by state
-- and join with property-tax data for a combined burden metric
EXPLAIN ANALYZE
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
