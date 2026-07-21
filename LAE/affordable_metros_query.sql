-- For a given user scenario, find metros where the average PITI is under 30% of income
EXPLAIN ANALYZE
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


CREATE INDEX idx_smr_scn ON SCENARIO_METRO_RESULT(scenario_id);
CREATE INDEX idx_scn_user ON SCENARIO(user_id);

-- For a given user scenario, find metros where the average PITI is under 30% of income
EXPLAIN ANALYZE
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
HAVING AVG(r.pti) < 0.3  -- ✅ move condition here
ORDER BY pti_percent ASC
LIMIT 15;

