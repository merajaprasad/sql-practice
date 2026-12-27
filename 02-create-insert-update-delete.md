# 02 · Create, Insert, Update, Delete

<!-- db: sql_sandbox -->

> **Database used:** `sql_sandbox` (a separate playground).
> These queries **change data**, so they run in their own database and can't break the practice tables.
> To start over at any time: `DROP DATABASE sql_sandbox;` and begin again from Q1.

---

## Theory

### CREATE: make a database and a table

```sql
CREATE DATABASE db_name;      -- make a new database
USE db_name;                  -- switch to it

CREATE TABLE table_name (
    column_name  DATA_TYPE  CONSTRAINTS,
    ...
);
```

Common **constraints**:

| Constraint | Meaning |
|------------|---------|
| `PRIMARY KEY` | unique + not null; identifies each row |
| `NOT NULL` | value is required |
| `UNIQUE` | no duplicate values allowed |
| `AUTO_INCREMENT` | MySQL generates 1, 2, 3 ... automatically |

### INSERT: add rows

```sql
INSERT INTO table_name (col1, col2, ...)
VALUES (v1, v2, ...),          -- one row
       (v1, v2, ...);          -- add more rows separated by commas
```
- Text and dates go in **single quotes**: `'PAID'`, `'2026-10-30'`.
- With an `AUTO_INCREMENT` id, leave the id column out of the list.

### ALTER: change the table structure (schema)

```sql
ALTER TABLE table_name ADD COLUMN column_name DATA_TYPE;
```

### UPDATE: change existing rows

```sql
UPDATE table_name
SET column = new_value
WHERE condition;            -- ⚠️ without WHERE, EVERY row changes
```

### DELETE: remove rows

```sql
DELETE FROM table_name
WHERE condition;            -- ⚠️ without WHERE, EVERY row is deleted
```

### Safe Update Mode
MySQL Workbench turns on **safe update mode** by default. It blocks `UPDATE`/`DELETE` statements whose `WHERE` doesn't use a **key column**. This protects you from changing the whole table by accident.

```sql
SELECT @@sql_safe_updates;   -- 1 = ON, 0 = OFF
SET sql_safe_updates = 0;    -- turn OFF for this session
SET sql_safe_updates = 1;    -- turn back ON
```

---

## Practice Questions

### Q1. Create a new database called `sql_sandbox` and switch to it.

<details>
<summary>Show answer</summary>

```sql
CREATE DATABASE sql_sandbox;
USE sql_sandbox;
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q2. Create an `orders` table with: `order_id` (primary key), `product` (text, max 30, required), `amount` (whole number, required), `delivery_date` (date, required), `payment_status` (text, max 20, required).

<details>
<summary>Show answer</summary>

```sql
CREATE TABLE orders (
    order_id       INT PRIMARY KEY,
    product        VARCHAR(30) NOT NULL,
    amount         INT NOT NULL,
    delivery_date  DATE NOT NULL,
    payment_status VARCHAR(20) NOT NULL
);
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q3. Check the structure of the table you just created.

<details>
<summary>Show answer</summary>

```sql
DESCRIBE orders;
```

<!-- result -->

**Result** (5 rows):

| Field | Type | Null | Key | Default | Extra |
|---|---|---|---|---|---|
| order_id | int | NO | PRI | NULL |  |
| product | varchar(30) | NO |  | NULL |  |
| amount | int | NO |  | NULL |  |
| delivery_date | date | NO |  | NULL |  |
| payment_status | varchar(20) | NO |  | NULL |  |

<!-- /result -->

</details>

### Q4. Insert one order: id 1, `'iphone 18 pro'`, amount 200000, delivered on 30 Oct 2026, status `'PAID'`.

<details>
<summary>Show answer</summary>

```sql
INSERT INTO orders
(order_id, product, amount, delivery_date, payment_status)
VALUES
(1, 'iphone 18 pro', 200000, '2026-10-30', 'PAID');
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q5. Insert several orders in a single statement.

<details>
<summary>Show answer</summary>

```sql
INSERT INTO orders
(order_id, product, amount, delivery_date, payment_status)
VALUES
(2, 'Samsung Galaxy S26 Ultra', 155200, '2026-12-13', 'PENDING'),
(3, 'iPhone 17 Pro', 140100, '2026-08-05', 'PAID'),
(4, 'iphone 18', 109800, '2026-09-16', 'PAID'),
(5, 'iPhone 17 Pro', 145500, '2026-11-29', 'PENDING'),
(6, 'Sony WH-1000XM6', 29300, '2026-10-29', 'PAID'),
(7, 'PlayStation 6', 55300, '2026-03-23', 'PENDING'),
(8, 'Apple Watch', 42000, '2026-04-21', 'FAILED'),
(9, 'Apple Watch', 39600, '2026-07-14', 'PAID'),
(10, 'PlayStation 6', 61900, '2026-05-16', 'PENDING');
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

