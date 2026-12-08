-- rationCalc Phase IV: controlled referential-action demonstrations
-- Student: Umumararungu Kethia | ID: 27845 | Group D
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Run as KETHIA_ADMIN in D_27845_KETHIA_RATIONCALC_DB.
-- All test data is rolled back to the savepoint at the end.

SET SERVEROUTPUT ON
SET FEEDBACK ON
SET VERIFY OFF

PROMPT === Confirm schema and PDB ===
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS CON_NAME FROM dual;

SAVEPOINT phase4_ref_action_test;

PROMPT === Create temporary parent and child records ===

INSERT INTO region (region_id, region_name, altitude_class)
VALUES (990001, 'PHASE4_TEST_REGION', 'Lowland');

INSERT INTO farm (farm_id, region_id, farm_code, land_size_ha, herd_size)
VALUES (990001, 990001, 'PHASE4_TEST_FARM', 1, 1);

INSERT INTO lactation_stage (stage_id, stage_name)
VALUES (990001, 'phase4_test_stage');

INSERT INTO cow (cow_id, farm_id, breed_id, stage_id, cow_tag, weight_kg, birth_date)
VALUES (990001, 990001, 1, 990001, 'PHASE4_TEST_COW', 400, DATE '2022-01-01');

INSERT INTO feed
    (feed_id, feed_name, feed_category, dm_percent, cp_percent,
     me_mj_per_kg, unit_cost_rwf, stock_kg, reorder_level_kg)
VALUES
    (990001, 'PHASE4_TEST_FEED', 'Roughage', 90, 12,
     8, 100, 50, 5);

INSERT INTO supplier (supplier_id, supplier_name, contact_phone)
VALUES (990001, 'PHASE4_TEST_SUPPLIER', NULL);

INSERT INTO feed_supplier (feed_id, supplier_id, supply_price_rwf)
VALUES (990001, 990001, 100);

PROMPT === CASCADE: deleting FEED should delete its FEED_SUPPLIER row ===

SELECT COUNT(*) AS CHILD_ROWS_BEFORE
FROM feed_supplier WHERE feed_id = 990001;

DELETE FROM feed WHERE feed_id = 990001;

SELECT COUNT(*) AS CHILD_ROWS_AFTER_CASCADE
FROM feed_supplier WHERE feed_id = 990001;

PROMPT === SET NULL: deleting LACTATION_STAGE should null COW.STAGE_ID ===

SELECT cow_id, stage_id FROM cow WHERE cow_id = 990001;

DELETE FROM lactation_stage WHERE stage_id = 990001;

SELECT cow_id, stage_id FROM cow WHERE cow_id = 990001;

PROMPT === NO ACTION: deleting FARM with a child COW should be rejected ===

BEGIN
    DELETE FROM farm WHERE farm_id = 990001;
    DBMS_OUTPUT.PUT_LINE('UNEXPECTED: FARM delete succeeded.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2292 THEN
            DBMS_OUTPUT.PUT_LINE('EXPECTED: ORA-02292 - child record exists; NO ACTION blocks FARM deletion.');
        ELSE
            RAISE;
        END IF;
END;
/

PROMPT === Verify temporary test records before rollback ===

SELECT COUNT(*) AS TEST_REGION_ROWS FROM region WHERE region_id = 990001;
SELECT COUNT(*) AS TEST_FARM_ROWS FROM farm WHERE farm_id = 990001;
SELECT COUNT(*) AS TEST_COW_ROWS FROM cow WHERE cow_id = 990001;
SELECT COUNT(*) AS TEST_SUPPLIER_ROWS FROM supplier WHERE supplier_id = 990001;

PROMPT === Roll back every test record and change ===

ROLLBACK TO phase4_ref_action_test;

PROMPT === Confirm test records were removed by rollback ===

SELECT COUNT(*) AS REGION_TEST_ROWS_AFTER_ROLLBACK FROM region WHERE region_id = 990001;
SELECT COUNT(*) AS FARM_TEST_ROWS_AFTER_ROLLBACK FROM farm WHERE farm_id = 990001;
SELECT COUNT(*) AS COW_TEST_ROWS_AFTER_ROLLBACK FROM cow WHERE cow_id = 990001;
SELECT COUNT(*) AS FEED_TEST_ROWS_AFTER_ROLLBACK FROM feed WHERE feed_id = 990001;
SELECT COUNT(*) AS SUPPLIER_TEST_ROWS_AFTER_ROLLBACK FROM supplier WHERE supplier_id = 990001;

PROMPT === Referential-action demonstrations complete; original data preserved ===

SET VERIFY ON
