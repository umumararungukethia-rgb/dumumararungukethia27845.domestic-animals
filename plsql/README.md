-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
# Phase V — PL/SQL Development

**Project:** Domestic Animal Ration Calculator (rationCalc)  
**Student:** Umumararungu Kethia (27845)  
**Group:** D  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Oracle PDB:** `D_27845_KETHIA_RATIONCALC_DB`

## Implemented objects

Package `PKG_RATIONCALC` groups five data-changing procedures and five read/calculation functions. Its private helper `validate_quantity` rejects null or non-positive quantities. The stock-alert procedure uses an explicit cursor, `BULK COLLECT ... LIMIT 100`, and `FORALL`.

### Public procedures

| Procedure | Purpose and parameters |
|---|---|
| `CREATE_RATION_PLAN` | Creates a cow's ration plan; `p_cow_id` and `p_plan_date` are IN, `p_status` is IN OUT (defaults to Draft when NULL), and `p_plan_id` is OUT. |
| `ADD_RATION_ITEM` | Adds or updates a feed line in a Draft plan; plan, feed and quantity are IN. |
| `RECORD_FEEDING` | Records actual feed given, decreases stock and records an OUT stock movement; returns feeding ID. |
| `RECORD_STOCK_MOVEMENT` | Records an IN/OUT movement and adjusts feed stock; returns movement ID. |
| `GENERATE_STOCK_ALERTS` | Creates alerts for feeds at/below reorder level; returns number created. |

### Public functions

| Function | Business purpose |
|---|---|
| `GET_RATION_COST` | Calculates planned ration cost in RWF. |
| `GET_RATION_QUANTITY` | Calculates total planned feed quantity in kg. |
| `GET_RATION_CP` | Calculates crude-protein contribution in kg from feed quantity and CP percentage. |
| `GET_RATION_ENERGY` | Calculates ration energy in MJ. |
| `GET_COW_STAGE` | Looks up the cow's lactation-stage name. |

## Design questions

### 1. Which business problem does each procedure/function solve, and why should that logic live in the database rather than in the application?

The procedures enforce core ration-management operations close to the relational data: creating a plan, adding feed items, recording actual feeding, adjusting stock with a movement history, and generating low-stock alerts. The functions calculate ration cost, quantity, crude protein and energy, and retrieve lactation stage. Keeping these rules in PL/SQL centralizes validation and stock changes so every client that uses the database follows the same rules and multi-table operations remain consistent.

### 2. How will the code keep working if the data type or size of a column changes later?

Parameters and local variables use table-column anchors such as `cow.cow_id%TYPE`, `ration_item.qty_kg%TYPE`, and `feeding_log.kg_given%TYPE`. The implementation should continue this pattern for new variables and use `%ROWTYPE` when a complete table row is needed. This reduces duplicated datatype declarations; a dependent object may still need recompilation after a schema change.

### 3. Which values might change in the future, and how will you avoid writing them directly into the code?

Feed stock, reorder levels, feed composition, unit prices, cow stage, ration quantities and plan status are stored in database rows and read at runtime. Reorder thresholds are taken from `FEED.REORDER_LEVEL_KG`, rather than assuming one universal threshold. Status and movement-type values are constrained business vocabularies; if these vocabularies become configurable, they should move to lookup tables rather than being scattered across application code.

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

The package handles expected conditions such as missing cows/feeds/plans, invalid status, invalid quantities, insufficient stock and invalid movement type with application errors in the -20001 to -20024 range. It also handles predefined exceptions such as `NO_DATA_FOUND` and `OTHERS`. Messages explain the failed business rule rather than exposing only a raw Oracle error. The private helper raises a user-defined invalid-quantity exception which callers translate into an application error.

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

The calling application or script should normally own the final COMMIT so it can group several operations into one business transaction. Procedures use SAVEPOINT and ROLLBACK TO SAVEPOINT to undo their own partial work when an operation fails, without committing unrelated caller work. The test scripts explicitly COMMIT successful setup/test transactions and demonstrate ROLLBACK to a savepoint.

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?

1. `RANK` on milk yield identifies the highest-yielding source observations for comparison and further investigation.
2. `LAG` partitioned by site compares each observation's milk yield with the preceding observation ID at that site. The source has no observation date, so ID order must not be described as chronological.
3. A running `SUM` of milk yield by site gives a cumulative total over observation IDs and helps compare the contribution of observations by site; it is not a time trend.
4. `DENSE_RANK` on feed CP percentage ranks available feed resources by protein concentration and can inform feed selection.
5. `LAG` and a running signed sum over stock movements show the previous movement and cumulative net movement for each feed, helping review stock movement history.

### 7. How will you prove that every object you created compiled without errors?

Run `SHOW ERRORS PACKAGE PKG_RATIONCALC`, `SHOW ERRORS PACKAGE BODY PKG_RATIONCALC`, inspect `USER_OBJECTS` for VALID status, and query `USER_ERRORS` for the package name. The recorded verification in the working session showed the package and body VALID and zero compilation errors in PDB `D_27845_KETHIA_RATIONCALC_DB`.

### 8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?

Use uppercase object names with a project prefix for packages (`PKG_RATIONCALC`); verb-first names for procedures (`CREATE_RATION_PLAN`); `GET_` names for functions; `c_` for explicit cursors; `e_` for user-defined exceptions; `p_` for parameters; and `v_` for local variables. Consistent names make code easier to scan, test, maintain and review.

## Window-function analyses

See `analytics/01` through `analytics/05`. Each script states its business question and interpretation. The observation source contains no observation date; `OBSERVATION_ID` is used as a stable sequence, not a date.

## Compilation and test evidence

The package compiled successfully in the target PDB. Recorded successful function outputs for plan 1/cow 2 were: cost 2,500 RWF, quantity 10 kg, crude protein 1.8 kg, energy 90 MJ, stage `early`. Invalid-input tests rejected a nonexistent cow, negative ration quantity, invalid feed for feeding, and invalid movement type. A savepoint rollback test restored stock to 15 kg and movement count to 3 after a temporary movement.

The SQL*Plus execution transcript and test matrix are in `../tests/`. Screenshots must be captured from the student's actual Oracle session and saved under `screenshots/phase5/`; no screenshots are fabricated in this package.
