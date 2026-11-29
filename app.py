import os

from flask import Flask, render_template, request, redirect, url_for, flash
import mysql.connector
from mysql.connector import Error

app = Flask(__name__)
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "change-this-development-secret")


def get_db_connection():
    """Create a fresh connection for each request; keep credentials out of source."""
    return mysql.connector.connect(
        host=os.environ.get("DB_HOST", "localhost"),
        user=os.environ.get("DB_USER", "root"),
        password=os.environ.get("DB_PASSWORD", ""),
        database=os.environ.get("DB_NAME", "hotel_db"),
    )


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
                   r.check_in, r.check_out, r.status
            FROM reservations AS r
            JOIN customers AS c ON c.customer_id = r.customer_id
            JOIN rooms AS rm ON rm.room_id = r.room_id
            ORDER BY r.check_in
        """)
        reservations = cursor.fetchall()
        return render_template(
            "index.html",
            customers=customers,
            reservations=reservations,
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
        connection.commit()
        flash("Reservation updated.", "success")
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
            "DELETE FROM reservations WHERE reservation_id = %s",
            (reservation_id,),
        )
        connection.commit()
        flash("Reservation deleted.", "success")
    except Error as exc:
        connection.rollback()
        flash(f"Could not delete reservation. Remove/refund related payments first: {exc}", "error")
    finally:
        cursor.close()
        connection.close()
    return redirect(url_for("index"))


if __name__ == "__main__":
    # Debug mode is disabled by default; never expose Flask's debugger publicly.
    app.run(debug=os.environ.get("FLASK_DEBUG", "0") == "1")
