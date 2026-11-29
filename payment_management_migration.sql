-- Apply this ONCE to an existing hotel_db created with the previous schema.sql.
-- Existing payment rows are preserved and receive refund_amount=0 and payment_status='completed'.
USE hotel_db;

ALTER TABLE payments
    ADD COLUMN refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00 AFTER amount,
    ADD COLUMN payment_status VARCHAR(20) NOT NULL DEFAULT 'completed' AFTER payment_method,
    ADD COLUMN last_refund_at TIMESTAMP NULL DEFAULT NULL AFTER payment_status,
    ADD CONSTRAINT chk_payments_refund_range
        CHECK (refund_amount >= 0 AND refund_amount <= amount),
    ADD CONSTRAINT chk_payments_status
        CHECK (payment_status IN ('completed', 'partially_refunded', 'refunded'));
