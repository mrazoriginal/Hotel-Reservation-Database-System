# Hotel Reservation Database System | سامانه پایگاه داده مدیریت رزرو هتل

A relational hotel reservation management system built with **MySQL 8.0.16+**, **Python**, **Flask**, and **HTML/Jinja**.

یک سامانه رابطه‌ای برای مدیریت اطلاعات مشتریان، اتاق‌ها، رزروها و پرداخت‌های هتل، پیاده‌سازی‌شده با **MySQL 8.0.16+**، **Python**، **Flask** و **HTML/Jinja**.

[Project demo video | ویدئوی دموی پروژه](https://youtu.be/CVGKbdJrCKo) · [GitHub repository | مخزن گیت‌هاب](https://github.com/mrazoriginal/Hotel-Reservation-Database-System)

**Jump to section | رفتن به بخش:** [English](#english) · [فارسی](#فارسی)

---

# English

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
| `migrate_to_current.sql` | Consolidated migration script for earlier database versions |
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

Check that MySQL is running, the environment variables point to the intended database, and the correct database setup has been completed.

---

# فارسی

## امکانات

- ثبت و نگهداری اطلاعات مشتریان و اتاق‌ها.
- ایجاد رزرو همراه با بررسی تداخل بازه‌های زمانی.
- ویرایش وضعیت رزرو و حذف ایمن رزروهای مجاز.
- ثبت چند پرداخت برای هر رزرو.
- ثبت بازپرداخت جزئی و کامل با حفظ سوابق مالی.
- نمایش خلاصه رزروها و پرداخت‌ها در رابط وب.
- نمونه کوئری‌های SQL برای دستورات SELECT، INSERT، UPDATE، DELETE، JOIN و توابع تجمیعی.

**محدوده بخش پرداخت:** ماژول پرداخت صرفاً یک دفتر ثبت اطلاعات مالی در پایگاه داده و بخشی از پروژه آموزشی است. این ماژول اطلاعات پرداخت و بازپرداخت را ثبت می‌کند و به درگاه بانکی متصل نمی‌شود، از کارت بانکی پول برداشت نمی‌کند و انتقال وجه واقعی انجام نمی‌دهد.

## طراحی پایگاه داده

پایگاه داده شامل چهار جدول اصلی است:

| جدول | کاربرد |
|---|---|
| `customers` | اطلاعات هویتی و راه‌های ارتباطی مشتریان |
| `rooms` | شماره اتاق، نوع اتاق، قیمت هر شب و وضعیت اتاق |
| `reservations` | اطلاعات رزرو، تاریخ ورود و خروج، مشتری و اتاق مربوطه |
| `payments` | سوابق پرداخت و مجموع مبالغ بازپرداخت‌شده |

روابط بین جداول:

- هر مشتری می‌تواند چند رزرو داشته باشد: `customers` 1:N `reservations`
- هر اتاق می‌تواند در بازه‌های زمانی متفاوت چند رزرو داشته باشد: `rooms` 1:N `reservations`
- هر رزرو می‌تواند شامل چند پرداخت باشد: `reservations` 1:N `payments`

برای حفظ صحت داده‌ها از کلیدهای اصلی و خارجی، محدودیت‌های UNIQUE و CHECK و ایندکس‌ها استفاده شده است. حذف رکوردهای ارجاع‌شده و سوابق مالی به‌صورت محدودشده انجام می‌شود تا اطلاعات وابسته به‌صورت ناخواسته حذف نشوند.

رویه ذخیره‌شده `create_reservation` با استفاده از تراکنش، اتاق انتخاب‌شده را هنگام بررسی تداخل رزروهای فعال قفل می‌کند. برنامه Flask ایجاد رزرو را از طریق همین رویه انجام می‌دهد.

وضعیت پرداخت به‌صورت **محاسباتی تعیین می‌شود و در جدول ذخیره نمی‌شود**:

- بدون بازپرداخت: `completed`
- بازپرداخت جزئی: `partially_refunded`
- بازپرداخت کامل: `refunded`

در ساختار فعلی فقط مقادیر `amount` و `refund_amount` ذخیره می‌شوند و کوئری برنامه Flask وضعیت نمایشی پرداخت را محاسبه می‌کند. این روش از ذخیره اطلاعات تکراری جلوگیری می‌کند.

## پیش‌نیازها

- MySQL نسخه **8.0.16 یا بالاتر**؛ برای اجرای واقعی محدودیت‌های CHECK ضروری است.
- Python نسخه 3.10 یا بالاتر پیشنهاد می‌شود.
- MySQL Workbench (اختیاری؛ برای اجرای دستورات SQL و مشاهده جداول کاربرد دارد).
- بسته‌های پایتون فهرست‌شده در فایل `requirements.txt`.

## راه‌اندازی: نصب جدید

برای ایجاد یک پایگاه داده جدید:

1. مخزن پروژه را Clone یا دانلود کنید.
2. در MySQL Workbench فایل `schema.sql` را اجرا کنید.
3. فایل `sample_data.sql` را یک‌بار برای درج داده‌های نمونه اجرا کنید. این فایل را روی پایگاه داده‌ای که قبلاً داده‌های نمونه را دریافت کرده است دوباره اجرا نکنید؛ ایمیل مشتریان و شماره اتاق‌های نمونه یکتا هستند.
4. وابستگی‌های پایتون را نصب کنید:

   ```bash
   python -m pip install -r requirements.txt
   ```

5. متغیرهای اتصال پایگاه داده را در همان ترمینالی که برنامه Flask را اجرا می‌کنید تنظیم کنید.

   در Windows PowerShell:

   ```powershell
   $env:DB_HOST="localhost"
   $env:DB_USER="root"
   $env:DB_PASSWORD="your_mysql_password"
   $env:DB_NAME="hotel_db"
   ```

   رمز واقعی پایگاه داده را داخل کد قرار ندهید و در Git منتشر نکنید.

6. برنامه را اجرا کنید:

   ```bash
   python app.py
   ```

7. نشانی زیر را در مرورگر باز کنید:

   [http://127.0.0.1:5000](http://127.0.0.1:5000)

برنامه به‌صورت پیش‌فرض با تنظیمات محیط توسعه محلی اجرا می‌شود. برای استقرار واقعی، یک مقدار قوی برای `FLASK_SECRET_KEY` تنظیم کنید، از حساب MySQL اختصاصی با حداقل سطح دسترسی استفاده کنید و برنامه را به‌جای سرور توسعه Flask، پشت یک WSGI server مناسب اجرا کنید.

## تنظیمات

برنامه متغیرهای محیطی زیر را می‌خواند:

| متغیر | مقدار پیش‌فرض | توضیح |
|---|---|---|
| `DB_HOST` | `localhost` | میزبان سرور MySQL |
| `DB_USER` | `root` | نام کاربری MySQL |
| `DB_PASSWORD` | خالی | رمز عبور MySQL |
| `DB_NAME` | `hotel_db` | نام پایگاه داده |
| `FLASK_SECRET_KEY` | تولید خودکار در اجرای محلی | کلید امضای نشست‌های Flask |
| `FLASK_DEBUG` | `0` | فقط برای اشکال‌زدایی محلی روی `1` تنظیم شود |

## فایل‌های پروژه

| فایل | توضیح |
|---|---|
| `app.py` | مسیرها و منطق برنامه Flask |
| `templates/index.html` | رابط وب برای مشتریان، رزروها، پرداخت‌ها و بازپرداخت‌ها |
| `schema.sql` | ساختار فعلی پایگاه داده، محدودیت‌ها، ایندکس‌ها و رویه ایجاد رزرو |
| `sample_data.sql` | داده‌های نمونه؛ فقط یک‌بار برای پایگاه داده جدید اجرا شود |
| `migrate_to_current.sql` | اسکریپت یکپارچه مهاجرت نسخه‌های قدیمی‌تر پایگاه داده |
| `queries.sql` | نمونه کوئری‌های SQL و عملیات CRUD |
| `docs/ER_DIAGRAM.md` | نمودار ER، کاردینالیتی و قواعد یکپارچگی داده |
| `docs/DATABASE_DESIGN_AND_NORMALIZATION.md` | نگاشت رابطه‌ای، وابستگی‌های تابعی و تحلیل نرمال‌سازی 1NF تا 3NF |
| `requirements.txt` | وابستگی‌های پایتون |

## عملکرد CRUD و پرداخت

- **ایجاد (Create):** افزودن مشتری، ایجاد رزرو از طریق رویه ذخیره‌شده و ثبت پرداخت.
- **مشاهده (Read):** مشاهده مشتریان، رزروها، سوابق پرداخت و مجموع مبالغ پرداختی.
- **ویرایش (Update):** تغییر وضعیت رزرو و ثبت بازپرداخت جزئی یا کامل.
- **حذف (Delete):** فقط رزروی که هیچ پرداختی ندارد قابل حذف است. رزروی که دارای سابقه پرداخت باشد حذف نمی‌شود؛ برای حفظ سوابق مالی باید وضعیت آن را لغو کنید.

بازپرداخت‌ها با به‌روزرسانی مقدار تجمعی `refund_amount` در رکورد پرداخت اصلی ثبت می‌شوند. محدودیت CHECK پایگاه داده مانع ثبت بازپرداخت کمتر از صفر یا بیشتر از مبلغ پرداخت اولیه می‌شود.

در فایل `queries.sql` نمونه دستورات SQL به‌صورت کامنت‌شده قرار گرفته‌اند. پیش از فعال‌کردن هر دستور INSERT، UPDATE یا DELETE، شناسه‌ها و شرط‌های آن را با دقت بررسی کنید.

## نرمال‌سازی و مستندات

ساختار پایگاه داده اطلاعات مشتریان، اتاق‌ها، رزروها و پرداخت‌ها را در جداول جداگانه نگهداری می‌کند. سند طراحی و نرمال‌سازی، وابستگی‌های تابعی و دلایل رعایت فرم‌های نرمال اول، دوم و سوم (1NF، 2NF و 3NF) را توضیح می‌دهد. نمودار ER نیز با قالب Mermaid در فایل `docs/ER_DIAGRAM.md` نگهداری می‌شود.

## رفع اشکال

### خطای پیدا نشدن ماژول Flask

مطمئن شوید VS Code از همان مفسر پایتونی استفاده می‌کند که وابستگی‌ها روی آن نصب شده‌اند:

```powershell
python -m pip install -r requirements.txt
```

در VS Code کلیدهای **Ctrl+Shift+P** را بزنید، گزینه **Python: Select Interpreter** را انتخاب کنید و مفسر صحیح را برگزینید.

### خطای MySQL 1045: عدم دسترسی

پیش از اجرای Flask، رمز صحیح را در همان نشست PowerShell تنظیم کنید:

```powershell
$env:DB_PASSWORD="your_mysql_password"
python app.py
```

این متغیر فقط در همان نشست ترمینال معتبر است. پس از بازکردن ترمینال جدید باید دوباره آن را تنظیم کنید.

### خطای اتصال به پایگاه داده یا نبود جدول‌ها

بررسی کنید سرویس MySQL فعال باشد، متغیرهای محیطی به پایگاه داده موردنظر اشاره کنند و مراحل راه‌اندازی پایگاه داده به‌درستی انجام شده باشند.
