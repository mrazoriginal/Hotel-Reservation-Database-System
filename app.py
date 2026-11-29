import os
from decimal import Decimal, InvalidOperation

from flask import Flask, render_template, request, redirect, url_for, flash
import mysql.connector
from mysql.connector import Error

app = Flask(__name__)
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "change-this-development-secret")

PAYMENT_METHODS = {"Cash", "Credit Card", "Bank Transfer"}


def get_db_connection():
    """Create a fresh connection for each request; keep credentials out of source."""
    return mysql.connector.connect(
        host=os.environ.get("DB_HOST", "localhost"),
        user=os.environ.get("DB_USER", "root"),
        password=os.environ.get("DB_PASSWORD", ""),
        database=os.environ.get("DB_NAME", "hotel_db"),
    )


def parse_money(value):
    try:
        amount = Decimal(value).quantize(Decimal("0.01"))
    except (InvalidOperation, TypeError, ValueError):
        return None
    return amount if amount > 0 else None


@app.route("/")
def index():
    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("""
            SELECT customer_id, full_name, phone, email
            FROM customers
            ORDER BY customer_id
        """)
        customers = cursor.fetchall()

        cursor.execute("""
            SELECT r.reservation_id, c.full_name, rm.room_number,
                   r.check_in, r.check_out, r.status,
                   COALESCE(p.payment_count, 0) AS payment_count,
                   COALESCE(p.net_paid, 0.00) AS net_paid
            FROM reservations AS r
            JOIN customers AS c ON c.customer_id = r.customer_id
            JOIN rooms AS rm ON rm.room_id = r.room_id
            LEFT JOIN (
                SELECT reservation_id, COUNT(*) AS payment_count,
                       SUM(amount - refund_amount) AS net_paid
                FROM payments
                GROUP BY reservation_id
            ) AS p ON p.reservation_id = r.reservation_id
            ORDER BY r.check_in
        """)
        reservations = cursor.fetchall()

        cursor.execute("""
            SELECT p.payment_id, p.reservation_id, c.full_name, rm.room_number,
                   p.amount, p.refund_amount, (p.amount - p.refund_amount) AS balance,
                   p.payment_method, p.payment_date,
                   CASE
                       WHEN p.refund_amount = 0 THEN 'completed'
                       WHEN p.refund_amount = p.amount THEN 'refunded'
                       ELSE 'partially_refunded'
                   END AS payment_status
            FROM payments AS p
            JOIN reservations AS r ON r.reservation_id = p.reservation_id
            JOIN customers AS c ON c.customer_id = r.customer_id
            JOIN rooms AS rm ON rm.room_id = r.room_id
            ORDER BY p.payment_date DESC, p.payment_id DESC
        """)
        payments = cursor.fetchall()

        cursor.execute("""
            SELECT r.reservation_id, c.full_name, rm.room_number,
                   r.check_in, r.check_out
            FROM reservations AS r
            JOIN customers AS c ON c.customer_id = r.customer_id
            JOIN rooms AS rm ON rm.room_id = r.room_id
            WHERE r.status IN ('booked', 'checked_in', 'checked_out')
            ORDER BY r.reservation_id DESC
        """)
        payable_reservations = cursor.fetchall()

        return render_template(
            "index.html",
            customers=customers,
            reservations=reservations,
            payments=payments,
            payable_reservations=payable_reservations,
            payment_methods=sorted(PAYMENT_METHODS),
        )
    finally:
        cursor.close()
        connection.close()


