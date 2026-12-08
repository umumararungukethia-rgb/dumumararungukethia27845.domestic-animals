-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Inventory of PK, FK, UQ, CHECK and NOT NULL constraints; invalid-row tests
-- must use actual mandatory columns and preserve existing data.
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME
SELECT table_name, constraint_name, constraint_type, search_condition, status, validated
FROM user_constraints
WHERE constraint_type IN ('P','R','U','C')
ORDER BY table_name, constraint_type, constraint_name;
PROMPT === NOT NULL columns ===
SELECT table_name, column_name, nullable, data_type, data_length
FROM user_tab_columns
WHERE nullable='N'
ORDER BY table_name, column_id;
PROMPT === FK definitions and delete rules ===
SELECT c.table_name, c.constraint_name, c.r_constraint_name, c.delete_rule, c.status, c.validated
FROM user_constraints c WHERE c.constraint_type='R'
ORDER BY c.table_name, c.constraint_name;
PROMPT === Test method ===
PROMPT Use a SAVEPOINT before each deliberately invalid INSERT/UPDATE; record the Oracle error; then ROLLBACK TO SAVEPOINT.
PROMPT Do not run guessed test rows against live data. Populate required parent keys first and use a disposable test key.
