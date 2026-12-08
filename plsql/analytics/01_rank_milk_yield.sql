-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
-- Business question: Which source cow observations have the highest daily milk yield?

SELECT source_lab_no, site_code, source_breed, milk_yield_l_day,
       RANK() OVER (ORDER BY milk_yield_l_day DESC) AS milk_rank
FROM source_cow_observation
ORDER BY milk_rank, source_lab_no;
