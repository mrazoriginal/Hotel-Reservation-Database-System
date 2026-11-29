# Hotel Reservation Database System

A relational hotel booking database built with **MySQL 8.0.16+** and a lightweight **Flask** interface.

[▶ Watch the project demo](https://youtu.be/CVGKbdJrCKo)

## Database structure

The system contains four normalized core tables:

| Table | Purpose |
|---|---|
| `customers` | Guest contact information |
| `rooms` | Room number, type, nightly price, and operational status |
| `reservations` | Guest-room booking periods and reservation status |
| `payments` | One or more payments associated with a reservation |

### Relationships

- `customers` 1:N `reservations`
- `rooms` 1:N `reservations` over time
- `reservations` 1:N `payments` (supports deposits and split payments)

## Database safeguards

- Primary and foreign keys on all entity relationships.
- Required reservation and payment references use `NOT NULL`.
- Unique room numbers and customer email addresses (email may be NULL).
- CHECK constraints for positive prices/payments, valid dates, and allowed statuses.
- Foreign-key delete restrictions to prevent accidental loss of referenced records.
- `create_reservation` stored procedure uses a transaction and locks the room row before checking date conflicts. It prevents overlapping active bookings for the same room when all booking writes use this procedure.

**Compatibility:** MySQL 8.0.16 or later is required for enforced CHECK constraints. Use InnoDB tables.

## Project files

- `schema.sql` — database, tables, constraints, indexes, and booking procedure.
- `sample_data.sql` — sample customers, rooms, reservations, and payments.
- `queries.sql` — SELECT, INSERT, UPDATE, DELETE, aggregation, joins, and overlap-check examples.
- `app.py` — Flask routes for listing records and basic customer/reservation CRUD.

## Setup

1. Install MySQL 8.0.16+ and create a MySQL user with permission to create the database, tables, and stored procedures.
2. Run `schema.sql` in MySQL Workbench or the MySQL command-line client.
3. Run `sample_data.sql` to insert demonstration data.
4. Install Python dependencies:

   ```bash
   python -m pip install flask mysql-connector-python
   ```

5. Configure the database connection using environment variables. Defaults are:
   - `DB_HOST=localhost`
   - `DB_USER=root`
   - `DB_PASSWORD=` (empty)
   - `DB_NAME=hotel_db`

   Windows PowerShell example:

   ```powershell
   $env:DB_HOST="localhost"
   $env:DB_USER="root"
   $env:DB_PASSWORD="your_mysql_password"
   $env:DB_NAME="hotel_db"
   ```

6. Start the application:

   ```bash
   python app.py
   ```

7. Open http://127.0.0.1:5000

## CRUD and SQL practice

Open `queries.sql` for runnable examples of:
- SELECT and multi-table JOIN queries
- SUM and GROUP BY aggregation
- INSERT records and create a reservation through the stored procedure
- UPDATE customer and reservation data
- DELETE dependent records in a foreign-key-safe order

The Flask application also exposes POST routes for adding customers, adding reservations, updating reservation status, and deleting reservations.

## Normalization notes

The four-table design separates customer, room, reservation, and payment facts. Each table has a single-column primary key; non-key attributes describe the entity identified by that key. Customer details are not repeated in reservations, room details are not repeated in reservations, and payment facts are stored separately. This supports 1NF, 2NF, and 3NF for the documented attributes and dependencies. See the project report for the formal functional-dependency analysis and ER diagram.

## Important implementation note

The room-overlap rule is enforced by the `create_reservation` procedure. Do not insert reservations directly if you need the concurrency-safe overlap protection. In a production system, restrict direct INSERT privileges and route all bookings through the procedure.
