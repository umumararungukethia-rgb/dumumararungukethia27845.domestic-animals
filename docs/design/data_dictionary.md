# Phase IV — Final ERD and Physical Data Dictionary

**Project:** Domestic Animal Ration Calculator (rationCalc)  
**Student:** Umumararungu Kethia (27845)  
**Group:** D  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Oracle target:** Oracle Database 21c  

> This document upgrades the Phase II logical design for Phase IV. It retains the 21 entities and the relationships already approved in the project. Physical data types, sizes, named constraints, defaults and delete actions are proposed below. Confirm the raw column mappings and any instructor-required changes before executing the DDL.

## 1. Table design and justification

The design contains 21 tables. Eight survey-derived tables store the cow/household observations and lookup values. The remaining thirteen application tables support feed catalogue, supplier purchasing, stock control, ration plans, feeding records, alerts and system logs. Application tables will initially require seed or user-entered data because they are not supplied by the survey.

### Normalization to Third Normal Form (3NF)

- **UNF to 1NF:** The source cow survey contains repeated nutrient-specific column groups (intake, requirement and gap). The repeated groups are represented as separate rows in `NUTRIENT_REQUIREMENT`, one row per cow, nutrient and assessment date. The derived gap is not stored because it is requirement minus intake. Each field contains one value.
- **1NF to 2NF:** The composite key of `NUTRIENT_REQUIREMENT` is (`cow_id`, `nutrient_id`, `assessed_on`). Cow attributes such as weight, breed, farm and lactation stage depend on the cow, not on the entire composite key, so they are stored in `COW` and related lookup tables. Milk yield is stored separately in `MILK_LOG` because it is a dated observation.
- **2NF to 3NF:** Descriptive attributes of region, breed, lactation stage and nutrient are stored in their own lookup tables. `FARM` stores household-level attributes; `COW` references the farm. This avoids transitive dependencies such as cow → farm → region description. The operational tables similarly separate supplier, feed, order header, order line, ration header and ration line.
- **Junction tables:** `NUTRIENT_REQUIREMENT`, `FEED_SUPPLIER`, `PURCHASE_ORDER_ITEM` and `RATION_ITEM` resolve many-to-many relationships. Their composite keys prevent duplicate pairings for the same parent combination (with assessment date included where applicable).
- **Derived values:** Nutrient gap, ration totals and other calculated results should be calculated in queries/PLSQL rather than redundantly stored unless a later business requirement explicitly needs a historical snapshot.

### Key strategy

Surrogate `NUMBER(10)` identity keys are used for most master and transaction tables because survey codes, names and business attributes may change and should not be used as internal references. Natural/composite keys are retained where they identify a relationship or date uniquely: `NUTRIENT_REQUIREMENT (cow_id, nutrient_id, assessed_on)`, `FEED_SUPPLIER (feed_id, supplier_id)`, `PURCHASE_ORDER_ITEM (po_id, feed_id)`, `RATION_ITEM (plan_id, feed_id)`, and `HOLIDAY (holiday_date)`. Unique constraints protect business identifiers such as `farm_code`, `cow_tag`, names and nutrient codes.

## 2. Table-by-table data dictionary