@app.route("/add_customer", methods=["POST"])
def add_customer():
    name = request.form.get("name", "").strip()
    phone = request.form.get("phone", "").strip() or None
    email = request.form.get("email", "").strip() or None

    if not name:
        flash("Customer name is required.", "error")
        return redirect(url_for("index"))

    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "INSERT INTO customers (full_name, phone, email) VALUES (%s, %s, %s)",
            (name, phone, email),
        )
        connection.commit()
        flash("Customer added successfully.", "success")
    except Error as exc:
        connection.rollback()
        flash(f"Could not add customer: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


@app.route("/add_reservation", methods=["POST"])
def add_reservation():
    try:
        customer_id = int(request.form["customer_id"])
        room_id = int(request.form["room_id"])
        check_in = request.form["check_in"]
        check_out = request.form["check_out"]
    except (KeyError, TypeError, ValueError):
        flash("Please provide valid reservation details.", "error")
        return redirect(url_for("index"))

    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        cursor.callproc(
            "create_reservation",
            (customer_id, room_id, check_in, check_out),
        )
        connection.commit()
        flash("Reservation created successfully.", "success")
    except Error as exc:
        connection.rollback()
        flash(f"Could not create reservation: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


@app.route("/update_reservation/<int:reservation_id>", methods=["POST"])
def update_reservation(reservation_id):
    new_status = request.form.get("status", "").strip()
    allowed_statuses = {"booked", "checked_in", "checked_out", "cancelled"}
    if new_status not in allowed_statuses:
        flash("Invalid reservation status.", "error")
        return redirect(url_for("index"))

    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "UPDATE reservations SET status = %s WHERE reservation_id = %s",
            (new_status, reservation_id),
        )
        if cursor.rowcount == 0:
            flash("Reservation was not found or its status was unchanged.", "error")
        else:
            flash("Reservation updated.", "success")
        connection.commit()
    except Error as exc:
        connection.rollback()
        flash(f"Could not update reservation: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


@app.route("/delete_reservation/<int:reservation_id>", methods=["POST"])
def delete_reservation(reservation_id):
    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT COUNT(*) FROM payments WHERE reservation_id = %s",
            (reservation_id,),
        )
        payment_count = cursor.fetchone()[0]
        if payment_count:
            flash(
                f"Reservation #{reservation_id} cannot be deleted because it has "
                f"{payment_count} payment record(s). Cancel it instead and retain its financial history.",
                "error",
            )
            return redirect(url_for("index"))

        cursor.execute(
            "DELETE FROM reservations WHERE reservation_id = %s",
            (reservation_id,),
        )
        connection.commit()
        if cursor.rowcount:
            flash("Reservation deleted successfully.", "success")
        else:
            flash("Reservation was not found.", "error")
    except Error as exc:
        connection.rollback()
        flash(f"Could not delete reservation: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


@app.route("/add_payment", methods=["POST"])
def add_payment():
    try:
        reservation_id = int(request.form["reservation_id"])
    except (KeyError, TypeError, ValueError):
        flash("Select a valid reservation.", "error")
        return redirect(url_for("index"))

    amount = parse_money(request.form.get("amount", ""))
    method = request.form.get("payment_method", "").strip()
    if amount is None:
        flash("Payment amount must be a valid number greater than zero.", "error")
        return redirect(url_for("index"))
    if method not in PAYMENT_METHODS:
        flash("Select a valid payment method.", "error")
        return redirect(url_for("index"))

    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT status FROM reservations WHERE reservation_id = %s",
            (reservation_id,),
        )
        reservation = cursor.fetchone()
        if not reservation or reservation[0] == "cancelled":
            flash("Payments can only be recorded for an existing, non-cancelled reservation.", "error")
            return redirect(url_for("index"))

        cursor.execute("""
            INSERT INTO payments (reservation_id, amount, payment_method)
            VALUES (%s, %s, %s)
        """, (reservation_id, amount, method))
        connection.commit()
        flash("Payment recorded successfully. No card or bank transaction was processed by this demo application.", "success")
    except Error as exc:
        connection.rollback()
        flash(f"Could not record payment: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


@app.route("/refund_payment/<int:payment_id>", methods=["POST"])
def refund_payment(payment_id):
    refund_amount = parse_money(request.form.get("refund_amount", ""))
    if refund_amount is None:
        flash("Refund amount must be a valid number greater than zero.", "error")
        return redirect(url_for("index"))

    connection = get_db_connection()
    cursor = connection.cursor()
    try:
        connection.start_transaction()
        cursor.execute("""
            SELECT amount, refund_amount
            FROM payments
            WHERE payment_id = %s
            FOR UPDATE
        """, (payment_id,))
        payment = cursor.fetchone()
        if not payment:
            connection.rollback()
            flash("Payment was not found.", "error")
            return redirect(url_for("index"))

        original_amount = Decimal(str(payment[0]))
        already_refunded = Decimal(str(payment[1]))
        remaining = original_amount - already_refunded
        if refund_amount > remaining:
            connection.rollback()
            flash(f"Refund exceeds the remaining refundable balance ({remaining:.2f}).", "error")
            return redirect(url_for("index"))

        new_refund_total = already_refunded + refund_amount
        new_status = "refunded" if new_refund_total == original_amount else "partially_refunded"
        cursor.execute("""
            UPDATE payments
            SET refund_amount = %s,
                payment_status = %s,
                last_refund_at = CURRENT_TIMESTAMP
            WHERE payment_id = %s
        """, (new_refund_total, new_status, payment_id))
        connection.commit()
        flash(f"Refund of {refund_amount:.2f} recorded. This updates the demo ledger only; it does not transfer money.", "success")
    except Error as exc:
        connection.rollback()
        flash(f"Could not record refund: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


if __name__ == "__main__":
    app.run(debug=os.environ.get("FLASK_DEBUG", "0") == "1")
