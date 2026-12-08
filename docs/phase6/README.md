# Phase VI — Security, Audit and Performance Evidence

**Student:** Umumararungu Kethia | **ID:** 27845 | **Group:** C  
**Project:** rationCalc | **Course:** INSY 8311

## Implemented and recorded

- `FN_IS_RESTRICTED_DAY` returns TRUE for Monday–Friday and for dates recorded in `HOLIDAY`; weekends not listed as holidays return FALSE.
- `PR_LOG_AUDIT` uses an autonomous transaction to record selected allowed/denied actions.
- Simple triggers protect `RATION_ITEM`; a compound trigger protects `RATION_PLAN`.
- Employee role `RATIONCALC_EMPLOYEE` and test user `RATION_EMP_TEST` were used to test selected privileges.
- Trace and TKPROF output for two transactions is retained in `RATIONCALC_PHASE6_TRACE/`.

## Scope and caveats

The implemented production triggers cover `RATION_ITEM` and `RATION_PLAN`, not every table. Holiday dates require manual maintenance. A simulated weekend test used a temporary test table and trigger; it should not be described as a production trigger test on a Saturday. The SQL-injection demonstration recorded a numeric type error; the general protection principle is to use bind variables and avoid concatenating untrusted input into dynamic SQL.

## Reproduction

Connect as `KETHIA_ADMIN` to `D_27845_KETHIA_RATIONCALC_DB`. Review `RATIONCALC_PHASE6_TRACE/phase6_evidence_queries.sql` and the Phase VI completion report. Re-run evidence queries and capture fresh screenshots showing the PDB service and results. The trace files are performance evidence, not source code for the triggers.
