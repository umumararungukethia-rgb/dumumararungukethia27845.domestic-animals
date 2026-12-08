# Phase IV — Normalization to Third Normal Form (3NF)

**Project:** Domestic Animal Ration Calculator (rationCalc)  
**Student:** Umumararungu Kethia (27845) · **Group:** D  
**Course:** INSY 8311 – Database Development with PL/SQL

## UNF — original source structure

The cow-level workbook contains 96 rows and 49 columns. A row contains a cow laboratory tag, site code, breed, body weight, lactation information, milk production, and multiple nutrition-related measures in a wide record. Nutritional measures are not all interchangeable: the source separately records dry-matter intake requirement (`DMIR kgDM`), dry-matter intake capacity (`DMIcapacity (kgDM)` / `DMIcapacity(kgDM)`), water intake and requirement, metabolizable-energy intake and requirement, and crude-protein intake and requirement.

## 1NF — atomic attributes

The raw staging table stores each source column as one atomic VARCHAR2 value and retains the original 49-column row for traceability. A normalized analytical representation can place nutrient observations in separate rows keyed by cow, nutrient and assessment date. However, the source workbook contains no assessment-date column, so a true dated observation key cannot be populated from source evidence. `SYSDATE` would represent import time, not the survey observation date, and must not be mislabelled as the latter.

## 2NF — remove partial dependencies

Cow descriptors (tag, weight, breed and lactation stage) belong to the cow entity. Nutrient-specific measures belong to a separate associative/fact entity referencing a cow and nutrient. Breed and stage descriptions are held in lookup tables. A nutrient fact should only be loaded when the source provides an unambiguous intake and requirement pair in known units.

## 3NF — remove transitive dependencies

The physical design separates `REGION`, `FARM`, `BREED`, `LACTATION_STAGE`, `COW`, `NUTRIENT`, `NUTRIENT_REQUIREMENT` and `MILK_LOG`. Application entities remain separated for feed, suppliers, purchasing, stock, ration plans, feeding, alerts and logs. Descriptive lookup attributes are not duplicated in dependent fact tables.

## Source-specific decisions and limitations

- `sites` contains codes 1 and 2. The supplied metadata gives no description for `sites`; these values are not treated as region names.
- The cow workbook contains no farm/household identifier and no mapping from `LabN°` to the separate household questionnaire identifier. A cow-to-farm FK cannot be populated truthfully from this workbook alone.
- `LabN°` has 90 distinct values across 96 rows. Tags 615, 618 and 622 occur multiple times. There are zero exact duplicate full rows. These are retained in staging and are not deleted without a source explanation.
- `DMIR kgDM` is described in the metadata as dry matter intake requirement. `DMIcapacity` is described as dry matter intake capacity. Capacity must not be substituted for requirement, nor treated as intake. The source's DM intake field/pair requires interpretation before loading `NUTRIENT_REQUIREMENT`.
- Water is described as daily intake/requirement. Crude protein intake is in grams and total required crude protein is given. The supplied metadata does not state the unit for metabolizable energy; do not invent one.
- The metadata labels `pic` as a lactation-period value but does not expand the abbreviation. Preserve `pic` as a source category pending confirmation rather than silently expanding it.
- `currentmilk` is the current milk production field. `Peakmilk` / `Pot. milk` is not current yield.

## Loading policy

Load all raw rows into `STG_RAW_SURVEY` first. Clean into a typed view while retaining staging unchanged. Seed only lookup values supported by source evidence. Do not fabricate region names, farm identities, assessment dates, or nutrient units. Record unresolved mappings as data-quality limitations and complete dependent fact loads when the correct source mapping is available.
