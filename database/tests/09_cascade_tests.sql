-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Oracle referential actions: ON DELETE CASCADE / SET NULL / default NO ACTION.
-- Oracle does not support ON UPDATE CASCADE; update referenced keys only through
-- controlled transactions and only where the parent key is not an identity key.
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME
SELECT table_name, constraint_name, delete_rule, status, validated
FROM user_constraints
WHERE constraint_type='R'
ORDER BY table_name, constraint_name;
PROMPT A row with DELETE_RULE=CASCADE is deleted when its parent is deleted.
PROMPT A row with DELETE_RULE=SET NULL has its FK set to NULL; the FK column must permit NULL.
PROMPT A row with DELETE_RULE=NO ACTION blocks parent deletion while children exist.
PROMPT Capture controlled parent/child test transactions in a disposable test schema or after creating rollback-safe test rows.
