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

-- 3. Reservation details with customer, room, and payment summary.
SELECT
    r.reservation_id, c.full_name, rm.room_number,
    r.check_in, r.check_out, r.status,
    COUNT(p.payment_id) AS payment_count,
    COALESCE(SUM(p.amount - p.refund_amount), 0.00) AS net_paid
FROM reservations AS r
JOIN customers AS c ON c.customer_id = r.customer_id
JOIN rooms AS rm ON rm.room_id = r.room_id
LEFT JOIN payments AS p ON p.reservation_id = r.reservation_id
GROUP BY r.reservation_id, c.full_name, rm.room_number,
         r.check_in, r.check_out, r.status
ORDER BY r.check_in;

-- 4. Total net payments retained after refunds.
SELECT COALESCE(SUM(amount - refund_amount), 0.00) AS net_revenue
FROM payments;

-- 5. Payment total per reservation.
SELECT reservation_id,
       COUNT(*) AS payment_count,
       SUM(amount) AS gross_paid,
       SUM(refund_amount) AS total_refunded,
       SUM(amount - refund_amount) AS net_paid
FROM payments
GROUP BY reservation_id
ORDER BY reservation_id;

-- 6. Reservations in a date range.
SELECT reservation_id, room_id, check_in, check_out, status
FROM reservations
WHERE check_in < '2027-01-01'
  AND check_out > '2026-12-01'
  AND status IN ('booked', 'checked_in');

-- =========================
-- INSERT examples
-- =========================

INSERT INTO customers (full_name, phone, email)
VALUES ('Test Customer', '555000111', 'test.customer@example.com');

-- Use valid IDs and dates for your database.
-- CALL create_reservation(7, 6, '2027-01-05', '2027-01-08');

-- Record a manual payment entry (does not process a real transaction).
-- INSERT INTO payments (reservation_id, amount, payment_method)
-- VALUES (8, 100.00, 'Cash');

-- =========================
-- UPDATE examples
-- =========================

UPDATE customers
SET phone = '555000222'
WHERE customer_id = 6;

UPDATE reservations
SET status = 'cancelled'
WHERE reservation_id = 5
  AND status = 'booked';

-- Record a refund without deleting the payment history.
-- UPDATE payments
-- SET refund_amount = 25.00,
--     payment_status = 'partially_refunded',
--     last_refund_at = CURRENT_TIMESTAMP
-- WHERE payment_id = 1 AND refund_amount + 25.00 <= amount;

-- =========================
-- DELETE examples
-- =========================

-- A payment-linked reservation cannot be deleted; preserve its ledger and cancel it.
-- UPDATE reservations SET status = 'cancelled' WHERE reservation_id = 1;

-- Delete only an unpaid test reservation.
-- DELETE FROM reservations
-- WHERE reservation_id = 999
--   AND NOT EXISTS (
--       SELECT 1 FROM payments WHERE payments.reservation_id = reservations.reservation_id
--   );

-- Delete a test customer only after all reservations referencing it are removed.
-- DELETE FROM customers
-- WHERE customer_id = 999
--   AND NOT EXISTS (
--       SELECT 1 FROM reservations
--       WHERE reservations.customer_id = customers.customer_id
--   );
