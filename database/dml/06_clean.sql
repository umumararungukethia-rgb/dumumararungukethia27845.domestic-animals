-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Non-destructive cleaning layer: preserves raw staging values and exposes typed values.
-- No assessment date or farm identity is fabricated. DMI capacity is kept separate from intake.
CREATE OR REPLACE VIEW vw_stg_cow_clean AS
SELECT
  TRIM(sites) AS site_code,
  TRIM(lab_no) AS lab_no,
  INITCAP(LOWER(TRIM(cow_breed))) AS breed_name,
  CASE WHEN REGEXP_LIKE(TRIM(bodyweight), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(bodyweight)) END AS weight_kg,
  CASE WHEN REGEXP_LIKE(TRIM(current_milk), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(current_milk)) END AS milk_yield_l_day,
  CASE WHEN REGEXP_LIKE(TRIM(dmir_kgdm), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(dmir_kgdm)) END AS dm_intake_kg_day,
  CASE WHEN REGEXP_LIKE(TRIM(dmi_capacity_1), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(dmi_capacity_1)) END AS dm_capacity_kg_day,
  CASE WHEN REGEXP_LIKE(TRIM(water_day), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(water_day)) END AS water_intake_l_day,
  CASE WHEN REGEXP_LIKE(TRIM(water_requirement), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(water_requirement)) END AS water_requirement_l_day,
  CASE WHEN REGEXP_LIKE(TRIM(me_intake), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(me_intake)) END AS me_intake,
  CASE WHEN REGEXP_LIKE(TRIM(me_maint_plus_milk), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(me_maint_plus_milk)) END AS me_requirement,
  CASE WHEN REGEXP_LIKE(TRIM(cp_intake_gr), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(cp_intake_gr)) END AS cp_intake_g_day,
  CASE WHEN REGEXP_LIKE(TRIM(total_required_cp), '^[+-]?[0-9]+([.][0-9]+)?$') THEN TO_NUMBER(TRIM(total_required_cp)) END AS cp_requirement_g_day,
  LOWER(TRIM(lactation_period)) AS lactation_stage,
  CASE WHEN REGEXP_LIKE(TRIM(days_in_milk), '^[0-9]+$') THEN TO_NUMBER(TRIM(days_in_milk)) END AS days_in_milk
FROM stg_raw_survey;

PROMPT === Cleaning/profile summary ===
SELECT COUNT(*) AS rows_total,
       COUNT(lab_no) AS rows_with_lab_no,
       COUNT(weight_kg) AS valid_weight,
       COUNT(milk_yield_l_day) AS valid_milk_yield,
       COUNT(dm_intake_kg_day) AS valid_dm_intake,
       COUNT(water_intake_l_day) AS valid_water_intake,
       COUNT(me_intake) AS valid_me_intake,
       COUNT(cp_intake_g_day) AS valid_cp_intake
FROM vw_stg_cow_clean;
PROMPT === Standardized category values ===
SELECT DISTINCT breed_name FROM vw_stg_cow_clean ORDER BY breed_name;
SELECT DISTINCT lactation_stage FROM vw_stg_cow_clean ORDER BY lactation_stage;
PROMPT === Site codes (not assumed to be named regions) ===
SELECT site_code, COUNT(*) AS rows_per_site
FROM vw_stg_cow_clean GROUP BY site_code ORDER BY site_code;