| Table | Purpose / why it exists | 3NF and key justification |
|---|---|---|
| `REGION` (survey-derived) | Agro-ecological region where a farm is located (lookup). | Lookup relation stores one description per code/name; dependent facts reference its key. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `FARM` (survey-derived) | A smallholder farm or household that keeps cows. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `BREED` (survey-derived) | Cow breed type (lookup). | Lookup relation stores one description per code/name; dependent facts reference its key. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `LACTATION_STAGE` (survey-derived) | Lactation period of a cow (lookup). | Lookup relation stores one description per code/name; dependent facts reference its key. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `COW` (survey-derived) | One lactating cow. This is what one record of the cow-level survey describes. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `NUTRIENT` (survey-derived) | Nutrient that is measured: dry matter, water, crude protein, metabolisable energy (lookup). | Lookup relation stores one description per code/name; dependent facts reference its key. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `NUTRIENT_REQUIREMENT` (survey-derived) | Daily intake and requirement of one nutrient for one cow on one assessment date (junction between COW and NUTRIENT). The gap is requirement minus intake and is calculated, not stored. | Junction/associative table resolves a many-to-many relationship; non-key attributes describe the full composite key. Composite key identifies each distinct relationship row; no extra surrogate key is needed. |
| `MILK_LOG` (survey-derived) | Milk yield of a cow on a date. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `FEED` (application-managed) | A feed resource with its composition, price and stock level. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `SUPPLIER` (application-managed) | A business that sells feed. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `FEED_SUPPLIER` (application-managed) | Which suppliers sell which feeds (many-to-many junction). | Junction/associative table resolves a many-to-many relationship; non-key attributes describe the full composite key. Composite key identifies each distinct relationship row; no extra surrogate key is needed. |
| `PURCHASE_ORDER` (application-managed) | An order of feed placed with one supplier. | Order header stores supplier and order-level facts; line-level feed quantities/prices are separated into PURCHASE_ORDER_ITEM. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `PURCHASE_ORDER_ITEM` (application-managed) | A feed line of a purchase order (many-to-many junction between PURCHASE_ORDER and FEED). | Junction/associative table resolves a many-to-many relationship; non-key attributes describe the full composite key. Composite key identifies each distinct relationship row; no extra surrogate key is needed. |
| `STOCK_MOVEMENT` (application-managed) | Every increase (IN) or decrease (OUT) of feed stock. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `RATION_PLAN` (application-managed) | A daily feeding plan generated for one cow. | Plan header stores cow/date/status; feed-specific quantities are separated into RATION_ITEM. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `RATION_ITEM` (application-managed) | A feed line of a ration plan (many-to-many junction between RATION_PLAN and FEED). | Junction/associative table resolves a many-to-many relationship; non-key attributes describe the full composite key. Composite key identifies each distinct relationship row; no extra surrogate key is needed. |
| `FEEDING_LOG` (application-managed) | What a cow was actually fed. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `ALERT` (application-managed) | Low-stock alert raised for a feed. | Attributes describe the table key; repeated descriptive data is referenced through foreign keys rather than copied. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `HOLIDAY` (application-managed) | Public holidays used by the restriction trigger (no edits to master data on those days). | One row per date; holiday name depends on the whole natural key. Natural date key ensures only one holiday record per date. |
| `AUDIT_LOG` (application-managed) | Standalone log written by triggers for every stock change. Not linked by foreign keys so it survives deletes. | Standalone event log; no FK by design so history survives deletion of operational rows. Surrogate identity primary key gives stable references independent of descriptive attributes. |
| `ERROR_LOG` (application-managed) | Standalone log of errors and denied actions raised by PL/SQL. | Standalone event log; no FK by design so history survives deletion of operational rows. Surrogate identity primary key gives stable references independent of descriptive attributes. |

### Column-level data dictionary

Types are Oracle SQL types. `IDENTITY` means `GENERATED BY DEFAULT AS IDENTITY`; all PK, FK, UQ and CHECK constraints must be explicitly named in DDL. A `DEFAULT` is a column default, not a separate Oracle constraint type.

#### REGION

**Purpose:** Agro-ecological region where a farm is located (lookup).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `region_id` | `NUMBER(10)` | NOT NULL; PK: `pk_region`; IDENTITY | Generated stable surrogate identifier for the region. |
| `region_name` | `VARCHAR2(100 CHAR)` | NOT NULL; UQ: `uq_region_region_name` | Region label from the survey; bounded text and unique lookup value. |
| `altitude_class` | `VARCHAR2(30 CHAR)` | NULL allowed; CHECK: ck_region_altitude_class: altitude_class IN ('Lowland','Highland') | Optional agro-ecological class; controlled vocabulary prevents spelling variants. |

#### FARM

**Purpose:** A smallholder farm or household that keeps cows.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `farm_id` | `NUMBER(10)` | NOT NULL; PK: `pk_farm`; IDENTITY | Generated surrogate identifier for the farm. |
| `region_id` | `NUMBER(10)` | NOT NULL; FK `fk_farm_region` → REGION (NO ACTION) | Region containing the farm; references REGION.region_id. |
| `farm_code` | `VARCHAR2(50 CHAR)` | NOT NULL; UQ: `uq_farm_farm_code` | Anonymised household/farm code; text preserves leading zeros and is unique. |
| `land_size_ha` | `NUMBER(10,2)` | NULL allowed; CHECK: ck_farm_land_size_ha: land_size_ha >= 0 | Farm area in hectares; decimal precision supports fractional land sizes. |
| `herd_size` | `NUMBER(5)` | NULL allowed; CHECK: ck_farm_herd_size: herd_size >= 0 | Count of cattle; integer and cannot be negative. |

#### BREED

**Purpose:** Cow breed type (lookup).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `breed_id` | `NUMBER(10)` | NOT NULL; PK: `pk_breed`; IDENTITY | Generated surrogate identifier for the breed. |
| `breed_name` | `VARCHAR2(80 CHAR)` | NOT NULL; UQ: `uq_breed_breed_name` | Breed/type label; unique lookup value. |

#### LACTATION_STAGE

