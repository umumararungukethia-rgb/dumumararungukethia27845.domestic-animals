-- rationCalc Phase IV: before/after execution-plan comparison
-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Course: INSY 8311 – Database Development with PL/SQL
-- Compares a forced full scan with an indexed lookup on source_lab_no.
-- The index is created in RATIONCALC_IDX.

SET PAGESIZE 100
SET LINESIZE 220
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

PROMPT === BEFORE: full table scan baseline ===
EXPLAIN PLAN SET STATEMENT_ID = 'PH4_BEFORE' FOR
SELECT observation_id, source_lab_no, site_code, milk_yield_l_day
FROM source_cow_observation
WHERE source_lab_no = '615';

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'PH4_BEFORE', 'BASIC +PREDICATE +COST'));

PROMPT === Create index on frequently searched source identifier ===
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM user_indexes
    WHERE index_name = 'IDX_SRC_COW_OBS_LAB';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE INDEX idx_src_cow_obs_lab ' ||
            'ON source_cow_observation(source_lab_no) ' ||
            'TABLESPACE RATIONCALC_IDX';
        DBMS_OUTPUT.PUT_LINE('Created IDX_SRC_COW_OBS_LAB.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('IDX_SRC_COW_OBS_LAB already exists.');
    END IF;
END;
/

PROMPT === AFTER: indexed lookup plan ===
EXPLAIN PLAN SET STATEMENT_ID = 'PH4_AFTER' FOR
SELECT /*+ INDEX(source_cow_observation IDX_SRC_COW_OBS_LAB) */
       observation_id, source_lab_no, site_code, milk_yield_l_day
FROM source_cow_observation
WHERE source_lab_no = '615';

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'PH4_AFTER', 'BASIC +PREDICATE +COST'));

PROMPT === Confirm index location and status ===
SELECT index_name, table_name, status, tablespace_name
FROM user_indexes
WHERE index_name = 'IDX_SRC_COW_OBS_LAB';

PROMPT === Gather table and index statistics ===
BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => USER,
        tabname => 'SOURCE_COW_OBSERVATION',
        cascade => TRUE
    );
END;
/

PROMPT === End execution-plan comparison ===
