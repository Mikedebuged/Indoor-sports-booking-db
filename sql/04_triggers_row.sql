-- 04_triggers_row.sql
-- Row-level triggers for business rules 6, 4, 2 and 3 (Section 4 of the report),
-- written from simplest to hardest.
--
-- How a row-level trigger works:
--   BEFORE INSERT / BEFORE UPDATE OF col  runs just before the row is saved
--   FOR EACH ROW                          runs once for every row affected
--   :NEW.column                           the value about to be saved (can be changed)
--   :OLD.column                           the value before an UPDATE
-- Each trigger ends with "/" on its own line, which tells the script runner
-- the PL/SQL block is finished. SHOW ERRORS prints any compile errors.
--
-- Our own error numbers (RAISE_APPLICATION_ERROR allows -20000 to -20999):
--   -20001  booking on a court under maintenance            (rule 2)
--   -20002  membership plan not found                       (rule 6)
--   -20003  equipment item not found                        (rule 4)
--   -20004  court not found                                 (rules 2 and 3)
-- The plan, item and court lookups run BEFORE the foreign key is checked,
-- so a bad ID would otherwise surface as a confusing ORA-01403 "no data found".

------------------------------------------------------------------------
-- Rule 6: membership end date
-- end_date = start_date + the plan's length in months.
------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_membership_end_date
BEFORE INSERT ON membership
FOR EACH ROW
DECLARE
    v_months  membership_plan.duration_months%TYPE;
BEGIN
    SELECT duration_months
    INTO   v_months
    FROM   membership_plan
    WHERE  plan_id = :NEW.plan_id;

    :NEW.end_date := ADD_MONTHS(:NEW.start_date, v_months);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Membership plan ' || :NEW.plan_id || ' does not exist.');
END;
/
SHOW ERRORS

------------------------------------------------------------------------
-- Rule 4: rental fee
-- fee_charged = the item's flat rental fee x quantity.
-- Runs on insert, and again if the quantity or item changes.
------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_rental_fee
BEFORE INSERT OR UPDATE OF quantity, equipment_id ON equipment_rental
FOR EACH ROW
DECLARE
    v_fee  equipment.rental_fee%TYPE;
BEGIN
    SELECT rental_fee
    INTO   v_fee
    FROM   equipment
    WHERE  equipment_id = :NEW.equipment_id;

    :NEW.fee_charged := v_fee * :NEW.quantity;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Equipment item ' || :NEW.equipment_id || ' does not exist.');
END;
/
SHOW ERRORS

------------------------------------------------------------------------
-- Rule 2: no bookings on closed courts
-- Rejects a new booking, or a booking moved to another court,
-- if that court's status is Maintenance.
------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_booking_court_open
BEFORE INSERT OR UPDATE OF court_id ON booking
FOR EACH ROW
DECLARE
    v_status  court.court_status%TYPE;
BEGIN
    SELECT court_status
    INTO   v_status
    FROM   court
    WHERE  court_id = :NEW.court_id;

    IF v_status = 'Maintenance' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Court ' || :NEW.court_id || ' is under maintenance and cannot be booked.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Court ' || :NEW.court_id || ' does not exist.');
END;
/
SHOW ERRORS

------------------------------------------------------------------------
-- Rule 3: court fee with membership discount
-- court_fee = hourly_rate x hours x (1 - discount / 100)
-- The discount is the HIGHEST discount_percent among the customer's
-- Active memberships that cover the booking date, or 0 if there is none.
-- Hours are worked out from :NEW.start_time and :NEW.end_time directly,
-- because the virtual column duration_hours is calculated from them anyway.
-- Runs on insert, and again if the court or times change.
------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_booking_court_fee
BEFORE INSERT OR UPDATE OF court_id, start_time, end_time ON booking
FOR EACH ROW
DECLARE
    v_rate      court.hourly_rate%TYPE;
    v_discount  membership_plan.discount_percent%TYPE;
    v_hours     NUMBER;
BEGIN
    -- Hourly rate of the court
    SELECT hourly_rate
    INTO   v_rate
    FROM   court
    WHERE  court_id = :NEW.court_id;

    -- Highest discount among Active memberships covering the booking date.
    -- MAX returns NULL when no membership matches; NVL turns that into 0.
    -- An aggregate query always returns one row, so no NO_DATA_FOUND here.
    SELECT NVL(MAX(p.discount_percent), 0)
    INTO   v_discount
    FROM   membership m
    JOIN   membership_plan p ON p.plan_id = m.plan_id
    WHERE  m.customer_id       = :NEW.customer_id
    AND    m.membership_status = 'Active'
    AND    TRUNC(:NEW.start_time) BETWEEN m.start_date AND m.end_date;

    v_hours := (:NEW.end_time - :NEW.start_time) * 24;

    :NEW.court_fee := ROUND(v_rate * v_hours * (1 - v_discount / 100), 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Court ' || :NEW.court_id || ' does not exist.');
END;
/
SHOW ERRORS