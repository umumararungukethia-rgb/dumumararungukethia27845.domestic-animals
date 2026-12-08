-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- INSY 8311 – Database Development with PL/SQL | Phase IV
-- Three reporting views were created in the connected schema during Phase IV.
-- This script verifies their presence and exposes their definitions for evidence.
SET PAGESIZE 100
SET LINESIZE 220
SHOW USER
SHOW CON_NAME
SELECT view_name, text_length FROM user_views
WHERE view_name IN ('VW_COW_MILK_REPORT','VW_FEED_STOCK_SUMMARY','VW_OPEN_FEED_ALERTS')
ORDER BY view_name;
SELECT view_name, text FROM user_views
WHERE view_name IN ('VW_COW_MILK_REPORT','VW_FEED_STOCK_SUMMARY','VW_OPEN_FEED_ALERTS')
ORDER BY view_name;
PROMPT === Query each reporting view ===
SELECT * FROM vw_cow_milk_report FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_feed_stock_summary FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_open_feed_alerts FETCH FIRST 10 ROWS ONLY;