💡 One `INSERT` with many rows is faster than many separate `INSERT`s.

</details>

### Q6. Check that all 10 rows are in the table.

<details>
<summary>Show answer</summary>

```sql
SELECT * FROM orders;
```

<!-- result -->

**Result** (10 rows):

| order_id | product | amount | delivery_date | payment_status |
|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID |
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING |
| 3 | iPhone 17 Pro | 140100 | 2026-08-05 | PAID |
| 4 | iphone 18 | 109800 | 2026-09-16 | PAID |
| 5 | iPhone 17 Pro | 145500 | 2026-11-29 | PENDING |
| 6 | Sony WH-1000XM6 | 29300 | 2026-10-29 | PAID |
| 7 | PlayStation 6 | 55300 | 2026-03-23 | PENDING |
| 8 | Apple Watch | 42000 | 2026-04-21 | FAILED |
| 9 | Apple Watch | 39600 | 2026-07-14 | PAID |
| 10 | PlayStation 6 | 61900 | 2026-05-16 | PENDING |

<!-- /result -->

</details>

### Q7. Create a `students` table where `student_id` is generated automatically, and `first_name`, `last_name` and `email` are required.

<details>
<summary>Show answer</summary>

```sql
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(30) NOT NULL,
    last_name  VARCHAR(30) NOT NULL,
    email      VARCHAR(50) NOT NULL
);
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q8. Insert 3 students without giving their ids.

<details>
<summary>Show answer</summary>

```sql
INSERT INTO students
(first_name, last_name, email)
VALUES
('Anisha', 'Rathi', 'anisha@gmail.com'),
('Guru', 'Prasad', 'guru@gmail.com'),
('Palak', 'Shah', 'palak@gmail.com');
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q9. Insert one more student, then check which ids MySQL generated.

<details>
<summary>Show answer</summary>

```sql
INSERT INTO students
(first_name, last_name, email)
VALUES
('Abhishek', 'Srivastava', 'abhishek@gmail.com');

SELECT * FROM students;
```

<!-- result -->

**Result** (4 rows):

| student_id | first_name | last_name | email |
|---|---|---|---|
| 1 | Anisha | Rathi | anisha@gmail.com |
| 2 | Guru | Prasad | guru@gmail.com |
| 3 | Palak | Shah | palak@gmail.com |
| 4 | Abhishek | Srivastava | abhishek@gmail.com |

<!-- /result -->

💡 The ids 1, 2, 3, 4 were generated by `AUTO_INCREMENT`.

</details>

### Q10. Try to insert a student with no last name. What happens?

<details>
<summary>Show answer</summary>

```sql
INSERT INTO students
(first_name, last_name, email)
VALUES
('Rohit', NULL, 'rohit@gmail.com');
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1048 (23000): Column 'last_name' cannot be null
```

<!-- /result -->

💡 `last_name` is `NOT NULL`, so MySQL rejects the row (**Error 1048**).

</details>

### Q11. Add a new column `order_date` (DATE) to the `orders` table.

<details>
<summary>Show answer</summary>

```sql
ALTER TABLE orders
ADD COLUMN order_date DATE;

SELECT * FROM orders;
```

<!-- result -->

