-- Student: Umumararungu Kethia | ID: 27845 | Group: C
-- Project: Domestic Animal Ration Calculator (rationCalc)
-- Course: INSY 8311 | Phase V - PL/SQL Development
CREATE OR REPLACE PACKAGE pkg_rationcalc AS
    PROCEDURE create_ration_plan (
        p_cow_id    IN cow.cow_id%TYPE,
        p_plan_date IN ration_plan.plan_date%TYPE,
        p_status    IN OUT ration_plan.status%TYPE,
        p_plan_id   OUT ration_plan.plan_id%TYPE
    );
    PROCEDURE add_ration_item (
        p_plan_id IN ration_item.plan_id%TYPE,
        p_feed_id IN ration_item.feed_id%TYPE,
        p_qty_kg  IN ration_item.qty_kg%TYPE
    );
    PROCEDURE record_feeding (
        p_cow_id IN feeding_log.cow_id%TYPE,
        p_feed_id IN feeding_log.feed_id%TYPE,
        p_plan_id IN feeding_log.plan_id%TYPE,
        p_qty_kg IN feeding_log.kg_given%TYPE,
        p_feeding_id OUT feeding_log.feeding_id%TYPE
    );
    PROCEDURE record_stock_movement (
        p_feed_id IN stock_movement.feed_id%TYPE,
        p_type IN stock_movement.movement_type%TYPE,
        p_qty_kg IN stock_movement.qty_kg%TYPE,
        p_po_id IN stock_movement.po_id%TYPE,
        p_movement_id OUT stock_movement.movement_id%TYPE
    );
    PROCEDURE generate_stock_alerts (p_alerts_created OUT NUMBER);
    FUNCTION get_ration_cost (p_plan_id IN ration_plan.plan_id%TYPE) RETURN NUMBER;
    FUNCTION get_ration_quantity (p_plan_id IN ration_plan.plan_id%TYPE) RETURN NUMBER;
    FUNCTION get_ration_cp (p_plan_id IN ration_plan.plan_id%TYPE) RETURN NUMBER;
    FUNCTION get_ration_energy (p_plan_id IN ration_plan.plan_id%TYPE) RETURN NUMBER;
    FUNCTION get_cow_stage (p_cow_id IN cow.cow_id%TYPE) RETURN VARCHAR2;
END pkg_rationcalc;
/
