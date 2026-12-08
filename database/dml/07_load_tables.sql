-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Seed verified survey lookup values only. Do not invent FARM_ID or ASSESSED_ON.
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

-- BREED: values observed in source workbook.
MERGE INTO breed b USING (
  SELECT DISTINCT INITCAP(LOWER(TRIM(cow_breed))) AS breed_name
  FROM stg_raw_survey WHERE TRIM(cow_breed) IS NOT NULL
) s ON (UPPER(b.breed_name)=UPPER(s.breed_name))
WHEN NOT MATCHED THEN INSERT (breed_name) VALUES (s.breed_name);

-- LACTATION_STAGE: standardise case; preserve source category 'pic' pending
-- confirmation of its full scientific meaning in the dataset documentation.
MERGE INTO lactation_stage l USING (
  SELECT DISTINCT LOWER(TRIM(lactation_period)) AS stage_name
  FROM stg_raw_survey WHERE TRIM(lactation_period) IS NOT NULL
) s ON (LOWER(l.stage_name)=s.stage_name)
WHEN NOT MATCHED THEN INSERT (stage_name) VALUES (s.stage_name);

-- Nutrient units are grounded in the source metadata. ME unit is not stated
-- in the supplied metadata, so ME is not seeded. DMIR is labelled as a
-- requirement and DMI capacity is not an intake; do not guess the DM pair.
MERGE INTO nutrient n USING (
  SELECT 'WATER' nutrient_code, 'Water' nutrient_name, 'L/day' unit FROM dual UNION ALL
  SELECT 'CP', 'Crude protein', 'g/day' FROM dual UNION ALL
  SELECT 'DM', 'Dry matter', 'kg DM/day' FROM dual
) s ON (n.nutrient_code=s.nutrient_code)
WHEN NOT MATCHED THEN INSERT (nutrient_code,nutrient_name,unit)
VALUES (s.nutrient_code,s.nutrient_name,s.unit);

COMMIT;
PROMPT === Lookup rows loaded ===
SELECT * FROM breed ORDER BY breed_id;
SELECT * FROM lactation_stage ORDER BY stage_id;
SELECT * FROM nutrient ORDER BY nutrient_id;
PROMPT FARM/COW/MILK_LOG/NUTRIENT_REQUIREMENT load intentionally held until a valid household-to-cow farm key and observation date are available.
