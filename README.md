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

## Entity Relationship Diagram (ERD)

The following diagram illustrates the rationCalc database structure, including its entities, attributes, primary keys, foreign keys, and relationships.

**ERD Diagram:** (https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=rationCalc_ERD_Improved.drawio&dark=auto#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)

The diagram was prepared and edited using [diagrams.net (Draw.io)](https://app.diagrams.net/).

## 11. Academic and technical references

See `docs/research/research_log.md` for the project's source list and APA-style references. Oracle PL/SQL documentation is available at:
https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

## 12. Submission status

This repository consolidates the uploaded Phase 0–V project materials and the Phase VI trace/evidence files. Phase VII documentation scaffolding has been added. Before final submission, verify the checklist in `SUBMISSION_CHECKLIST.md`; in particular, add the actual tested `innovation/app.py`, dashboard screenshots, pipeline diagram, final 10-slide presentation, and any missing Phase VI SQL source scripts. Do not claim that an artifact is complete until it exists and has been tested.
