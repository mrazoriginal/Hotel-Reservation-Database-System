-- Upgrade an existing hotel_db to the current payment schema.
-- Safe to run more than once. Existing payment rows are preserved.
-- Requires MySQL 8.0.16+ (enforced CHECK constraints).
--
-- Fresh installations should run schema.sql instead; this migration is for
-- databases created by earlier project versions.

USE hotel_db;

DROP PROCEDURE IF EXISTS migrate_payment_schema_to_current;
DELIMITER //

CREATE PROCEDURE migrate_payment_schema_to_current()
BEGIN
    -- Add refund tracking to databases that predate payment management.
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'payments'
          AND COLUMN_NAME = 'refund_amount'
    ) THEN
        ALTER TABLE payments
            ADD COLUMN refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00
            AFTER amount;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'payments'
          AND COLUMN_NAME = 'last_refund_at'
    ) THEN
        ALTER TABLE payments
            ADD COLUMN last_refund_at TIMESTAMP NULL DEFAULT NULL
            AFTER payment_method;
    END IF;

    -- Remove the obsolete stored status and its constraint, if an earlier
    -- migration added them. The application derives status from refund totals.
    IF EXISTS (
        SELECT 1
        FROM information_schema.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'payments'
          AND CONSTRAINT_NAME = 'chk_payments_status'
          AND CONSTRAINT_TYPE = 'CHECK'
    ) THEN
        ALTER TABLE payments DROP CHECK chk_payments_status;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'payments'
          AND COLUMN_NAME = 'payment_status'
    ) THEN
        ALTER TABLE payments DROP COLUMN payment_status;
    END IF;

    -- Ensure the refund amount remains within the original payment amount.
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'payments'
          AND CONSTRAINT_NAME = 'chk_payments_refund_range'
          AND CONSTRAINT_TYPE = 'CHECK'
    ) THEN
        ALTER TABLE payments
            ADD CONSTRAINT chk_payments_refund_range
            CHECK (refund_amount >= 0 AND refund_amount <= amount);
    END IF;
END//

DELIMITER ;

CALL migrate_payment_schema_to_current();
DROP PROCEDURE migrate_payment_schema_to_current;
