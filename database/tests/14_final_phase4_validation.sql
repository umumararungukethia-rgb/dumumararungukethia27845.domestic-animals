-- rationCalc Phase IV final validation
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Course: INSY 8311 - Database Development with PL/SQL
SET SERVEROUTPUT ON
SET PAGESIZE 100
SET LINESIZE 220
SET FEEDBACK ON
SHOW USER
SHOW CON_NAME
PROMPT === TABLE COUNTS ===
SELECT table_name, num_rows FROM user_tables ORDER BY table_name;
PROMPT === CONSTRAINT SUMMARY ===
SELECT constraint_type, status, COUNT(*) total FROM user_constraints GROUP BY constraint_type, status ORDER BY constraint_type, status;
PROMPT === DISABLED OR NOT VALIDATED CONSTRAINTS ===
SELECT constraint_name, table_name, status, validated FROM user_constraints WHERE status <> 'ENABLED' OR validated <> 'VALIDATED';
PROMPT === FOREIGN KEY DELETE RULES ===
SELECT delete_rule, COUNT(*) total FROM user_constraints WHERE constraint_type = 'R' GROUP BY delete_rule ORDER BY delete_rule;
PROMPT === INDEX TABLESPACE SUMMARY ===
SELECT tablespace_name, COUNT(*) total_indexes FROM user_indexes GROUP BY tablespace_name ORDER BY tablespace_name;
PROMPT === INVALID INDEXES ===
SELECT index_name, table_name, status FROM user_indexes WHERE status <> 'VALID';
PROMPT === VIEW INVENTORY ===
SELECT view_name FROM user_views ORDER BY view_name;
PROMPT === INVALID OBJECTS ===
SELECT object_name, object_type, status FROM user_objects WHERE status <> 'VALID' ORDER BY object_type, object_name;
PROMPT === STAGING AND SOURCE OBSERVATION COUNTS ===
SELECT 'STG_RAW_SURVEY' table_name, COUNT(*) total_rows FROM stg_raw_survey UNION ALL SELECT 'SOURCE_COW_OBSERVATION', COUNT(*) FROM source_cow_observation;
PROMPT === LOOKUP COUNTS ===
SELECT 'BREED' table_name, COUNT(*) total_rows FROM breed UNION ALL SELECT 'LACTATION_STAGE', COUNT(*) FROM lactation_stage UNION ALL SELECT 'NUTRIENT', COUNT(*) FROM nutrient;
PROMPT === SOURCE DATA PROFILE ===
SELECT COUNT(*) total_observations, COUNT(DISTINCT source_lab_no) distinct_lab_numbers, COUNT(DISTINCT site_code) distinct_sites, COUNT(DISTINCT breed_name) distinct_breeds, COUNT(DISTINCT lactation_stage_name) distinct_stages FROM source_cow_observation;
PROMPT === DUPLICATE SOURCE IDENTIFIERS ===
SELECT source_lab_no, COUNT(*) observation_count FROM source_cow_observation GROUP BY source_lab_no HAVING COUNT(*) > 1 ORDER BY source_lab_no;
PROMPT === MISSING ANALYTICAL VALUES ===
SELECT COUNT(*) total_rows, SUM(CASE WHEN milk_yield_l_day IS NULL THEN 1 ELSE 0 END) missing_milk, SUM(CASE WHEN dm_intake_kg_day IS NULL THEN 1 ELSE 0 END) missing_dm, SUM(CASE WHEN water_intake_l_day IS NULL THEN 1 ELSE 0 END) missing_water, SUM(CASE WHEN me_intake_mj_day IS NULL THEN 1 ELSE 0 END) missing_me, SUM(CASE WHEN cp_intake_g_day IS NULL THEN 1 ELSE 0 END) missing_cp FROM source_cow_observation;
PROMPT === MILK YIELD BY SITE ===
SELECT site_code, COUNT(*) observations, ROUND(AVG(milk_yield_l_day),2) avg_milk_l_day FROM source_cow_observation GROUP BY site_code ORDER BY site_code;
PROMPT === MILK YIELD BY BREED ===
SELECT breed_name, COUNT(*) observations, ROUND(AVG(milk_yield_l_day),2) avg_milk_l_day FROM source_cow_observation GROUP BY breed_name ORDER BY breed_name;
PROMPT === MILK YIELD BY LACTATION STAGE ===
SELECT lactation_stage_name, COUNT(*) observations, ROUND(AVG(milk_yield_l_day),2) avg_milk_l_day FROM source_cow_observation GROUP BY lactation_stage_name ORDER BY lactation_stage_name;
PROMPT === REPORTING VIEW ROW COUNTS ===
SELECT 'VW_COW_MILK_REPORT' view_name, COUNT(*) total_rows FROM vw_cow_milk_report UNION ALL SELECT 'VW_FEED_STOCK_SUMMARY', COUNT(*) FROM vw_feed_stock_summary UNION ALL SELECT 'VW_OPEN_FEED_ALERTS', COUNT(*) FROM vw_open_feed_alerts UNION ALL SELECT 'VW_STG_COW_CLEAN', COUNT(*) FROM vw_stg_cow_clean;
PROMPT === FINAL VALIDATION COMPLETE ===
