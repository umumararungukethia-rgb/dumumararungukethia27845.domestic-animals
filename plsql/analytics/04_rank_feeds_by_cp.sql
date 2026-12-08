-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
-- Business question: Which currently recorded feed has the highest crude-protein percentage?

SELECT feed_id, feed_name, cp_percent,
       DENSE_RANK() OVER (ORDER BY cp_percent DESC) AS protein_rank
FROM feed
ORDER BY protein_rank, feed_name;
