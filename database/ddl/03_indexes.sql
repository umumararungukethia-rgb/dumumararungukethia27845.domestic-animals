-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Create an index on each FK column when no existing index starts with that column.
-- Indexes are stored in RATIONCALC_IDX. Existing suitable indexes are retained.
SET SERVEROUTPUT ON
DECLARE
  v_name VARCHAR2(30);
  v_exists NUMBER;
BEGIN
  FOR r IN (
    SELECT c.table_name, cc.column_name
    FROM user_constraints c
    JOIN user_cons_columns cc
      ON cc.constraint_name=c.constraint_name AND cc.table_name=c.table_name
    WHERE c.constraint_type='R'
    ORDER BY c.table_name, cc.position
  ) LOOP
    SELECT COUNT(*) INTO v_exists
    FROM user_ind_columns ic
    WHERE ic.table_name=r.table_name
      AND ic.column_position=1
      AND ic.column_name=r.column_name;
    IF v_exists=0 THEN
      v_name := SUBSTR('idx_'||LOWER(r.table_name)||'_'||LOWER(r.column_name),1,30);
      EXECUTE IMMEDIATE 'CREATE INDEX '||v_name||' ON '||r.table_name||' ('||r.column_name||') TABLESPACE RATIONCALC_IDX';
      DBMS_OUTPUT.PUT_LINE('CREATED '||v_name||' ON '||r.table_name||'('||r.column_name||')');
    ELSE
      DBMS_OUTPUT.PUT_LINE('EXISTS  '||r.table_name||'('||r.column_name||')');
    END IF;
  END LOOP;
END;
/
PROMPT === Index verification ===
SELECT i.index_name, i.table_name, i.status, i.tablespace_name
FROM user_indexes i ORDER BY i.table_name, i.index_name;
