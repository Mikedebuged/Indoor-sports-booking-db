-- 06_sample_data.sql
-- Sample data for the Indoor Sports Facility Booking System.
-- All names, emails and phone numbers are made up.
--
-- Loaded in dependency order: parents first, then children.
-- IDs are never typed: Oracle generates them (IDENTITY), and every insert
-- looks up the IDs it needs by name with a subquery or a join.
-- The Part 4 triggers fill in membership end dates, court fees and
-- rental fees, so those columns are never typed either.
--
-- Designed so every report has a pattern to show:
--   bookings from September to December 2026, mostly evenings and weekends;
--   Badminton the most popular sport; a few frequent customers;
--   members and non-members; cancelled bookings; bookings paid in full,
--   part-paid and unpaid; Pending payments and Refunded payments;
--   one court under maintenance with no bookings.
--
-- Ends with COMMIT: unlike the tests, this data is meant to stay.

-- Rough size: 12 customers, 3 plans, 7 memberships, 5 sports,
-- 6 courts, 7 equipment items, 40 bookings,
-- 26 rentals, 31 payments.

------------------------------------------------------------------------
-- Membership plans
------------------------------------------------------------------------
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent) VALUES ('Silver', 6, 150, 10);
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent) VALUES ('Gold', 12, 280, 20);
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent) VALUES ('Platinum', 12, 450, 30);

------------------------------------------------------------------------
-- Customers
------------------------------------------------------------------------
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Maya', 'Chen', 'maya.chen@example.com', '250-555-0110', DATE '1975-01-01', DATE '2026-01-05');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Liam', 'Okafor', 'liam.okafor@example.com', '250-555-0111', DATE '1982-06-12', DATE '2026-01-16');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Priya', 'Sandhu', 'priya.sandhu@example.com', '250-555-0112', DATE '1989-11-23', DATE '2026-01-27');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Noah', 'Bergstrom', 'noah.bergstrom@example.com', '250-555-0113', DATE '1996-04-06', DATE '2026-02-07');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Zara', 'Haddad', 'zara.haddad@example.com', '250-555-0114', NULL, DATE '2026-02-18');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Ethan', 'Moreau', 'ethan.moreau@example.com', '250-555-0115', DATE '1980-02-28', DATE '2026-03-01');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Aisha', 'Rahman', 'aisha.rahman@example.com', '250-555-0116', DATE '1987-07-11', DATE '2026-03-12');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Lucas', 'Ferreira', 'lucas.ferreira@example.com', '250-555-0117', DATE '1994-12-22', DATE '2026-03-23');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Chloe', 'Nakamura', 'chloe.nakamura@example.com', '250-555-0118', DATE '2001-05-05', DATE '2026-04-03');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Owen', 'MacLeod', 'owen.macleod@example.com', '250-555-0119', DATE '1978-10-16', DATE '2026-04-14');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Sofia', 'Rossi', 'sofia.rossi@example.com', '250-555-0120', DATE '1985-03-27', DATE '2026-04-25');
INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registered_on)
VALUES ('Daniel', 'Kowalski', 'daniel.kowalski@example.com', '250-555-0121', NULL, DATE '2026-05-06');

------------------------------------------------------------------------
-- Sports
------------------------------------------------------------------------
INSERT INTO sport (sport_name, max_players) VALUES ('Badminton', 4);
INSERT INTO sport (sport_name, max_players) VALUES ('Basketball', 10);
INSERT INTO sport (sport_name, max_players) VALUES ('Volleyball', 12);
INSERT INTO sport (sport_name, max_players) VALUES ('Soccer', 10);
INSERT INTO sport (sport_name, max_players) VALUES ('Pickleball', 4);

