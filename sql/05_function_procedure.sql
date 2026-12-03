-- 05_function_procedure.sql
-- Two functions and two procedures for the booking system.
-- The second function and second procedure each use a cursor.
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
--
-- What's in this file:
--   booking_balance        FUNCTION   money one booking still owes
--   cancel_booking         PROCEDURE  cancel a booking and refund its payments
--   customer_balance       FUNCTION   money one customer owes in total  (explicit cursor)
--   complete_past_bookings PROCEDURE  mark finished bookings Completed  (cursor FOR loop)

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

------------------------------------------------------------------------
-- FUNCTION customer_balance                              (CURSOR 1)
-- How much one customer owes across all their bookings: the front desk
-- checks this before taking a new booking.
--
-- Uses an EXPLICIT cursor, written out step by step:
--   CURSOR ... IS SELECT   declare the query
--   OPEN                   run it
--   FETCH ... INTO         read one row at a time into a variable
--   %NOTFOUND              TRUE once there are no rows left
--   CLOSE                  release it
-- For each booking it calls booking_balance, so the two functions always agree.
-- Returns 0 for a customer with no bookings, or one who doesn't exist.
------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION customer_balance (
    p_customer_id  IN customer.customer_id%TYPE
) RETURN NUMBER
IS
    CURSOR c_bookings IS
        SELECT booking_id
        FROM   booking
        WHERE  customer_id     = p_customer_id
        AND    booking_status <> 'Cancelled';

    v_booking_id  booking.booking_id%TYPE;
    v_total       NUMBER := 0;
BEGIN
    OPEN c_bookings;
    LOOP
        FETCH c_bookings INTO v_booking_id;
        EXIT WHEN c_bookings%NOTFOUND;
        v_total := v_total + booking_balance(v_booking_id);
    END LOOP;
    CLOSE c_bookings;

    RETURN v_total;
END customer_balance;
/
SHOW ERRORS

------------------------------------------------------------------------
-- PROCEDURE complete_past_bookings                       (CURSOR 2)
-- End-of-day housekeeping: every Confirmed booking whose end time has
-- passed is marked Completed, and each one is printed.
--
-- Uses a cursor FOR loop, the short form: Oracle opens the cursor,
-- fetches each row into r and closes it automatically.
-- Cancelled bookings are left alone. Changing the status fires none of
-- the Part 4 triggers, because they only watch courts, times and quantities.
-- The procedure does not COMMIT: the caller decides when to save.
------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE complete_past_bookings
IS
    CURSOR c_finished IS
        SELECT b.booking_id,
               c.first_name || ' ' || c.last_name  AS customer_name,
               b.start_time
        FROM   booking b
        JOIN   customer c ON c.customer_id = b.customer_id
        WHERE  b.booking_status = 'Confirmed'
        AND    b.end_time       < SYSDATE
        ORDER  BY b.start_time;

    v_count  NUMBER := 0;
BEGIN
    FOR r IN c_finished LOOP
        UPDATE booking
        SET    booking_status = 'Completed'
        WHERE  booking_id     = r.booking_id;

        DBMS_OUTPUT.PUT_LINE('Booking ' || r.booking_id || ' (' || r.customer_name || ', '
                             || TO_CHAR(r.start_time, 'YYYY-MM-DD HH24:MI') || ') marked Completed.');
        v_count := v_count + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(v_count || ' booking(s) marked Completed.');
END complete_past_bookings;
/
SHOW ERRORS