-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
# Phase V Test Record

**Project:** Domestic Animal Ration Calculator (rationCalc)  
**Student:** Umumararungu Kethia (27845) | **Group:** D  
**PDB:** `D_27845_KETHIA_RATIONCALC_DB`

## Recorded execution results

| Test | Input / operation | Expected | Actual recorded | Result |
|---|---|---|---|---|
| CREATE_RATION_PLAN normal | Cow 2, plan date, NULL status | Create plan; status defaults to Draft | Plan ID 1, Draft | PASS |
| ADD_RATION_ITEM normal | Plan 1, feed 2, 10 kg | Add ration line | 10 kg saved | PASS |
| GET_RATION_COST | Plan 1 | 2,500 RWF | 2,500 | PASS |
| GET_RATION_QUANTITY | Plan 1 | 10 kg | 10 | PASS |
| GET_RATION_CP | Plan 1 | 1.8 kg | 1.8 | PASS |
| GET_RATION_ENERGY | Plan 1 | 90 MJ | 90 | PASS |
| GET_COW_STAGE | Cow 2 | early | early | PASS |
| RECORD_FEEDING | Cow 2/feed 2/plan 1/5 kg | Insert log and reduce stock | Feeding ID 1; OUT movement 5 kg | PASS |
| RECORD_STOCK_MOVEMENT | Feed 2, IN 10 kg | Increase stock and insert movement | Movement ID 2 | PASS |
| RECORD_STOCK_MOVEMENT | Feed 2, OUT 90 kg | Reduce stock and insert movement | Movement ID 3; stock 15 kg | PASS |
| GENERATE_STOCK_ALERTS | Feed 2 stock 15, reorder 20 | Create low-stock alert | 1 alert; shortfall 5 kg | PASS |
| Invalid CREATE_RATION_PLAN | Nonexistent cow | Reject | ORA-20001 | PASS |
| Invalid ADD_RATION_ITEM | Negative quantity | Reject | ORA-20006 | PASS |
| Invalid RECORD_FEEDING | Invalid feed ID | Reject | ORA-20009 | PASS |
| Invalid RECORD_STOCK_MOVEMENT | Movement type XYZ | Reject | ORA-20017 | PASS |
| Rollback proof | SAVEPOINT, temporary IN 25 kg, ROLLBACK TO | Restore stock and movement count | Stock 15 kg; movement count 3 | PASS |

## Additional test coverage still required for full rubric

The assignment requires normal, edge and invalid tests for every procedure and function. The table above records the tests actually observed in the execution transcripts. It does **not** claim that every edge case has been run. Before submission, run and record boundary tests for zero/null quantities, empty ration plans, unknown plan IDs, missing optional plan IDs, repeated open alerts, and each remaining function/procedure error branch. Save SQL*Plus output screenshots with `SHOW CON_NAME` visible.

## Test session setup

```sql
SHOW CON_NAME;
SET SERVEROUTPUT ON;
```

## Compilation verification

```sql
SHOW ERRORS PACKAGE PKG_RATIONCALC;
SHOW ERRORS PACKAGE BODY PKG_RATIONCALC;
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'PKG_RATIONCALC'
ORDER BY object_type;
SELECT COUNT(*) AS compilation_errors
FROM user_errors
WHERE name = 'PKG_RATIONCALC';
```

Recorded result: package and package body VALID; compilation error count 0.