**Result** (10 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | NULL |
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING | NULL |
| 3 | iPhone 17 Pro | 140100 | 2026-08-05 | PAID | NULL |
| 4 | iphone 18 | 109800 | 2026-09-16 | PAID | NULL |
| 5 | iPhone 17 Pro | 145500 | 2026-11-29 | PENDING | NULL |
| 6 | Sony WH-1000XM6 | 29300 | 2026-10-29 | PAID | NULL |
| 7 | PlayStation 6 | 55300 | 2026-03-23 | PENDING | NULL |
| 8 | Apple Watch | 42000 | 2026-04-21 | FAILED | NULL |
| 9 | Apple Watch | 39600 | 2026-07-14 | PAID | NULL |
| 10 | PlayStation 6 | 61900 | 2026-05-16 | PENDING | NULL |

<!-- /result -->

💡 Existing rows get `NULL` in the new column.

</details>

### Q12. Set the order date of order 1 to `'2026-10-26'`.

<details>
<summary>Show answer</summary>

```sql
UPDATE orders
SET order_date = '2026-10-26'
WHERE order_id = 1;
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q13. Check whether safe update mode is ON in your session.

<details>
<summary>Show answer</summary>

```sql
SELECT @@sql_safe_updates;
```

<!-- result -->

**Result** (1 row):

| @@sql_safe_updates |
|---|
| 0 |

<!-- /result -->

💡 Workbench usually shows `1` (ON). The terminal client usually shows `0` (OFF).

</details>

### Q14. With safe update mode ON, try to set every order's `order_date` to 4 days before its `delivery_date`.

<details>
<summary>Show answer</summary>

```sql
SET sql_safe_updates = 1;

UPDATE orders
SET order_date = DATE_SUB(delivery_date, INTERVAL 4 DAY);
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1175 (HY000): You are using safe update mode and you tried to update a table without a WHERE that uses a KEY column.
```

<!-- /result -->

💡 **Error 1175**: safe mode blocks an UPDATE with no `WHERE` on a key column.

</details>

### Q15. Same thing, but trying `WHERE 1 = 1`. Does that get around safe mode?

<details>
<summary>Show answer</summary>

```sql
SET sql_safe_updates = 1;

UPDATE orders
SET order_date = DATE_SUB(delivery_date, INTERVAL 3 DAY)
WHERE 1 = 1;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1175 (HY000): You are using safe update mode and you tried to update a table without a WHERE that uses a KEY column.
```

<!-- /result -->

💡 **No.** `1 = 1` is not a key column, so safe mode still blocks it. Use Q16 or Q17 instead.

</details>

### Q16. Update every order's `order_date` to 3 days before delivery, using a key column so it works with safe mode ON.

<details>
<summary>Show answer</summary>

```sql
SET sql_safe_updates = 1;

UPDATE orders
SET order_date = DATE_SUB(delivery_date, INTERVAL 3 DAY)
WHERE order_id > 0;

SELECT order_id, amount, delivery_date, order_date
FROM orders;
```

<!-- result -->

**Result** (10 rows):

| order_id | amount | delivery_date | order_date |
|---|---|---|---|
| 1 | 200000 | 2026-10-30 | 2026-10-27 |
| 2 | 155200 | 2026-12-13 | 2026-12-10 |
| 3 | 140100 | 2026-08-05 | 2026-08-02 |
| 4 | 109800 | 2026-09-16 | 2026-09-13 |
| 5 | 145500 | 2026-11-29 | 2026-11-26 |
| 6 | 29300 | 2026-10-29 | 2026-10-26 |
| 7 | 55300 | 2026-03-23 | 2026-03-20 |
| 8 | 42000 | 2026-04-21 | 2026-04-18 |
| 9 | 39600 | 2026-07-14 | 2026-07-11 |
| 10 | 61900 | 2026-05-16 | 2026-05-13 |

<!-- /result -->

💡 `order_id` is the primary key, so `WHERE order_id > 0` satisfies safe mode and still matches every row.

</details>

### Q17. Turn safe mode OFF and run the update with no WHERE at all.

<details>
<summary>Show answer</summary>

```sql
SET sql_safe_updates = 0;

UPDATE orders
SET order_date = DATE_SUB(delivery_date, INTERVAL 3 DAY);

SET sql_safe_updates = 1;   -- good habit: turn it back ON
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q18. Remove the order date of order 7 (make it empty).

<details>
<summary>Show answer</summary>

```sql
UPDATE orders
SET order_date = NULL
WHERE order_id = 7;

SELECT * FROM orders WHERE order_id = 7;
```

<!-- result -->

**Result** (1 row):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 7 | PlayStation 6 | 55300 | 2026-03-23 | PENDING | NULL |

<!-- /result -->

</details>

### Q19. Insert a test order with id 95, then delete it.

<details>
<summary>Show answer</summary>

```sql
INSERT INTO orders
(order_id, product, amount, delivery_date, payment_status)
VALUES
(95, 'Sony WH-1000XM6345', 20000, '2026-11-13', 'FAILED');

DELETE FROM orders
WHERE order_id = 95;

SELECT COUNT(*) AS total_orders FROM orders;
```

<!-- result -->

**Result** (1 row):

| total_orders |
|---|
| 10 |

<!-- /result -->

</details>

---

## Common Mistakes

| Error | Why it happens | Fix |
|-------|----------------|-----|
| **1048** Column 'x' cannot be null | Inserting NULL into a `NOT NULL` column | Give a value for every required column |
| **1062** Duplicate entry for key 'PRIMARY' | Inserting an id that already exists | Use a new id, or use `AUTO_INCREMENT` |
| **1175** Safe update mode | `UPDATE`/`DELETE` without a key column in `WHERE` | Add `WHERE <key_column> ...`, or `SET sql_safe_updates = 0` |
| Whole table changed | Forgot the `WHERE` in `UPDATE`/`DELETE` | Always write the `WHERE` first. Run a `SELECT` with the same `WHERE` to preview. |

---

## Try It Yourself (extra questions, not from class)

1. Insert an order with id `11` for a `'OnePlus 15'` costing `83600`, delivered `'2026-07-05'`, status `'PAID'`.
2. Change the `payment_status` of order 2 from `'PENDING'` to `'PAID'`.
3. Add a column `city` (`VARCHAR(30)`) to `students`, then set Anisha's city to `'Pune'`.
4. Delete every order whose status is `'FAILED'`. (Run a `SELECT` with the same `WHERE` first.)
5. Try inserting order id `1` again. What error do you get?

---

⬅️ [01 · Database Basics](01-database-basics.md) | [Index](README.md) | [03 · Select & Filtering](03-select-and-filtering.md) ➡️
