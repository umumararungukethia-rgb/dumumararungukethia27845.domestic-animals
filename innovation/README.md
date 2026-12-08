# Phase VII Innovation — Scheduled Stock Monitoring and Streamlit Dashboard

**Student:** Umumararungu Kethia | **ID:** 27845 | **Group:** C

## Innovation components

1. **Oracle Scheduler automation:** `JOB_DAILY_STOCK_ALERTS` runs daily at 08:00 and calls `PKG_RATIONCALC.GENERATE_STOCK_ALERTS`.
2. **Streamlit dashboard:** a Python interface intended to read live feed inventory, alerts, and Scheduler job history from the project's Oracle PDB.

## Database configuration

- Oracle service: `localhost:1521/D_27845_KETHIA_RATIONCALC_DB`
- Schema used during development: `KETHIA_ADMIN`
- Python packages: `streamlit`, `pandas`, `plotly`, `oracledb`

Never place the database password in source code, README files, screenshots, or Git history. For a proper deployment, create a dedicated least-privilege read-only account for the dashboard.

## Run the dashboard

From this directory, from this directory:

```bash
python -m pip install streamlit pandas plotly oracledb
python -m streamlit run app.py
```

Open `http://localhost:8501` in a browser. Enter the local database connection details in the app's connection form. Confirm that the PDB name and actual feed/alert rows are displayed.

## Recorded Scheduler test

The job `JOB_DAILY_STOCK_ALERTS` was enabled and configured with daily frequency at 08:00. A manual `DBMS_SCHEDULER.RUN_JOB` execution completed successfully (`SUCCEEDED`, error number 0). The procedure reported zero new alerts because the test feed already had an open alert; duplicate open alerts are intentionally avoided.

## Included evidence

- `app.py` — dashboard source code based on the code supplied for the project, with database query handling and compatibility cleanups.
- `screenshots/dashboard_live.webp` — screenshot supplied by the student showing the connected dashboard, feed inventory, stock-versus-reorder chart, and inventory status chart.

## Evidence still to add

- `screenshots/scheduler_job.png` — screenshot showing the enabled Scheduler job and successful run details.
- A fresh run of `app.py` after copying it to the project folder, confirming all dashboard sections load from the Oracle PDB.

Do not present screenshots of static/sample data as a live database demonstration.
