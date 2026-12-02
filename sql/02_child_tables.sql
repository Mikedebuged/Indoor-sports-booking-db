-- =====================================================================
-- 02_child_tables.sql
-- Child tables. Run order inside this file (report, Section 5):
--   Membership, Court_Sport, Booking, Equipment_Rental, Payment
-- =====================================================================


-- ---------------------------------------------------------------------
-- COURT_SPORT   (owner: Fayokunmi Olowomakan)
-- Report Section 4: Court_Sport (court_id FK, sport_id FK)
-- "Supports" (Sport N : M Court) becomes this table. Booking's
-- (court_id, sport_id) is one composite foreign key to it.
-- Requires: court, sport
-- ---------------------------------------------------------------------
CREATE TABLE court_sport (
    court_id  NUMBER(10) NOT NULL,
    sport_id  NUMBER(10) NOT NULL,
    CONSTRAINT pk_court_sport       PRIMARY KEY (court_id, sport_id),
    CONSTRAINT fk_court_sport_court FOREIGN KEY (court_id)
                                    REFERENCES court (court_id),
    CONSTRAINT fk_court_sport_sport FOREIGN KEY (sport_id)
                                    REFERENCES sport (sport_id)
);


-- ---------------------------------------------------------------------
-- EQUIPMENT_RENTAL   (owner: Fayokunmi Olowomakan)
-- Report Section 4: Equipment_Rental (booking_id FK, equipment_id FK,
--                                     quantity, fee_charged)
-- "Rents" (Booking M : N Equipment). fee_charged is kept, not derived,
-- so later price changes don't rewrite old rentals (assumption 7).
-- Rule 4's trigger (Part 4) will set fee_charged; until then type it.
-- Requires: booking, equipment
-- ---------------------------------------------------------------------
CREATE TABLE equipment_rental (
    booking_id    NUMBER(10)   NOT NULL,
    equipment_id  NUMBER(10)   NOT NULL,
    quantity      NUMBER(3)    NOT NULL,
    fee_charged   NUMBER(10,2) NOT NULL,
    CONSTRAINT pk_equipment_rental   PRIMARY KEY (booking_id, equipment_id),
    CONSTRAINT fk_rental_booking     FOREIGN KEY (booking_id)
                                     REFERENCES booking (booking_id),
    CONSTRAINT fk_rental_equipment   FOREIGN KEY (equipment_id)
                                     REFERENCES equipment (equipment_id),
    CONSTRAINT ck_rental_quantity    CHECK (quantity > 0),
    CONSTRAINT ck_rental_fee_charged CHECK (fee_charged >= 0)
);
