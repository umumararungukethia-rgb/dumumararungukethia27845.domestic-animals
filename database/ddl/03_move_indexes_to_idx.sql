-- rationCalc Phase IV: move existing indexes to RATIONCALC_IDX
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Run as KETHIA_ADMIN in D_27845_KETHIA_RATIONCALC_DB.
-- Rebuilds existing indexes in the dedicated index tablespace; no table data is changed.

SET SERVEROUTPUT ON
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME

DECLARE
    v_sql VARCHAR2(1000);
BEGIN
    FOR r IN (
        SELECT index_name, tablespace_name
        FROM user_indexes
        WHERE tablespace_name <> 'RATIONCALC_IDX'
        ORDER BY index_name
    ) LOOP
        v_sql := 'ALTER INDEX "' || REPLACE(r.index_name, '"', '""') ||
                 '" REBUILD TABLESPACE RATIONCALC_IDX';
        EXECUTE IMMEDIATE v_sql;
        DBMS_OUTPUT.PUT_LINE('MOVED ' || r.index_name ||
                             ' FROM ' || NVL(r.tablespace_name, '(NULL)') ||
                             ' TO RATIONCALC_IDX');
    END LOOP;
END;
/

PROMPT === Verify index tablespace placement ===
SELECT tablespace_name, COUNT(*) AS index_count
FROM user_indexes
GROUP BY tablespace_name
ORDER BY tablespace_name;

PROMPT === Indexes not in RATIONCALC_IDX (expected: no rows) ===
SELECT index_name, table_name, tablespace_name, status
FROM user_indexes
WHERE tablespace_name <> 'RATIONCALC_IDX'
ORDER BY table_name, index_name;
