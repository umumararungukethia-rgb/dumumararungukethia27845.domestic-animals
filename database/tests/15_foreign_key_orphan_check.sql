-- rationCalc Phase IV: generic orphan check for single-column foreign keys
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
SET SERVEROUTPUT ON
DECLARE
    v_sql VARCHAR2(4000);
    v_orphans NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== FOREIGN KEY ORPHAN CHECK ===');
    FOR r IN (
        SELECT fk.constraint_name, fk.table_name, fkc.column_name,
               pk.table_name parent_table, pkc.column_name parent_column,
               (SELECT COUNT(*) FROM user_cons_columns x WHERE x.constraint_name = fk.constraint_name AND x.table_name = fk.table_name) column_count
        FROM user_constraints fk
        JOIN user_cons_columns fkc ON fkc.constraint_name = fk.constraint_name AND fkc.table_name = fk.table_name
        JOIN user_constraints pk ON pk.constraint_name = fk.r_constraint_name
        JOIN user_cons_columns pkc ON pkc.constraint_name = pk.constraint_name AND pkc.table_name = pk.table_name AND pkc.position = fkc.position
        WHERE fk.constraint_type = 'R'
        ORDER BY fk.table_name, fk.constraint_name
    ) LOOP
        IF r.column_count = 1 THEN
            v_sql := 'SELECT COUNT(*) FROM ' || r.table_name || ' c WHERE c.' || r.column_name || ' IS NOT NULL AND NOT EXISTS (SELECT 1 FROM ' || r.parent_table || ' p WHERE p.' || r.parent_column || ' = c.' || r.column_name || ')';
            EXECUTE IMMEDIATE v_sql INTO v_orphans;
            DBMS_OUTPUT.PUT_LINE(r.table_name || '.' || r.column_name || ' -> ' || r.parent_table || '.' || r.parent_column || ' | Orphans: ' || v_orphans);
        END IF;
    END LOOP;
END;
/
