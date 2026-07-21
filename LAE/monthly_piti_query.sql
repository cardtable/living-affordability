-- Find average monthly PITI (principal + interest + taxes + insurance)
-- per metro and per state, sorted by affordability
EXPLAIN ANALYZE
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

CREATE INDEX idx_smr_metro ON SCENARIO_METRO_RESULT(metro_id);
CREATE INDEX idx_metro_state ON METRO(state_id);

EXPLAIN ANALYZE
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

ALTER TABLE METRO DROP INDEX idx_metro_state;
ALTER TABLE SCENARIO_METRO_RESULT DROP INDEX idx_smr_metro;