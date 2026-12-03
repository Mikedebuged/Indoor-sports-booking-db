-- 07_views.sql
-- Management report views (Section 2 of the report).
--
-- A VIEW is a saved SELECT. It stores no data of its own: every time you
-- query it, Oracle runs the SELECT again on the current data. So a manager
-- can get a report with one short statement, for example:
--     SELECT * FROM vw_monthly_revenue ORDER BY month;
--
-- CREATE OR REPLACE lets this file run again without dropping the views first.
-- ORDER BY is left to the query that uses the view, not the view itself.
--
-- Cancelled bookings are left out of the activity reports (popularity,
-- peak hours, top customers, equipment demand), because nobody played.
--
-- The free-courts question takes a date, a time and a sport as inputs,
-- so it is a query with variables instead of a view:
-- queries/court_availability.sql

------------------------------------------------------------------------
-- 1. Which sports are most popular?
-- LEFT JOIN keeps sports that have no bookings (they show 0).
-- The status condition sits in the ON clause, not in WHERE: in WHERE it
-- would throw away the sports with no bookings again.
------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_sport_popularity AS
SELECT s.sport_name,
       COUNT(b.booking_id)            AS bookings,
       NVL(SUM(b.duration_hours), 0)  AS hours_booked
FROM   sport s
LEFT   JOIN booking b
       ON  b.sport_id        = s.sport_id
       AND b.booking_status <> 'Cancelled'
GROUP  BY s.sport_name;

------------------------------------------------------------------------
-- 2. When is the centre busiest?
-- Bookings counted by weekday and starting hour.
-- day_number (Mon = 1 ... Sun = 7) is there so the result can be sorted
-- in weekday order: TRUNC(date, 'IW') is the Monday of that week.
------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_peak_hours AS
SELECT TRUNC(start_time) - TRUNC(start_time, 'IW') + 1        AS day_number,
       TO_CHAR(start_time, 'Dy', 'NLS_DATE_LANGUAGE=ENGLISH')  AS weekday,
       TO_CHAR(start_time, 'HH24')                             AS start_hour,
       COUNT(*)                                                AS bookings
FROM   booking
WHERE  booking_status <> 'Cancelled'
GROUP  BY TRUNC(start_time) - TRUNC(start_time, 'IW') + 1,
          TO_CHAR(start_time, 'Dy', 'NLS_DATE_LANGUAGE=ENGLISH'),
          TO_CHAR(start_time, 'HH24');

------------------------------------------------------------------------
-- 3. Who are the most frequent customers?
-- total_paid is worked out in its own subquery. If payments were joined
-- in the main query, a booking with 2 payments would be counted twice
-- in "bookings" (the double-counting trap).
------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_top_customers AS
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name  AS customer_name,
       COUNT(b.booking_id)                 AS bookings,
       NVL(SUM(b.duration_hours), 0)       AS hours_played,
       (SELECT NVL(SUM(p.amount), 0)
        FROM   payment p
        JOIN   booking b2 ON b2.booking_id = p.booking_id
        WHERE  b2.customer_id    = c.customer_id
        AND    p.payment_status = 'Paid')  AS total_paid
FROM   customer c
LEFT   JOIN booking b
       ON  b.customer_id     = c.customer_id
       AND b.booking_status <> 'Cancelled'
GROUP  BY c.customer_id, c.first_name, c.last_name;

------------------------------------------------------------------------
-- 4. How much revenue came in each month?
-- Only payments with status 'Paid' count. Pending money hasn't arrived
-- yet and Refunded money was given back.
------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT TO_CHAR(payment_date, 'YYYY-MM')  AS month,
       COUNT(*)                          AS payments,
       SUM(amount)                       AS revenue
FROM   payment
WHERE  payment_status = 'Paid'
GROUP  BY TO_CHAR(payment_date, 'YYYY-MM');

------------------------------------------------------------------------
-- 5. Which equipment is rented most?
-- The inner query keeps only rentals on bookings that weren't cancelled.
-- LEFT JOIN keeps items that were never rented (they show 0).
------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_equipment_demand AS
SELECT e.equipment_name,
       e.total_quantity                 AS owned,
       COUNT(x.equipment_id)            AS times_rented,
       NVL(SUM(x.quantity), 0)          AS units_rented,
       NVL(SUM(x.fee_charged), 0)       AS rental_revenue
FROM   equipment e
LEFT   JOIN (SELECT r.equipment_id, r.quantity, r.fee_charged
             FROM   equipment_rental r
             JOIN   booking b ON b.booking_id = r.booking_id
             WHERE  b.booking_status <> 'Cancelled') x
       ON x.equipment_id = e.equipment_id
GROUP  BY e.equipment_name, e.total_quantity;

------------------------------------------------------------------------
-- 6. Which bookings still have money owing?
-- One row per booking. Rentals and payments are each totalled in their
-- own subquery, so neither multiplies the other (the double-counting
-- trap: joining a booking to 2 rentals AND 2 payments at once gives
-- 4 rows, and every sum comes out doubled).
-- balance_owing uses the booking_balance function from Part 5.
-- To see only bookings that owe money:
--     SELECT * FROM vw_booking_balance WHERE balance_owing > 0;
------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_booking_balance AS
SELECT b.booking_id,
       c.first_name || ' ' || c.last_name  AS customer_name,
       ct.court_name,
       b.booking_date,
       b.booking_status,
       b.court_fee,
       (SELECT NVL(SUM(r.fee_charged), 0)
        FROM   equipment_rental r
        WHERE  r.booking_id = b.booking_id)  AS rental_fees,
       (SELECT NVL(SUM(p.amount), 0)
        FROM   payment p
        WHERE  p.booking_id     = b.booking_id
        AND    p.payment_status = 'Paid')    AS amount_paid,
       booking_balance(b.booking_id)         AS balance_owing
FROM   booking b
JOIN   customer c ON c.customer_id = b.customer_id
JOIN   court ct   ON ct.court_id   = b.court_id;