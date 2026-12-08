-- rationCalc Phase IV: analytical queries on source observations
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Course: INSY 8311 – Database Development with PL/SQL
-- Uses the 96 source observations loaded into SOURCE_COW_OBSERVATION.

SET PAGESIZE 100
SET LINESIZE 220
SET VERIFY OFF
SHOW USER
SHOW CON_NAME

PROMPT === Q1: Observation count and distinct laboratory identifiers ===
SELECT COUNT(*) AS observation_rows,
       COUNT(DISTINCT source_lab_no) AS distinct_lab_numbers,
       COUNT(*) - COUNT(DISTINCT source_lab_no) AS repeated_identifier_excess
FROM source_cow_observation;

PROMPT === Q2: Observations by site code ===
SELECT site_code, COUNT(*) AS observation_count,
       ROUND(AVG(weight_kg), 2) AS avg_weight_kg,
       ROUND(AVG(milk_yield_l_day), 2) AS avg_milk_l_day
FROM source_cow_observation
GROUP BY site_code
ORDER BY site_code;

PROMPT === Q3: Observations by breed and lactation stage ===
SELECT source_breed, lactation_stage, COUNT(*) AS observation_count,
       ROUND(AVG(weight_kg), 2) AS avg_weight_kg,
       ROUND(AVG(milk_yield_l_day), 2) AS avg_milk_l_day
FROM source_cow_observation
GROUP BY source_breed, lactation_stage
ORDER BY source_breed, lactation_stage;

PROMPT === Q4: Descriptive statistics for milk and weight ===
SELECT COUNT(*) AS valid_rows,
       ROUND(MIN(weight_kg), 2) AS min_weight_kg,
       ROUND(MAX(weight_kg), 2) AS max_weight_kg,
       ROUND(AVG(weight_kg), 2) AS avg_weight_kg,
       ROUND(MIN(milk_yield_l_day), 2) AS min_milk_l_day,
       ROUND(MAX(milk_yield_l_day), 2) AS max_milk_l_day,
       ROUND(AVG(milk_yield_l_day), 2) AS avg_milk_l_day
FROM source_cow_observation;

PROMPT === Q5: Dry matter intake compared with recorded capacity ===
SELECT source_lab_no, site_code, dm_intake_kg_day, dm_capacity_kg_day,
       ROUND(dm_intake_kg_day - dm_capacity_kg_day, 3) AS intake_minus_capacity
FROM source_cow_observation
WHERE dm_intake_kg_day IS NOT NULL
  AND dm_capacity_kg_day IS NOT NULL
ORDER BY intake_minus_capacity DESC;

PROMPT === Q6: Water intake shortfall (requirement minus intake) ===
SELECT source_lab_no, water_intake_l_day, water_requirement_l_day,
       ROUND(water_requirement_l_day - water_intake_l_day, 3) AS water_shortfall_l_day
FROM source_cow_observation
WHERE water_intake_l_day IS NOT NULL
  AND water_requirement_l_day IS NOT NULL
ORDER BY water_shortfall_l_day DESC;

PROMPT === Q7: Energy and crude protein gaps (requirement minus intake) ===
SELECT source_lab_no,
       ROUND(me_requirement - me_intake, 3) AS me_gap,
       ROUND(cp_requirement_g_day - cp_intake_g_day, 3) AS cp_gap_g_day
FROM source_cow_observation
WHERE me_intake IS NOT NULL AND me_requirement IS NOT NULL
  AND cp_intake_g_day IS NOT NULL AND cp_requirement_g_day IS NOT NULL
ORDER BY cp_gap_g_day DESC;

PROMPT === Q8: Repeated laboratory identifiers (not automatically duplicates) ===
SELECT source_lab_no, COUNT(*) AS observation_count,
       COUNT(DISTINCT site_code) AS site_count,
       COUNT(DISTINCT weight_kg) AS distinct_weights,
       COUNT(DISTINCT days_in_milk) AS distinct_days_in_milk
FROM source_cow_observation
GROUP BY source_lab_no
HAVING COUNT(*) > 1
ORDER BY source_lab_no;

PROMPT === Q9: Subquery - observations with milk yield above overall average ===
SELECT source_lab_no, site_code, source_breed, lactation_stage,
       milk_yield_l_day
FROM source_cow_observation
WHERE milk_yield_l_day >
      (SELECT AVG(milk_yield_l_day) FROM source_cow_observation)
ORDER BY milk_yield_l_day DESC;

PROMPT === Q10: Subquery - sites with average milk yield above overall average ===
SELECT site_code, ROUND(AVG(milk_yield_l_day), 2) AS site_avg_milk_l_day
FROM source_cow_observation
GROUP BY site_code
HAVING AVG(milk_yield_l_day) >
       (SELECT AVG(milk_yield_l_day) FROM source_cow_observation)
ORDER BY site_code;

PROMPT === Q11: Missing-value profile ===
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN water_intake_l_day IS NULL THEN 1 ELSE 0 END) AS missing_water_intake,
       SUM(CASE WHEN me_intake IS NULL THEN 1 ELSE 0 END) AS missing_me_intake,
       SUM(CASE WHEN cp_intake_g_day IS NULL THEN 1 ELSE 0 END) AS missing_cp_intake,
       SUM(CASE WHEN milk_yield_l_day IS NULL THEN 1 ELSE 0 END) AS missing_milk_yield
FROM source_cow_observation;

SET VERIFY ON
