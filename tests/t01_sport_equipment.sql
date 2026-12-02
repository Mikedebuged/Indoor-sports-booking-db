-- =====================================================================
-- t01_sport_equipment.sql
-- Tests for the Sport and Equipment tables. Run after install.sql.
-- Ends with ROLLBACK, so it leaves no rows behind.
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON

-- ---------- Valid rows: should succeed ----------
INSERT INTO sport (sport_name, max_players) VALUES ('Test Badminton', 4);
INSERT INTO sport (sport_name, max_players) VALUES ('Test Basketball', 10);

-- No player limit is allowed (report: max_players has a CHECK, no NOT NULL)
INSERT INTO sport (sport_name, max_players) VALUES ('Test Open Play', NULL);

INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES ((SELECT sport_id FROM sport WHERE sport_name = 'Test Badminton'),
        'Test Racket', 5.00, 4);

-- Duplicate equipment name -> should FAIL with ORA-00001 (uq_equipment_name)
INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES (NULL, 'Test Racket', 3.00, 2);

-- Equipment with no sport is allowed (partial participation in Uses)
INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES (NULL, 'Test Towel', 0, 20);

SELECT * FROM sport     WHERE sport_name     LIKE 'Test %';
SELECT * FROM equipment WHERE equipment_name LIKE 'Test %';

-- ---------- Each of these should FAIL ----------

-- Duplicate sport name -> ORA-00001 (uq_sport_name)
INSERT INTO sport (sport_name, max_players) VALUES ('Test Badminton', 2);

-- Zero players -> ORA-02290 (ck_sport_max_players)
INSERT INTO sport (sport_name, max_players) VALUES ('Test Ghost', 0);

-- No sport name -> ORA-01400
INSERT INTO sport (sport_name, max_players) VALUES (NULL, 2);

-- Typing an ID into an identity column -> ORA-32795
INSERT INTO sport (sport_id, sport_name, max_players) VALUES (999, 'Test Typed ID', 2);

-- Negative rental fee -> ORA-02290 (ck_equipment_fee)
INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES (NULL, 'Test Bad Fee', -1, 5);

-- Negative stock -> ORA-02290 (ck_equipment_quantity)
INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES (NULL, 'Test Bad Stock', 2, -3);

-- Sport that does not exist -> ORA-02291 (fk_equipment_sport)
INSERT INTO equipment (sport_id, equipment_name, rental_fee, total_quantity)
VALUES (-1, 'Test Orphan', 2, 1);

-- Deleting a sport that equipment uses -> ORA-02292
DELETE FROM sport WHERE sport_name = 'Test Badminton';

ROLLBACK;
