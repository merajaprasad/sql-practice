# 01 · Database Basics

<!-- db: sql_practice -->

> **Tables used:** `orders`, `students`
> **Before you start:** run [`setup.sql`](setup.sql) once (see [00-setup.md](00-setup.md)).

---

## Theory

### What is a database?
A **database** is an organised collection of data. A **DBMS** (Database Management System) is the software that stores it and lets you read and change it.

### Relational vs Non-Relational

```
                 ┌──► Relational      ──► stores data in TABLES ──► uses SQL
   Databases ────┤
                 └──► Non-Relational  ──► documents, key-value, graphs ... (e.g. MongoDB)
```

- **Relational (SQL) databases** store data in **tables**, much like an Excel or Google Sheet.
- **SQL** = **S**tructured **Q**uery **L**anguage, the language used to talk to relational databases.
- Popular relational databases: **MySQL**, **PostgreSQL**, **MS SQL Server**, **Oracle DB**, **SQLite**.

### Tables, rows and columns

`users` table:

| user_id | name  | email          | phone    |
|---------|-------|----------------|----------|
| 1       | Rohit | rohit@mail.com | 12345678 |
| 2       | Raja  | raja@mail.com  | 98765432 |

- **Column**: one kind of information (`name`, `email`, ...). Every column has a **data type**.
- **Row**: one record (one user).

### CRUD: the 4 basic operations

| Operation | SQL command | Type  |
|-----------|-------------|-------|
| **C**reate | `INSERT`   | Write |
| **R**ead   | `SELECT`   | Read  |
| **U**pdate | `UPDATE`   | Write |
| **D**elete | `DELETE`   | Write |

### Primary Key
A **primary key** gives every row a **unique identity** (like a roll number).
- It must be **UNIQUE**: no two rows can have the same value.
- It must be **NOT NULL**: it can never be empty.
- MySQL automatically creates an **index** on the primary key (see file 10).

### AUTO_INCREMENT
With `AUTO_INCREMENT`, MySQL fills the id for you: 1, 2, 3, 4 ... You don't pass the id in `INSERT`.

### MySQL data types
Every column has a **data type**. It decides what kind of value the column can hold.

#### Numbers

| Type | Use | Example in `sql_practice` |
|------|-----|---------------------------|
| `INT` | whole numbers | `orders.order_id`, `orders.amount`, `seller_a_orders.quantity` |
| `DECIMAL(p, s)` | **exact** decimals, the right choice for money (see file 04) | `fest_coupons.amount_rs DECIMAL(10,2)`, `employees.salary DECIMAL(10,2)`, `shop_a_product_sales.revenue_rs DECIMAL(12,2)` |
| `FLOAT` / `DOUBLE` | **approximate** decimals. Avoid them for money, because tiny rounding errors creep in | – |
| `TINYINT` / `BIGINT` | smaller / larger whole numbers | – |

`DECIMAL(5,2)` is a handy type for percentages like a discount: it allows at most 5 digits with 2 after the point, so the largest value is `999.99`.

#### Text

| Type | Use | Example in `sql_practice` |
|------|-----|---------------------------|
| `VARCHAR(n)` | short text, up to *n* characters | `orders.product VARCHAR(30)`, `employees.email VARCHAR(150)` |
| `CHAR(n)` | fixed-length text, e.g. a country code `'IN'` | – |
| `TEXT` | long text, e.g. a product description | – |

#### Date & time

| Type | Stores | Use it for | Example in `sql_practice` |
|------|--------|------------|---------------------------|
| `DATE` | date only: `'2026-12-10'` | birthdays, delivery dates, joining dates | `orders.delivery_date`, `employees.joining_date` |
| `DATETIME` | date + time: `'2026-12-10 14:30:00'` | **when something happened**: order placed, payment made | – |
| `TIMESTAMP` | date + time, **can fill itself in** | `created_at` / `updated_at` columns | – |
| `TIME` / `YEAR` | time only / year only | – | – |

⚠️ `TIMESTAMP` only covers the years **1970 to 2038**, and MySQL converts it between time zones. That's fine for "row created at" columns, but use `DATE` or `DATETIME` for anything else.

