# Test Results

Indoor Sports Facility Booking System — COMP 3610

Every test script is in `tests/`. Each one inserts rows, tries things that
should fail, and ends with `ROLLBACK`, so it leaves the database as it found it.
Tests were run on Oracle FreeSQL from VS Code (Oracle SQL Developer extension),
after a clean `install.sql`.

A test **passes** when a valid row is accepted and a bad row is rejected with
the expected error. An error is the good outcome for a bad row: it means the
database protected itself.

**Summary:** 8 test scripts, 67 checks: 66 passed, 0 failures, 1 not recorded yet (t05b check 8).

---

## t01 — Parent tables (Part 1)

| # | What we tried | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Insert a valid plan, customer, sport, court and equipment item | Accepted | 1 row inserted (each) | ✅ |
| 2 | Leave out `court_status` and `registered_on` | Defaults fill in | `Available`, today's date | ✅ |
| 3 | Customer with email `not-an-email` | ORA-02290 | ORA-02290 `CK_CUSTOMER_EMAIL` | ✅ |
| 4 | Second customer with the same phone | ORA-00001 | ORA-00001 `UQ_CUSTOMER_PHONE` | ✅ |
| 5 | Customer with no last name | ORA-01400 | ORA-01400 `CUSTOMER.LAST_NAME` | ✅ |
| 6 | Court type `Grass` | ORA-02290 | ORA-02290 `CK_COURT_TYPE` | ✅ |
| 7 | Hourly rate of −10 | ORA-02290 | ORA-02290 `CK_COURT_RATE` | ✅ |
| 8 | Membership plan with a 120% discount | ORA-02290 | ORA-02290 `CK_MEMBERSHIP_PLAN_DISC` | ✅ |

## t02 — Child tables (Part 2)

| # | What we tried | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Insert valid parent rows, a membership, a booking, a rental and a payment | Accepted | 11 rows inserted | ✅ |
| 2 | 90-minute booking (18:00–19:30) | `duration_hours` = 1.5, `booking_date` = the day | 1.5, 05-DEC-26 | ✅ |
| 3 | Book Soccer on a court that only hosts Badminton | ORA-02291 | ORA-02291 `FK_BOOKING_COURT_SPORT` | ✅ |
| 4 | Delete a court that is in use | ORA-02292 | ORA-02292 `FK_COURT_SPORT_COURT` | ✅ |
| 5 | Booking that ends before it starts | ORA-02290 | ORA-02290 `CK_BOOKING_TIMES` | ✅ |
| 6 | Booking that runs past midnight | ORA-02290 | ORA-02290 `CK_BOOKING_SAME_DAY` | ✅ |
| 7 | Payment method `Bitcoin` | ORA-02290 | ORA-02290 `CK_PAYMENT_METHOD` | ✅ |
| 8 | Payment for a booking that doesn't exist | ORA-02291 | ORA-02291 `FK_PAYMENT_BOOKING` | ✅ |
| 9 | Same item twice on one booking | ORA-00001 | ORA-00001 `PK_EQUIPMENT_RENTAL` | ✅ |
| 10 | Membership that ends before it starts | ORA-02290 | ORA-02290 `CK_MEMBERSHIP_DATES` | ✅ |

> Test 10 was run as an INSERT, before Part 4. Since Part 4 the trigger sets
> `end_date` on insert, so the script now tests this rule with an UPDATE.

## t03 — Indexes (Part 3)

| # | What we checked | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Columns of our indexes (`user_ind_columns`) | 8 rows (one index has 2 columns) | 8 rows, `COURT_ID` 1 and `START_TIME` 2 | ✅ |
| 2 | Number of our indexes | 7 | 7 | ✅ |
| 3 | Indexes Oracle created for primary keys and UNIQUE columns | 16 (10 PK + 6 unique) | 16 | ✅ |
| 4 | `EXPLAIN PLAN` for bookings on one court from a given time | Uses our index | `INDEX RANGE SCAN IX_BOOKING_COURT_START` | ✅ |

## t04 — Row-level triggers (Part 4)

