-- =====================================================================
-- 01_parent_tables.sql
-- Parent tables. Run order inside this file (report, Section 5):
--   Membership_Plan, Customer, Sport, Court, Equipment
-- Equipment comes last because it points to Sport.
-- =====================================================================


-- ---------------------------------------------------------------------
-- SPORT   (owner: Fayokunmi Olowomakan)
-- Report Section 4: Sport (sport_id, sport_name, max_players)
-- ---------------------------------------------------------------------
CREATE TABLE sport (
    sport_id     NUMBER(10)   GENERATED ALWAYS AS IDENTITY,
    sport_name   VARCHAR2(30) NOT NULL,
    max_players  NUMBER(3),
    CONSTRAINT pk_sport             PRIMARY KEY (sport_id),
    CONSTRAINT uq_sport_name        UNIQUE (sport_name),
    CONSTRAINT ck_sport_max_players CHECK (max_players > 0)
);


-- ---------------------------------------------------------------------
-- EQUIPMENT   (owner: Fayokunmi Olowomakan)
-- Report Section 4: Equipment (equipment_id, sport_id FK, equipment_name,
--                              total_quantity, rental_fee)
-- "Uses" (Sport 1 : M Equipment) becomes sport_id. Participation is
-- partial, so sport_id is NULL for general items such as shoes.
-- rental_fee is a flat fee per item per booking (assumption 4).
-- ---------------------------------------------------------------------
CREATE TABLE equipment (
    equipment_id    NUMBER(10)   GENERATED ALWAYS AS IDENTITY,
    sport_id        NUMBER(10),
    equipment_name  VARCHAR2(50) NOT NULL,
    total_quantity  NUMBER(5)    NOT NULL,
    rental_fee      NUMBER(10,2) NOT NULL,
    CONSTRAINT pk_equipment          PRIMARY KEY (equipment_id),
    CONSTRAINT fk_equipment_sport    FOREIGN KEY (sport_id)
                                     REFERENCES sport (sport_id),
    CONSTRAINT uq_equipment_name     UNIQUE (equipment_name),
    CONSTRAINT ck_equipment_quantity CHECK (total_quantity >= 0),
    CONSTRAINT ck_equipment_fee      CHECK (rental_fee >= 0)
);
