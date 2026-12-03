-- 02_child_tables.sql
-- Child tables: Membership, Court_Sport, Booking, Equipment_Rental, Payment.
-- Order matters: Booking needs Court_Sport; Equipment_Rental and Payment need Booking.
-- Matches Section 4 (Table definitions) of the mid-term report.
-- All foreign keys use Oracle's default delete rule, which blocks deleting a
-- parent row that is still in use (assumption 6: cancel or refund, never delete).

------------------------------------------------------------------------
-- Membership (Holds: Customer 1 : M Membership, Is of: Membership M : 1 Plan)
-- end_date is set by a trigger from the plan length (rule 6, Part 4).
-- Until then, type it by hand.
------------------------------------------------------------------------
CREATE TABLE membership (
    membership_id      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    customer_id        NUMBER(10)    NOT NULL,
    plan_id            NUMBER(10)    NOT NULL,
    start_date         DATE          NOT NULL,
    end_date           DATE          NOT NULL,
    membership_status  VARCHAR2(10)  DEFAULT 'Active' NOT NULL,
    CONSTRAINT pk_membership          PRIMARY KEY (membership_id),
    CONSTRAINT fk_membership_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
    CONSTRAINT fk_membership_plan     FOREIGN KEY (plan_id) REFERENCES membership_plan (plan_id),
    CONSTRAINT ck_membership_dates    CHECK (end_date > start_date),
    CONSTRAINT ck_membership_status   CHECK (membership_status IN ('Active', 'Expired', 'Cancelled'))
);

------------------------------------------------------------------------
-- Court_Sport (Supports: Sport N : M Court)
-- One row per court and sport pair. The pair is the primary key.
------------------------------------------------------------------------
CREATE TABLE court_sport (
    court_id  NUMBER(10)  NOT NULL,
    sport_id  NUMBER(10)  NOT NULL,
    CONSTRAINT pk_court_sport       PRIMARY KEY (court_id, sport_id),
    CONSTRAINT fk_court_sport_court FOREIGN KEY (court_id) REFERENCES court (court_id),
    CONSTRAINT fk_court_sport_sport FOREIGN KEY (sport_id) REFERENCES sport (sport_id)
);

------------------------------------------------------------------------
-- Booking (Makes, Booked in, Played in)
-- court_id and sport_id together form ONE foreign key to Court_Sport,
-- so a court can only be booked for a sport it can host.
-- booking_date and duration_hours are virtual: Oracle calculates them.
-- court_fee is calculated by a trigger (rule 3, Part 4).
-- Until then, type it by hand.
------------------------------------------------------------------------
CREATE TABLE booking (
    booking_id      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    customer_id     NUMBER(10)    NOT NULL,
    court_id        NUMBER(10)    NOT NULL,
    sport_id        NUMBER(10)    NOT NULL,
    start_time      DATE          NOT NULL,
    end_time        DATE          NOT NULL,
    booking_date    DATE   GENERATED ALWAYS AS (TRUNC(start_time)) VIRTUAL,
    duration_hours  NUMBER GENERATED ALWAYS AS ((end_time - start_time) * 24) VIRTUAL,
    booking_status  VARCHAR2(15)  DEFAULT 'Confirmed' NOT NULL,
    court_fee       NUMBER(10,2)  NOT NULL,
    created_at      DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_booking             PRIMARY KEY (booking_id),
    CONSTRAINT fk_booking_customer    FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
    CONSTRAINT fk_booking_court_sport FOREIGN KEY (court_id, sport_id)
                                      REFERENCES court_sport (court_id, sport_id),
    CONSTRAINT ck_booking_times       CHECK (end_time > start_time),
    CONSTRAINT ck_booking_same_day    CHECK (TRUNC(end_time) = TRUNC(start_time)),
    CONSTRAINT ck_booking_status      CHECK (booking_status IN ('Confirmed', 'Cancelled', 'Completed')),
    CONSTRAINT ck_booking_fee         CHECK (court_fee >= 0)
);

------------------------------------------------------------------------
-- Equipment_Rental (Rents: Booking M : N Equipment)
-- quantity and fee_charged describe one item within one booking.
-- fee_charged is calculated by a trigger (rule 4, Part 4).
-- Until then, type it by hand.
------------------------------------------------------------------------
CREATE TABLE equipment_rental (
    booking_id    NUMBER(10)    NOT NULL,
    equipment_id  NUMBER(10)    NOT NULL,
    quantity      NUMBER(3)     NOT NULL,
    fee_charged   NUMBER(10,2)  NOT NULL,
    CONSTRAINT pk_equipment_rental PRIMARY KEY (booking_id, equipment_id),
    CONSTRAINT fk_rental_booking   FOREIGN KEY (booking_id) REFERENCES booking (booking_id),
    CONSTRAINT fk_rental_equipment FOREIGN KEY (equipment_id) REFERENCES equipment (equipment_id),
    CONSTRAINT ck_rental_quantity  CHECK (quantity > 0),
    CONSTRAINT ck_rental_fee       CHECK (fee_charged >= 0)
);

------------------------------------------------------------------------
-- Payment (Paid by: Booking 1 : M Payment)
-- A booking can be paid in several payments (assumption 5).
-- Refunded payments keep their row so the history stays complete.
------------------------------------------------------------------------
CREATE TABLE payment (
    payment_id      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    booking_id      NUMBER(10)    NOT NULL,
    amount          NUMBER(10,2)  NOT NULL,
    payment_date    DATE          DEFAULT SYSDATE NOT NULL,
    payment_method  VARCHAR2(10)  NOT NULL,
    payment_status  VARCHAR2(10)  NOT NULL,
    CONSTRAINT pk_payment         PRIMARY KEY (payment_id),
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES booking (booking_id),
    CONSTRAINT ck_payment_amount  CHECK (amount > 0),
    CONSTRAINT ck_payment_method  CHECK (payment_method IN ('Cash', 'Card', 'Mobile')),
    CONSTRAINT ck_payment_status  CHECK (payment_status IN ('Paid', 'Pending', 'Refunded'))
);