-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
-- Business question: How does each observation compare with the previous observation ID at the same site? Note: no observation date exists; ID order is not chronological.

SELECT observation_id, source_lab_no, site_code, milk_yield_l_day,
       LAG(milk_yield_l_day) OVER (PARTITION BY site_code ORDER BY observation_id) AS previous_yield_l_day
FROM source_cow_observation
ORDER BY site_code, observation_id;
