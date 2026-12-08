# Data Pipeline Diagram — Phase VII

Create the diagram in diagrams.net (draw.io), export it as `data_pipeline.png`, and save it in this folder. The diagram must represent the actual project workflow and should be authored/verified by the student.

Recommended left-to-right stages:
1. **Raw source data:** Mendeley cow-level and household-level Excel workbooks plus metadata.
2. **Data profiling and design:** inspect source fields, data quality, map fields, normalize UNF → 1NF → 2NF → 3NF, produce ERD/data dictionary.
3. **Oracle environment:** Oracle 21c XE, PDB `D_27845_KETHIA_RATIONCALC_DB`, schema `KETHIA_ADMIN`, data/index/temp tablespaces.
4. **Staging and loading:** Python/Excel staging loader, staging table, SQL cleaning and normalized-table loading.
5. **PL/SQL business logic:** `PKG_RATIONCALC`, functions, procedures, analytical SQL and stock-alert generation.
6. **Security and audit:** restricted-day function, triggers, roles/privileges, audit log and trace evidence.
7. **Innovation:** Oracle Scheduler daily stock-alert job and Streamlit dashboard reading the PDB.
8. **Outputs:** ration calculations, feeding/stock records, inventory alerts, audit evidence and dashboard.

Use arrows to show data flow. Add a small note that the Oracle database is the source of truth and the dashboard reads live database records. Do not imply that the dashboard has been included or tested until `innovation/app.py` and live screenshots have been added.
