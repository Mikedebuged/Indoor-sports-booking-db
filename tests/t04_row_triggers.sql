-- t04_row_triggers.sql
-- Part 4 test. Run after install.sql. Ends with ROLLBACK.
-- Notice that end_date, fee_charged and court_fee are never typed in:
-- the triggers fill them.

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

------------------------------------------------------------------------
-- Set up
------------------------------------------------------------------------
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent)
VALUES ('Silver', 6, 150, 10);
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent)
VALUES ('Gold', 12, 300, 20);

INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Bob', 'Nomember', 'bob@test.com', '250-000-0001');     -- no membership
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Argo', 'Gold', 'argo@test.com', '250-000-0002');       -- Gold only
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Cara', 'Both', 'cara@test.com', '250-000-0003');       -- Silver and Gold
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Dan', 'Expired', 'dan@test.com', '250-000-0004');      -- Gold, but Expired

INSERT INTO sport (sport_name, max_players) VALUES ('Badminton', 4);

INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court A', 'Wooden', 40);
INSERT INTO court (court_name, court_type, hourly_rate, court_status)
VALUES ('Court B', 'Wooden', 40, 'Maintenance');

INSERT INTO court_sport (court_id, sport_id)
SELECT c.court_id, s.sport_id FROM court c, sport s WHERE s.sport_name = 'Badminton';

INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Badminton'), 'Badminton racket', 10, 5);

------------------------------------------------------------------------
-- Rule 6: membership end date. end_date is NOT typed in.
-- Expect: Argo Gold 2026-12-01 -> 2027-12-01 (12 months)
--         Cara Silver 2026-12-01 -> 2027-06-01 (6 months)
------------------------------------------------------------------------
INSERT INTO membership (customer_id, plan_id, start_date)
VALUES ((SELECT customer_id FROM customer WHERE email = 'argo@test.com'),
        (SELECT plan_id FROM membership_plan WHERE plan_name = 'Gold'), DATE '2026-12-01');

INSERT INTO membership (customer_id, plan_id, start_date)
VALUES ((SELECT customer_id FROM customer WHERE email = 'cara@test.com'),
        (SELECT plan_id FROM membership_plan WHERE plan_name = 'Silver'), DATE '2026-12-01');

INSERT INTO membership (customer_id, plan_id, start_date)
VALUES ((SELECT customer_id FROM customer WHERE email = 'cara@test.com'),
        (SELECT plan_id FROM membership_plan WHERE plan_name = 'Gold'), DATE '2026-12-01');

INSERT INTO membership (customer_id, plan_id, start_date, membership_status)
VALUES ((SELECT customer_id FROM customer WHERE email = 'dan@test.com'),
        (SELECT plan_id FROM membership_plan WHERE plan_name = 'Gold'), DATE '2026-12-01', 'Expired');

SELECT c.first_name, p.plan_name, m.start_date, m.end_date, m.membership_status
FROM   membership m
JOIN   customer c        ON c.customer_id = m.customer_id
JOIN   membership_plan p ON p.plan_id = m.plan_id
ORDER  BY c.first_name, p.plan_name;

-- Plan that doesn't exist: ORA-20002 (our message)
INSERT INTO membership (customer_id, plan_id, start_date)
VALUES ((SELECT customer_id FROM customer WHERE email = 'argo@test.com'), 999999, DATE '2026-12-01');

