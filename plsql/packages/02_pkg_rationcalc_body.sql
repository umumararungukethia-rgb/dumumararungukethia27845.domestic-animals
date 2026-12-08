-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
CREATE OR REPLACE PACKAGE BODY pkg_rationcalc AS

    e_invalid_quantity EXCEPTION;
    e_insufficient_stock EXCEPTION;
    e_invalid_status EXCEPTION;


    -- PRIVATE HELPER: Validate positive quantity

    PROCEDURE validate_quantity (
        p_qty IN NUMBER
    ) IS
    BEGIN
        IF p_qty IS NULL OR p_qty <= 0 THEN
            RAISE e_invalid_quantity;
        END IF;
    END validate_quantity;


    -- PROCEDURE 1: CREATE RATION PLAN

    PROCEDURE create_ration_plan (
        p_cow_id    IN cow.cow_id%TYPE,
        p_plan_date IN ration_plan.plan_date%TYPE,
        p_status    IN OUT ration_plan.status%TYPE,
        p_plan_id   OUT ration_plan.plan_id%TYPE
    ) IS
        v_cow_id cow.cow_id%TYPE;
    BEGIN
        SAVEPOINT sp_create_ration_plan;

        IF p_status IS NULL THEN
            p_status := 'Draft';
        END IF;

        IF p_status NOT IN ('Draft', 'Approved', 'Rejected') THEN
            RAISE e_invalid_status;
        END IF;

        SELECT cow_id
        INTO v_cow_id
        FROM cow
        WHERE cow_id = p_cow_id;

        INSERT INTO ration_plan (
            plan_id,
            cow_id,
            plan_date,
            status
        )
        VALUES (
            seq_ration_plan.NEXTVAL,
            p_cow_id,
            NVL(p_plan_date, SYSDATE),
            p_status
        )
        RETURNING plan_id INTO p_plan_id;

        DBMS_OUTPUT.PUT_LINE(
            'Ration plan created. Plan ID: ' || p_plan_id
        );

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK TO sp_create_ration_plan;
            RAISE_APPLICATION_ERROR(
                -20001,
                'Cannot create ration plan: cow does not exist.'
            );

        WHEN e_invalid_status THEN
            ROLLBACK TO sp_create_ration_plan;
            RAISE_APPLICATION_ERROR(
                -20002,
                'Invalid plan status. Use Draft, Approved or Rejected.'
            );

        WHEN OTHERS THEN
            ROLLBACK TO sp_create_ration_plan;
            RAISE_APPLICATION_ERROR(
                -20003,
                'Ration plan creation failed: ' || SQLERRM
            );
    END create_ration_plan;


    -- PROCEDURE 2: ADD RATION ITEM

    PROCEDURE add_ration_item (
        p_plan_id IN ration_item.plan_id%TYPE,
        p_feed_id IN ration_item.feed_id%TYPE,
        p_qty_kg  IN ration_item.qty_kg%TYPE
    ) IS
        v_status ration_plan.status%TYPE;
        v_feed_id feed.feed_id%TYPE;
    BEGIN
        SAVEPOINT sp_add_ration_item;

        validate_quantity(p_qty_kg);

        SELECT status
        INTO v_status
        FROM ration_plan
        WHERE plan_id = p_plan_id
        FOR UPDATE;

        IF v_status <> 'Draft' THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'Feed items can only be added to Draft plans.'
            );
        END IF;

        SELECT feed_id
        INTO v_feed_id
        FROM feed
        WHERE feed_id = p_feed_id;

        UPDATE ration_item
        SET qty_kg = qty_kg + p_qty_kg
        WHERE plan_id = p_plan_id
          AND feed_id = p_feed_id;

        IF SQL%ROWCOUNT = 0 THEN
            INSERT INTO ration_item (
                plan_id,
                feed_id,
                qty_kg
            )
            VALUES (
                p_plan_id,
                p_feed_id,
                p_qty_kg
            );
        END IF;

        DBMS_OUTPUT.PUT_LINE('Ration item successfully added.');

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK TO sp_add_ration_item;
            RAISE_APPLICATION_ERROR(
                -20005,
                'Ration plan or feed does not exist.'
            );

        WHEN e_invalid_quantity THEN
            ROLLBACK TO sp_add_ration_item;
            RAISE_APPLICATION_ERROR(
                -20006,
                'Feed quantity must be greater than zero.'
            );

        WHEN OTHERS THEN
            ROLLBACK TO sp_add_ration_item;
            RAISE_APPLICATION_ERROR(
                -20007,
                'Adding ration item failed: ' || SQLERRM
            );
    END add_ration_item;


    -- PROCEDURE 3: RECORD FEEDING

    PROCEDURE record_feeding (
        p_cow_id  IN feeding_log.cow_id%TYPE,
        p_feed_id IN feeding_log.feed_id%TYPE,
        p_plan_id IN feeding_log.plan_id%TYPE,
        p_qty_kg  IN feeding_log.kg_given%TYPE,
        p_feeding_id OUT feeding_log.feeding_id%TYPE
    ) IS
        v_stock feed.stock_kg%TYPE;
        v_plan_cow ration_plan.cow_id%TYPE;
    BEGIN
        SAVEPOINT sp_record_feeding;

        validate_quantity(p_qty_kg);

        SELECT stock_kg
        INTO v_stock
        FROM feed
        WHERE feed_id = p_feed_id
        FOR UPDATE;

        IF v_stock < p_qty_kg THEN
            RAISE e_insufficient_stock;
        END IF;

        SELECT cow_id
        INTO v_plan_cow
        FROM cow
        WHERE cow_id = p_cow_id;

        IF p_plan_id IS NOT NULL THEN
            SELECT cow_id
            INTO v_plan_cow
            FROM ration_plan
            WHERE plan_id = p_plan_id;

            IF v_plan_cow <> p_cow_id THEN
                RAISE_APPLICATION_ERROR(
                    -20008,
                    'The ration plan belongs to another cow.'
                );
            END IF;
        END IF;

        INSERT INTO feeding_log (
            feeding_id,
            cow_id,
            feed_id,
            plan_id,
            fed_at,
            kg_given
        )
        VALUES (
            seq_feeding_log.NEXTVAL,
            p_cow_id,
            p_feed_id,
            p_plan_id,
            SYSTIMESTAMP,
            p_qty_kg
        )
        RETURNING feeding_id INTO p_feeding_id;

        UPDATE feed
        SET stock_kg = stock_kg - p_qty_kg
        WHERE feed_id = p_feed_id;

        INSERT INTO stock_movement (
            movement_id,
            feed_id,
            po_id,
            movement_type,
            qty_kg,
            movement_date
        )
        VALUES (
            seq_stock_movement.NEXTVAL,
            p_feed_id,
            NULL,
            'OUT',
            p_qty_kg,
            SYSDATE
        );

        DBMS_OUTPUT.PUT_LINE(
            'Feeding recorded. Feeding ID: ' || p_feeding_id
        );

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK TO sp_record_feeding;
            RAISE_APPLICATION_ERROR(
                -20009,
                'Cow, feed or ration plan does not exist.'
            );

        WHEN e_invalid_quantity THEN
            ROLLBACK TO sp_record_feeding;
            RAISE_APPLICATION_ERROR(
                -20010,
                'Feeding quantity must be greater than zero.'
            );

        WHEN e_insufficient_stock THEN
            ROLLBACK TO sp_record_feeding;
            RAISE_APPLICATION_ERROR(
                -20011,
                'Insufficient feed stock for this feeding.'
            );

        WHEN OTHERS THEN
            ROLLBACK TO sp_record_feeding;
            RAISE_APPLICATION_ERROR(
                -20012,
                'Feeding transaction failed: ' || SQLERRM
            );
    END record_feeding;


    -- PROCEDURE 4: RECORD STOCK MOVEMENT

    PROCEDURE record_stock_movement (
        p_feed_id IN stock_movement.feed_id%TYPE,
        p_type    IN stock_movement.movement_type%TYPE,
        p_qty_kg  IN stock_movement.qty_kg%TYPE,
        p_po_id   IN stock_movement.po_id%TYPE,
        p_movement_id OUT stock_movement.movement_id%TYPE
    ) IS
        v_stock feed.stock_kg%TYPE;
    BEGIN
        SAVEPOINT sp_stock_movement;

        validate_quantity(p_qty_kg);

        IF p_type NOT IN ('IN', 'OUT') THEN
            RAISE_APPLICATION_ERROR(
                -20013,
                'Movement type must be IN or OUT.'
            );
        END IF;

        SELECT stock_kg
        INTO v_stock
        FROM feed
        WHERE feed_id = p_feed_id
        FOR UPDATE;

        IF p_type = 'OUT' AND v_stock < p_qty_kg THEN
            RAISE e_insufficient_stock;
        END IF;

        IF p_type = 'IN' THEN
            UPDATE feed
            SET stock_kg = stock_kg + p_qty_kg
            WHERE feed_id = p_feed_id;
        ELSE
            UPDATE feed
            SET stock_kg = stock_kg - p_qty_kg
            WHERE feed_id = p_feed_id;
        END IF;

        INSERT INTO stock_movement (
            movement_id,
            feed_id,
            po_id,
            movement_type,
            qty_kg,
            movement_date
        )
        VALUES (
            seq_stock_movement.NEXTVAL,
            p_feed_id,
            p_po_id,
            p_type,
            p_qty_kg,
            SYSDATE
        )
        RETURNING movement_id INTO p_movement_id;

        DBMS_OUTPUT.PUT_LINE(
            'Stock movement recorded. ID: ' || p_movement_id
        );

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK TO sp_stock_movement;
            RAISE_APPLICATION_ERROR(
                -20014,
                'Feed does not exist.'
            );

        WHEN e_invalid_quantity THEN
            ROLLBACK TO sp_stock_movement;
            RAISE_APPLICATION_ERROR(
                -20015,
                'Stock movement quantity must be positive.'
            );

        WHEN e_insufficient_stock THEN
            ROLLBACK TO sp_stock_movement;
            RAISE_APPLICATION_ERROR(
                -20016,
                'Insufficient stock for outgoing movement.'
            );

        WHEN OTHERS THEN
            ROLLBACK TO sp_stock_movement;
            RAISE_APPLICATION_ERROR(
                -20017,
                'Stock movement failed: ' || SQLERRM
            );
    END record_stock_movement;


    -- PROCEDURE 5: GENERATE STOCK ALERTS
    -- Explicit cursor + BULK COLLECT + FORALL

    PROCEDURE generate_stock_alerts (
        p_alerts_created OUT NUMBER
    ) IS

        CURSOR c_low_stock IS
            SELECT feed_id,
                   GREATEST(reorder_level_kg - stock_kg, 0)
                   AS shortfall_kg
            FROM feed
            WHERE stock_kg <= reorder_level_kg
              AND NOT EXISTS (
                  SELECT 1
                  FROM alert a
                  WHERE a.feed_id = feed.feed_id
                    AND a.status = 'Open'
              );

        TYPE t_alert_records IS TABLE OF c_low_stock%ROWTYPE;
        v_alerts t_alert_records;

    BEGIN
        SAVEPOINT sp_generate_alerts;

        p_alerts_created := 0;

        OPEN c_low_stock;

        LOOP
            FETCH c_low_stock
            BULK COLLECT INTO v_alerts
            LIMIT 100;

            EXIT WHEN v_alerts.COUNT = 0;

            FORALL i IN 1 .. v_alerts.COUNT
                INSERT INTO alert (
                    alert_id,
                    feed_id,
                    alert_date,
                    shortfall_kg,
                    status
                )
                VALUES (
                    seq_alert.NEXTVAL,
                    v_alerts(i).feed_id,
                    SYSDATE,
                    v_alerts(i).shortfall_kg,
                    'Open'
                );

            p_alerts_created :=
                p_alerts_created + v_alerts.COUNT;
        END LOOP;

        CLOSE c_low_stock;

        DBMS_OUTPUT.PUT_LINE(
            'Stock alerts generated: ' || p_alerts_created
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF c_low_stock%ISOPEN THEN
                CLOSE c_low_stock;
            END IF;

            ROLLBACK TO sp_generate_alerts;

            RAISE_APPLICATION_ERROR(
                -20018,
                'Stock alert generation failed: ' || SQLERRM
            );
    END generate_stock_alerts;


    -- FUNCTION 1: RATION COST

    FUNCTION get_ration_cost (
        p_plan_id IN ration_plan.plan_id%TYPE
    ) RETURN NUMBER IS
        v_cost NUMBER;
    BEGIN
        SELECT NVL(SUM(ri.qty_kg * f.unit_cost_rwf), 0)
        INTO v_cost
        FROM ration_item ri
        JOIN feed f ON f.feed_id = ri.feed_id
        WHERE ri.plan_id = p_plan_id;

        RETURN v_cost;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20019,
                'Unable to calculate ration cost: ' || SQLERRM
            );
    END get_ration_cost;


    -- FUNCTION 2: RATION QUANTITY

    FUNCTION get_ration_quantity (
        p_plan_id IN ration_plan.plan_id%TYPE
    ) RETURN NUMBER IS
        v_quantity NUMBER;
    BEGIN
        SELECT NVL(SUM(qty_kg), 0)
        INTO v_quantity
        FROM ration_item
        WHERE plan_id = p_plan_id;

        RETURN v_quantity;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20020,
                'Unable to calculate ration quantity: ' || SQLERRM
            );
    END get_ration_quantity;


    -- FUNCTION 3: CRUDE PROTEIN CONTRIBUTION
    -- Result in kg of crude protein

    FUNCTION get_ration_cp (
        p_plan_id IN ration_plan.plan_id%TYPE
    ) RETURN NUMBER IS
        v_cp NUMBER;
    BEGIN
        SELECT NVL(
            SUM(ri.qty_kg * f.cp_percent / 100),
            0
        )
        INTO v_cp
        FROM ration_item ri
        JOIN feed f ON f.feed_id = ri.feed_id
        WHERE ri.plan_id = p_plan_id;

        RETURN v_cp;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20021,
                'Unable to calculate crude protein contribution: '
                || SQLERRM
            );
    END get_ration_cp;


    -- FUNCTION 4: ENERGY CONTRIBUTION
    -- Result in MJ

    FUNCTION get_ration_energy (
        p_plan_id IN ration_plan.plan_id%TYPE
    ) RETURN NUMBER IS
        v_energy NUMBER;
    BEGIN
        SELECT NVL(
            SUM(ri.qty_kg * f.me_mj_per_kg),
            0
        )
        INTO v_energy
        FROM ration_item ri
        JOIN feed f ON f.feed_id = ri.feed_id
        WHERE ri.plan_id = p_plan_id;

        RETURN v_energy;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20022,
                'Unable to calculate ration energy: ' || SQLERRM
            );
    END get_ration_energy;


    -- FUNCTION 5: COW LACTATION STAGE

    FUNCTION get_cow_stage (
        p_cow_id IN cow.cow_id%TYPE
    ) RETURN VARCHAR2 IS
        v_stage lactation_stage.stage_name%TYPE;
    BEGIN
        SELECT ls.stage_name
        INTO v_stage
        FROM cow c
        LEFT JOIN lactation_stage ls
          ON ls.stage_id = c.stage_id
        WHERE c.cow_id = p_cow_id;

        RETURN NVL(v_stage, 'Not assigned');

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20023,
                'Cow does not exist.'
            );

        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20024,
                'Unable to retrieve cow lactation stage: ' || SQLERRM
            );
    END get_cow_stage;

END pkg_rationcalc;

/