USE hotel_db;

INSERT INTO customers (full_name, phone, email) VALUES
('John Smith', '123456789', 'john@example.com'),
('Emily Johnson', '987654321', 'emily@example.com'),
('Michael Brown', '555123456', 'michael@example.com'),
('Sarah Davis', '444987654', 'sarah@example.com'),
('David Wilson', '333222111', 'david@example.com'),
('Olivia Taylor', '222333444', 'olivia@example.com');

INSERT INTO rooms (room_number, room_type, price_per_night, status) VALUES
('101', 'Single', 80.00, 'available'),
('102', 'Single', 85.00, 'available'),
('201', 'Double', 120.00, 'available'),
('202', 'Double', 130.00, 'available'),
('301', 'Suite', 250.00, 'available'),
('302', 'Suite', 275.00, 'available'),
('401', 'Family', 180.00, 'available'),
('402', 'Family', 190.00, 'maintenance');

-- Example reservations use the procedure to apply the overlap check.
CALL create_reservation(1, 1, '2026-12-01', '2026-12-05');
CALL create_reservation(2, 3, '2026-12-10', '2026-12-12');
CALL create_reservation(3, 5, '2026-12-15', '2026-12-20');
CALL create_reservation(4, 2, '2026-12-03', '2026-12-06');
CALL create_reservation(5, 7, '2026-12-08', '2026-12-11');

-- A reservation may have multiple payment records (deposit + balance).
INSERT INTO payments (reservation_id, amount, payment_method) VALUES
(1, 160.00, 'Credit Card'),
(1, 160.00, 'Cash'),
(2, 240.00, 'Cash'),
(3, 500.00, 'Credit Card'),
(3, 750.00, 'Bank Transfer'),
(4, 255.00, 'Credit Card'),
(5, 540.00, 'Cash');
