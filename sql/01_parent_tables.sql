-- 01_parent_tables.sql
-- Parent tables: Membership_Plan, Customer, Sport, Court, Equipment.
-- Equipment is created last because it references Sport.
-- Matches Section 4 (Table definitions) of the mid-term report.
-- Every constraint is named so an error message says which rule broke.
-- Every status column is NOT NULL as well as checked: a CHECK alone lets NULL through.

------------------------------------------------------------------------
-- Membership_Plan
------------------------------------------------------------------------
CREATE TABLE membership_plan (
    plan_id           NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    plan_name         VARCHAR2(30)  NOT NULL,
    duration_months   NUMBER(3)     NOT NULL,
    fee               NUMBER(10,2)  NOT NULL,
    discount_percent  NUMBER(5,2)   NOT NULL,
    CONSTRAINT pk_membership_plan        PRIMARY KEY (plan_id),
    CONSTRAINT uq_membership_plan_name   UNIQUE (plan_name),
    CONSTRAINT ck_membership_plan_months CHECK (duration_months > 0),
    CONSTRAINT ck_membership_plan_fee    CHECK (fee >= 0),
    CONSTRAINT ck_membership_plan_disc   CHECK (discount_percent BETWEEN 0 AND 100)
);

------------------------------------------------------------------------
-- Customer
-- date_of_birth is optional. Age is derived from it in queries, not stored:
-- a virtual column cannot use SYSDATE because SYSDATE is not deterministic.
--   TRUNC(MONTHS_BETWEEN(SYSDATE, date_of_birth) / 12)
------------------------------------------------------------------------
CREATE TABLE customer (
    customer_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    first_name     VARCHAR2(50)  NOT NULL,
    last_name      VARCHAR2(50)  NOT NULL,
    email          VARCHAR2(100) NOT NULL,
    phone          VARCHAR2(20)  NOT NULL,
    date_of_birth  DATE,
    registered_on  DATE          DEFAULT TRUNC(SYSDATE) NOT NULL,
    CONSTRAINT pk_customer        PRIMARY KEY (customer_id),
    CONSTRAINT uq_customer_email  UNIQUE (email),
    CONSTRAINT uq_customer_phone  UNIQUE (phone),
    CONSTRAINT ck_customer_email  CHECK (email LIKE '%_@_%._%')
);

------------------------------------------------------------------------
-- Sport
------------------------------------------------------------------------
CREATE TABLE sport (
    sport_id     NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    sport_name   VARCHAR2(30) NOT NULL,
    max_players  NUMBER(3),
    CONSTRAINT pk_sport             PRIMARY KEY (sport_id),
    CONSTRAINT uq_sport_name        UNIQUE (sport_name),
    CONSTRAINT ck_sport_max_players CHECK (max_players > 0)
);

------------------------------------------------------------------------
-- Court
-- court_status lets a manager close a court for maintenance without
-- deleting it or its booking history.
------------------------------------------------------------------------
CREATE TABLE court (
    court_id      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    court_name    VARCHAR2(30)  NOT NULL,
    court_type    VARCHAR2(20)  NOT NULL,
    hourly_rate   NUMBER(10,2)  NOT NULL,
    court_status  VARCHAR2(15)  DEFAULT 'Available' NOT NULL,
    CONSTRAINT pk_court        PRIMARY KEY (court_id),
    CONSTRAINT uq_court_name   UNIQUE (court_name),
    CONSTRAINT ck_court_type   CHECK (court_type IN ('Wooden', 'Synthetic', 'Turf')),
    CONSTRAINT ck_court_rate   CHECK (hourly_rate > 0),
    CONSTRAINT ck_court_status CHECK (court_status IN ('Available', 'Maintenance'))
);

------------------------------------------------------------------------
-- Equipment (Uses: Sport 1 : M Equipment)
-- sport_id is NULL for general items such as indoor shoes, so the
-- participation on the Equipment side is partial.
-- rental_fee is a flat fee per item per booking.
------------------------------------------------------------------------
CREATE TABLE equipment (
    equipment_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    sport_id        NUMBER(10),
    equipment_name  VARCHAR2(50)  NOT NULL,
    total_quantity  NUMBER(5)     NOT NULL,
    rental_fee      NUMBER(10,2)  NOT NULL,
    CONSTRAINT pk_equipment          PRIMARY KEY (equipment_id),
    CONSTRAINT uq_equipment_name     UNIQUE (equipment_name),
    CONSTRAINT fk_equipment_sport    FOREIGN KEY (sport_id) REFERENCES sport (sport_id),
    CONSTRAINT ck_equipment_quantity CHECK (total_quantity >= 0),
    CONSTRAINT ck_equipment_fee      CHECK (rental_fee >= 0)
);