**Purpose:** Lactation period of a cow (lookup).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `stage_id` | `NUMBER(10)` | NOT NULL; PK: `pk_lactation_stage`; IDENTITY | Generated surrogate identifier for the lactation stage. |
| `stage_name` | `VARCHAR2(40 CHAR)` | NOT NULL; UQ: `uq_lactation_stage_stage_name` | Stage label such as early, mid or late. |

#### COW

**Purpose:** One lactating cow. This is what one record of the cow-level survey describes.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `cow_id` | `NUMBER(10)` | NOT NULL; PK: `pk_cow`; IDENTITY | Generated internal cow identifier. |
| `farm_id` | `NUMBER(10)` | NOT NULL; FK `fk_cow_farm` → FARM (NO ACTION) | Farm that keeps the cow; references FARM.farm_id. |
| `breed_id` | `NUMBER(10)` | NOT NULL; FK `fk_cow_breed` → BREED (NO ACTION) | Breed assigned to the cow; references BREED.breed_id. |
| `stage_id` | `NUMBER(10)` | NULL allowed; FK `fk_cow_lactation_stage` → LACTATION_STAGE (ON DELETE SET NULL) | Optional current lactation stage; cow record remains if a stage lookup is retired. |
| `cow_tag` | `VARCHAR2(50 CHAR)` | NOT NULL; UQ: `uq_cow_cow_tag` | Anonymised survey tag; text preserves original identifier format. |
| `weight_kg` | `NUMBER(7,2)` | NOT NULL; CHECK: ck_cow_weight_kg: weight_kg > 0 | Body weight in kilograms; positive decimal measurement. |
| `birth_date` | `DATE` | NULL allowed | Optional date of birth; Oracle DATE stores calendar date and time. |

#### NUTRIENT

**Purpose:** Nutrient that is measured: dry matter, water, crude protein, metabolisable energy (lookup).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `nutrient_id` | `NUMBER(10)` | NOT NULL; PK: `pk_nutrient`; IDENTITY | Generated nutrient lookup key. |
| `nutrient_code` | `VARCHAR2(12 CHAR)` | NOT NULL; UQ: `uq_nutrient_nutrient_code`; CHECK: ck_nutrient_code: nutrient_code IN ('DM','WATER','CP','ME') | Stable short code used by PL/SQL; restricted to project nutrient set. |
| `nutrient_name` | `VARCHAR2(80 CHAR)` | NOT NULL | Readable nutrient name. |
| `unit` | `VARCHAR2(30 CHAR)` | NOT NULL | Unit associated with nutrient quantity. |

#### NUTRIENT_REQUIREMENT

**Purpose:** Daily intake and requirement of one nutrient for one cow on one assessment date (junction between COW and NUTRIENT). The gap is requirement minus intake and is calculated, not stored.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `cow_id` | `NUMBER(10)` | NOT NULL; PK: `pk_nutrient_requirement`; FK `fk_nutrient_requirement_cow` → COW (ON DELETE CASCADE) | Cow assessed; first component of composite primary key and FK to COW. |
| `nutrient_id` | `NUMBER(10)` | NOT NULL; PK: `pk_nutrient_requirement`; FK `fk_nutrient_requirement_nutrient` → NUTRIENT (NO ACTION) | Nutrient assessed; second component of composite primary key and FK to NUTRIENT. |
| `assessed_on` | `DATE` | NOT NULL; PK: `pk_nutrient_requirement` | Assessment date; third component of composite primary key. |
| `intake_qty` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_nutrient_req_intake: intake_qty >= 0 | Daily intake quantity; non-negative decimal measurement. |
| `requirement_qty` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_nutrient_req_requirement: requirement_qty >= 0 | Daily required quantity; non-negative decimal measurement. |

#### MILK_LOG

**Purpose:** Milk yield of a cow on a date.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `milk_log_id` | `NUMBER(10)` | NOT NULL; PK: `pk_milk_log`; IDENTITY | Generated identifier for each milk-yield observation. |
| `cow_id` | `NUMBER(10)` | NOT NULL; FK `fk_milk_log_cow` → COW (NO ACTION) | Cow associated with this milk-yield observation. |
| `log_date` | `DATE` | NOT NULL | Date associated with milk-yield observation. |
| `milk_yield_l` | `NUMBER(8,2)` | NOT NULL; CHECK: ck_milk_log_yield: milk_yield_l >= 0 | Daily milk yield in litres; non-negative decimal. |

#### FEED

