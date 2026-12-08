# rationCalc — Domestic Animal Ration Calculator

**Student:** Umumararungu Kethia  
**Student ID:** 27845  
**Group:** C  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Academic year:** 2026–2027

## 1. Project overview

rationCalc is an Oracle Database 21c XE and PL/SQL project intended to support daily ration planning and feed-inventory monitoring for smallholder dairy farms in Rwanda. It organizes farm, cow, breed, milk, feed, nutrient, ration, supplier, purchasing, stock, alert, and audit information.

The database is designed to support:
- structured storage of farm and animal information;
- nutrient and ration calculations through PL/SQL functions and package routines;
- recording feeding and stock movements;
- identification of feeds at or below reorder levels;
- analytical queries for milk yield, feed composition, and stock movement;
- restricted-day controls and audit logging documented in the Phase VI evidence.

## 2. Problem and objectives

The project addresses the practical challenge of matching dairy-cow feed requirements with available feed inventory. Manual calculations and disconnected stock records can make it difficult to identify nutrient gaps, ration costs, and potential stock-outs.

**Main objective:** Develop a relational Oracle database with PL/SQL business logic to support ration calculations, feeding records, and feed-stock monitoring.

**Specific objectives**
1. Design a normalized relational schema for the project's farm, cow, feed, nutrient, ration, and inventory data.
2. load and validate source data using a staging and cleaning workflow.
3. Implement reusable PL/SQL functions, procedures, and a package for ration and inventory operations.
4. Use analytical SQL to examine milk yield, feed quality, and stock movements.
5. Apply database controls and audit evidence for selected restricted operations.
6. Demonstrate a practical innovation that uses the Oracle database as its source of truth.

## 3. Data sources and provenance

The project folder includes the raw Excel workbooks and a dataset card in `data/`. The documented sources include Mendeley Data datasets under CC BY 4.0. Consult:
- `data/README.md`
- `data/dataset_card.md`
- `docs/research/research_log.md`
- `docs/design/data_quality_report.md`

The cow-level workbook in this repository contains 96 data rows, although the referenced publication page describes 111 cows. The project records this discrepancy rather than silently changing the source count. The household workbook and metadata are also retained. Review the dataset card for the exact record and quality counts.

## 4. Database environment

| Setting | Value |
|---|---|
| Oracle version | Oracle Database 21c XE (21.3) |
| PDB service | `D_27845_KETHIA_RATIONCALC_DB` |
| Schema | `KETHIA_ADMIN` |
| Tablespaces | `RATIONCALC_DATA`, `RATIONCALC_IDX`, `RATIONCALC_TEMP` |
| Connection example | `localhost:1521/D_27845_KETHIA_RATIONCALC_DB` |

**Security:** Database passwords are intentionally not included. Configure credentials locally. Do not commit passwords, wallet files, connection strings containing passwords, or private keys.

## 5. Repository map

```text
rationCalc/
├── README.md
├── data/                       raw workbooks, loader, dataset card
├── database/
│   ├── setup/                  PDB, user, tablespace and verification scripts
│   ├── ddl/                    indexes and views
│   ├── dml/                    staging, cleaning and loading scripts
│   └── tests/                  constraints, referential actions and validation
├── docs/
│   ├── research/               research log and references
│   ├── proposal/               project proposal
│   ├── business_process/       process explanation and modeling guidance
│   ├── design/                 ERD, normalization, data dictionary and mappings
│   └── presentation/           presentation and Phase VI report drafts
├── plsql/
│   ├── functions/
│   ├── procedures/
│   ├── packages/
│   └── analytics/
├── queries/                    analysis and execution-plan queries
├── tests/                      Phase V test evidence
├── RATIONCALC_PHASE6_TRACE/    trace, TKPROF and Phase VI evidence
└── screenshots/                database setup evidence
```

## 6. Setup and execution

Run scripts only in a test/local Oracle environment unless you understand their effects. Some setup scripts require SYSDBA privileges and may create or modify a PDB, user, tablespaces, or database settings.

### A. Create and configure the PDB (only if not already created)
Connect as SYSDBA to the CDB and execute scripts in `database/setup/` in the documented order:
1. `01_create_pdb.sql`
2. `02_create_user.sql`
3. `03_tablespaces.sql`
4. `04_archive_log.sql` (CDB-level setting; review before running)
5. `05_verify.sql`
6. `06_em_express.sql` (optional EM Express configuration)

