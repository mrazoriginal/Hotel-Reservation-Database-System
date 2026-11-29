# Hotel Reservation Database System

A relational hotel reservation management system built with **MySQL 8.0.16+**, **Python**, **Flask**, and **HTML/Jinja**.

[Project demo video](https://youtu.be/CVGKbdJrCKo) · [GitHub repository](https://github.com/mrazoriginal/Hotel-Reservation-Database-System)

## Features

- Customer and room records.
- Reservation creation with date-overlap validation.
- Reservation status updates and safe deletion.
- Multiple payment entries per reservation.
- Partial and full refund recording while preserving payment history.
- Reservation and payment summaries in the web interface.
- SQL examples for SELECT, INSERT, UPDATE, DELETE, JOIN, and aggregation.

**Payment scope:** The payment module is a manual database ledger for coursework. It records payment and refund information; it does not charge cards, connect to banks, or transfer real money.

## Database design

The database contains four tables:

| Table | Purpose |
|---|---|
| `customers` | Customer contact details |
| `rooms` | Room number, type, nightly price, and availability status |
| `reservations` | Customer/room booking dates and reservation status |
| `payments` | Payment and cumulative refund records |

Relationships:

- `customers` 1:N `reservations`
- `rooms` 1:N `reservations` over time
- `reservations` 1:N `payments`

Primary keys, foreign keys, UNIQUE constraints, CHECK constraints, and indexes enforce data integrity. Foreign keys use restrictive deletion behavior so referenced records and financial history are not silently removed.

The `create_reservation` stored procedure uses a transaction and locks the selected room while checking for overlapping active reservations. The Flask application creates reservations through this procedure.

Payment status is **derived**, not stored:
- No refund: `completed`
- Partial refund: `partially_refunded`
- Full refund: `refunded`

The current schema stores `amount` and `refund_amount`; the Flask query calculates the display status. This avoids redundant status data.

## Requirements

- MySQL **8.0.16 or later** (required for enforced CHECK constraints).
- Python 3.10+ recommended.
- MySQL Workbench (optional; useful for running and inspecting SQL).
- Python packages listed in `requirements.txt`.

## Setup: fresh installation

For a new database:

1. Clone or download this repository.
2. Open MySQL Workbench and run `schema.sql`.
3. Run `sample_data.sql` once to insert the demonstration records. Do not rerun it on a populated database; its sample emails and room numbers are unique.
4. Install Python dependencies:

   ```bash
   python -m pip install -r requirements.txt
   ```

5. Configure the database connection in the terminal used to start Flask.

   Windows PowerShell:

   ```powershell
   $env:DB_HOST="localhost"
   $env:DB_USER="root"
   $env:DB_PASSWORD="your_mysql_password"
   $env:DB_NAME="hotel_db"
   ```

   Do not put your real database password in source code or commit it to Git.

6. Start the application:

   ```bash
   python app.py
   ```

7. Open [http://127.0.0.1:5000](http://127.0.0.1:5000).

The application defaults to local development settings. For deployment, set a strong `FLASK_SECRET_KEY`, use a dedicated least-privilege MySQL account, and run behind a production WSGI server rather than Flask's development server.

## Upgrade: existing database

If you already have an earlier version of `hotel_db` containing reservations or payments:

1. **Back up the database first.**
2. Do not rerun `schema.sql` and do not drop/recreate `hotel_db`.
3. Run **`migrate_to_current.sql` once** (it is safe to rerun).
4. Update your local `app.py` and `templates/index.html` to the current repository versions.
5. Restart Flask.

The consolidated migration:
- Adds `refund_amount` and `last_refund_at` if they are missing.
- Removes the obsolete stored `payment_status` field and its old CHECK constraint if present.
- Ensures the refund-range CHECK constraint exists.
- Preserves existing payment rows and their original amounts.

It handles both the older pre-payment-management schema and the intermediate schema produced by the two former migration files. The former migration files have been removed from the current project to avoid ambiguity.

## Configuration

The application reads these environment variables:

| Variable | Default | Description |
|---|---|---|
| `DB_HOST` | `localhost` | MySQL server |
| `DB_USER` | `root` | MySQL username |
| `DB_PASSWORD` | empty | MySQL password |
| `DB_NAME` | `hotel_db` | Database name |
| `FLASK_SECRET_KEY` | generated for local run | Flask session signing key |
| `FLASK_DEBUG` | `0` | Set to `1` only for local debugging |

## Project files

| File | Description |
|---|---|
| `app.py` | Flask routes and application logic |
| `templates/index.html` | Web interface for customers, reservations, payments, and refunds |
| `schema.sql` | Current database schema, constraints, indexes, and reservation procedure |
| `sample_data.sql` | Demonstration records (run once on a fresh database) |
| `migrate_to_current.sql` | Consolidated upgrade script for existing databases |
| `queries.sql` | Demonstration SQL queries and CRUD examples |
| `docs/ER_DIAGRAM.md` | ER diagram, cardinality, and integrity rules |
| `docs/DATABASE_DESIGN_AND_NORMALIZATION.md` | Relational mapping, functional dependencies, and 1NF–3NF analysis |
| `requirements.txt` | Python dependencies |

## CRUD and payment behavior

- **Create:** Add customers, create reservations through the stored procedure, and record payment ledger entries.
- **Read:** Browse customers, reservations, payment history, and payment totals.
- **Update:** Change reservation status and record partial/full refunds.
- **Delete:** Delete an unpaid reservation only. A reservation with payment records cannot be deleted; cancel it instead to preserve its financial history.

Refunds update the cumulative `refund_amount` on the original payment record. The database CHECK constraint prevents refunds below zero or above the original payment amount.

The SQL examples in `queries.sql` include safe, commented examples. Review IDs and conditions before uncommenting any INSERT, UPDATE, or DELETE statement against your own data.

## Normalization and documentation

The schema separates customers, rooms, reservations, and payments. The design and normalization document explains the functional dependencies and the reasoning for 1NF, 2NF, and 3NF. The ER diagram is maintained in Mermaid format in `docs/ER_DIAGRAM.md`.

## Troubleshooting

### Flask module not found

Make sure VS Code is using the same Python interpreter where dependencies were installed:

```powershell
python -m pip install -r requirements.txt
```

In VS Code, use **Ctrl+Shift+P → Python: Select Interpreter** and select that interpreter.

### MySQL error 1045: access denied

Set the correct password in the same PowerShell session before starting Flask:

```powershell
$env:DB_PASSWORD="your_mysql_password"
python app.py
```

The variable is session-scoped. Set it again after opening a new terminal.

### Database connection or missing-table errors

Check that MySQL is running, the environment variables point to the intended database, and the correct setup path was completed:
- Fresh database: `schema.sql`, then `sample_data.sql`.
- Existing database: back up, then `migrate_to_current.sql`; do not recreate the database.

## Academic project scope

This repository includes the database implementation, ER model, relational mapping, normalization notes, SQL examples, and a Flask demonstration interface. Screenshots of local execution and database query results should be captured from the running environment for the final academic submission.