**Purpose:** A feed resource with its composition, price and stock level.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `feed_id` | `NUMBER(10)` | NOT NULL; PK: `pk_feed`; IDENTITY | Generated feed catalogue identifier. |
| `feed_name` | `VARCHAR2(120 CHAR)` | NOT NULL; UQ: `uq_feed_feed_name` | Feed resource name; unique catalogue label. |
| `feed_category` | `VARCHAR2(30 CHAR)` | NULL allowed; CHECK: ck_feed_category: feed_category IN ('Roughage','Concentrate','By-product') | Optional controlled feed classification. |
| `dm_percent` | `NUMBER(5,2)` | NOT NULL; CHECK: ck_feed_dm_percent: dm_percent BETWEEN 0 AND 100 | Dry matter percentage; bounded percentage. |
| `cp_percent` | `NUMBER(5,2)` | NOT NULL; CHECK: ck_feed_cp_percent: cp_percent BETWEEN 0 AND 100 | Crude protein percentage; bounded percentage. |
| `me_mj_per_kg` | `NUMBER(8,3)` | NOT NULL; CHECK: ck_feed_me: me_mj_per_kg >= 0 | Metabolisable energy per kg dry matter; non-negative decimal. |
| `unit_cost_rwf` | `NUMBER(12,2)` | NOT NULL; CHECK: ck_feed_unit_cost: unit_cost_rwf >= 0 | Cost per kilogram in Rwandan francs; non-negative currency. |
| `stock_kg` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_feed_stock: stock_kg >= 0; DEFAULT 0 | Current feed quantity in kilograms; starts at zero and cannot be negative. |
| `reorder_level_kg` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_feed_reorder: reorder_level_kg >= 0; DEFAULT 0 | Low-stock threshold in kilograms; defaults to zero and cannot be negative. |

#### SUPPLIER

**Purpose:** A business that sells feed.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `supplier_id` | `NUMBER(10)` | NOT NULL; PK: `pk_supplier`; IDENTITY | Generated supplier identifier. |
| `supplier_name` | `VARCHAR2(150 CHAR)` | NOT NULL; UQ: `uq_supplier_supplier_name` | Supplier business name; unique catalogue entry. |
| `contact_phone` | `VARCHAR2(30 CHAR)` | NULL allowed | Phone stored as text to preserve country code, plus sign and leading zeros. |

#### FEED_SUPPLIER

**Purpose:** Which suppliers sell which feeds (many-to-many junction).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `feed_id` | `NUMBER(10)` | NOT NULL; PK: `pk_feed_supplier`; FK `fk_feed_supplier_feed` → FEED (ON DELETE CASCADE) | Feed supplied; first component of composite primary key and FK to FEED. |
| `supplier_id` | `NUMBER(10)` | NOT NULL; PK: `pk_feed_supplier`; FK `fk_feed_supplier_supplier` → SUPPLIER (ON DELETE CASCADE) | Supplier selling the feed; second component of composite primary key and FK to SUPPLIER. |
| `supply_price_rwf` | `NUMBER(12,2)` | NULL allowed; CHECK: ck_feed_supplier_price: supply_price_rwf >= 0 | Supplier-specific quoted price per kilogram; nullable until a quote is known. |

#### PURCHASE_ORDER

**Purpose:** An order of feed placed with one supplier.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `po_id` | `NUMBER(10)` | NOT NULL; PK: `pk_purchase_order`; IDENTITY | Generated purchase-order identifier. |
| `supplier_id` | `NUMBER(10)` | NOT NULL; FK `fk_purchase_order_supplier` → SUPPLIER (NO ACTION) | Supplier receiving the order. |
| `order_date` | `DATE` | NOT NULL; DEFAULT SYSDATE | Date order was placed; defaults to current database date/time. |
| `status` | `VARCHAR2(20 CHAR)` | NOT NULL; CHECK: ck_purchase_order_status: status IN ('Placed','Received','Cancelled'); DEFAULT 'Placed' | Order workflow state; defaults to Placed and only defined states are accepted. |

#### PURCHASE_ORDER_ITEM

**Purpose:** A feed line of a purchase order (many-to-many junction between PURCHASE_ORDER and FEED).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `po_id` | `NUMBER(10)` | NOT NULL; PK: `pk_purchase_order_item`; FK `fk_purchase_order_item_purchase_order` → PURCHASE_ORDER (ON DELETE CASCADE) | Purchase order containing this line; first component of composite primary key. |
| `feed_id` | `NUMBER(10)` | NOT NULL; PK: `pk_purchase_order_item`; FK `fk_purchase_order_item_feed` → FEED (NO ACTION) | Feed ordered on this line; second component of composite primary key. |
| `qty_kg` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_po_item_qty: qty_kg > 0 | Quantity ordered/planned in kilograms; positive decimal. |
| `unit_price_rwf` | `NUMBER(12,2)` | NOT NULL; CHECK: ck_po_item_price: unit_price_rwf >= 0 | Agreed price per kilogram; non-negative currency. |

#### STOCK_MOVEMENT