Do not rerun PDB/user/tablespace creation scripts on an existing installation without reviewing them first.

### B. Load and validate data
Connect to the project PDB as `KETHIA_ADMIN`. Review `data/README.md` and `data/load_staging.py`. Execute the relevant DDL and DML scripts in `database/` in the order documented by the Phase IV notes. Run validation scripts in `database/tests/` and inspect the outputs before proceeding.

### C. Create PL/SQL objects
Follow `plsql/RUN_ORDER.md`. Compile the package specification and body, check compilation errors with `SHOW ERRORS`, then run the analytical SQL scripts. The individual functions and procedures are also retained in their respective folders.

### D. Run tests
Use:
- `database/tests/` for schema, constraints, referential actions and data validation;
- `tests/PHASE_V_TEST_RESULTS.md` for the recorded Phase V test outcomes;
- `RATIONCALC_PHASE6_TRACE/phase6_evidence_queries.sql` for Phase VI evidence queries.

The test result documents are records of prior work; rerun the tests on the target PDB to reproduce them.

## 7. PL/SQL functionality

The Phase V package `PKG_RATIONCALC` includes routines for creating ration plans, adding ration items, calculating ration cost/quantity/crude protein/energy, identifying cow lactation stage, recording feeding and stock movements, and generating stock alerts. Related standalone functions and procedures are retained under `plsql/`.

Analytical SQL includes ranking, `LAG`, running totals, and stock-movement analysis. The database package is the intended location for business rules; a user interface should call database routines rather than reimplementing those rules.

## 8. Phase VI — security, restrictions and audit

The Phase VI work recorded in the project evidence includes:
- a restricted-day function that classifies weekdays and dates listed in `HOLIDAY`;
- autonomous audit logging for selected permitted and denied operations;
- row-level and compound-trigger controls on `RATION_ITEM` and `RATION_PLAN`;
- an employee role and test account used to demonstrate restricted privileges;
- SQL trace and TKPROF outputs for two transactions.

The restrictions described here apply to the objects and operations actually implemented; they should not be interpreted as database-wide protection on every table. Public-holiday dates must be maintained in `HOLIDAY`. See the Phase VI report and evidence queries for test details.

## 9. Phase VII — innovation: scheduled stock alerts and dashboard

The scheduled automation configured in the PDB is named `JOB_DAILY_STOCK_ALERTS`. It is configured to run daily at 08:00 and invokes `PKG_RATIONCALC.GENERATE_STOCK_ALERTS`. The recorded manual run succeeded. It created zero new alerts because the test feed already had an open alert, which is consistent with the package's duplicate-open-alert prevention logic.

A Streamlit dashboard was separately prepared to connect to the Oracle PDB and display feed inventory, reorder thresholds, alerts, and Scheduler job/run information. The dashboard source is included at `innovation/app.py`, and the student-supplied live dashboard screenshot is included at `innovation/screenshots/dashboard_live.webp`. The app reads feed inventory, alerts, and Scheduler job/run information from the Oracle PDB. The screenshot shows the connected PDB name, a feed row with stock below its reorder level, and the two inventory charts. Capture a separate Scheduler job/run screenshot and rerun the app from the packaged folder before final submission. See `innovation/README.md` for setup guidance.

## 10. Known limitations and future work

- Confirm source dataset record-count differences with the dataset publisher/instructor and preserve provenance.
- Expand and rerun validation tests against a clean installation of the PDB.
- Extend audit/restricted-day controls to additional tables only where required by business rules.
- Maintain the `HOLIDAY` table with verified official dates.
- Use a least-privilege, read-only Oracle account for dashboard access rather than an administrator account.
- Add automated tests and environment configuration that does not expose credentials.
- Add the final live dashboard screenshot, data-pipeline diagram, and final presentation evidence.

## 11. Academic and technical references

See `docs/research/research_log.md` for the project's source list and APA-style references. Oracle PL/SQL documentation is available at:
https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

## 12. Submission status

This repository consolidates the uploaded Phase 0–V project materials and the Phase VI trace/evidence files. Phase VII documentation scaffolding has been added. Before final submission, verify the checklist in `SUBMISSION_CHECKLIST.md`; in particular, add the actual tested `innovation/app.py`, dashboard screenshots, pipeline diagram, final 10-slide presentation, and any missing Phase VI SQL source scripts. Do not claim that an artifact is complete until it exists and has been tested.
