# Phase IV — Raw Data Quality Report

**Source:** `Data for reviewing (NEW).xlsx`, worksheet `raw data`  
**Metadata:** same workbook, worksheet `Metadata`  
**Project:** rationCalc · **Student:** Umumararungu Kethia (27845) · **Group:** D

| Check | Result |
|---|---:|
| Source rows | 96 |
| Source columns | 49 |
| Missing `LabN°` | 0 |
| Distinct `LabN°` values | 90 |
| Exact duplicate full rows | 0 |
| Site code 1 | 66 rows |
| Site code 2 | 30 rows |
| Breed Cross | 53 rows |
| Breed exotic | 43 rows |

Repeated laboratory tags: 615 occurs 4 times, 618 occurs 2 times, and 622 occurs 3 times. Since the six extra occurrences are not exact duplicate rows and no observation date is supplied, these records must be retained for review rather than deduplicated automatically.

Lactation-stage source values are `pic` (38), `mid` (28), `late` (22) and `Early` (8). Standardise case to `pic`, `mid`, `late`, `early`; retain the abbreviation `pic` until its meaning is confirmed.

The metadata describes site values only with a blank description. Therefore, site codes 1 and 2 cannot be renamed as geographic regions. The cow dataset contains no farm ID or household questionnaire ID, and no crosswalk to the separate household workbook is supplied. As a result, a valid `COW.FARM_ID` mapping cannot currently be derived.

No assessment date field is present. The import date must not be represented as the original observation date. The metadata identifies `DMIR kgDM` as dry matter intake requirement and `DMIcapacity` as dry matter intake capacity; these are different measures. The metabolizable-energy unit is not specified in the supplied metadata.

**Conclusion:** all 96 records can be preserved in staging. Parent/child loading into `COW`, `MILK_LOG` and `NUTRIENT_REQUIREMENT` must wait for a valid farm crosswalk and the missing observation-date / nutrient-measure interpretation. No source records have been fabricated or silently removed.
