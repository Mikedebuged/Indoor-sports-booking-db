-- t06_sample_data.sql
-- Part 6 check. Run after install.sql (which now loads the sample data).
-- Read-only: it changes nothing.

------------------------------------------------------------------------
-- 1. Row counts per table. Expected:
--    MEMBERSHIP_PLAN 3, CUSTOMER 12, MEMBERSHIP 7, SPORT 5, COURT 6,
--    EQUIPMENT 7, COURT_SPORT 12, BOOKING 40, EQUIPMENT_RENTAL 26, PAYMENT 31
------------------------------------------------------------------------
SELECT 'MEMBERSHIP_PLAN'  AS table_name, COUNT(*) AS row_count FROM membership_plan  UNION ALL
SELECT 'CUSTOMER',                       COUNT(*)              FROM customer         UNION ALL
SELECT 'MEMBERSHIP',                     COUNT(*)              FROM membership       UNION ALL
SELECT 'SPORT',                          COUNT(*)              FROM sport            UNION ALL
SELECT 'COURT',                          COUNT(*)              FROM court            UNION ALL
SELECT 'EQUIPMENT',                      COUNT(*)              FROM equipment        UNION ALL
SELECT 'COURT_SPORT',                    COUNT(*)              FROM court_sport      UNION ALL
SELECT 'BOOKING',                        COUNT(*)              FROM booking          UNION ALL
SELECT 'EQUIPMENT_RENTAL',               COUNT(*)              FROM equipment_rental UNION ALL
SELECT 'PAYMENT',                        COUNT(*)              FROM payment;

------------------------------------------------------------------------
-- 2. Membership end dates were set by the trigger (start + plan months)
------------------------------------------------------------------------
SELECT c.first_name || ' ' || c.last_name AS customer, p.plan_name,
       m.start_date, m.end_date, m.membership_status
FROM   membership m
JOIN   customer c        ON c.customer_id = m.customer_id
JOIN   membership_plan p ON p.plan_id     = m.plan_id
ORDER  BY customer, m.start_date;

------------------------------------------------------------------------
-- 3. Three court fees to check by hand
--    court_fee = hourly_rate x hours x (1 - discount / 100)
--
--    Chloe Nakamura, Court A, 2026-09-06 12:00-13:30, Silver but EXPIRED
--        an expired membership gives no discount: 40 x 1.5 x (1 - 0) = 60
--    Priya Sandhu,   Court C, 2026-10-25 19:30-21:30, Platinum 30%
--        45 x 2 x (1 - 0.30) = 63
--    Zara Haddad,    Turf 2,  2026-10-17 11:00-12:00, Silver 10% AND Gold 20%
--        the higher discount wins: 55 x 1 x (1 - 0.20) = 44
------------------------------------------------------------------------
SELECT c.first_name || ' ' || c.last_name AS customer, ct.court_name,
       b.start_time, b.duration_hours, ct.hourly_rate, b.court_fee
FROM   booking b
JOIN   customer c ON c.customer_id = b.customer_id
JOIN   court ct   ON ct.court_id   = b.court_id
WHERE (ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-06 12:00', 'YYYY-MM-DD HH24:MI'))
OR    (ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-25 19:30', 'YYYY-MM-DD HH24:MI'))
OR    (ct.court_name = 'Turf 2'  AND b.start_time = TO_DATE('2026-10-17 11:00', 'YYYY-MM-DD HH24:MI'))
ORDER  BY b.start_time;

------------------------------------------------------------------------
-- 4. Patterns the reports will use (a preview of Part 7)
------------------------------------------------------------------------
-- Bookings by status: expect Completed 26, Confirmed 11, Cancelled 3
SELECT booking_status, COUNT(*) AS bookings
FROM   booking
GROUP  BY booking_status
ORDER  BY bookings DESC;

-- Bookings by sport: Badminton should be the most popular
SELECT s.sport_name, COUNT(*) AS bookings
FROM   booking b
JOIN   sport s ON s.sport_id = b.sport_id
GROUP  BY s.sport_name
ORDER  BY bookings DESC;

-- Court D is under maintenance: expect 0 bookings
SELECT COUNT(*) AS court_d_bookings
FROM   booking b
JOIN   court ct ON ct.court_id = b.court_id
WHERE  ct.court_name = 'Court D';

-- Bookings that still owe money (uses the Part 5 function)
SELECT b.booking_id, c.first_name || ' ' || c.last_name AS customer,
       b.booking_status, booking_balance(b.booking_id) AS balance_owing
FROM   booking b
JOIN   customer c ON c.customer_id = b.customer_id
WHERE  booking_balance(b.booking_id) > 0
ORDER  BY balance_owing DESC;