USE hotel_db;

-- =========================
-- SELECT examples
-- =========================

-- 1. List all customers.
SELECT * FROM customers ORDER BY customer_id;

-- 2. List rooms currently available for booking.
SELECT room_id, room_number, room_type, price_per_night
FROM rooms
WHERE status = 'available'
ORDER BY price_per_night;

-- 3. Reservation details with customer and room information.
SELECT
    r.reservation_id,
    c.full_name,
    rm.room_number,
    rm.room_type,
    r.check_in,
    r.check_out,
    r.status
FROM reservations AS r
JOIN customers AS c ON c.customer_id = r.customer_id
JOIN rooms AS rm ON rm.room_id = r.room_id
ORDER BY r.check_in;

-- 4. Total payments received.
SELECT COALESCE(SUM(amount), 0) AS total_revenue
FROM payments;

-- 5. Payment total per reservation.
SELECT
    r.reservation_id,
    c.full_name,
    COALESCE(SUM(p.amount), 0) AS amount_paid
FROM reservations AS r
JOIN customers AS c ON c.customer_id = r.customer_id
LEFT JOIN payments AS p ON p.reservation_id = r.reservation_id
GROUP BY r.reservation_id, c.full_name
ORDER BY r.reservation_id;

-- 6. Reservations in a date range.
SELECT reservation_id, room_id, check_in, check_out, status
FROM reservations
WHERE check_in < '2027-01-01'
  AND check_out > '2026-12-01'
  AND status IN ('booked', 'checked_in');

-- =========================
-- INSERT example
-- =========================

INSERT INTO customers (full_name, phone, email)
VALUES ('Test Customer', '555000111', 'test.customer@example.com');

-- Create a reservation through the transaction-safe procedure.
-- Replace the IDs/dates if running after modifying the sample data.
CALL create_reservation(7, 6, '2027-01-05', '2027-01-08');

-- =========================
-- UPDATE example
-- =========================

UPDATE customers
SET phone = '555000222'
WHERE customer_id = 6;

UPDATE reservations
SET status = 'cancelled'
WHERE reservation_id = 5
  AND status = 'booked';

-- =========================
-- DELETE example
-- =========================

-- Delete a payment first if it exists; FK constraints prevent deleting
-- a reservation that still has payment records.
DELETE FROM payments
WHERE reservation_id = 6;

-- Delete only the test customer when no reservations reference it.
-- This statement is intentionally safe: RESTRICT protects referenced rows.
DELETE FROM reservations
WHERE reservation_id = 6;

DELETE FROM customers
WHERE customer_id = 7
  AND NOT EXISTS (
      SELECT 1 FROM reservations
      WHERE reservations.customer_id = customers.customer_id
  );

-- =========================
-- Overlap validation example
-- =========================

-- This call should fail if room 1 already has a conflicting active booking.
-- The procedure checks date overlap and serializes booking attempts per room.
-- CALL create_reservation(1, 1, '2026-12-03', '2026-12-07');