------------------------------------------------------------------------
-- Courts (Court D is under maintenance, so it has no bookings)
------------------------------------------------------------------------
INSERT INTO court (court_name, court_type, hourly_rate, court_status) VALUES ('Court A', 'Wooden', 40, 'Available');
INSERT INTO court (court_name, court_type, hourly_rate, court_status) VALUES ('Court B', 'Wooden', 40, 'Available');
INSERT INTO court (court_name, court_type, hourly_rate, court_status) VALUES ('Court C', 'Wooden', 45, 'Available');
INSERT INTO court (court_name, court_type, hourly_rate, court_status) VALUES ('Turf 1', 'Turf', 60, 'Available');
INSERT INTO court (court_name, court_type, hourly_rate, court_status) VALUES ('Turf 2', 'Turf', 55, 'Available');
INSERT INTO court (court_name, court_type, hourly_rate, court_status) VALUES ('Court D', 'Synthetic', 35, 'Maintenance');

------------------------------------------------------------------------
-- Equipment (Indoor shoes belong to no sport, so sport_id is NULL)
------------------------------------------------------------------------
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Badminton'), 'Badminton racket', 12, 5);
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Badminton'), 'Shuttlecock tube', 20, 3);
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Basketball'), 'Basketball', 6, 4);
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Volleyball'), 'Volleyball', 6, 4);
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Soccer'), 'Soccer ball', 8, 5);
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Pickleball'), 'Pickleball paddle', 10, 5);
INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES (NULL, 'Indoor shoes (pair)', 15, 4);

------------------------------------------------------------------------
-- Which sports each court can host (Court_Sport)
------------------------------------------------------------------------
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court A' AND s.sport_name = 'Pickleball';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court A' AND s.sport_name = 'Volleyball';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court B' AND s.sport_name = 'Pickleball';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court C' AND s.sport_name = 'Basketball';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court C' AND s.sport_name = 'Volleyball';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court C' AND s.sport_name = 'Badminton';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Turf 1' AND s.sport_name = 'Soccer';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Turf 2' AND s.sport_name = 'Soccer';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court D' AND s.sport_name = 'Badminton';
INSERT INTO court_sport (court_id, sport_id)
SELECT ct.court_id, s.sport_id FROM court ct, sport s
WHERE ct.court_name = 'Court D' AND s.sport_name = 'Pickleball';

------------------------------------------------------------------------
-- Memberships (end_date is set by trg_membership_end_date)
-- Zara holds Silver and Gold at once: her bookings get the higher (Gold) discount.
-- Chloe's is Expired and Owen's is Cancelled: no discount for them.
------------------------------------------------------------------------
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-07-01', 'Active'
FROM customer c, membership_plan p
WHERE c.email = 'maya.chen@example.com' AND p.plan_name = 'Gold';
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-08-15', 'Active'
FROM customer c, membership_plan p
WHERE c.email = 'priya.sandhu@example.com' AND p.plan_name = 'Platinum';
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-09-01', 'Active'
FROM customer c, membership_plan p
WHERE c.email = 'zara.haddad@example.com' AND p.plan_name = 'Silver';
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-10-01', 'Active'
FROM customer c, membership_plan p
WHERE c.email = 'zara.haddad@example.com' AND p.plan_name = 'Gold';
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-06-01', 'Active'
FROM customer c, membership_plan p
WHERE c.email = 'aisha.rahman@example.com' AND p.plan_name = 'Gold';
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-04-10', 'Expired'
FROM customer c, membership_plan p
WHERE c.email = 'chloe.nakamura@example.com' AND p.plan_name = 'Silver';
INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
SELECT c.customer_id, p.plan_id, DATE '2026-08-01', 'Cancelled'
FROM customer c, membership_plan p
WHERE c.email = 'owen.macleod@example.com' AND p.plan_name = 'Silver';

------------------------------------------------------------------------
-- Bookings (court_fee is set by trg_booking_court_fee)
-- Before 2026-12-02: Completed or Cancelled. From 2026-12-02 on: Confirmed or Cancelled.
------------------------------------------------------------------------

