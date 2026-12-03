-- 00_drop_all.sql
-- Drops every table so install.sql can rebuild from scratch.
-- Child tables go first, then parents, so no foreign key blocks a drop.
-- Oracle 12c has no DROP TABLE IF EXISTS, so each drop ignores
-- ORA-00942 (table does not exist). That keeps it safe on an empty schema.

DECLARE
    TYPE name_list IS TABLE OF VARCHAR2(30);
    tables name_list := name_list(
        -- child tables (Part 2)
        'PAYMENT', 'EQUIPMENT_RENTAL', 'BOOKING', 'COURT_SPORT', 'MEMBERSHIP',
        -- parent tables (Part 1), Equipment before Sport
        'EQUIPMENT', 'COURT', 'SPORT', 'CUSTOMER', 'MEMBERSHIP_PLAN'
    );
BEGIN
    FOR i IN 1 .. tables.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TABLE ' || tables(i) || ' CASCADE CONSTRAINTS PURGE';
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE != -942 THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
/