**Purpose:** Every increase (IN) or decrease (OUT) of feed stock.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `movement_id` | `NUMBER(10)` | NOT NULL; PK: `pk_stock_movement`; IDENTITY | Generated stock-movement identifier. |
| `feed_id` | `NUMBER(10)` | NOT NULL; FK `fk_stock_movement_feed` → FEED (NO ACTION) | Feed whose stock quantity changed. |
| `po_id` | `NUMBER(10)` | NULL allowed; FK `fk_stock_movement_purchase_order` → PURCHASE_ORDER (ON DELETE SET NULL) | Optional purchase order associated with this stock movement. |
| `movement_type` | `VARCHAR2(3 CHAR)` | NOT NULL; CHECK: ck_stock_movement_type: movement_type IN ('IN','OUT') | Movement direction; only IN and OUT are permitted. |
| `qty_kg` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_stock_movement_qty: qty_kg > 0 | Quantity ordered/planned in kilograms; positive decimal. |
| `movement_date` | `DATE` | NOT NULL; DEFAULT SYSDATE | Date and time of stock movement; defaults to current date/time. |

#### RATION_PLAN

**Purpose:** A daily feeding plan generated for one cow.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `plan_id` | `NUMBER(10)` | NOT NULL; PK: `pk_ration_plan`; IDENTITY | Generated ration-plan identifier. |
| `cow_id` | `NUMBER(10)` | NOT NULL; FK `fk_ration_plan_cow` → COW (NO ACTION) | Cow for which the ration plan was generated. |
| `plan_date` | `DATE` | NOT NULL; DEFAULT TRUNC(SYSDATE) | Date the daily plan applies to; defaults to today. |
| `status` | `VARCHAR2(20 CHAR)` | NOT NULL; CHECK: ck_ration_plan_status: status IN ('Draft','Approved','Rejected'); DEFAULT 'Draft' | Plan workflow state; defaults to Draft and only defined states are accepted. |

#### RATION_ITEM

**Purpose:** A feed line of a ration plan (many-to-many junction between RATION_PLAN and FEED).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `plan_id` | `NUMBER(10)` | NOT NULL; PK: `pk_ration_item`; FK `fk_ration_item_ration_plan` → RATION_PLAN (ON DELETE CASCADE) | Ration plan containing this line; first component of composite primary key. |
| `feed_id` | `NUMBER(10)` | NOT NULL; PK: `pk_ration_item`; FK `fk_ration_item_feed` → FEED (NO ACTION) | Feed used in the ration; second component of composite primary key. |
| `qty_kg` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_ration_item_qty: qty_kg > 0 | Quantity ordered/planned in kilograms; positive decimal. |

#### FEEDING_LOG

**Purpose:** What a cow was actually fed.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `feeding_id` | `NUMBER(10)` | NOT NULL; PK: `pk_feeding_log`; IDENTITY | Generated feeding-log identifier. |
| `cow_id` | `NUMBER(10)` | NOT NULL; FK `fk_feeding_log_cow` → COW (NO ACTION) | Cow that received the feed. |
| `feed_id` | `NUMBER(10)` | NOT NULL; FK `fk_feeding_log_feed` → FEED (NO ACTION) | Feed that was given. |
| `plan_id` | `NUMBER(10)` | NULL allowed; FK `fk_feeding_log_ration_plan` → RATION_PLAN (ON DELETE SET NULL) | Optional plan followed by the feeding record. |
| `fed_at` | `TIMESTAMP` | NOT NULL; DEFAULT SYSTIMESTAMP | Actual feeding timestamp; TIMESTAMP preserves time precision. |
| `kg_given` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_feeding_log_kg: kg_given > 0 | Actual quantity fed in kilograms; must be positive. |

#### ALERT

**Purpose:** Low-stock alert raised for a feed.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `alert_id` | `NUMBER(10)` | NOT NULL; PK: `pk_alert`; IDENTITY | Generated low-stock alert identifier. |
| `feed_id` | `NUMBER(10)` | NOT NULL; FK `fk_alert_feed` → FEED (NO ACTION) | Feed for which the alert was raised. |
| `alert_date` | `DATE` | NOT NULL; DEFAULT SYSDATE | Date alert was raised; defaults to current date/time. |
| `shortfall_kg` | `NUMBER(12,3)` | NOT NULL; CHECK: ck_alert_shortfall: shortfall_kg >= 0 | Quantity short of the required stock; non-negative. |
| `status` | `VARCHAR2(10 CHAR)` | NOT NULL; CHECK: ck_alert_status: status IN ('Open','Closed'); DEFAULT 'Open' | Alert workflow state; defaults to Open and only defined states are accepted. |

#### HOLIDAY

