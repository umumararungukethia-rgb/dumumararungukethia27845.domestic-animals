-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV validation evidence
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME
PROMPT === Tables ===
SELECT COUNT(*) AS table_count FROM user_tables;
PROMPT === Constraint state ===
SELECT status, validated, COUNT(*) AS constraints
FROM user_constraints GROUP BY status, validated ORDER BY status, validated;
PROMPT === Disabled or not validated constraints (must be zero) ===
SELECT constraint_name, table_name, status, validated
FROM user_constraints
WHERE status <> 'ENABLED' OR validated <> 'VALIDATED'
ORDER BY table_name, constraint_name;
PROMPT === Foreign-key orphan checks ===
SELECT 'COW.FARM_ID -> FARM.FARM_ID' AS relationship, COUNT(*) AS orphan_rows
FROM cow c WHERE NOT EXISTS (SELECT 1 FROM farm f WHERE f.farm_id=c.farm_id)
UNION ALL
SELECT 'COW.BREED_ID -> BREED.BREED_ID', COUNT(*)
FROM cow c WHERE NOT EXISTS (SELECT 1 FROM breed b WHERE b.breed_id=c.breed_id)
UNION ALL
SELECT 'COW.STAGE_ID -> LACTATION_STAGE.STAGE_ID', COUNT(*)
FROM cow c WHERE c.stage_id IS NOT NULL AND NOT EXISTS
 (SELECT 1 FROM lactation_stage s WHERE s.stage_id=c.stage_id);
PROMPT === Indexes and tablespaces ===
SELECT i.index_name, i.table_name, i.status, t.tablespace_name
FROM user_indexes i JOIN user_tables t ON t.table_name=i.table_name
ORDER BY i.table_name, i.index_name;
PROMPT === Views ===
SELECT view_name FROM user_views ORDER BY view_name;
PROMPT === Survey staging ===
SELECT COUNT(*) AS staging_rows FROM stg_raw_survey;