-- September 2026
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-02 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-02 12:00', 'YYYY-MM-DD HH24:MI'), 'Cancelled', TO_DATE('2026-08-20 06:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'priya.sandhu@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-06 12:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-06 13:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-08-23 10:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'chloe.nakamura@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-10 20:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-10 21:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-08-28 15:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'aisha.rahman@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Pickleball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-14 18:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-14 20:00', 'YYYY-MM-DD HH24:MI'), 'Cancelled', TO_DATE('2026-09-03 16:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'maya.chen@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Pickleball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-18 15:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-18 17:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-15 13:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'zara.haddad@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Volleyball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-19 17:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-19 19:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-13 13:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'owen.macleod@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-26 20:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-26 22:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-17 16:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'maya.chen@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-27 18:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-27 20:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-23 16:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'ethan.moreau@example.com' AND ct.court_name = 'Turf 1' AND s.sport_name = 'Soccer';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-09-30 17:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-09-30 19:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-18 17:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'noah.bergstrom@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Volleyball';

-- October 2026
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-05 17:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-05 19:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-21 09:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'chloe.nakamura@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Basketball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-08 16:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-08 17:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-26 13:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'sofia.rossi@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-08 20:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-08 21:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-01 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'owen.macleod@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Pickleball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-11 19:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-11 21:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-09-29 16:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'aisha.rahman@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-17 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-17 12:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-15 04:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'zara.haddad@example.com' AND ct.court_name = 'Turf 2' AND s.sport_name = 'Soccer';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-21 10:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-21 11:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-12 06:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'liam.okafor@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Basketball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-22 20:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-22 21:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-08 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'zara.haddad@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-10-25 19:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-10-25 21:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-18 14:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'priya.sandhu@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Basketball';

-- November 2026
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-03 16:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-03 17:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-26 16:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'maya.chen@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-03 18:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-03 20:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-10-27 18:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'aisha.rahman@example.com' AND ct.court_name = 'Turf 1' AND s.sport_name = 'Soccer';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-04 16:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-04 18:00', 'YYYY-MM-DD HH24:MI'), 'Cancelled', TO_DATE('2026-10-29 14:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'aisha.rahman@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Volleyball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-07 19:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-07 21:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-04 15:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'lucas.ferreira@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Pickleball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-15 17:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-15 18:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-10 11:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'chloe.nakamura@example.com' AND ct.court_name = 'Turf 1' AND s.sport_name = 'Soccer';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-16 16:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-16 17:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-13 15:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'sofia.rossi@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-16 19:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-16 21:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-15 17:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'priya.sandhu@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-17 12:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-17 13:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-08 05:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'maya.chen@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Basketball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-17 15:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-17 17:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-06 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'sofia.rossi@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-20 18:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-20 19:30', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-12 11:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'aisha.rahman@example.com' AND ct.court_name = 'Turf 1' AND s.sport_name = 'Soccer';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-22 21:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-22 22:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-10 15:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'chloe.nakamura@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-11-26 11:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-11-26 13:00', 'YYYY-MM-DD HH24:MI'), 'Completed', TO_DATE('2026-11-16 07:30', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'zara.haddad@example.com' AND ct.court_name = 'Turf 2' AND s.sport_name = 'Soccer';

-- December 2026
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-02 18:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-02 19:30', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-28 18:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'priya.sandhu@example.com' AND ct.court_name = 'Turf 2' AND s.sport_name = 'Soccer';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-03 17:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-03 18:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-20 09:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'maya.chen@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-06 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-06 12:30', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-30 09:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'priya.sandhu@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-10 14:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-10 15:30', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-27 11:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'noah.bergstrom@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-12 09:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-12 10:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-30 05:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'sofia.rossi@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Volleyball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-12 17:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-12 18:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-12-01 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'daniel.kowalski@example.com' AND ct.court_name = 'Court C' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-12 18:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-12 19:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-30 11:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'owen.macleod@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-13 15:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-13 16:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-11-29 14:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'maya.chen@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Badminton';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-15 17:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-15 18:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-12-01 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'liam.okafor@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Pickleball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-18 16:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-18 17:00', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-12-01 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'liam.okafor@example.com' AND ct.court_name = 'Court A' AND s.sport_name = 'Pickleball';
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, booking_status, created_at)
SELECT c.customer_id, ct.court_id, s.sport_id, TO_DATE('2026-12-19 19:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2026-12-19 21:30', 'YYYY-MM-DD HH24:MI'), 'Confirmed', TO_DATE('2026-12-01 12:00', 'YYYY-MM-DD HH24:MI')
FROM customer c, court ct, sport s
WHERE c.email = 'priya.sandhu@example.com' AND ct.court_name = 'Court B' AND s.sport_name = 'Badminton';

