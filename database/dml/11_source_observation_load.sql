-- rationCalc Phase IV: preserve source cow observations without inventing farm/cow links
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Course: INSY 8311 – Database Development with PL/SQL
-- Purpose: retain all 96 source observations, including repeated LabN° values.
-- IMPORTANT: LabN° is treated as a source laboratory identifier, NOT a unique COW.COW_TAG.
-- Site codes are retained as source codes, NOT converted into named regions or farms.
-- No source assessment date is available; no date is fabricated.

SET SERVEROUTPUT ON
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME

PROMPT === Create source observation table if it does not already exist ===
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM user_tables
    WHERE table_name = 'SOURCE_COW_OBSERVATION';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE source_cow_observation (
                observation_id       NUMBER(10) NOT NULL,
                source_lab_no        VARCHAR2(30) NOT NULL,
                site_code            VARCHAR2(10),
                source_breed         VARCHAR2(100),
                lactation_stage      VARCHAR2(50),
                weight_kg            NUMBER(8,2),
                milk_yield_l_day     NUMBER(10,3),
                dm_intake_kg_day     NUMBER(10,3),
                dm_capacity_kg_day   NUMBER(10,3),
                water_intake_l_day   NUMBER(10,3),
                water_requirement_l_day NUMBER(10,3),
                me_intake            NUMBER(12,3),
                me_requirement       NUMBER(12,3),
                cp_intake_g_day      NUMBER(12,3),
                cp_requirement_g_day NUMBER(12,3),
                days_in_milk         NUMBER(8),
                CONSTRAINT pk_source_cow_obs PRIMARY KEY (observation_id),
                CONSTRAINT ck_src_obs_weight CHECK (weight_kg IS NULL OR weight_kg > 0),
                CONSTRAINT ck_src_obs_milk CHECK (milk_yield_l_day IS NULL OR milk_yield_l_day >= 0)
            ) TABLESPACE RATIONCALC_DATA
        ]';
        DBMS_OUTPUT.PUT_LINE('Created SOURCE_COW_OBSERVATION.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('SOURCE_COW_OBSERVATION already exists; reusing it.');
    END IF;
END;
/

PROMPT === Replace source observation rows from the cleaned staging view ===
DELETE FROM source_cow_observation;

INSERT INTO source_cow_observation (
    observation_id, source_lab_no, site_code, source_breed, lactation_stage,
    weight_kg, milk_yield_l_day, dm_intake_kg_day, dm_capacity_kg_day,
    water_intake_l_day, water_requirement_l_day, me_intake, me_requirement,
    cp_intake_g_day, cp_requirement_g_day, days_in_milk
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY lab_no, site_code, weight_kg, milk_yield_l_day, days_in_milk
    ),
    lab_no, site_code, breed_name, lactation_stage,
    weight_kg, milk_yield_l_day, dm_intake_kg_day, dm_capacity_kg_day,
    water_intake_l_day, water_requirement_l_day, me_intake, me_requirement,
    cp_intake_g_day, cp_requirement_g_day, days_in_milk
FROM vw_stg_cow_clean
WHERE lab_no IS NOT NULL;

COMMIT;

PROMPT === Source observation load summary ===
SELECT COUNT(*) AS loaded_observations FROM source_cow_observation;

PROMPT === Repeated laboratory identifiers retained ===
SELECT source_lab_no, COUNT(*) AS observation_count
FROM source_cow_observation
GROUP BY source_lab_no
HAVING COUNT(*) > 1
ORDER BY source_lab_no;

PROMPT === Source observation sample ===
SELECT *
FROM (
    SELECT observation_id, source_lab_no, site_code, source_breed,
           lactation_stage, weight_kg, milk_yield_l_day,
           dm_intake_kg_day, dm_capacity_kg_day
    FROM source_cow_observation
    ORDER BY observation_id
)
WHERE ROWNUM <= 10;

PROMPT === End source observation load ===
