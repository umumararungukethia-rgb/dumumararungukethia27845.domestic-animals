-- rationCalc Phase IV: corrected final validation
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME

PROMPT === Tables ===
SELECT COUNT(*) AS table_count FROM user_tables;

PROMPT === Constraint state ===
SELECT status, validated, COUNT(*) AS constraints
FROM user_constraints
GROUP BY status, validated
ORDER BY status, validated;

PROMPT === Disabled or unvalidated constraints (expected: no rows) ===
SELECT constraint_name, table_name, status, validated
FROM user_constraints
WHERE status <> 'ENABLED' OR validated <> 'VALIDATED'
ORDER BY table_name, constraint_name;

PROMPT === Foreign-key orphan checks ===
SELECT 'COW.FARM_ID -> FARM.FARM_ID' AS relationship, COUNT(*) AS orphan_rows
FROM cow c
WHERE NOT EXISTS (SELECT 1 FROM farm f WHERE f.farm_id = c.farm_id)
UNION ALL
SELECT 'COW.BREED_ID -> BREED.BREED_ID', COUNT(*)
FROM cow c
WHERE NOT EXISTS (SELECT 1 FROM breed b WHERE b.breed_id = c.breed_id)
UNION ALL
SELECT 'COW.STAGE_ID -> LACTATION_STAGE.STAGE_ID', COUNT(*)
FROM cow c
WHERE c.stage_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM lactation_stage s WHERE s.stage_id = c.stage_id)
UNION ALL
SELECT 'MILK_LOG.COW_ID -> COW.COW_ID', COUNT(*)
FROM milk_log m
WHERE NOT EXISTS (SELECT 1 FROM cow c WHERE c.cow_id = m.cow_id)
UNION ALL
SELECT 'NUTRIENT_REQUIREMENT.COW_ID -> COW.COW_ID', COUNT(*)
FROM nutrient_requirement n
WHERE NOT EXISTS (SELECT 1 FROM cow c WHERE c.cow_id = n.cow_id)
UNION ALL
SELECT 'NUTRIENT_REQUIREMENT.NUTRIENT_ID -> NUTRIENT.NUTRIENT_ID', COUNT(*)
FROM nutrient_requirement n
WHERE NOT EXISTS (SELECT 1 FROM nutrient x WHERE x.nutrient_id = n.nutrient_id);

PROMPT === Indexes: actual index tablespace (not table tablespace) ===
SELECT index_name, table_name, status, tablespace_name
FROM user_indexes
ORDER BY table_name, index_name;

PROMPT === Index counts by tablespace ===
SELECT tablespace_name, COUNT(*) AS index_count
FROM user_indexes
GROUP BY tablespace_name
ORDER BY tablespace_name;

PROMPT === Views ===
SELECT view_name FROM user_views ORDER BY view_name;

PROMPT === Staging row count ===
SELECT COUNT(*) AS staging_rows FROM stg_raw_survey;

PROMPT === Lookup row counts ===
SELECT 'BREED' table_name, COUNT(*) row_count FROM breed
UNION ALL SELECT 'LACTATION_STAGE', COUNT(*) FROM lactation_stage
UNION ALL SELECT 'NUTRIENT', COUNT(*) FROM nutrient
UNION ALL SELECT 'FARM', COUNT(*) FROM farm
UNION ALL SELECT 'COW', COUNT(*) FROM cow
UNION ALL SELECT 'MILK_LOG', COUNT(*) FROM milk_log
UNION ALL SELECT 'NUTRIENT_REQUIREMENT', COUNT(*) FROM nutrient_requirement;
