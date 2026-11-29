# سامانه مدیریت رزرو هتل | Hotel Reservation Database System

[مشاهده ویدئوی دموی پروژه | Watch the project demo](https://youtu.be/CVGKbdJrCKo)

---

## فارسی

یک پایگاه داده رابطه‌ای برای مدیریت مشتریان، اتاق‌ها، رزروها و پرداخت‌های هتل، پیاده‌سازی‌شده با **MySQL 8.0.16+** و یک رابط سبک **Flask**.

### ساختار پایگاه داده

| جدول | کاربرد |
|---|---|
| `customers` | اطلاعات تماس و مشخصات مشتریان |
| `rooms` | شماره اتاق، نوع اتاق، قیمت هر شب و وضعیت اتاق |
| `reservations` | بازه زمانی رزرو و وضعیت آن |
| `payments` | یک یا چند پرداخت مربوط به هر رزرو |

### روابط بین جداول

- هر مشتری می‌تواند چند رزرو داشته باشد: مشتری ۱ به چند رزرو.
- هر اتاق می‌تواند در بازه‌های زمانی مختلف چند رزرو داشته باشد: اتاق ۱ به چند رزرو در طول زمان.
- هر رزرو می‌تواند چند پرداخت داشته باشد؛ این ساختار پرداخت بیعانه و تسویه در چند مرحله را پشتیبانی می‌کند.

### محدودیت‌ها و ایمنی داده‌ها

- تعریف کلید اصلی و کلید خارجی برای ارتباط جداول.
- اجباری بودن شناسه مشتری و اتاق در رزرو و شناسه رزرو در پرداخت.
- یکتا بودن شماره اتاق و ایمیل مشتری (ایمیل می‌تواند خالی باشد).
- محدودیت برای مثبت بودن قیمت و مبلغ پرداخت، معتبر بودن تاریخ‌ها و مقادیر مجاز وضعیت‌ها.
- جلوگیری از حذف مشتری، اتاق یا رزروی که رکوردهای وابسته دارد.
- رویه ذخیره‌شده `create_reservation` با تراکنش و قفل‌کردن رکورد اتاق، رزروهای هم‌زمان و هم‌پوشان را کنترل می‌کند؛ برای حفظ این تضمین، ایجاد رزرو باید از همین رویه انجام شود.

**سازگاری:** برای اعمال واقعی محدودیت‌های CHECK به MySQL نسخه 8.0.16 یا جدیدتر و موتور InnoDB نیاز است.

### فایل‌های پروژه

- `schema.sql`: ساخت پایگاه داده، جداول، محدودیت‌ها، ایندکس‌ها و رویه ثبت رزرو.
- `sample_data.sql`: داده‌های نمونه مشتریان، اتاق‌ها، رزروها و پرداخت‌ها.
- `queries.sql`: نمونه کوئری‌های SELECT، INSERT، UPDATE، DELETE، JOIN و محاسبات تجمیعی.
- `app.py`: مسیرهای Flask برای نمایش اطلاعات و عملیات پایه مشتری و رزرو.

### راه‌اندازی

۱. MySQL نسخه 8.0.16 یا جدیدتر را نصب کنید و کاربری با دسترسی ساخت پایگاه داده، جدول و رویه ذخیره‌شده داشته باشید.

۲. فایل `schema.sql` را در MySQL Workbench یا خط فرمان MySQL اجرا کنید.

۳. سپس فایل `sample_data.sql` را اجرا کنید تا داده‌های آزمایشی وارد شوند.

۴. وابستگی‌های پایتون را نصب کنید:

```bash
python -m pip install flask mysql-connector-python
```

۵. اطلاعات اتصال را با متغیرهای محیطی تنظیم کنید. مقادیر پیش‌فرض:

- `DB_HOST=localhost`
- `DB_USER=root`
- `DB_PASSWORD=` (خالی)
- `DB_NAME=hotel_db`

نمونه در Windows PowerShell:

```powershell
$env:DB_HOST="localhost"
$env:DB_USER="root"
$env:DB_PASSWORD="your_mysql_password"
$env:DB_NAME="hotel_db"
```

۶. برنامه را اجرا کنید:

```bash
python app.py
```

۷. در مرورگر به نشانی http://127.0.0.1:5000 بروید.

### عملیات و کوئری‌ها

در فایل `queries.sql` نمونه‌هایی از موارد زیر وجود دارد:

- نمایش اطلاعات و اجرای JOIN بین چند جدول.
- محاسبه مجموع پرداخت‌ها و گروه‌بندی نتایج.
- افزودن مشتری و ایجاد رزرو با رویه ذخیره‌شده.
- به‌روزرسانی اطلاعات مشتری و وضعیت رزرو.
- حذف رکوردها با رعایت ترتیب وابستگی کلیدهای خارجی.

برنامه Flask نیز مسیرهایی برای افزودن مشتری، ایجاد رزرو، تغییر وضعیت رزرو و حذف رزرو دارد.

### نرمال‌سازی

اطلاعات مشتری، اتاق، رزرو و پرداخت در جداول جداگانه نگهداری می‌شوند. ویژگی‌های مشتری و اتاق در جدول رزرو تکرار نشده‌اند و اطلاعات پرداخت نیز مستقل است. ساختار فعلی با اصول 1NF، 2NF و 3NF سازگار است؛ با این حال، تحلیل رسمی وابستگی‌های تابعی و اثبات مراحل نرمال‌سازی باید در گزارش دانشگاهی ارائه شود.

### نکته مهم درباره رزرو هم‌زمان

قانون جلوگیری از هم‌پوشانی تاریخ رزرو در رویه `create_reservation` پیاده‌سازی شده است. برای استفاده از این کنترل، رزروها را مستقیماً با INSERT وارد نکنید و از رویه استفاده کنید. در سامانه عملیاتی، بهتر است دسترسی INSERT مستقیم محدود شود.



## عیب‌یابی مشکلات راه‌اندازی

### ۱. انتخاب مفسر اشتباه پایتون در VS Code

**نشانه:** خطای `ModuleNotFoundError: No module named 'flask'` با وجود نصب بودن Flask.

**علت:** ممکن است VS Code پروژه را با نسخه‌ای از Python اجرا کند که بسته‌ها در آن نصب نشده‌اند. در این پروژه، بسته‌ها در Python 3.11 نصب شده بودند، اما VS Code از Python 3.15 نسخه ۳۲ بیتی استفاده می‌کرد.

**راه‌حل:**
1. در VS Code کلیدهای `Ctrl+Shift+P` را بزنید.
2. دستور `Python: Select Interpreter` را اجرا کنید.
3. همان نسخه پایتونی را انتخاب کنید که Flask و MySQL Connector در آن نصب شده‌اند.
4. در ترمینال VS Code اجرا کنید:

```powershell
python -m pip install flask mysql-connector-python
```

برای پیش‌فرض پروژه‌های جدید VS Code نیز می‌توانید `python.defaultInterpreterPath` را در تنظیمات کاربر روی مسیر Python موردنظر تنظیم کنید. پروژه‌های باز ممکن است همچنان مفسر انتخاب‌شده قبلی خود را حفظ کنند.

### ۲. خطای احراز هویت MySQL به دلیل خالی بودن رمز عبور

**نشانه:** خطای `1045 (28000): Access denied for user 'root'@'localhost' (using password: NO)`.

**علت:** برنامه Flask بدون رمز عبور به MySQL متصل می‌شود، درحالی‌که حساب MySQL شما برای ورود به رمز عبور نیاز دارد.

**راه‌حل در Windows PowerShell:** رمز عبور واقعی حساب MySQL را فقط در ترمینال خود تنظیم کنید؛ آن را در کد یا مخزن Git قرار ندهید و برای دیگران ارسال نکنید.

```powershell
$env:DB_PASSWORD="your_mysql_password"
python app.py
```

این متغیر فقط برای همان نشست ترمینال PowerShell فعال است. اگر ترمینال را ببندید، باید دوباره آن را تنظیم کنید.


---

## English

A relational hotel management database for handling customers, rooms, reservations, and payments, built with **MySQL 8.0.16+** and a lightweight **Flask** interface.

### Database structure

| Table | Purpose |
|---|---|
| `customers` | Customer names and contact information |
| `rooms` | Room number, type, nightly price, and operational status |
| `reservations` | Booking dates and reservation status |
| `payments` | One or more payments associated with each reservation |

### Relationships

- One customer can have many reservations (Customer 1:N Reservations).
- One room can have many reservations over time (Room 1:N Reservations).
- One reservation can have multiple payments, supporting deposits and split payments (Reservation 1:N Payments).

### Constraints and data integrity

- Primary and foreign keys define the relationships.
- Reservation customer/room references and payment reservation references are required.
- Room numbers and non-null customer emails are unique.
- CHECK constraints validate positive prices/payments, date ranges, and allowed status values.
- Foreign-key restrictions prevent deleting records that are still referenced.
- The `create_reservation` stored procedure uses a transaction and locks the room row to prevent overlapping concurrent bookings. All booking creation should go through this procedure to retain that protection.

**Compatibility:** MySQL 8.0.16 or later is required for enforced CHECK constraints. Tables use InnoDB.

### Project files

- `schema.sql` — database, tables, constraints, indexes, and reservation procedure.
- `sample_data.sql` — sample customers, rooms, reservations, and payments.
- `queries.sql` — SELECT, INSERT, UPDATE, DELETE, JOIN, and aggregate query examples.
- `app.py` — Flask routes for customer/reservation operations, manual payment entries, refund ledger updates, and payment-aware reservation deletion.
- `payment_management_migration.sql` — one-time, data-preserving migration for existing databases to add refund tracking columns and constraints.

### Setup

1. Install MySQL 8.0.16+ and use a MySQL account allowed to create databases, tables, and stored procedures.
2. Run `schema.sql` in MySQL Workbench or the MySQL command-line client.
3. Run `sample_data.sql` to insert demonstration data.

**If you already have an existing `hotel_db` with payment records, do not rerun `schema.sql` or delete/recreate the database. Run `payment_management_migration.sql` exactly once instead. It preserves existing payments and adds refund-tracking fields.**
4. Install Python dependencies:

```bash
python -m pip install flask mysql-connector-python
```

5. Configure the database connection through environment variables. Defaults:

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

7. Open http://127.0.0.1:5000 in your browser.

### CRUD and SQL examples

The `queries.sql` file demonstrates:

- SELECT queries and multi-table JOINs.
- SUM and GROUP BY aggregation.
- INSERT operations and reservation creation through the stored procedure.
- UPDATE operations for customer details and reservation status.
- DELETE operations in a foreign-key-safe order.

The Flask application provides routes to add customers, create reservations, update reservation status, and manage a manual payment ledger. Payment entries can be recorded against reservations; partial/full refunds are recorded against the original payment without deleting the payment row. Reservations with payment history cannot be deleted and should be cancelled instead. This is a demonstration ledger only: it does not process card transactions or transfer/refund real money.

### Normalization

Customer, room, reservation, and payment facts are stored separately. Customer and room details are not duplicated in reservation rows, and payment records are kept independently. The current structure is consistent with 1NF, 2NF, and 3NF for the documented attributes. A formal functional-dependency analysis and normalization proof should be included in the academic report.

### Concurrent reservation note

The room-overlap rule is implemented in the `create_reservation` procedure. Do not insert reservations directly if concurrency-safe overlap protection is required. In a production deployment, direct INSERT privileges should be restricted and booking creation should be routed through the procedure.


## Troubleshooting

### 1. Wrong Python interpreter selected in VS Code

**Symptom:** `ModuleNotFoundError: No module named 'flask'` even though Flask is installed.

**Cause:** VS Code may run the project with a Python installation that does not contain the installed packages. In this case, the packages were installed in Python 3.11, while VS Code was using Python 3.15 (32-bit).

**Fix:**
1. Press `Ctrl+Shift+P` in VS Code.
2. Run `Python: Select Interpreter`.
3. Select the Python installation where Flask and MySQL Connector are installed.
4. In the VS Code terminal, run:

```powershell
python -m pip install flask mysql-connector-python
```

You can also set `python.defaultInterpreterPath` in VS Code User Settings to make the desired Python installation the default for new projects. Existing projects may retain their previously selected interpreter.

### 2. MySQL authentication error caused by an empty password

**Symptom:** `1045 (28000): Access denied for user 'root'@'localhost' (using password: NO)`.

**Cause:** Flask is attempting to connect to MySQL without a password, but the MySQL account requires one.

**Fix in Windows PowerShell:** Set your actual MySQL password in your local terminal. Do not put it in source code or commit it to the repository.

```powershell
$env:DB_PASSWORD="your_mysql_password"
python app.py
```

This environment variable applies only to the current PowerShell session. Set it again if you close the terminal.

---

## Project links

- **Repository:** https://github.com/mrazoriginal/Hotel-Reservation-Database-System
- **Demo video:** https://youtu.be/CVGKbdJrCKo
