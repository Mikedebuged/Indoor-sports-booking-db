-- t01_parent_tables.sql
-- Part 1 test: valid rows insert, and each bad row fails with the expected error.
-- Run after install.sql. Ends with ROLLBACK, so it leaves no rows behind.

SET ECHO ON

------------------------------------------------------------------------
-- Valid rows: all of these should succeed
------------------------------------------------------------------------
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent)
VALUES ('Gold', 12, 600, 20);

INSERT INTO customer (first_name, last_name, email, phone, date_of_birth)
VALUES ('Jane', 'Doe', 'jane.doe@example.com', '250-555-0101', DATE '2000-05-14');

INSERT INTO sport (sport_name, max_players)
VALUES ('Badminton', 4);

INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court 1', 'Wooden', 40);

INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Badminton'),
        'Badminton Racket', 5, 4);

-- Defaults filled in: court_status 'Available', registered_on today
SELECT court_name, court_status FROM court;
SELECT first_name, registered_on FROM customer;

------------------------------------------------------------------------
-- Bad rows: each of these should fail
------------------------------------------------------------------------

-- Malformed email: expect ORA-02290 (ck_customer_email)
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Bad', 'Email', 'not-an-email', '250-555-0102');

-- Duplicate phone: expect ORA-00001 (uq_customer_phone)
INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Dup', 'Phone', 'dup.phone@example.com', '250-555-0101');

-- Court type of 'Grass': expect ORA-02290 (ck_court_type)
INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court 2', 'Grass', 40);

-- Negative hourly rate: expect ORA-02290 (ck_court_rate)
INSERT INTO court (court_name, court_type, hourly_rate)
VALUES ('Court 3', 'Hardwood', -10);

-- 120% discount: expect ORA-02290 (ck_membership_plan_disc)
INSERT INTO membership_plan (plan_name, duration_months, fee, discount_percent)
VALUES ('Too Good', 12, 600, 120);

-- Customer with no last name: expect ORA-01400 (NULL into NOT NULL)
INSERT INTO customer (first_name, email, phone)
VALUES ('NoLast', 'no.last@example.com', '250-555-0103');

ROLLBACK;