------------------------------------------------------------------------
-- Equipment rentals (fee_charged is set by trg_rental_fee)
-- Each booking is found by its court and start time.
------------------------------------------------------------------------
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-09-02 11:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Shuttlecock tube';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-06 12:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Badminton racket';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-10 20:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Pickleball paddle';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 2
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-09-14 18:30', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Pickleball paddle';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-18 15:30', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Volleyball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-19 17:30', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Badminton racket';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-26 20:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Indoor shoes (pair)';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 1' AND b.start_time = TO_DATE('2026-09-27 18:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Soccer ball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-30 17:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Volleyball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-05 17:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Basketball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-10-08 16:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Badminton racket';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-10-08 20:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Pickleball paddle';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 2
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 2' AND b.start_time = TO_DATE('2026-10-17 11:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Soccer ball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-21 10:30', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Basketball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-10-22 20:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Shuttlecock tube';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-25 19:30', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Basketball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-11-07 19:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Pickleball paddle';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 1' AND b.start_time = TO_DATE('2026-11-15 17:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Soccer ball';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-11-17 15:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Badminton racket';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-12-03 17:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Shuttlecock tube';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 2
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-12-10 14:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Badminton racket';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-12-10 14:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Indoor shoes (pair)';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 3
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-12-12 09:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Indoor shoes (pair)';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-12-12 18:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Shuttlecock tube';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 1
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-12-13 15:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Shuttlecock tube';
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
SELECT b.booking_id, e.equipment_id, 4
FROM booking b, court ct, equipment e
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-12-18 16:00', 'YYYY-MM-DD HH24:MI') AND e.equipment_name = 'Pickleball paddle';

------------------------------------------------------------------------
-- Payments
-- Full payments are worked out from the stored fees (court fee + rentals),
-- so they always match what the triggers charged.
-- 20.00 payments are deposits; some completed bookings were never paid.
------------------------------------------------------------------------
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-08-20', 'Cash', 'Refunded'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-09-02 11:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-08-23', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-06 12:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-09-10', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-10 20:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-09-18', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-18 15:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-09-19', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-19 17:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-09-26', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-26 20:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-09-18', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-09-30 17:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-05', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-05 17:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-08', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-10-08 16:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-08', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-10-08 20:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-11', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-10-11 19:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-17', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 2' AND b.start_time = TO_DATE('2026-10-17 11:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-21', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-21 10:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-10-08', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-10-22 20:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-10-25', 'Cash', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-10-25 19:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-03', 'Cash', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-11-03 16:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-03', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 1' AND b.start_time = TO_DATE('2026-11-03 18:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-10-29', 'Mobile', 'Refunded'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-11-04 16:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-07', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-11-07 19:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-15', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 1' AND b.start_time = TO_DATE('2026-11-15 17:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-16', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-11-16 19:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-17', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-11-17 12:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-17', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-11-17 15:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-20', 'Cash', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 1' AND b.start_time = TO_DATE('2026-11-20 18:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, b.court_fee + NVL((SELECT SUM(r.fee_charged) FROM equipment_rental r WHERE r.booking_id = b.booking_id), 0), DATE '2026-11-26', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Turf 2' AND b.start_time = TO_DATE('2026-11-26 11:30', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-11-30', 'Card', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court B' AND b.start_time = TO_DATE('2026-12-06 11:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-11-27', 'Cash', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-12-10 14:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-11-30', 'Card', 'Pending'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court C' AND b.start_time = TO_DATE('2026-12-12 09:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-11-29', 'Card', 'Pending'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-12-13 15:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-12-01', 'Cash', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-12-15 17:00', 'YYYY-MM-DD HH24:MI');
INSERT INTO payment (booking_id, amount, payment_date, payment_method, payment_status)
SELECT b.booking_id, 20, DATE '2026-12-01', 'Mobile', 'Paid'
FROM booking b, court ct
WHERE b.court_id = ct.court_id AND ct.court_name = 'Court A' AND b.start_time = TO_DATE('2026-12-18 16:00', 'YYYY-MM-DD HH24:MI');

COMMIT;