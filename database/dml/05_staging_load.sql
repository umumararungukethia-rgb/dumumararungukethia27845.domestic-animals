-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- The 49-column all-text staging load is performed by: python data/load_staging.py
-- This script verifies the load and profiles duplicate source tags.
SET PAGESIZE 100
SET LINESIZE 200
PROMPT === Current PDB and schema ===
SHOW USER
SHOW CON_NAME
PROMPT === Staging row count ===
SELECT COUNT(*) AS staging_rows FROM stg_raw_survey;
PROMPT === Missing source identifiers ===
SELECT COUNT(*) AS missing_lab_no FROM stg_raw_survey WHERE TRIM(lab_no) IS NULL;
PROMPT === Duplicate source identifiers (review; do not auto-delete) ===
SELECT TRIM(lab_no) AS lab_no, COUNT(*) AS occurrences
FROM stg_raw_survey
GROUP BY TRIM(lab_no)
HAVING COUNT(*) > 1
ORDER BY TRIM(lab_no);
