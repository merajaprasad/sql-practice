# 04 · Built-in Functions (String, Date, Math, CAST)

<!-- db: sql_practice -->

> **Tables used:** `orders`, `students`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

A **function** takes a value and returns a new value. It doesn't change the data stored in the table, only what you see in the output.

### String functions

| Function | What it does | Example → Result |
|----------|--------------|------------------|
| `UPPER(s)` | to CAPITALS | `UPPER('iPad')` → `IPAD` |
| `LOWER(s)` | to small letters | `LOWER('iPad')` → `ipad` |
| `TRIM(s)` | removes spaces at the **start and end** (like Python's `strip()`) | `TRIM('  hi  ')` → `hi` |
| `CONCAT(a, b, ...)` | joins strings together | `CONCAT('Guru', ' ', 'Prasad')` → `Guru Prasad` |

**Function chaining:** `TRIM(UPPER(product))` runs the inside first (`UPPER`), then `TRIM`.

**Alias (`AS`):** gives an output column a readable name: `UPPER(product) AS product_upper`.

### Date functions

| Function | What it does | Example → Result |
|----------|--------------|------------------|
| `YEAR(d)`, `MONTH(d)`, `DAY(d)` | parts of a date | `MONTH('2026-10-30')` → `10` |
| `DATE_SUB(d, INTERVAL n DAY)` | date minus *n* days | `DATE_SUB('2026-10-30', INTERVAL 3 DAY)` → `2026-10-27` |
| `DATEDIFF(x, y)` | number of days **x − y** | `DATEDIFF('2026-10-30', '2026-10-26')` → `4` |

⚠️ `DATEDIFF(x, y)` is **x minus y**. If x is earlier than y, the answer is **negative**. It ignores the time part.

### Math functions

| Function | What it does | Example → Result |
|----------|--------------|------------------|
| `ROUND(n, d)` | round to *d* decimal places | `ROUND(1092.1234, 2)` → `1092.12` |
| `GREATEST(a, b, ...)` | the largest value | `GREATEST(-6, 0)` → `0` |
| `+ - * /` | arithmetic | `amount * 0.01` |

`GREATEST(x, 0)` is a handy way to say "if x is negative, use 0 instead".

### CAST and DECIMAL(p, s)
`CAST(value AS type)` converts a value into another data type.

```
DECIMAL(10, 2)
        │   └── Scale     = exact number of digits AFTER the decimal point
        └────── Precision = MAX total digits (before + after the decimal point)
```

| Expression | Result | Why |
|------------|--------|-----|
| `CAST(40 AS DECIMAL(10,2))` | `40.00` | pads to 2 decimals |
| `CAST(199.9 AS DECIMAL(10,2))` | `199.90` | pads to 2 decimals |
| `CAST(589.9871 AS DECIMAL(10,2))` | `589.99` | rounds to 2 decimals |
| `CAST(589.9123 AS DECIMAL(10,2))` | `589.91` | rounds to 2 decimals |
| `CAST(123456789.00 AS DECIMAL(10,2))` | out of range | 9 digits before the point, but only 10 − 2 = 8 allowed |

`DECIMAL(5,2)` allows at most 5 digits in total, with 2 after the point, so the biggest value is `999.99`.

---

## Practice Questions

### Q1. Show each product name in CAPITAL letters with the extra spaces removed, as a column called `trimmed_product`.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, product, TRIM(UPPER(product)) AS trimmed_product, amount
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | trimmed_product | amount |
|---|---|---|---|
| 1 | iphone 18 pro | IPHONE 18 PRO | 200000 |
| 2 | Samsung Galaxy S26 Ultra | SAMSUNG GALAXY S26 ULTRA | 155200 |
| 3 | iPhone 17 Pro | IPHONE 17 PRO | 140100 |
| 4 | iphone 18 | IPHONE 18 | 109800 |
| 5 | iPhone 17 Pro | IPHONE 17 PRO | 145500 |

_… 89 more rows._

<!-- /result -->

💡 Function chaining: `UPPER` runs first, then `TRIM`.

</details>

### Q2. Show every product name in small letters.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, product, LOWER(product) AS product_lower
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | product_lower |
|---|---|---|
| 1 | iphone 18 pro | iphone 18 pro |
| 2 | Samsung Galaxy S26 Ultra | samsung galaxy s26 ultra |
| 3 | iPhone 17 Pro | iphone 17 pro |
| 4 | iphone 18 | iphone 18 |
| 5 | iPhone 17 Pro | iphone 17 pro |

_… 89 more rows._

<!-- /result -->

</details>

### Q3. Show each student's full name (first name + space + last name) as `full_name`.

<details>
<summary>Show answer</summary>

```sql
SELECT student_id, CONCAT(first_name, ' ', last_name) AS full_name
FROM students;
```

<!-- result -->

**Result** (4 rows):

| student_id | full_name |
|---|---|
| 1 | Anisha Rathi |
| 2 | Guru Prasad |
| 3 | Palak Shah |
| 4 | Abhishek Srivastava |

<!-- /result -->

</details>

### Q4. Split each order's `delivery_date` into separate year, month and day columns.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id,
       YEAR(delivery_date)  AS year,
       MONTH(delivery_date) AS month,
       DAY(delivery_date)   AS day
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | year | month | day |
|---|---|---|---|
| 1 | 2026 | 10 | 30 |
| 2 | 2026 | 12 | 13 |
| 3 | 2026 | 8 | 5 |
| 4 | 2026 | 9 | 16 |
| 5 | 2026 | 11 | 29 |

_… 89 more rows._

<!-- /result -->

</details>

### Q5. Show each order's delivery date and the date 3 days before it.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, delivery_date,
       DATE_SUB(delivery_date, INTERVAL 3 DAY) AS three_days_before
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | delivery_date | three_days_before |
|---|---|---|
| 1 | 2026-10-30 | 2026-10-27 |
| 2 | 2026-12-13 | 2026-12-10 |
| 3 | 2026-08-05 | 2026-08-02 |
| 4 | 2026-09-16 | 2026-09-13 |
| 5 | 2026-11-29 | 2026-11-26 |

_… 89 more rows._

<!-- /result -->

💡 `setup.sql` used exactly this to fill the `order_date` column.

</details>

### Q6. For orders 10, 20, 30, 40, 50, show `DATEDIFF(order_date, delivery_date)`. Why is it negative?

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, amount, product,
       DATEDIFF(order_date, delivery_date) AS date_diff
FROM orders
WHERE order_id = 10 OR order_id = 20 OR order_id = 30 OR order_id = 40 OR order_id = 50;
```

<!-- result -->

**Result** (5 rows):

| order_id | amount | product | date_diff |
|---|---|---|---|
| 10 | 61900 | PlayStation 6 | -3 |
| 20 | 29700 | Sony WH-1000XM6 | -3 |
| 30 | 157700 | Samsung Galaxy S26 Ultra | -3 |
| 40 | 154000 | Dell XPS 15 | -3 |
| 50 | 256600 | MacBook Pro | -3 |

<!-- /result -->

💡 `DATEDIFF(x, y) = x − y`. The order date comes **before** the delivery date, so the answer is negative.

</details>

### Q7. Fix Q6 so the number of days is positive (use `IN`).

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, amount, product,
       DATEDIFF(delivery_date, order_date) AS date_diff
FROM orders
WHERE order_id IN (10, 20, 30, 40, 50);
```

<!-- result -->

**Result** (5 rows):

| order_id | amount | product | date_diff |
|---|---|---|---|
| 10 | 61900 | PlayStation 6 | 3 |
| 20 | 29700 | Sony WH-1000XM6 | 3 |
| 30 | 157700 | Samsung Galaxy S26 Ultra | 3 |
| 40 | 154000 | Dell XPS 15 | 3 |
| 50 | 256600 | MacBook Pro | 3 |

<!-- /result -->

</details>

### Q8. Show the delivery gap in days for every order with id from 10 to 50.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, amount, product,
       DATEDIFF(delivery_date, order_date) AS date_diff
FROM orders
WHERE order_id BETWEEN 10 AND 50;
```

<!-- result -->

**Result** (41 rows, first 5 shown):

| order_id | amount | product | date_diff |
|---|---|---|---|
| 10 | 61900 | PlayStation 6 | 3 |
| 11 | 207400 | Canon EOS R6 | 3 |
| 12 | 27900 | Sony WH-1000XM6 | 3 |
| 13 | 83600 | OnePlus 15 | 3 |
| 14 | 182800 | Canon EOS R6 | 3 |

_… 36 more rows._

<!-- /result -->

💡 Order 42 shows `NULL` because its `order_date` is NULL. Any calculation with NULL gives NULL.

</details>

### Q9. What does `DATEDIFF` return when the values include a time?

<details>
<summary>Show answer</summary>

```sql
SELECT DATEDIFF('2026-10-30 11:00:00', '2026-10-25 07:30:00') AS days;
```

<!-- result -->

**Result** (1 row):

| days |
|---|
| 5 |

<!-- /result -->

💡 `DATEDIFF` ignores the time and only counts calendar days.

</details>

### Q10. Shipping cost is 1% of the order amount. Show it for every order.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, amount, amount * 0.01 AS shipping_cost
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | amount | shipping_cost |
|---|---|---|
| 1 | 200000 | 2000.00 |
| 2 | 155200 | 1552.00 |
| 3 | 140100 | 1401.00 |
| 4 | 109800 | 1098.00 |
| 5 | 145500 | 1455.00 |

_… 89 more rows._

<!-- /result -->

</details>

### Q11. Show what `GREATEST` returns for 10 vs 0 and for −6 vs 0.

<details>
<summary>Show answer</summary>

```sql
SELECT GREATEST(10, 0) AS a, GREATEST(-6, 0) AS b;
```

<!-- result -->

**Result** (1 row):

| a | b |
|---|---|
| 10 | 0 |

<!-- /result -->

💡 `GREATEST(x, 0)` returns x if x > 0, otherwise 0.

</details>

### Q12. Show delivery days (never below 0) and a shipping cost of 0.78% rounded to 2 decimals.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id,
       GREATEST(DATEDIFF(delivery_date, order_date), 0) AS delivery_days,
       ROUND(amount * 0.0078, 2) AS shipping_cost
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | delivery_days | shipping_cost |
|---|---|---|
| 1 | 3 | 1560.00 |
| 2 | 47 | 1210.56 |
| 3 | 3 | 1092.78 |
| 4 | 3 | 856.44 |
| 5 | 3 | 1134.90 |

_… 89 more rows._

<!-- /result -->

</details>

### Q13. Round 1092.1234 to 2 decimal places.

<details>
<summary>Show answer</summary>

```sql
SELECT ROUND(1092.1234, 2) AS rounded;
```

<!-- result -->

**Result** (1 row):

| rounded |
|---|
| 1092.12 |

<!-- /result -->

</details>

### Q14. Show each order's amount including 18% GST, as an exact number with 2 decimals.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, CAST(amount * 1.18 AS DECIMAL(10, 2)) AS amount_with_gst
FROM orders;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | amount_with_gst |
|---|---|
| 1 | 236000.00 |
| 2 | 183136.00 |
| 3 | 165318.00 |
| 4 | 129564.00 |
| 5 | 171690.00 |

_… 89 more rows._

<!-- /result -->

</details>

### Q15. Run the `DECIMAL(10,2)` examples from the class notes and check the results.

<details>
<summary>Show answer</summary>

```sql
SELECT CAST(40 AS DECIMAL(10,2))       AS a,
       CAST(199.9 AS DECIMAL(10,2))    AS b,
       CAST(589.9871 AS DECIMAL(10,2)) AS c,
       CAST(589.9123 AS DECIMAL(10,2)) AS d;
```

<!-- result -->

**Result** (1 row):

| a | b | c | d |
|---|---|---|---|
| 40.00 | 199.90 | 589.99 | 589.91 |

<!-- /result -->

</details>

### Q16. What happens when a number is too big for `DECIMAL(10,2)`?

<details>
<summary>Show answer</summary>

```sql
SELECT CAST(123456789.00 AS DECIMAL(10,2)) AS too_big;
SHOW WARNINGS;
```

<!-- result -->

**Result** (1 row):

| too_big |
|---|
| 99999999.99 |

**Result** (1 row):

| Level | Code | Message |
|---|---|---|
| Warning | 1264 | Out of range value for column 'too_big' at row 1 |

<!-- /result -->

💡 In a `SELECT`, MySQL doesn't stop. It **caps** the value at the largest allowed number (`99999999.99`) and raises **warning 1264**. If you try to **store** that value in a `DECIMAL(10,2)` column, you get a real **error 1264** instead (see Common Mistakes).

</details>

---

## Common Mistakes

| Mistake | What happens | Fix |
|---------|--------------|-----|
| `DATEDIFF(order_date, delivery_date)` | negative days | Put the **later** date first |
| Calculation with a NULL value | result becomes `NULL` | Use `COALESCE(col, 0)` (see file 07) |
| Storing a value that's too big in a `DECIMAL` column | **Error 1264: Out of range value** | Increase the precision, e.g. `DECIMAL(12,2)` |
| `TRIM` to remove spaces *inside* text | `TRIM` only removes spaces at the start and end | Use `REPLACE(s, '  ', ' ')` for inner spaces |

The out-of-range error, shown on a temporary table:

```sql
CREATE TEMPORARY TABLE price_test (price DECIMAL(10,2));
INSERT INTO price_test VALUES (123456789.00);
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1264 (22003): Out of range value for column 'price' at row 1
```

<!-- /result -->

---

## Try It Yourself (extra questions, not from class)

1. Show each product with its name length (`LENGTH(product)`), longest names first.
2. Show each student's email in UPPER case and their initials, like `A.R.` (hint: `LEFT(first_name, 1)`).
3. Show orders delivered on a **weekend**. (Hint: `DAYOFWEEK(d)` returns 1 = Sunday, 7 = Saturday.)
4. Show each order's amount in lakhs, rounded to 1 decimal (e.g. `2.0` for 200000).
5. Create a student code like `ST-001` from `student_id`. (Hint: `CONCAT('ST-', LPAD(student_id, 3, '0'))`)

---

⬅️ [03 · Select & Filtering](03-select-and-filtering.md) | [Index](README.md) | [05 · Aggregation & GROUP BY](05-aggregation-group-by.md) ➡️