**Purpose:** Public holidays used by the restriction trigger (no edits to master data on those days).

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `holiday_date` | `DATE` | NOT NULL; PK: `pk_holiday` | Natural key: each calendar holiday date is unique. |
| `holiday_name` | `VARCHAR2(120 CHAR)` | NOT NULL | Public-holiday name. |

#### AUDIT_LOG

**Purpose:** Standalone log written by triggers for every stock change. Not linked by foreign keys so it survives deletes.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `audit_id` | `NUMBER(10)` | NOT NULL; PK: `pk_audit_log`; IDENTITY | Generated audit-record identifier. |
| `table_name` | `VARCHAR2(30 CHAR)` | NOT NULL | Name of table affected by the audited action. |
| `record_key` | `VARCHAR2(100 CHAR)` | NOT NULL | Affected row key stored as text so different key formats can be recorded. |
| `action` | `VARCHAR2(6 CHAR)` | NOT NULL; CHECK: ck_audit_log_action: action IN ('INSERT','UPDATE','DELETE') | Audited DML operation; only INSERT, UPDATE or DELETE. |
| `old_value` | `CLOB` | NULL allowed | Optional prior value; CLOB supports longer audit payloads. |
| `new_value` | `CLOB` | NULL allowed | Optional new value; CLOB supports longer audit payloads. |
| `changed_by` | `VARCHAR2(128 CHAR)` | NOT NULL; DEFAULT USER | Oracle database account responsible for the change. |
| `changed_at` | `TIMESTAMP` | NOT NULL; DEFAULT SYSTIMESTAMP | Timestamp of audit event. |

#### ERROR_LOG

**Purpose:** Standalone log of errors and denied actions raised by PL/SQL.

| Column | Oracle data type | NULL? / constraint | Why / description |
|---|---|---|---|
| `error_id` | `NUMBER(10)` | NOT NULL; PK: `pk_error_log`; IDENTITY | Generated error-record identifier. |
| `error_time` | `TIMESTAMP` | NOT NULL; DEFAULT SYSTIMESTAMP | Timestamp when error/denied action occurred. |
| `username` | `VARCHAR2(128 CHAR)` | NOT NULL; DEFAULT USER | Database account associated with the error. |
| `message` | `VARCHAR2(4000 CHAR)` | NOT NULL | Error message or denied-action explanation. |

## 3. Unique, check and default rules summary

The following rules are proposed in addition to all primary and foreign keys. Constraint names follow the lecturer’s naming convention. For composite unique keys, use a descriptive name such as `uq_<table>_<column>_<column>`.

