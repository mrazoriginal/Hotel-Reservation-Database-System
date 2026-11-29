# Entity–Relationship Diagram

The following ER model represents the implemented MySQL schema.

```mermaid
erDiagram
    CUSTOMERS ||--o{ RESERVATIONS : places
    ROOMS ||--o{ RESERVATIONS : assigned_to_over_time
    RESERVATIONS ||--o{ PAYMENTS : has

    CUSTOMERS {
        int customer_id PK
        varchar full_name
        varchar phone
        varchar email UK
        timestamp created_at
    }
    ROOMS {
        int room_id PK
        varchar room_number UK
        varchar room_type
        decimal price_per_night
        varchar status
    }
    RESERVATIONS {
        int reservation_id PK
        int customer_id FK
        int room_id FK
        date check_in
        date check_out
        varchar status
        timestamp created_at
    }
    PAYMENTS {
        int payment_id PK
        int reservation_id FK
        decimal amount
        decimal refund_amount
        timestamp payment_date
        varchar payment_method
        varchar payment_status
        timestamp last_refund_at
    }
```

## Cardinality and participation

- **CUSTOMERS 1:N RESERVATIONS:** each reservation references exactly one customer; a customer may have zero or many reservations.
- **ROOMS 1:N RESERVATIONS:** each reservation references exactly one room; a room may be referenced by many reservations over different periods.
- **RESERVATIONS 1:N PAYMENTS:** each payment references exactly one reservation; a reservation may have zero or many payment records.

## Integrity rules

- Primary keys uniquely identify rows.
- Foreign keys prevent orphan reservations and payments.
- Room number and non-null customer email values are unique.
- Check constraints validate positive room prices and payment amounts, valid date ranges, and allowed status values.
- The `create_reservation` procedure checks overlapping active reservations while holding a lock on the room row.
- A reservation with payment records cannot be deleted; cancellation preserves its financial history.

> Note: `payment_status` is currently stored alongside `amount` and `refund_amount`, although it can be derived from those values. This is a denormalization and should be removed or explicitly justified before claiming strict 3NF for the payment relation.
