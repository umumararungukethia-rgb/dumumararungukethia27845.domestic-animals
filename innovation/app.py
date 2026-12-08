import streamlit as st
import pandas as pd
import plotly.express as px
import oracledb
from datetime import datetime

st.set_page_config(
    page_title="rationCalc | Inventory Dashboard",
    page_icon="🌱",
    layout="wide"
)

# ---------------- PAGE STYLE ----------------
st.markdown("""
<style>
    .stApp {background-color: #f5f8f5;}
    h1, h2, h3 {color: #173d2b;}
    div[data-testid="stMetric"] {
        background: white;
        padding: 18px;
        border-radius: 12px;
        border: 1px solid #e1e9e1;
    }
</style>
""", unsafe_allow_html=True)

# ---------------- DATABASE CONNECTION ----------------
st.sidebar.title("🌱 rationCalc")
st.sidebar.caption("Domestic Animal Ration Calculator")
st.sidebar.divider()
st.sidebar.subheader("Oracle Database Connection")

with st.sidebar.form("database_connection"):
    username = st.text_input("Database username", value="KETHIA_ADMIN")
    password = st.text_input("Database password", type="password")
    host = st.text_input("Host", value="localhost")
    port = st.text_input("Port", value="1521")
    service = st.text_input(
        "PDB service name",
        value="D_27845_KETHIA_RATIONCALC_DB"
    )
    connect_button = st.form_submit_button("Connect to Oracle")

if connect_button:
    st.session_state.db_config = {
        "username": username,
        "password": password,
        "dsn": f"{host}:{port}/{service}"
    }

if "db_config" not in st.session_state:
    st.title("🌱 rationCalc Inventory Dashboard")
    st.info("Enter your Oracle database credentials in the sidebar to connect.")
    st.stop()

# ---------------- DATABASE QUERY HELPER ----------------
def query_df(connection, sql):
    """Execute a SELECT query and return its rows as a pandas DataFrame."""
    cursor = connection.cursor()
    try:
        cursor.execute(sql)
        columns = [column[0] for column in cursor.description]
        rows = cursor.fetchall()
        return pd.DataFrame(rows, columns=columns)
    finally:
        cursor.close()

# ---------------- DATABASE QUERIES ----------------
def load_dashboard_data(username, password, dsn):
    """Read current dashboard data from the connected Oracle PDB."""
    connection = oracledb.connect(
        user=username,
        password=password,
        dsn=dsn
    )
    try:
        pdb = query_df(
            connection,
            "SELECT SYS_CONTEXT('USERENV','CON_NAME') AS PDB_NAME FROM DUAL"
        )

        feeds = query_df(connection, """
            SELECT FEED_ID, FEED_NAME, FEED_CATEGORY,
                   STOCK_KG, REORDER_LEVEL_KG, UNIT_COST_RWF
            FROM FEED
            ORDER BY FEED_NAME
        """)

        alerts = query_df(connection, """
            SELECT A.ALERT_ID, A.FEED_ID, F.FEED_NAME,
                   A.ALERT_DATE, A.SHORTFALL_KG, A.STATUS
            FROM ALERT A
            JOIN FEED F ON F.FEED_ID = A.FEED_ID
            ORDER BY A.ALERT_DATE DESC
        """)

        jobs = query_df(connection, """
            SELECT JOB_NAME, ENABLED, STATE, REPEAT_INTERVAL
            FROM USER_SCHEDULER_JOBS
            WHERE JOB_NAME = 'JOB_DAILY_STOCK_ALERTS'
        """)

        history = query_df(connection, """
            SELECT LOG_DATE, STATUS, ERROR#, ADDITIONAL_INFO
            FROM USER_SCHEDULER_JOB_RUN_DETAILS
            WHERE JOB_NAME = 'JOB_DAILY_STOCK_ALERTS'
            ORDER BY LOG_DATE DESC
            FETCH FIRST 10 ROWS ONLY
        """)

        return pdb, feeds, alerts, jobs, history
    finally:
        connection.close()

config = st.session_state.db_config