| Table | Constraint / default | Rule and reason |
|---|---|---|
| `REGION` | `ck_region_altitude_class` | `altitude_class IN ('Lowland','Highland')`; prevents invalid or out-of-range values. |
| `FARM` | `ck_farm_land_size_ha` | `land_size_ha >= 0`; prevents invalid or out-of-range values. |
| `FARM` | `ck_farm_herd_size` | `herd_size >= 0`; prevents invalid or out-of-range values. |
| `COW` | `ck_cow_weight_kg` | `weight_kg > 0`; prevents invalid or out-of-range values. |
| `NUTRIENT` | `ck_nutrient_code` | `nutrient_code IN ('DM','WATER','CP','ME')`; prevents invalid or out-of-range values. |
| `NUTRIENT_REQUIREMENT` | `ck_nutrient_req_intake` | `intake_qty >= 0`; prevents invalid or out-of-range values. |
| `NUTRIENT_REQUIREMENT` | `ck_nutrient_req_requirement` | `requirement_qty >= 0`; prevents invalid or out-of-range values. |
| `MILK_LOG` | `ck_milk_log_yield` | `milk_yield_l >= 0`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_dm_percent` | `dm_percent BETWEEN 0 AND 100`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_cp_percent` | `cp_percent BETWEEN 0 AND 100`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_category` | `feed_category IN ('Roughage','Concentrate','By-product')`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_me` | `me_mj_per_kg >= 0`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_unit_cost` | `unit_cost_rwf >= 0`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_stock` | `stock_kg >= 0`; prevents invalid or out-of-range values. |
| `FEED` | `ck_feed_reorder` | `reorder_level_kg >= 0`; prevents invalid or out-of-range values. |
| `FEED_SUPPLIER` | `ck_feed_supplier_price` | `supply_price_rwf >= 0`; prevents invalid or out-of-range values. |
| `PURCHASE_ORDER` | `ck_purchase_order_status` | `status IN ('Placed','Received','Cancelled')`; prevents invalid or out-of-range values. |
| `PURCHASE_ORDER_ITEM` | `ck_po_item_qty` | `qty_kg > 0`; prevents invalid or out-of-range values. |
| `PURCHASE_ORDER_ITEM` | `ck_po_item_price` | `unit_price_rwf >= 0`; prevents invalid or out-of-range values. |
| `STOCK_MOVEMENT` | `ck_stock_movement_type` | `movement_type IN ('IN','OUT')`; prevents invalid or out-of-range values. |
| `STOCK_MOVEMENT` | `ck_stock_movement_qty` | `qty_kg > 0`; prevents invalid or out-of-range values. |
| `RATION_PLAN` | `ck_ration_plan_status` | `status IN ('Draft','Approved','Rejected')`; prevents invalid or out-of-range values. |
| `RATION_ITEM` | `ck_ration_item_qty` | `qty_kg > 0`; prevents invalid or out-of-range values. |
| `FEEDING_LOG` | `ck_feeding_log_kg` | `kg_given > 0`; prevents invalid or out-of-range values. |
| `ALERT` | `ck_alert_shortfall` | `shortfall_kg >= 0`; prevents invalid or out-of-range values. |
| `ALERT` | `ck_alert_status` | `status IN ('Open','Closed')`; prevents invalid or out-of-range values. |
| `AUDIT_LOG` | `ck_audit_log_action` | `action IN ('INSERT','UPDATE','DELETE')`; prevents invalid or out-of-range values. |
| `FEED` | `stock_kg` DEFAULT | `NOT NULL DEFAULT 0`; provides a predictable initial value when the caller omits the column. |
| `FEED` | `reorder_level_kg` DEFAULT | `NOT NULL DEFAULT 0`; provides a predictable initial value when the caller omits the column. |
| `PURCHASE_ORDER` | `order_date` DEFAULT | `NOT NULL DEFAULT SYSDATE`; provides a predictable initial value when the caller omits the column. |
| `PURCHASE_ORDER` | `status` DEFAULT | `NOT NULL DEFAULT 'Placed'`; provides a predictable initial value when the caller omits the column. |
| `STOCK_MOVEMENT` | `movement_date` DEFAULT | `NOT NULL DEFAULT SYSDATE`; provides a predictable initial value when the caller omits the column. |
| `RATION_PLAN` | `plan_date` DEFAULT | `NOT NULL DEFAULT TRUNC(SYSDATE)`; provides a predictable initial value when the caller omits the column. |
| `FEEDING_LOG` | `fed_at` DEFAULT | `NOT NULL DEFAULT SYSTIMESTAMP`; provides a predictable initial value when the caller omits the column. |
| `ALERT` | `alert_date` DEFAULT | `NOT NULL DEFAULT SYSDATE`; provides a predictable initial value when the caller omits the column. |
| `ALERT` | `status` DEFAULT | `NOT NULL DEFAULT 'Open'`; provides a predictable initial value when the caller omits the column. |
| `AUDIT_LOG` | `changed_by` DEFAULT | `NOT NULL DEFAULT USER`; provides a predictable initial value when the caller omits the column. |
| `AUDIT_LOG` | `changed_at` DEFAULT | `NOT NULL DEFAULT SYSTIMESTAMP`; provides a predictable initial value when the caller omits the column. |
| `ERROR_LOG` | `error_time` DEFAULT | `NOT NULL DEFAULT SYSTIMESTAMP`; provides a predictable initial value when the caller omits the column. |
| `ERROR_LOG` | `username` DEFAULT | `NOT NULL DEFAULT USER`; provides a predictable initial value when the caller omits the column. |

## 4. Foreign-key decision table

Oracle supports `ON DELETE CASCADE` and `ON DELETE SET NULL`. If no delete clause is written, Oracle applies NO ACTION behaviour: the parent delete is rejected while matching child rows exist. Oracle does not support `ON UPDATE CASCADE`; update referenced keys only through a controlled transaction.