#### Special

| Type | Use | Example |
|------|-----|---------|
| `ENUM('a','b',...)` | the value must be **one of a fixed list** | `status ENUM('pending','paid','shipped')` |
| `BOOLEAN` | true/false, stored as `TINYINT(1)` (1 = true, 0 = false) | `is_active BOOLEAN` |
| `JSON` | JSON data | `settings JSON` |

#### Quick rule: which type should I use?

| Data | Type |
|------|------|
| IDs, counts, quantities | `INT` |
| Money, prices, percentages | `DECIMAL` |
| Names, emails, codes | `VARCHAR` |
| Long descriptions | `TEXT` |
| A date only (birthday, delivery date) | `DATE` |
| When an event happened | `DATETIME` |
| Row created/updated time, auto-filled | `TIMESTAMP` |
| A fixed set of choices | `ENUM` |
| Yes/No | `BOOLEAN` |

### Good to know
- SQL is **case-insensitive** for keywords: `create`, `CREATE` and `cReAtE` all work. Writing keywords in CAPITALS is a common habit that makes queries easier to read.
- `--` starts a **comment**. MySQL ignores the rest of that line.
- End every statement with a semicolon `;`.
- In MySQL, comparing strings is **case-insensitive** by default: `'macbook pro'` matches `'MacBook Pro'`.

---

## Practice Questions

### Q1. Switch to the practice database.

<details>
<summary>Show answer</summary>

```sql
USE sql_practice;
```

💡 `USE` selects which database the next queries run against.

</details>

### Q2. See the structure (columns and data types) of the `orders` table.

<details>
<summary>Show answer</summary>

```sql
DESCRIBE orders;
```

<!-- result -->

**Result** (6 rows):

| Field | Type | Null | Key | Default | Extra |
|---|---|---|---|---|---|
| order_id | int | NO | PRI | NULL |  |
| product | varchar(30) | NO |  | NULL |  |
| amount | int | NO |  | NULL |  |
| delivery_date | date | NO |  | NULL |  |
| payment_status | varchar(20) | NO |  | NULL |  |
| order_date | date | YES |  | NULL |  |

<!-- /result -->

💡 `Key = PRI` marks the primary key. `Null = NO` means the column can't be empty.

</details>

### Q3. Read all the rows and columns of the `orders` table.

<details>
<summary>Show answer</summary>

