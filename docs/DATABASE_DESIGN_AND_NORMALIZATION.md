# Database Design: Relational Mapping and Normalization

## 1. Relational mapping

The ER model is mapped to four relations:

1. **CUSTOMERS**(`customer_id` PK, `full_name`, `phone`, `email` UNIQUE, `created_at`)
2. **ROOMS**(`room_id` PK, `room_number` UNIQUE, `room_type`, `price_per_night`, `status`)
3. **RESERVATIONS**(`reservation_id` PK, `customer_id` FK → CUSTOMERS, `room_id` FK → ROOMS, `check_in`, `check_out`, `status`, `created_at`)
4. **PAYMENTS**(`payment_id` PK, `reservation_id` FK → RESERVATIONS, `amount`, `refund_amount`, `payment_date`, `payment_method`, `payment_status`, `last_refund_at`)

The 1:N relationships are implemented by placing the foreign key on the many-side relation. No separate junction table is needed because none of the relationships is many-to-many.

## 2. Functional dependencies

The following dependencies are based on the declared primary and alternate keys:

- CUSTOMERS: `customer_id → full_name, phone, email, created_at`; also `email → customer_id, full_name, phone, created_at` when email is non-NULL and unique.
- ROOMS: `room_id → room_number, room_type, price_per_night, status`; also `room_number → room_id, room_type, price_per_night, status`.
- RESERVATIONS: `reservation_id → customer_id, room_id, check_in, check_out, status, created_at`.
- PAYMENTS: `payment_id → reservation_id, amount, refund_amount, payment_date, payment_method, payment_status, last_refund_at`.

## 3. Normalization analysis

### First Normal Form (1NF)

Each table has a primary key. Every column stores a single value of its declared domain; there are no repeating groups or arrays of values. Multiple payments for one reservation are represented as separate rows in PAYMENTS rather than as repeated payment columns in RESERVATIONS. Therefore, the relations satisfy 1NF.

### Second Normal Form (2NF)

All relations use single-column primary keys. Consequently, no non-key attribute can depend on only part of a composite primary key. The relations satisfy 2NF, assuming the functional dependencies listed above.

### Third Normal Form (3NF)

CUSTOMERS, ROOMS, and RESERVATIONS satisfy 3NF under the documented dependencies: each non-key attribute depends on the key, the whole key, and nothing but the key. Their descriptive attributes are stored with their own entity rather than copied into RESERVATIONS.

**Payment relation caveat:** the current implementation stores `payment_status` even though its business meaning is determined by `amount` and `refund_amount`:
- refund_amount = 0 → completed
- 0 < refund_amount < amount → partially_refunded
- refund_amount = amount → refunded

If this rule is mandatory, `payment_status` is a derived non-key attribute and introduces redundancy. For strict 3NF, remove the stored `payment_status` column and calculate it in SELECT queries (for example with CASE). The current schema should therefore be described as 3NF except for this deliberately redundant payment-status field, unless that field is removed.

## 4. Integrity and business rules

- `check_out > check_in` is enforced by a CHECK constraint.
- `price_per_night > 0` and `amount > 0` are enforced by CHECK constraints.
- Refunds cannot be negative or exceed the original payment amount.
- Foreign keys use RESTRICT on deletion to preserve referenced records and financial history.
- Reservation creation uses the `create_reservation` stored procedure to check date overlap under a room-row lock.
- A room can have multiple reservations over time; the procedure prevents overlapping active reservations.

## 5. Scope limitation

The payment screen is a manual accounting demonstration. It records payment and refund entries in the database; it does not connect to a payment gateway, charge cards, contact banks, or transfer money.