| # | What we tried | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Gold membership (12 months) from 2026-12-01, no end date typed | End date 2027-12-01 | 01-DEC-27 | ✅ |
| 2 | Silver membership (6 months) from 2026-12-01 | End date 2027-06-01 | 01-JUN-27 | ✅ |
| 3 | Membership with a plan that doesn't exist | ORA-20002 | ORA-20002 "Membership plan 999999 does not exist." | ✅ |
| 4 | 2-hour booking at $40/h, no membership | Fee 80 | 80 | ✅ |
| 5 | Same, Gold member (20%) | Fee 64 | 64 | ✅ |
| 6 | Same, member with Silver (10%) and Gold (20%) | Higher discount wins: 64 | 64 | ✅ |
| 7 | Same, Expired membership, with a wrong fee (999) typed | Trigger ignores it: 80 | 80 | ✅ |
| 8 | Shorten a booking to 1 hour | Fee recalculated to 40 | 40 | ✅ |
| 9 | New booking on a court under Maintenance | ORA-20001 | ORA-20001 "Court 2 is under maintenance…" | ✅ |
| 10 | Move a booking to a court under Maintenance | ORA-20001 | ORA-20001 | ✅ |
| 11 | Rent 3 rackets at $5 | Fee 15 | 15 | ✅ |
| 12 | Change the quantity to 2 | Fee recalculated to 10 | 10 | ✅ |
| 13 | Rent an item that doesn't exist | ORA-20003 | ORA-20003 "Equipment item 999999 does not exist." | ✅ |

## t05 — Function and procedure (Part 5)

| # | What we tried | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | `booking_balance` on a booking: fee 80 + rentals 10 − paid 50 (a Pending 20 doesn't count) | 40 | 40 | ✅ |
| 2 | Mark the Pending payment as Paid | 20 | 20 | ✅ |
| 3 | `booking_balance` on a booking that doesn't exist | NULL | NULL | ✅ |
| 4 | `cancel_booking` on that booking | Cancelled, 2 payments refunded | "Booking 1 cancelled. 2 payment(s) refunded." | ✅ |
| 5 | Check after cancelling | Status Cancelled, balance 0, both payments Refunded | Cancelled, 0, Refunded ×2 | ✅ |
| 6 | Cancel the same booking again | ORA-20007 | ORA-20007 "Booking 1 is already cancelled." | ✅ |
| 7 | Cancel a booking that doesn't exist | ORA-20009 | ORA-20009 "Booking 999999 does not exist." | ✅ |

## t05b — Cursors and sequences (Part 5)

Tests `customer_balance` (function, explicit cursor), `complete_past_bookings`
(procedure, cursor FOR loop) and the sequences behind the IDENTITY columns.
Run with the sample data loaded; ends with `ROLLBACK`.

| # | What we tried | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | `customer_balance` for three customers checked by hand: Ethan (one booking owing 125), Noah (64 + 61.5), Daniel (one booking owing 45) | 125, 125.5, 45 | 125, 125.5, 45 | ✅ |
| 2 | Same totals from adding up `vw_booking_balance` per customer | Same 12 totals as the function | Identical: Priya 135.75 highest, Aisha and Lucas 0 | ✅ |
| 3 | `customer_balance` for a customer who doesn't exist | 0 | 0 | ✅ |
| 4 | Confirmed bookings that have already ended (run on 2026-12-03) | The ones `complete_past_bookings` should pick up | Bookings 30 (2026-12-02) and 31 (2026-12-03) | ✅ |
| 5 | Run `complete_past_bookings` | One line per booking, then the count | "Booking 30 (Priya Sandhu, 2026-12-02 18:00) marked Completed.", "Booking 31 (Maya Chen, 2026-12-03 17:00) marked Completed.", "2 booking(s) marked Completed." | ✅ |
| 6 | Confirmed bookings that have ended, after the run | 0 | 0 | ✅ |
| 7 | Run `complete_past_bookings` again | Nothing to do | "0 booking(s) marked Completed." | ✅ |
| 8 | Sequences behind the IDENTITY columns (`user_tab_identity_cols`) | 8 rows: every table except court_sport and equipment_rental | *Not recorded yet: the saved output stops after BOOKING, COURT, CUSTOMER, EQUIPMENT* | |

