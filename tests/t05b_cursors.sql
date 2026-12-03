-- t05b_cursors.sql
-- Test for customer_balance (function, explicit cursor) and
-- complete_past_bookings (procedure, cursor FOR loop), plus the sequences
-- behind the IDENTITY columns.
-- Run after install.sql, WITH the sample data loaded. Ends with ROLLBACK.

-- Show the DBMS_OUTPUT messages from the procedure.
SET SERVEROUTPUT ON

------------------------------------------------------------------------
-- 1. FUNCTION customer_balance
-- Checked by hand from the sample data:
--   Ethan Moreau:   one booking owing 125             -> 125
--   Noah Bergstrom: bookings owing 64 and 61.5        -> 125.5
--   Daniel Kowalski: one booking owing 45             -> 45
------------------------------------------------------------------------
SELECT customer_id,
       first_name || ' ' || last_name  AS customer_name,
       customer_balance(customer_id)   AS total_owing
FROM   customer
ORDER  BY total_owing DESC, customer_name;

-- Cross-check: adding up the per-booking view gives the same totals
SELECT customer_name, SUM(balance_owing) AS total_owing
FROM   vw_booking_balance
GROUP  BY customer_name
ORDER  BY total_owing DESC, customer_name;

-- A customer who doesn't exist: 0
SELECT customer_balance(999999) AS no_such_customer FROM dual;

------------------------------------------------------------------------
-- 2. PROCEDURE complete_past_bookings
-- First, the Confirmed bookings that have already ended (depends on today's date).
------------------------------------------------------------------------
SELECT booking_id, start_time, end_time, booking_status
FROM   booking
WHERE  booking_status = 'Confirmed'
AND    end_time       < SYSDATE
ORDER  BY start_time;

-- Run it: one "marked Completed" line per booking above, then the count
EXEC complete_past_bookings;

-- Now none should be left
SELECT COUNT(*) AS still_confirmed_but_finished
FROM   booking
WHERE  booking_status = 'Confirmed'
AND    end_time       < SYSDATE;

-- Run it again: nothing left to do, "0 booking(s) marked Completed."
EXEC complete_past_bookings;

------------------------------------------------------------------------
-- 3. SEQUENCES
-- Every IDENTITY column is backed by a sequence that Oracle creates
-- and names itself (ISEQ$$_...). It hands out the next ID number.
-- Expect 8 rows: every table except court_sport and equipment_rental,
-- whose keys are made of two foreign keys instead.
------------------------------------------------------------------------
SELECT table_name, column_name, sequence_name
FROM   user_tab_identity_cols
ORDER  BY table_name;

ROLLBACK;