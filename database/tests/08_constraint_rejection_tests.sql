-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Controlled invalid UPDATE tests. Each failed statement is rolled back to a savepoint.
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SHOW USER
SHOW CON_NAME

PROMPT === CHECK constraint rejection: CK_NUTRIENT_CODE ===
SAVEPOINT sp_check_test;
UPDATE nutrient SET nutrient_code = 'INVALID' WHERE nutrient_id = 2;
ROLLBACK TO sp_check_test;

PROMPT === UNIQUE constraint rejection: UQ_BREED_NAME ===
SAVEPOINT sp_unique_test;
UPDATE breed SET breed_name = 'Cross' WHERE breed_name = 'Exotic';
ROLLBACK TO sp_unique_test;

PROMPT === PRIMARY KEY rejection: PK_BREED ===
SAVEPOINT sp_pk_test;
UPDATE breed SET breed_id = 1 WHERE breed_id = 2;
ROLLBACK TO sp_pk_test;

PROMPT === NOT NULL rejection: NUTRIENT_NAME ===
SAVEPOINT sp_notnull_test;
UPDATE nutrient SET nutrient_name = NULL WHERE nutrient_id = 1;
ROLLBACK TO sp_notnull_test;

PROMPT === Confirm lookup rows remain unchanged ===
SELECT breed_id, breed_name FROM breed ORDER BY breed_id;
SELECT nutrient_id, nutrient_code, nutrient_name FROM nutrient ORDER BY nutrient_id;

PROMPT === Confirm constraints remain enabled and validated ===
SELECT constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE constraint_name IN ('CK_NUTRIENT_CODE','UQ_BREED_NAME','PK_BREED')
ORDER BY constraint_name;

PROMPT === End of controlled rejection tests ===