------------------------------------------------------------------------
-- Rule 3: court fee. 2-hour bookings on Court A at $40/hour. court_fee is NOT typed in.
-- Expect: Bob  80  (no membership)
--         Argo 64  (Gold 20%)
--         Cara 64  (Silver 10% and Gold 20%: the higher one wins)
--         Dan  80  (his membership is Expired, so no discount)
------------------------------------------------------------------------
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time)
VALUES ((SELECT customer_id FROM customer WHERE email = 'bob@test.com'),
        (SELECT court_id FROM court WHERE court_name = 'Court A'),
        (SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        TO_DATE('2026-12-10 10:00', 'YYYY-MM-DD HH24:MI'),
        TO_DATE('2026-12-10 12:00', 'YYYY-MM-DD HH24:MI'));

INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time)
VALUES ((SELECT customer_id FROM customer WHERE email = 'argo@test.com'),
        (SELECT court_id FROM court WHERE court_name = 'Court A'),
        (SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        TO_DATE('2026-12-10 12:00', 'YYYY-MM-DD HH24:MI'),
        TO_DATE('2026-12-10 14:00', 'YYYY-MM-DD HH24:MI'));

INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time)
VALUES ((SELECT customer_id FROM customer WHERE email = 'cara@test.com'),
        (SELECT court_id FROM court WHERE court_name = 'Court A'),
        (SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        TO_DATE('2026-12-10 14:00', 'YYYY-MM-DD HH24:MI'),
        TO_DATE('2026-12-10 16:00', 'YYYY-MM-DD HH24:MI'));

-- Dan types a wrong fee on purpose: the trigger overwrites it with 80
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time, court_fee)
VALUES ((SELECT customer_id FROM customer WHERE email = 'dan@test.com'),
        (SELECT court_id FROM court WHERE court_name = 'Court A'),
        (SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        TO_DATE('2026-12-10 16:00', 'YYYY-MM-DD HH24:MI'),
        TO_DATE('2026-12-10 18:00', 'YYYY-MM-DD HH24:MI'), 999);

SELECT c.first_name, b.start_time, b.duration_hours, b.court_fee
FROM   booking b
JOIN   customer c ON c.customer_id = b.customer_id
ORDER  BY b.start_time;

-- Shorten Bob's booking to 1 hour: the fee recalculates to 40
UPDATE booking
SET    end_time = TO_DATE('2026-12-10 11:00', 'YYYY-MM-DD HH24:MI')
WHERE  customer_id = (SELECT customer_id FROM customer WHERE email = 'bob@test.com');

SELECT c.first_name, b.duration_hours, b.court_fee
FROM   booking b
JOIN   customer c ON c.customer_id = b.customer_id
WHERE  c.email = 'bob@test.com';

------------------------------------------------------------------------
-- Rule 2: no bookings on closed courts
------------------------------------------------------------------------

-- New booking on Court B (Maintenance): ORA-20001 (our message)
INSERT INTO booking (customer_id, court_id, sport_id, start_time, end_time)
VALUES ((SELECT customer_id FROM customer WHERE email = 'bob@test.com'),
        (SELECT court_id FROM court WHERE court_name = 'Court B'),
        (SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        TO_DATE('2026-12-11 10:00', 'YYYY-MM-DD HH24:MI'),
        TO_DATE('2026-12-11 11:00', 'YYYY-MM-DD HH24:MI'));

-- Moving Argo's booking to Court B: ORA-20001 (our message)
UPDATE booking
SET    court_id = (SELECT court_id FROM court WHERE court_name = 'Court B')
WHERE  customer_id = (SELECT customer_id FROM customer WHERE email = 'argo@test.com');

------------------------------------------------------------------------
-- Rule 4: rental fee. 3 rackets at $5. fee_charged is NOT typed in.
-- Expect 15, then 10 after changing the quantity to 2.
------------------------------------------------------------------------
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
VALUES ((SELECT b.booking_id FROM booking b JOIN customer c ON c.customer_id = b.customer_id
         WHERE c.email = 'argo@test.com'),
        (SELECT equipment_id FROM equipment WHERE equipment_name = 'Badminton racket'),
        3);

SELECT e.equipment_name, r.quantity, r.fee_charged
FROM   equipment_rental r
JOIN   equipment e ON e.equipment_id = r.equipment_id;

UPDATE equipment_rental SET quantity = 2;

SELECT e.equipment_name, r.quantity, r.fee_charged
FROM   equipment_rental r
JOIN   equipment e ON e.equipment_id = r.equipment_id;

-- Item that doesn't exist: ORA-20003 (our message)
INSERT INTO equipment_rental (booking_id, equipment_id, quantity)
VALUES ((SELECT b.booking_id FROM booking b JOIN customer c ON c.customer_id = b.customer_id
         WHERE c.email = 'argo@test.com'),
        999999, 1);

ROLLBACK;