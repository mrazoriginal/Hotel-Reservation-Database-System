-- Apply this ONCE after payment_management_migration.sql.
-- Removes the redundant stored payment_status attribute.
-- The Flask application derives the displayed status from amount and refund_amount.
USE hotel_db;

ALTER TABLE payments
    DROP CHECK chk_payments_status,
    DROP COLUMN payment_status;
