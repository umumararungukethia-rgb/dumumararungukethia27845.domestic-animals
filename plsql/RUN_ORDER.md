-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
# Phase V run order

Run in SQL*Plus as `KETHIA_ADMIN` while connected to `D_27845_KETHIA_RATIONCALC_DB`.

1. `@plsql/packages/01_pkg_rationcalc_spec.sql`
2. `@plsql/packages/02_pkg_rationcalc_body.sql`
3. Run `SHOW ERRORS PACKAGE PKG_RATIONCALC;` and `SHOW ERRORS PACKAGE BODY PKG_RATIONCALC;`
4. Run `plsql/analytics/01` through `05` in order.
5. Use `tests/PHASE_V_TEST_RESULTS.md` as the record of previously executed tests; rerun additional edge tests before final submission.

If SQL*Plus cannot resolve relative paths, change directory to the project root first or use the full path to the script.
