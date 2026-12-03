# Indoor Sports Facility Booking System

An Oracle database for an indoor sports centre, built for COMP 3610 (Database Systems) at Thompson Rivers University. It stores customers, membership plans, memberships, sports, courts, equipment, bookings, equipment rentals and payments.

The database enforces part of the business logic itself. Triggers calculate court fees (with membership discounts), rental fees and membership end dates, and they reject bookings on courts under maintenance. Two functions work out what a booking, or a customer across all their bookings, still owes. Two procedures cancel a booking and refund its payments, and mark finished bookings Completed. Six views answer the manager's report questions.

Built by Argo Dhali, Michael Ezeobidi, Fayokunmi Olowomakan and David Pelemo.

## Progress

- [x] Part 0: tools and repository
- [x] Part 1: parent tables and drop script
- [x] Part 2: child tables
- [x] Part 3: indexes
- [x] Part 4: row-level triggers (rules 2, 3, 4, 6)
- [x] Part 5: functions, procedures and cursors
- [x] Part 6: sample data
- [x] Part 7: report views

What each part builds and how it was tested is in [ROADMAP.md](ROADMAP.md). The recorded test results are in [docs/test-results.md](docs/test-results.md).

## Design

![ER diagram](docs/er-diagram.png)

10 tables, 7 indexes, 4 triggers, 2 functions, 2 procedures and 6 report views.

## How to run

1. Sign in to [FreeSQL](https://freesql.com), click **Connect**, and add a connection with those details in VS Code (Oracle SQL Developer extension).
2. Open this folder in VS Code and run `install.sql` on that connection:

   ```
   @install.sql
   ```

   It drops everything, then builds the tables, indexes, triggers, functions and procedures, loads the sample data and creates the views. You can run it again at any time to start over.
3. Run the tests in order, `tests/t01_parent_tables.sql` to `tests/t07_views.sql` (`t05b` comes after `t05`). Each one ends with `ROLLBACK` (or only reads data), so the sample data is still there afterwards. Compare the output with [docs/test-results.md](docs/test-results.md).

## Files

```
install.sql                       runs every script in sql/ in order

sql/
  00_drop_all.sql                 drops every table (safe on an empty schema)
  01_parent_tables.sql            Membership_Plan, Customer, Sport, Court, Equipment
  02_child_tables.sql             Membership, Court_Sport, Booking, Equipment_Rental, Payment
  03_indexes.sql                  7 indexes: foreign keys and report columns
  04_triggers_row.sql             4 triggers: membership end date, rental fee,
                                  closed courts, court fee with discount
  05_function_procedure.sql       booking_balance and customer_balance (functions),
                                  cancel_booking and complete_past_bookings (procedures)
  06_sample_data.sql              made-up customers, bookings, rentals and payments
  07_views.sql                    6 report views (vw_sport_popularity, vw_peak_hours,
                                  vw_top_customers, vw_monthly_revenue,
                                  vw_equipment_demand, vw_booking_balance)

tests/
  t01_parent_tables.sql           constraints on the parent tables
  t02_child_tables.sql            foreign keys, composite keys, virtual columns
  t03_indexes.sql                 index list and an EXPLAIN PLAN (read-only)
  t04_row_triggers.sql            fee, end date and closed-court triggers
  t05_function_procedure.sql      booking_balance and cancel_booking
  t05b_cursors.sql                customer_balance, complete_past_bookings and the
                                  sequences behind the IDENTITY columns
  t06_sample_data.sql             row counts and hand-checked fees (read-only)
  t07_views.sql                   each report view (read-only)

docs/
  er-diagram.png                  ER diagram
  test-results.md                 every check: what we tried, expected and actual result
```

## What was left out

Three items from the mid-term report were not built:

- **No double booking (rule 1).** The database doesn't stop two bookings on the same court at overlapping times.
- **Equipment stock (rule 5).** Rentals aren't checked against the quantity the centre owns.
- **Court availability query.** There's no query to list the courts free at a given date, time and sport.

Rules 1 and 5 need a trigger that reads the table it is changing, which Oracle blocks in a row-level trigger (ORA-04091, "table is mutating"). Doing it properly needs a compound trigger, so these are left as future work.
