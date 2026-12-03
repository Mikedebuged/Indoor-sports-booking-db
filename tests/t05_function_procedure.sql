-- t05_function_procedure.sql
-- Test for booking_balance (function) and cancel_booking (procedure).
-- Run after install.sql. Ends with ROLLBACK.

------------------------------------------------------------------------
-- Start from empty tables, so the sample data doesn't clash with the
-- test rows. Children first, because of the foreign keys.
-- The ROLLBACK at the end of this file brings the sample data back.
------------------------------------------------------------------------
DELETE FROM payment;
DELETE FROM equipment_rental;
DELETE FROM booking;
DELETE FROM court_sport;
DELETE FROM membership;
DELETE FROM equipment;
DELETE FROM court;
DELETE FROM sport;
DELETE FROM customer;
DELETE FROM membership_plan;

-- Show the DBMS_OUTPUT message from cancel_booking.
-- (SET lines can't have a comment on the same line.)
SET SERVEROUTPUT ON

------------------------------------------------------------------------
-- Set up one booking:
--   2 hours on Court A at $40/hour, no membership -> court fee 80 (Part 4 trigger)
--   2 rackets at $5                               -> rental fee 10 (Part 4 trigger)
--   payments: 50 Paid, 20 Pending
-- Expected balance: 80 + 10 - 50 = 40  (the Pending 20 doesn't count yet)
------------------------------------------------------------------------
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Argo', 'Dhali', 'argo@test.com', '250-000-0001');
INSERT INTO sport (sport_name, max_players) VALUES ('Badminton', 4);
INSERT INTO court (court_name, court_type, hourly_rate) VALUES ('Court A', 'Wooden', 40);
INSERT INTO court_sport (court_id, sport_id)
SELECT c.court_id, s.sport_id FROM court c, sport s;
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Badminton'), 'Badminton racket', 4, 5);

INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time)
VALUES ((SELECT customer_id FROM customer WHERE email = 'argo@test.com'),
        (SELECT court_id FROM court WHERE court_name = 'Court A'),
        (SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        TO_DATE('2026-12-15 18:00', 'YYYY-MM-DD HH24:MI'),
        TO_DATE('2026-12-15 20:00', 'YYYY-MM-DD HH24:MI'));

INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
VALUES ((SELECT MAX(booking_id) FROM booking),
        (SELECT equipment_id FROM equipment WHERE equipment_name = 'Badminton racket'), 2);

INSERT INTO payment (booking_id, amount, payment_method, payment_status)
VALUES ((SELECT MAX(booking_id) FROM booking), 50, 'Card', 'Paid');
INSERT INTO payment (booking_id, amount, payment_method, payment_status)
VALUES ((SELECT MAX(booking_id) FROM booking), 20, 'Cash', 'Pending');

------------------------------------------------------------------------
-- FUNCTION: used inside a SELECT, just like a built-in function.
-- Expect: court_fee 80, balance 40
------------------------------------------------------------------------
SELECT booking_id, court_fee, booking_status,
       booking_balance(booking_id) AS balance_owing
FROM   booking;

-- Mark the pending 20 as Paid: balance drops to 20
UPDATE payment SET payment_status = 'Paid' WHERE payment_status = 'Pending';

SELECT booking_id, booking_balance(booking_id) AS balance_owing
FROM   booking;

-- A booking that doesn't exist: NULL
SELECT booking_balance(999999) AS no_such_booking FROM dual;

------------------------------------------------------------------------
-- PROCEDURE: called on its own, inside a small PL/SQL block,
-- because we look the booking ID up first.
-- Expect: "Booking n cancelled. 2 payment(s) refunded."
------------------------------------------------------------------------
DECLARE
    v_id  booking.booking_id%TYPE;
BEGIN
    SELECT MAX(booking_id) INTO v_id FROM booking;
    cancel_booking(v_id);
END;
/

-- Expect: booking Cancelled, balance 0, both payments Refunded
SELECT booking_id, booking_status, booking_balance(booking_id) AS balance_owing
FROM   booking;

SELECT payment_id, amount, payment_status FROM payment ORDER BY payment_id;

-- Cancel it again: FAILS with ORA-20007 (already cancelled)
DECLARE
    v_id  booking.booking_id%TYPE;
BEGIN
    SELECT MAX(booking_id) INTO v_id FROM booking;
    cancel_booking(v_id);
END;
/

-- A booking that doesn't exist: FAILS with ORA-20009
EXEC cancel_booking(999999);

ROLLBACK;