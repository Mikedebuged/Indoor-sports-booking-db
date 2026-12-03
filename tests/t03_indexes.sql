-- t03_indexes.sql
-- Part 3 check. Run after install.sql. Read-only: it changes nothing.

------------------------------------------------------------------------
-- 1. Our seven indexes and their columns.
--    Expect 8 rows: one per index, except IX_BOOKING_COURT_START,
--    which has two (COURT_ID at position 1, START_TIME at position 2).
------------------------------------------------------------------------
SELECT index_name, table_name, column_name, column_position
FROM   user_ind_columns
WHERE  index_name LIKE 'IX\_%' ESCAPE '\'
ORDER  BY table_name, index_name, column_position;

------------------------------------------------------------------------
-- 2. Count check. Expect 7.
------------------------------------------------------------------------
SELECT COUNT(*) AS our_indexes
FROM   user_indexes
WHERE  index_name LIKE 'IX\_%' ESCAPE '\';

------------------------------------------------------------------------
-- 3. Indexes Oracle created by itself for PRIMARY KEY and UNIQUE
--    constraints. These are why we did not index those columns ourselves.
--    Limited to the project's ten tables, so other tables in the same
--    schema (for example old lab exercises) are left out. Expect 16 rows.
------------------------------------------------------------------------
SELECT index_name, table_name, uniqueness
FROM   user_indexes
WHERE  index_name NOT LIKE 'IX\_%' ESCAPE '\'
AND    table_name IN ('MEMBERSHIP_PLAN', 'CUSTOMER', 'SPORT', 'COURT', 'EQUIPMENT',
                      'MEMBERSHIP', 'COURT_SPORT', 'BOOKING', 'EQUIPMENT_RENTAL', 'PAYMENT')
ORDER  BY table_name, index_name;

------------------------------------------------------------------------
-- 4. Did Oracle choose an index? Look for INDEX RANGE SCAN in the plan.
--    On a nearly empty table it may pick TABLE ACCESS FULL instead,
--    because reading a few rows directly is cheaper. Check again after
--    Part 6 loads sample data.
------------------------------------------------------------------------
EXPLAIN PLAN FOR
SELECT * FROM booking
WHERE  court_id = 1
AND    start_time >= DATE '2026-12-01';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);