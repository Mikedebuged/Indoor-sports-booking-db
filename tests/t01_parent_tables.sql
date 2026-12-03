-- t01_parent_tables.sql
-- Part 1 test. Run after install.sql.
-- The first block should succeed. Every statement after it should FAIL
-- with the error shown. Ends with ROLLBACK, so no rows are left behind.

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
-- Valid rows: these should all succeed
------------------------------------------------------------------------
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent)
VALUES ('Gold', 12, 300, 20);

INSERT INTO customer (first_name, last_name, email, phone, date_of_birth)
VALUES ('Argo', 'Dhali', 'argo@test.com', '250-111-2222', DATE '2003-05-01');

INSERT INTO sport (sport_name, max_players) VALUES ('Badminton', 4);

INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court A', 'Wooden', 40);

INSERT INTO equipment (sport_id, equipment_name, total_quantity, rental_fee)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Badminton'), 'Badminton racket', 4, 5);

-- General item with no sport: sport_id is left NULL, which is allowed
INSERT INTO equipment (equipment_name, total_quantity, rental_fee)
VALUES ('Indoor shoes', 10, 3);

------------------------------------------------------------------------
-- Each of these should FAIL
------------------------------------------------------------------------

-- Malformed email: ORA-02290 (CK_CUSTOMER_EMAIL)
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Bad', 'Email', 'notanemail', '250-999-0000');

-- Duplicate phone: ORA-00001 (UQ_CUSTOMER_PHONE)
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Same', 'Phone', 'same@test.com', '250-111-2222');

-- Customer with no last name: ORA-01400
INSERT INTO customer (first_name, email, phone)
VALUES ('No', 'nolast@test.com', '250-333-4444');

-- Court type not in the list: ORA-02290 (CK_COURT_TYPE)
INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court B', 'Grass', 40);

-- Negative hourly rate: ORA-02290 (CK_COURT_RATE)
INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court C', 'Wooden', -10);

-- 120% discount: ORA-02290 (CK_MEMBERSHIP_PLAN_DISC)
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent)
VALUES ('Diamond', 12, 500, 120);

------------------------------------------------------------------------
-- Check: only the valid rows are there
------------------------------------------------------------------------
SELECT customer_id, first_name, last_name, email, registered_on FROM customer;
SELECT court_id, court_name, court_type, hourly_rate, court_status FROM court;
SELECT equipment_id, equipment_name, sport_id FROM equipment;

ROLLBACK;