try:
    pdb, feeds, alerts, jobs, history = load_dashboard_data(
        config["username"],
        config["password"],
        config["dsn"]
    )
except Exception as error:
    st.error(f"Database connection or query failed: {error}")
    st.info("Check your username, password, PDB service and database availability.")
    st.stop()

# ---------------- HEADER ----------------
st.title("🌱 rationCalc")
st.subheader("Feed Inventory & Smart Stock Alert Dashboard")

pdb_name = str(pdb.iloc[0]["PDB_NAME"]) if not pdb.empty else "Unknown"
st.caption(
    f"Connected to: {pdb_name} | "
    f"Last refreshed: {datetime.now().strftime('%d %b %Y, %H:%M:%S')}"
)

if st.button("🔄 Refresh dashboard"):
    st.rerun()

# ---------------- METRICS ----------------
total_feeds = len(feeds)
open_alerts = int(
    (alerts["STATUS"].astype(str).str.upper() == "OPEN").sum()
) if not alerts.empty else 0
low_stock = int(
    (feeds["STOCK_KG"] <= feeds["REORDER_LEVEL_KG"]).sum()
) if not feeds.empty else 0
total_shortfall = float(
    alerts.loc[
        alerts["STATUS"].astype(str).str.upper() == "OPEN",
        "SHORTFALL_KG"
    ].fillna(0).sum()
) if not alerts.empty else 0.0

c1, c2, c3, c4 = st.columns(4)
c1.metric("Total feed types", total_feeds)
c2.metric("Open stock alerts", open_alerts)
c3.metric("Low-stock feeds", low_stock)
c4.metric("Total open shortfall", f"{total_shortfall:,.2f} kg")

st.divider()

# ---------------- INVENTORY ----------------
st.subheader("📦 Feed Inventory")

inventory = feeds.copy()
if not inventory.empty:
    inventory["STOCK STATUS"] = inventory.apply(
        lambda row: "LOW STOCK"
        if row["STOCK_KG"] <= row["REORDER_LEVEL_KG"]
        else "AVAILABLE",
        axis=1
    )
else:
    inventory["STOCK STATUS"] = pd.Series(dtype="object")

st.dataframe(
    inventory,
    width="stretch",
    hide_index=True
)

# ---------------- CHARTS ----------------
left, right = st.columns(2)

with left:
    st.subheader("Stock vs Reorder Level")
    if not feeds.empty:
        chart_data = feeds.melt(
            id_vars=["FEED_NAME"],
            value_vars=["STOCK_KG", "REORDER_LEVEL_KG"],
            var_name="Stock measure",
            value_name="Quantity (kg)"
        )
        fig = px.bar(
            chart_data,
            x="FEED_NAME",
            y="Quantity (kg)",
            color="Stock measure",
            barmode="group",
            title="Current inventory compared with reorder levels"
        )
        st.plotly_chart(fig, width="stretch")
    else:
        st.info("No feed records found.")

with right:
    st.subheader("Inventory Status")
    if not feeds.empty:
        status_counts = inventory["STOCK STATUS"].value_counts().reset_index()
        status_counts.columns = ["Status", "Number of feeds"]
        fig = px.pie(
            status_counts,
            names="Status",
            values="Number of feeds",
            hole=0.45
        )
        st.plotly_chart(fig, width="stretch")
    else:
        st.info("No inventory data available.")

# ---------------- ALERTS ----------------
st.divider()
st.subheader("🚨 Stock Alerts")

if not alerts.empty:
    st.dataframe(alerts, width="stretch", hide_index=True)
else:
    st.success("No stock alerts recorded.")

# ---------------- SCHEDULER ----------------
st.divider()
st.subheader("⚙️ Automated Stock Monitoring")

if not jobs.empty:
    st.dataframe(jobs, width="stretch", hide_index=True)
else:
    st.warning("The scheduled stock-alert job was not found.")

st.markdown("**Recent scheduler executions**")

if not history.empty:
    st.dataframe(history, width="stretch", hide_index=True)
else:
    st.info("No scheduler execution history available.")

st.divider()
st.caption("rationCalc | Oracle Database 21c | Streamlit | Academic project")