| Foreign key name | Child table.column | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| `fk_farm_region` | `FARM.region_id` | `REGION` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_cow_farm` | `COW.farm_id` | `FARM` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_cow_breed` | `COW.breed_id` | `BREED` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_cow_lactation_stage` | `COW.stage_id` | `LACTATION_STAGE` | ON DELETE SET NULL | The relationship is optional and the child record remains meaningful without the deleted lookup/parent; the FK column is nullable. |
| `fk_milk_log_cow` | `MILK_LOG.cow_id` | `COW` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_nutrient_requirement_cow` | `NUTRIENT_REQUIREMENT.cow_id` | `COW` | ON DELETE CASCADE | The child row is wholly dependent on this parent (junction/detail row); deleting the parent should remove its dependent link/detail rows. |
| `fk_nutrient_requirement_nutrient` | `NUTRIENT_REQUIREMENT.nutrient_id` | `NUTRIENT` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_ration_plan_cow` | `RATION_PLAN.cow_id` | `COW` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_ration_item_ration_plan` | `RATION_ITEM.plan_id` | `RATION_PLAN` | ON DELETE CASCADE | The child row is wholly dependent on this parent (junction/detail row); deleting the parent should remove its dependent link/detail rows. |
| `fk_ration_item_feed` | `RATION_ITEM.feed_id` | `FEED` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_feeding_log_cow` | `FEEDING_LOG.cow_id` | `COW` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_feeding_log_feed` | `FEEDING_LOG.feed_id` | `FEED` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_feeding_log_ration_plan` | `FEEDING_LOG.plan_id` | `RATION_PLAN` | ON DELETE SET NULL | The relationship is optional and the child record remains meaningful without the deleted lookup/parent; the FK column is nullable. |
| `fk_feed_supplier_feed` | `FEED_SUPPLIER.feed_id` | `FEED` | ON DELETE CASCADE | The child row is wholly dependent on this parent (junction/detail row); deleting the parent should remove its dependent link/detail rows. |
| `fk_feed_supplier_supplier` | `FEED_SUPPLIER.supplier_id` | `SUPPLIER` | ON DELETE CASCADE | The child row is wholly dependent on this parent (junction/detail row); deleting the parent should remove its dependent link/detail rows. |
| `fk_purchase_order_supplier` | `PURCHASE_ORDER.supplier_id` | `SUPPLIER` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_purchase_order_item_purchase_order` | `PURCHASE_ORDER_ITEM.po_id` | `PURCHASE_ORDER` | ON DELETE CASCADE | The child row is wholly dependent on this parent (junction/detail row); deleting the parent should remove its dependent link/detail rows. |
| `fk_purchase_order_item_feed` | `PURCHASE_ORDER_ITEM.feed_id` | `FEED` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_stock_movement_feed` | `STOCK_MOVEMENT.feed_id` | `FEED` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |
| `fk_stock_movement_purchase_order` | `STOCK_MOVEMENT.po_id` | `PURCHASE_ORDER` | ON DELETE SET NULL | The relationship is optional and the child record remains meaningful without the deleted lookup/parent; the FK column is nullable. |
| `fk_alert_feed` | `ALERT.feed_id` | `FEED` | NO ACTION | Preserves operational or historical records; deletion is rejected while dependent child rows exist. |

## 5. ERD notation and consistency notes

- The physical ERD is `erd.png`; editable Graphviz source is `erd_phase4.dot`. The ERD displays every table, PK, FK, UQ and CHECK column, relationship cardinality/optionality and the selected delete rule.
- Every FK is mandatory unless the original logical design marks it optional (`COW.stage_id`, `FEEDING_LOG.plan_id`, `STOCK_MOVEMENT.po_id`).
- Parent-to-child optionality follows the existing logical design. For order and ration headers the existing ERD specifies one-or-many detail rows; the database cannot enforce “at least one child” with a simple FK, so this remains an application/transaction validation rule.
- `AUDIT_LOG`, `ERROR_LOG` and `HOLIDAY` intentionally have no foreign keys. Audit and error history must remain available even if operational records are deleted; holidays are independent calendar records.
- Oracle `CHECK` constraints cannot use non-deterministic expressions such as `SYSDATE`. Therefore `COW.birth_date` must be checked by application/PLSQL validation (or a trigger), not by a CHECK constraint.
- Oracle `NUMBER(10) GENERATED BY DEFAULT AS IDENTITY` is used for surrogate identifiers. Do not define identity generation for composite-key columns or `HOLIDAY.holiday_date`.

## 6. Items to confirm before DDL

1. Confirm the raw field mapping and actual date/number formats by running `python3 data/profile_raw.py`; the project’s field-mapping document says the raw Excel headers must be checked rather than assumed.
2. Confirm whether `FARM` records should be loaded for every household in the household dataset or only farms linked to cows in the cow-level file. Keep the anonymised household code as the matching key; do not load names, phone numbers, GPS or personal IDs.
3. Confirm with the instructor how the “100–500+ rows” criterion is interpreted. The dataset card records 96 cow-level rows in the downloaded file and 393 unique household questionnaire numbers, but the household workbook contains repeated/blank rows; raw worksheet row counts must not be treated as clean entity counts.
4. A table FK alone cannot enforce that a `STOCK_MOVEMENT.po_id` order line contains the same `feed_id`; if this business rule is required, validate it in PL/SQL or add a composite FK to `PURCHASE_ORDER_ITEM` in a later reviewed schema revision.

---

*Phase IV physical design proposal based on the Phase II logical model. Execute only after checking this document against the final DDL and imported raw data.*