> Checks 4 and 5 depend on the date the test is run: only bookings that have
> ended by then are picked up. The 12 customer totals add up to 841.25, the
> same as the 17 per-booking balances in t06 check 9.

## t06 — Sample data (Part 6)

Read-only: this script only queries the sample data loaded by `install.sql`.

| # | What we checked | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Rows per table | Plans 3, customers 12, memberships 7, sports 5, courts 6, equipment 7, court_sport 12, bookings 40, rentals 26, payments 31 | Exactly those counts (10 rows) | ✅ |
| 2 | Membership end dates set by the trigger (start + plan months) | 7 memberships, each ending one plan length after it starts | All 7 correct, e.g. Silver 10-APR-26 → 10-OCT-26, Gold 01-JUN-26 → 01-JUN-27, Platinum 15-AUG-26 → 15-AUG-27 | ✅ |
| 3 | Court fee: Chloe, Court A, 1.5 h at $40, Silver but Expired | 60 (no discount) | 60 | ✅ |
| 4 | Court fee: Priya, Court C, 2 h at $45, Platinum 30% | 63 | 63 | ✅ |
| 5 | Court fee: Zara, Turf 2, 1 h at $55, Silver 10% and Gold 20% | 44 (higher discount wins) | 44 | ✅ |
| 6 | Bookings by status | Completed 26, Confirmed 11, Cancelled 3 | Completed 26, Confirmed 11, Cancelled 3 | ✅ |
| 7 | Bookings by sport | Badminton most popular | Badminton 19, Soccer 7, Pickleball 6, Basketball 4, Volleyball 4 | ✅ |
| 8 | Bookings on Court D (under Maintenance) | 0 | 0 | ✅ |
| 9 | Bookings that still owe money (`booking_balance` > 0) | Some unpaid and part-paid bookings | 17 bookings, from 125 (booking 8, Ethan Moreau) down to 20 (booking 38, Liam Okafor) | ✅ |

> Check 7 counts every booking, so Badminton shows 19 here and 18 in
> `vw_sport_popularity` (t07), which leaves out the cancelled one.
> Check 9 includes booking 2 (Chloe, Court A, 2026-09-06) owing 60, the same
> balance worked out by hand in t07 check 6.

## t07 — Report views (Part 7)

| # | What we checked | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | `vw_sport_popularity` | Badminton most popular | Badminton 18 bookings, 26 hours | ✅ |
| 2 | `vw_peak_hours` | Evening peak | 17:00 (7), 18:00 (5), 19:00 (5) | ✅ |
| 3 | `vw_top_customers` | A few frequent customers | Maya Chen and Priya Sandhu, 5 bookings each | ✅ |
| 4 | `vw_monthly_revenue` | Paid payments per month | Aug 20, Sep 316, Oct 468, Nov 659, Dec 40 | ✅ |
| 5 | `vw_equipment_demand` | Every item listed | 7 items, Badminton racket most rented (18 units) | ✅ |
| 6 | `vw_booking_balance`, checked by hand: Chloe, Court A, 2026-09-06: 60 + 20 − 20 | 60 | 60 | ✅ |
| 7 | Revenue leaves out Pending and Refunded payments | All 1583, Paid 1503, view 1503 | 1583, 1503, 1503 | ✅ |
| 8 | Views saved in the database | 6 | 6 | ✅ |

> Cancelled bookings are left out of the activity reports, which is why
> Badminton shows 18 bookings and not 19.

---

## Rules from the report that were not built

| Rule | Status |
|---|---|
| Rule 1: no overlapping bookings on the same court | Not built. A court can be double-booked. |
| Rule 5: equipment can't be rented beyond the quantity owned | Not built. Stock isn't checked. |
| Court availability query | Not built. |

These rules need a trigger that reads the same table it is changing, which
Oracle blocks in a row-level trigger (ORA-04091, "table is mutating").
They are left as future work.
