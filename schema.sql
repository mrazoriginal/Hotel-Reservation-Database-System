-- Hotel Reservation Database System
-- Target: MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16)

CREATE DATABASE IF NOT EXISTS hotel_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE hotel_db;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NULL,
    email VARCHAR(100) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_customers_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(10) NOT NULL,
    room_type VARCHAR(50) NOT NULL,
    price_per_night DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'available',
    CONSTRAINT uq_rooms_room_number UNIQUE (room_number),
    CONSTRAINT chk_rooms_price_positive CHECK (price_per_night > 0),
    CONSTRAINT chk_rooms_status CHECK (status IN ('available', 'maintenance', 'inactive'))
) ENGINE=InnoDB;

CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'booked',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reservations_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_reservations_room
        FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_reservations_dates CHECK (check_out > check_in),
    CONSTRAINT chk_reservations_status
        CHECK (status IN ('booked', 'checked_in', 'checked_out', 'cancelled')),
    INDEX idx_reservations_room_dates (room_id, check_in, check_out),
    INDEX idx_reservations_customer (customer_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'completed',
    last_refund_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_payments_reservation
        FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_payments_amount_positive CHECK (amount > 0),
    CONSTRAINT chk_payments_refund_range CHECK (refund_amount >= 0 AND refund_amount <= amount),
    CONSTRAINT chk_payments_status
        CHECK (payment_status IN ('completed', 'partially_refunded', 'refunded')),
    INDEX idx_payments_reservation (reservation_id)
) ENGINE=InnoDB;

-- Use this procedure for reservation creation. It locks the room row so two
-- concurrent booking requests for the same room cannot both pass the overlap check.
DROP PROCEDURE IF EXISTS create_reservation;
DELIMITER //
CREATE PROCEDURE create_reservation(
    IN p_customer_id INT,
    IN p_room_id INT,
    IN p_check_in DATE,
    IN p_check_out DATE
)
BEGIN
    DECLARE v_room_id INT DEFAULT NULL;
    DECLARE v_conflicts INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_check_in IS NULL OR p_check_out IS NULL OR p_check_out <= p_check_in THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Check-out date must be later than check-in date.';
    END IF;

    START TRANSACTION;

    SELECT room_id INTO v_room_id
    FROM rooms
    WHERE room_id = p_room_id AND status = 'available'
    FOR UPDATE;

    IF v_room_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Room does not exist or is not available.';
    END IF;

    SELECT COUNT(*) INTO v_conflicts
    FROM reservations
    WHERE room_id = p_room_id
      AND status IN ('booked', 'checked_in')
      AND p_check_in < check_out
      AND p_check_out > check_in;

    IF v_conflicts > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'The room is already reserved for part of this period.';
    END IF;

    INSERT INTO reservations (customer_id, room_id, check_in, check_out, status)
    VALUES (p_customer_id, p_room_id, p_check_in, p_check_out, 'booked');

    COMMIT;
END//
DELIMITER ;

-- Relationship summary:
-- customers 1 --- N reservations
-- rooms 1 --- N reservations (over time)
-- reservations 1 --- N payments (supports deposits/partial payments)
