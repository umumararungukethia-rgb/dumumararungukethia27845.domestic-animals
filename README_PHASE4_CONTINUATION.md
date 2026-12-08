# Phase IV continuation — execution notes

The Phase IV scripts are provided under `database/ddl`, `database/dml`, `database/tests` and `queries`.

## Execute

1. From the project root, load the raw workbook into the existing 49-column staging table:
   `python data/load_staging.py`
2. In SQL*Plus, connect to `KETHIA_ADMIN` in `D_27845_KETHIA_RATIONCALC_DB` and run:
   - `@database/dml/05_staging_load.sql`
   - `@database/dml/06_clean.sql`
   - `@database/dml/07_load_tables.sql`
   - `@database/ddl/03_indexes.sql`
   - `@database/ddl/04_views.sql`
   - `@database/tests/08_constraint_tests.sql`
   - `@database/tests/09_cascade_tests.sql`
   - `@database/tests/10_validation.sql`
3. Save SQL*Plus screenshots in `screenshots/phase4/` with the PDB visible.

## Important source-data limitation

The supplied cow workbook does not contain a farm identifier, household crosswalk or assessment date. Site values 1 and 2 are not described as geographic regions. The source also distinguishes dry-matter intake requirement from dry-matter intake capacity. Consequently, the scripts preserve and profile all 96 raw records but do not invent `FARM_ID`, survey dates or nutrient values to force-load dependent tables. The outstanding mappings must be supplied by a validated source crosswalk or approved design decision.
