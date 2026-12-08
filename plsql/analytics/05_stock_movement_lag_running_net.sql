-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
-- Business question: What was the previous movement for each feed, and what is its cumulative net stock movement? Movement ID provides ordering, not a guaranteed timestamp order.

SELECT movement_id, feed_id, movement_type, qty_kg, movement_date,
       LAG(qty_kg) OVER (PARTITION BY feed_id ORDER BY movement_id) AS previous_movement_kg,
       SUM(CASE WHEN movement_type = 'IN' THEN qty_kg
                WHEN movement_type = 'OUT' THEN -qty_kg ELSE 0 END)
         OVER (PARTITION BY feed_id ORDER BY movement_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_net_movement_kg
FROM stock_movement
ORDER BY feed_id, movement_id;
