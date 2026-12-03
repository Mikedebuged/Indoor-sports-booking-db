-- t07_views.sql
-- Part 7 check. Run after install.sql (with the sample data loaded).
-- Read-only: it changes nothing.

------------------------------------------------------------------------
-- 1. Each report, sorted the way a manager would read it
------------------------------------------------------------------------

-- Most popular sports: Badminton should be first
SELECT * FROM vw_sport_popularity ORDER BY bookings DESC;

-- Busiest times, weekday order
SELECT * FROM vw_peak_hours ORDER BY day_number, start_hour;

-- The 5 busiest hours overall (any weekday)
SELECT start_hour, SUM(bookings) AS bookings
FROM   vw_peak_hours
GROUP  BY start_hour
ORDER  BY bookings DESC, start_hour
FETCH FIRST 5 ROWS ONLY;

-- Most frequent customers
SELECT * FROM vw_top_customers ORDER BY bookings DESC, total_paid DESC;

-- Revenue per month
SELECT * FROM vw_monthly_revenue ORDER BY month;

-- Equipment demand
SELECT * FROM vw_equipment_demand ORDER BY units_rented DESC;

-- Bookings that still owe money
SELECT * FROM vw_booking_balance WHERE balance_owing > 0 ORDER BY balance_owing DESC;

------------------------------------------------------------------------
-- 2. One balance checked by hand
-- Chloe Nakamura, Court A, 2026-09-06 12:00-13:30, Badminton:
--   court fee      40 x 1.5 x (1 - 0)  = 60   (her Silver plan is Expired)
--   rentals        4 rackets x $5      = 20
--   paid           one $20 deposit     = 20
--   balance        60 + 20 - 20        = 60
------------------------------------------------------------------------
SELECT *
FROM   vw_booking_balance
WHERE  customer_name = 'Chloe Nakamura'
AND    court_name    = 'Court A'
AND    booking_date  = DATE '2026-09-06';

------------------------------------------------------------------------
-- 3. Revenue leaves out Pending and Refunded payments
--    Expect: all payments 1583, Paid only 1503, view total 1503.
--    The 80 difference = 2 Refunded deposits (40) + 2 Pending deposits (40).
------------------------------------------------------------------------
SELECT SUM(amount) AS all_payments FROM payment;
SELECT SUM(amount) AS paid_only    FROM payment WHERE payment_status = 'Paid';
SELECT SUM(revenue) AS view_total  FROM vw_monthly_revenue;

------------------------------------------------------------------------
-- 4. The views are saved in the database
------------------------------------------------------------------------
SELECT view_name FROM user_views WHERE view_name LIKE 'VW\_%' ESCAPE '\' ORDER BY view_name;