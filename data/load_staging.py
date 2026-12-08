"""Load the cow-level Excel source into STG_RAW_SURVEY (all VARCHAR2 columns).
Student: Umumararungu Kethia | ID: 27845 | Group: C
Project: rationCalc | INSY 8311 – Database Development with PL/SQL
Run from project root: python data/load_staging.py
"""
from pathlib import Path
from getpass import getpass
import pandas as pd
import oracledb

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'data' / 'raw' / 'Data for reviewing (NEW).xlsx'
SHEET = 'raw data'
DB_COLUMNS = [
    'SITES','LAB_NO','COW_BREED','COW_AGE_YEARS','PARITY','BODYWEIGHT','MW',
    'DMIR_GR','DMIR_KGDM','GAP_MILK','POTENTIAL_MILK','CURRENT_MILK','CURRENT_MILK_1',
    'PCT_GAP_MILK','WATER_DAY','WATER_REQUIREMENT','GAP_WATER','PCT_WATER_GAP',
    'DAYS_IN_MILK','LACTATION_PERIOD','ASS_CALF_MILK','DM_FEEDS','ME_FEEDS','NDF',
    'DMI_INDEX','DMI_CAPACITY_1','DMI_GAP','PCT_GAP_DMI','ME_INTAKE','ENERGY_MAINTENANCE',
    'ENERGY_MILK_PRODUCTION','ME_MAINT_PLUS_MILK','GAP_ME','PCT_ME_GAP','BODYWEIGHT_1',
    'MW_1','CP_MAINTENANCE','CP_MILK','TOTAL_REQUIRED_CP','DMI_CAPACITY_2','PCT_PROTEIN',
    'PROTEIN_CONTENT_GR_KG','CP_INTAKE_GR','GAP_CP','PCT_CP_GAP','CURRENT_MILK_2',
    'POTENTIAL_MILK_2','GAP_INTAKE','PCT_GAP'
]

def clean_cell(v):
    if pd.isna(v):
        return None
    s = str(v).strip()
    return s if s else None

def main():
    if not SOURCE.exists():
        raise FileNotFoundError(SOURCE)
    df = pd.read_excel(SOURCE, sheet_name=SHEET, dtype=object)
    if len(df.columns) != len(DB_COLUMNS):
        raise ValueError(f'Expected {len(DB_COLUMNS)} columns, found {len(df.columns)}')
    rows = [tuple(clean_cell(v) for v in row) for row in df.itertuples(index=False, name=None)]
    user = input('Oracle username [KETHIA_ADMIN]: ').strip() or 'KETHIA_ADMIN'
    password = getpass('Oracle password: ')
    dsn = 'localhost:1521/d_27845_kethia_rationcalc_db'
    cols = ','.join(DB_COLUMNS)
    binds = ','.join(':'+str(i+1) for i in range(len(DB_COLUMNS)))
    sql = f'INSERT INTO STG_RAW_SURVEY ({cols}) VALUES ({binds})'
    with oracledb.connect(user=user, password=password, dsn=dsn) as conn:
        with conn.cursor() as cur:
            cur.execute('DELETE FROM STG_RAW_SURVEY')
            cur.executemany(sql, rows)
        conn.commit()
        with conn.cursor() as cur:
            cur.execute('SELECT COUNT(*) FROM STG_RAW_SURVEY')
            count = cur.fetchone()[0]
    print(f'Success: loaded {count} rows into KETHIA_ADMIN.STG_RAW_SURVEY.')
    print('Source row count:', len(rows))
    print('Duplicate LAB_NO values are retained for review; no records were silently removed.')

if __name__ == '__main__':
    main()
