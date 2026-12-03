-- 05_function_procedure.sql
-- One function and one procedure for the booking system.
--
-- Function vs procedure:
--   A FUNCTION returns a value, so it can be used inside a SELECT,
--   like any built-in function:  SELECT booking_balance(5) FROM dual;
--   A PROCEDURE carries out an action and returns nothing. It is called
--   on its own:  EXEC cancel_booking(5);
--
-- Our error numbers:
--   -20007  booking is already cancelled
--   -20008  a completed booking can't be cancelled
--   -20009  booking not found

------------------------------------------------------------------------
-- FUNCTION booking_balance
-- How much a booking still owes:
--   court fee + equipment rental fees - payments with status 'Paid'
-- Pending and Refunded payments don't count as money received.
-- A cancelled booking owes nothing, so it returns 0.
-- Returns NULL if the booking doesn't exist.
-- Used by the unpaid-balance report (vw_booking_balance, Part 7).
------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION booking_balance (
    p_booking_id  IN booking.booking_id%TYPE
) RETURN NUMBER
IS
    v_court_fee  booking.court_fee%TYPE;
    v_status     booking.booking_status%TYPE;
    v_rentals    NUMBER;
    v_paid       NUMBER;
BEGIN
    SELECT court_fee, booking_status
    INTO   v_court_fee, v_status
    FROM   booking
    WHERE  booking_id = p_booking_id;

    IF v_status = 'Cancelled' THEN
        RETURN 0;
    END IF;

    -- NVL turns "no rows" (SUM gives NULL) into 0
    SELECT NVL(SUM(fee_charged), 0)
    INTO   v_rentals
    FROM   equipment_rental
    WHERE  booking_id = p_booking_id;

    SELECT NVL(SUM(amount), 0)
    INTO   v_paid
    FROM   payment
    WHERE  booking_id     = p_booking_id
    AND    payment_status = 'Paid';

    RETURN v_court_fee + v_rentals - v_paid;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END booking_balance;
/
SHOW ERRORS

------------------------------------------------------------------------
-- PROCEDURE cancel_booking
-- Cancels a booking and refunds the money already paid for it:
--   1. booking_status becomes 'Cancelled'
--   2. every 'Paid' payment for the booking becomes 'Refunded'
-- Nothing is deleted, so the history stays for the reports
-- (assumption 6 in the report).
-- The procedure does not COMMIT: the caller decides when to save.
------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE cancel_booking (
    p_booking_id  IN booking.booking_id%TYPE
)
IS
    v_status  booking.booking_status%TYPE;
BEGIN
    SELECT booking_status
    INTO   v_status
    FROM   booking
    WHERE  booking_id = p_booking_id;

    IF v_status = 'Cancelled' THEN
        RAISE_APPLICATION_ERROR(-20007, 'Booking ' || p_booking_id || ' is already cancelled.');
    ELSIF v_status = 'Completed' THEN
        RAISE_APPLICATION_ERROR(-20008, 'Booking ' || p_booking_id || ' is completed and cannot be cancelled.');
    END IF;

    UPDATE booking
    SET    booking_status = 'Cancelled'
    WHERE  booking_id     = p_booking_id;

    UPDATE payment
    SET    payment_status = 'Refunded'
    WHERE  booking_id     = p_booking_id
    AND    payment_status = 'Paid';

    -- SQL%ROWCOUNT = how many rows the last UPDATE changed
    DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' cancelled. '
                         || SQL%ROWCOUNT || ' payment(s) refunded.');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20009, 'Booking ' || p_booking_id || ' does not exist.');
END cancel_booking;
/
SHOW ERRORS