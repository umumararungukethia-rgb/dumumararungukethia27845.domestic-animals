-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
-- Business question: What is the cumulative sum of observed milk yield by site, ordered by observation ID? This is not a time trend.

SELECT observation_id, source_lab_no, site_code, milk_yield_l_day,
       SUM(milk_yield_l_day) OVER (PARTITION BY site_code ORDER BY observation_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_milk_yield_l
FROM source_cow_observation
ORDER BY site_code, observation_id;
