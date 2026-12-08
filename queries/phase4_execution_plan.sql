-- Project: rationCalc | Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Run in SQL*Plus or SQL Developer after survey target tables have been populated.
SET AUTOTRACE TRACEONLY EXPLAIN
SELECT c.cow_id, c.cow_tag, f.farm_code, b.breed_name
FROM cow c JOIN farm f ON f.farm_id=c.farm_id
JOIN breed b ON b.breed_id=c.breed_id
WHERE c.cow_tag='224';
SET AUTOTRACE OFF
-- Compare with an equivalent query before/after creating the relevant FK/search indexes.