```sql
SELECT * FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | 2026-10-27 |
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING | 2026-10-27 |
| 3 | iPhone 17 Pro | 140100 | 2026-08-05 | PAID | 2026-08-02 |
| 4 | iphone 18 | 109800 | 2026-09-16 | PAID | 2026-09-13 |
| 5 | iPhone 17 Pro | 145500 | 2026-11-29 | PENDING | 2026-11-26 |

_… 89 more rows._

<!-- /result -->

💡 `*` means "all columns".

</details>

### Q4. Read only `order_id`, `product` and `amount` from `orders`.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, product, amount
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | amount |
|---|---|---|
| 1 | iphone 18 pro | 200000 |
| 2 | Samsung Galaxy S26 Ultra | 155200 |
| 3 | iPhone 17 Pro | 140100 |
| 4 | iphone 18 | 109800 |
| 5 | iPhone 17 Pro | 145500 |

_… 89 more rows._

<!-- /result -->

</details>

### Q5. See the structure of the `students` table. Which column is AUTO_INCREMENT?

<details>
<summary>Show answer</summary>

```sql
DESCRIBE students;
```

<!-- result -->

**Result** (4 rows):

| Field | Type | Null | Key | Default | Extra |
|---|---|---|---|---|---|
| student_id | int | NO | PRI | NULL | auto_increment |
| first_name | varchar(30) | NO |  | NULL |  |
| last_name | varchar(30) | NO |  | NULL |  |
| email | varchar(50) | NO |  | NULL |  |

<!-- /result -->

💡 `student_id` shows `auto_increment` in the `Extra` column.

</details>

> **Q6–Q9 use temporary tables.** `CREATE TEMPORARY TABLE` makes a table that disappears automatically when you disconnect. It's perfect for experiments, because nothing in `sql_practice` changes. Run each answer as **one block**.

### Q6. Create a table with an `ENUM` status, a `BOOLEAN` flag and a `created_at` that fills itself in. Insert one row **without** giving `created_at`, and look at the result.

<details>
<summary>Show answer</summary>

```sql
CREATE TEMPORARY TABLE type_demo (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    status     ENUM('pending', 'paid', 'shipped') NOT NULL,
    is_gift    BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO type_demo (status, is_gift) VALUES ('paid', TRUE);

SELECT * FROM type_demo;
```

<!-- result -->

**Result** (1 row):

| id | status | is_gift | created_at |
|---|---|---|---|
| 1 | paid | 1 | 2026-12-27 14:08:16 |

<!-- /result -->

💡 `created_at` was filled with the current date and time, so yours will be different. `TRUE` was stored as `1`, because `BOOLEAN` is really `TINYINT(1)`.

</details>

### Q7. What happens if you insert a status that is **not** in the ENUM list?

<details>
<summary>Show answer</summary>

```sql
CREATE TEMPORARY TABLE type_demo (
    id     INT PRIMARY KEY AUTO_INCREMENT,
    status ENUM('pending', 'paid', 'shipped') NOT NULL
);

INSERT INTO type_demo (status) VALUES ('delivered');
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1265 (01000): Data truncated for column 'status' at row 1
```

<!-- /result -->

💡 `'delivered'` isn't one of the allowed values, so MySQL rejects it. That's the point of `ENUM`: it keeps bad values out. The message says "Data truncated", which is confusing. For an ENUM column, error **1265** simply means "value not in the list".

</details>

### Q8. Try storing the year **2040** in a `TIMESTAMP` column, then in a `DATETIME` column.

<details>
<summary>Show answer</summary>

```sql
CREATE TEMPORARY TABLE ts_demo (ts TIMESTAMP);

INSERT INTO ts_demo VALUES ('2040-01-01 10:00:00');
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1292 (22007): Incorrect datetime value: '2040-01-01 10:00:00' for column 'ts' at row 1
```

<!-- /result -->

```sql
CREATE TEMPORARY TABLE dt_demo (dt DATETIME);

INSERT INTO dt_demo VALUES ('2040-01-01 10:00:00');

SELECT * FROM dt_demo;
```

<!-- result -->

**Result** (1 row):

| dt |
|---|
| 2040-01-01 10:00:00 |

<!-- /result -->

💡 `TIMESTAMP` stops at **2038**, while `DATETIME` has no such limit. That's why event dates (orders, payments, deliveries) should use `DATETIME`.

</details>

### Q9. Why is `DECIMAL` better than `FLOAT` for money? Add 0.1 + 0.2 using both.

<details>
<summary>Show answer</summary>

```sql
CREATE TEMPORARY TABLE money_demo (as_float FLOAT, as_decimal DECIMAL(10,2));

INSERT INTO money_demo VALUES (0.1, 0.1), (0.2, 0.2);

SELECT SUM(as_float) AS float_total, SUM(as_decimal) AS decimal_total
FROM money_demo;
```

<!-- result -->

**Result** (1 row):

| float_total | decimal_total |
|---|---|
| 0.30000000447034836 | 0.30 |

<!-- /result -->

💡 `FLOAT` stores an *approximation* of 0.1 and 0.2, so the total comes out slightly wrong. `DECIMAL` stores them exactly and gives `0.30`.

</details>

---

## Quick Quiz (theory)

1. Which two rules does a primary key enforce?
2. Which CRUD operations are "write" operations?
3. Is `SELECT` the same as `select` in SQL?

<details>
<summary>Show answers</summary>

1. **UNIQUE** and **NOT NULL**.
2. **Create (INSERT), Update (UPDATE), Delete (DELETE)**. Read (SELECT) is the only read operation.
3. **Yes.** Keywords are case-insensitive.

</details>

---

⬅️ [00 · Setup](00-setup.md) | [Index](README.md) | [02 · Create, Insert, Update, Delete](02-create-insert-update-delete.md) ➡️
