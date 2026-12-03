-- 03_indexes.sql
-- The seven indexes planned in Section 4 (Indexes) of the mid-term report.
--
-- Oracle creates an index automatically for every PRIMARY KEY and UNIQUE
-- constraint, but NOT for foreign keys. Without these, joins on foreign keys
-- are slower, and deleting or updating a parent row can lock the whole
-- child table while Oracle checks it.
-- Naming: ix_<table>_<column(s)>

------------------------------------------------------------------------
-- Booking
------------------------------------------------------------------------
-- Overlap checks (rule 1) and court-availability searches:
-- "bookings on this court around this time". court_id comes first because
-- every search names one court, then narrows by time.
CREATE INDEX ix_booking_court_start ON booking (court_id, start_time);

-- Customer booking history and vw_top_customers
CREATE INDEX ix_booking_customer ON booking (customer_id);

-- vw_sport_popularity
CREATE INDEX ix_booking_sport ON booking (sport_id);

------------------------------------------------------------------------
-- Membership
------------------------------------------------------------------------
-- Finding a customer's active membership when the court fee is calculated (rule 3)
CREATE INDEX ix_membership_customer ON membership (customer_id);

------------------------------------------------------------------------
-- Equipment_Rental
------------------------------------------------------------------------
-- Stock checks (rule 5) and vw_equipment_demand.
-- booking_id needs no index of its own: it is the first column of the
-- primary key (booking_id, equipment_id), so the PK index already covers it.
CREATE INDEX ix_rental_equipment ON equipment_rental (equipment_id);

------------------------------------------------------------------------
-- Payment
------------------------------------------------------------------------
-- Amount paid and owed per booking (vw_booking_balance)
CREATE INDEX ix_payment_booking ON payment (booking_id);

-- vw_monthly_revenue
CREATE INDEX ix_payment_date ON payment (payment_date);