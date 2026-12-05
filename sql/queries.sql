-- Q1: Every room with its number of confirmed bookings and their total value (0 if none).
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id) AS confirmed_bookings,
       COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q2: Guests who have more than one booking (GROUP BY + HAVING).
SELECT g.id, g.firstname, g.lastname, COUNT(b.id) AS bookings
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- Q3: Rooms free every night from 12 Mar to the morning of 14 Mar (checkout day frees the room).
-- A booking blocks a room if checkin < 14 Mar AND checkout > 12 Mar; cancelled bookings are ignored.
SELECT r.id, r.room_number, r.room_type
FROM rooms r
WHERE NOT EXISTS (
  SELECT 1 FROM bookings b
  WHERE b.room_id = r.id
    AND LOWER(b.status) <> 'cancelled'
    AND b.checkin  < DATE '2026-03-14'
    AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Q4: Nights booked per room in March 2026 (stays clipped to March, cancelled ignored,
-- invalid date ranges count as 0, rooms with no bookings show 0).
SELECT r.id, r.room_number,
       COALESCE(SUM(CASE WHEN b.id IS NOT NULL THEN
         GREATEST(0, LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01'))
       END), 0) AS march_nights
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id AND LOWER(b.status) <> 'cancelled'
GROUP BY r.id, r.room_number
ORDER BY r.id;
-- Part 5.2: Data audit. One row per problem found; check_id (A01 to A21) names the problem.
-- Part 5.2 continued: constraints that would have prevented each problem.
-- These would FAIL on the current data, which proves the problems exist. Run them on a clean schema.
ALTER TABLE rooms    ADD CONSTRAINT uq_room_number UNIQUE (room_number);                          -- A01
ALTER TABLE rooms    ADD CONSTRAINT ck_price CHECK (price_per_night > 0);                         -- A02
ALTER TABLE rooms    ALTER COLUMN price_per_night SET NOT NULL;                                   -- A02
CREATE UNIQUE INDEX uq_guest_email ON guests (LOWER(email));                                      -- A03
ALTER TABLE guests   ADD CONSTRAINT ck_email CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$');       -- A04
ALTER TABLE bookings ADD CONSTRAINT ck_dates CHECK (checkout > checkin);                          -- A06
ALTER TABLE bookings ADD CONSTRAINT fk_room  FOREIGN KEY (room_id)  REFERENCES rooms(id);         -- A07
ALTER TABLE bookings ADD CONSTRAINT fk_guest FOREIGN KEY (guest_id) REFERENCES guests(id);        -- A08
ALTER TABLE payments ADD CONSTRAINT fk_booking FOREIGN KEY (booking_id) REFERENCES bookings(id);  -- A09
ALTER TABLE messages ADD CONSTRAINT fk_msg_guest FOREIGN KEY (guest_id) REFERENCES guests(id);    -- A10
ALTER TABLE bookings ADD CONSTRAINT ck_status CHECK (status IN ('confirmed','cancelled'));        -- A11
CREATE EXTENSION IF NOT EXISTS btree_gist;
ALTER TABLE bookings ADD CONSTRAINT no_overlap EXCLUDE USING gist
  (room_id WITH =, daterange(checkin, checkout) WITH &&) WHERE (status <> 'cancelled');           -- A12
ALTER TABLE bookings ADD CONSTRAINT ck_created CHECK (created_at::date <= checkin);               -- A19
-- A13, A15, A17, A18, A20, A21 compare values across tables, so a CHECK cannot do it; they need triggers or server-side logic.
-- A14: add an idempotency_key column to payments and make it UNIQUE.
-- A16: remove depositpaid or derive it from captured payments.
