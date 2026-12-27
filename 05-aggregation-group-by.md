# 05 · Aggregation, GROUP BY & HAVING

<!-- db: sql_practice -->

> **Tables used:** `orders`, `fest_coupons`, `seller_a_orders`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

### Aggregate functions: many values → ONE value

| Function | Returns |
|----------|---------|
| `COUNT(*)` | number of **rows** |
| `COUNT(col)` | number of **non-NULL** values in `col` |
| `COUNT(DISTINCT col)` | number of **unique** non-NULL values |
| `SUM(col)` | total |
| `AVG(col)` | average (NULLs are skipped) |
| `MIN(col)` / `MAX(col)` | smallest / largest |

How COUNT treats NULLs and duplicates:

```
COUNT( X, Y, Z, NULL, A, NULL )              → 4   (NULLs are skipped)
COUNT( X, Y, Z, NULL, A, NULL, X, Z )        → 6
COUNT( DISTINCT X, Y, Z, NULL, A, NULL, X, Z ) → 4  (duplicates X, Z counted once)
```

### GROUP BY: one row per group

Example `students` table (from the class notes):

| id | name | marks | batch |
|----|------|-------|-------|
| 1 | A | 70 | AIML |
| 2 | B | 60 | DS |
| 3 | C | 80 | SDE |
| 4 | D | 20 | DS |
| 5 | E | 40 | AIML |
| 6 | F | 65 | DS |
| 7 | G | 90 | SDE |
| 8 | H | 70 | SDE |
| 9 | I | 50 | SDE |

```sql
SELECT AVG(marks) FROM students;                  -- 60.55  (one number for the whole table)

SELECT batch, AVG(marks) FROM students GROUP BY batch;
```
```
   AIML: 70, 40          →  avg 55
   DS:   60, 20, 65      →  avg 48.3
   SDE:  80, 90, 70, 50  →  avg 72.5
```
`GROUP BY batch` **splits the rows into buckets** (one bucket per batch). Then each aggregate function runs **inside each bucket**.

### WHERE vs HAVING
- **WHERE** filters **rows**, *before* grouping.
- **HAVING** filters **groups**, *after* grouping.

"Batches where the average marks > 50":
```sql
SELECT batch, AVG(marks) AS avg_marks
FROM students
GROUP BY batch
HAVING avg_marks > 50;      -- ✅  (WHERE avg_marks > 50 would be an error)
```

### The order SQL actually runs a query in

```
FROM      → pick the table
WHERE     → keep only some rows
GROUP BY  → build the buckets
HAVING    → drop some buckets
SELECT    → compute the columns
ORDER BY  → sort (can break ties with a second column)
LIMIT     → keep the first n rows
```

A full example using every clause. (`coupon_day` is an imaginary column, so this is for reading only.)
```sql
SELECT stall_name, SUM(amount_rs) AS fri_total_rs
FROM fest_coupons
WHERE coupon_day = 'Fri' AND stall_name IS NOT NULL
GROUP BY stall_name
HAVING SUM(amount_rs) >= 400
ORDER BY fri_total_rs DESC, stall_name ASC;
```

### The golden rule of GROUP BY
Every column in `SELECT` must either be **in the GROUP BY** or **inside an aggregate function**.

```sql
SELECT batch,          -- ✅ in GROUP BY
       name,           -- ❌ which name? A bucket has many names → error 1055
       AVG(marks),     -- ✅ aggregate
       MIN(marks)      -- ✅ aggregate
FROM students
GROUP BY batch;
```

---

## Practice Questions

### Q1. What is the total amount of all orders?

<details>
<summary>Show answer</summary>

```sql
SELECT SUM(amount) AS total_amount
FROM orders;
```

<!-- result -->

**Result** (1 row):

| total_amount |
|---|
| 11615200 |

<!-- /result -->

</details>

### Q2. Compare `COUNT(*)` with `COUNT(order_date)`. Why are they different?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*), COUNT(order_date)
FROM orders;
```

<!-- result -->

**Result** (1 row):

| COUNT(*) | COUNT(order_date) |
|---|---|
| 94 | 93 |

<!-- /result -->

💡 `COUNT(*)` counts all rows. `COUNT(order_date)` skips the one NULL date (order 42).

</details>

### Q3. How many **different** order dates are there?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(DISTINCT order_date)
FROM orders;
```

<!-- result -->

**Result** (1 row):

| COUNT(DISTINCT order_date) |
|---|
| 81 |

<!-- /result -->

</details>

### Q4. Look at the `fest_coupons` table.

<details>
<summary>Show answer</summary>

```sql
SELECT * FROM fest_coupons;
```

<!-- result -->

**Result** (30 rows, first 5 shown):

| coupon_id | student_name | stall_name | amount_rs |
|---|---|---|---|
| 1 | Aarav | Food Court | 50.00 |
| 2 | Priya | Game Zone | 100.00 |
| 3 | Rahul | Food Court | 80.00 |
| 4 | Sneha | Art Corner | 40.00 |
| 5 | Karan | Game Zone | 150.00 |

_… 25 more rows._

<!-- /result -->

</details>

### Q5. For the `'Game Zone'` stall only, show the number of coupons and the total, average (2 decimals), minimum and maximum amount.

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*)                 AS number_of_coupons,
    SUM(amount_rs)           AS total_amount,
    ROUND(AVG(amount_rs), 2) AS avg_amount,
    MIN(amount_rs)           AS min_amount,
    MAX(amount_rs)           AS max_amount
FROM fest_coupons
WHERE stall_name = 'Game Zone';
```

<!-- result -->

**Result** (1 row):

| number_of_coupons | total_amount | avg_amount | min_amount | max_amount |
|---|---|---|---|---|
| 7 | 770.00 | 110.00 | 50.00 | 200.00 |

<!-- /result -->

</details>

### Q6. Show the same statistics for **every** stall (one row per stall).

<details>
<summary>Show answer</summary>

```sql
SELECT
    stall_name,
    COUNT(*)                 AS number_of_coupons,
    SUM(amount_rs)           AS total_amount,
    ROUND(AVG(amount_rs), 2) AS avg_amount,
    MIN(amount_rs)           AS min_amount,
    MAX(amount_rs)           AS max_amount
FROM fest_coupons
GROUP BY stall_name;
```

<!-- result -->

**Result** (5 rows):

| stall_name | number_of_coupons | total_amount | avg_amount | min_amount | max_amount |
|---|---|---|---|---|---|
| Food Court | 9 | 890.00 | 98.89 | 40.00 | 200.00 |
| Game Zone | 7 | 770.00 | 110.00 | 50.00 | 200.00 |
| Art Corner | 6 | 400.00 | 66.67 | 30.00 | 110.00 |
| Music Cafe | 6 | 680.00 | 113.33 | 80.00 | 150.00 |
| NULL | 2 | 150.00 | 75.00 | 50.00 | 100.00 |

<!-- /result -->

💡 The coupons with no stall (NULL) form a group of their own.

</details>

### Q7. Show the stalls whose average coupon amount is more than ₹100.

<details>
<summary>Show answer</summary>

```sql
SELECT
    stall_name,
    COUNT(*)                 AS number_of_coupons,
    SUM(amount_rs)           AS total_amount,
    ROUND(AVG(amount_rs), 2) AS avg_amount,
    MIN(amount_rs)           AS min_amount,
    MAX(amount_rs)           AS max_amount
FROM fest_coupons
GROUP BY stall_name
HAVING avg_amount > 100;
```

<!-- result -->

**Result** (2 rows):

| stall_name | number_of_coupons | total_amount | avg_amount | min_amount | max_amount |
|---|---|---|---|---|---|
| Game Zone | 7 | 770.00 | 110.00 | 50.00 | 200.00 |
| Music Cafe | 6 | 680.00 | 113.33 | 80.00 | 150.00 |

<!-- /result -->

💡 We filter on a group's average, so we need `HAVING`, not `WHERE`.

</details>

### Q8. How many different stalls are there?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(DISTINCT stall_name)
FROM fest_coupons;
```

<!-- result -->

**Result** (1 row):

| COUNT(DISTINCT stall_name) |
|---|
| 4 |

<!-- /result -->

💡 4, because `COUNT(DISTINCT ...)` ignores the NULL stall.

</details>

### Q9. Show the per-stall statistics sorted by stall name.

<details>
<summary>Show answer</summary>

```sql
SELECT
    stall_name,
    COUNT(*)                 AS number_of_coupons,
    SUM(amount_rs)           AS total_amount,
    ROUND(AVG(amount_rs), 2) AS avg_amount,
    MIN(amount_rs)           AS min_amount,
    MAX(amount_rs)           AS max_amount
FROM fest_coupons
GROUP BY stall_name
ORDER BY stall_name;
```

<!-- result -->

**Result** (5 rows):

| stall_name | number_of_coupons | total_amount | avg_amount | min_amount | max_amount |
|---|---|---|---|---|---|
| NULL | 2 | 150.00 | 75.00 | 50.00 | 100.00 |
| Art Corner | 6 | 400.00 | 66.67 | 30.00 | 110.00 |
| Food Court | 9 | 890.00 | 98.89 | 40.00 | 200.00 |
| Game Zone | 7 | 770.00 | 110.00 | 50.00 | 200.00 |
| Music Cafe | 6 | 680.00 | 113.33 | 80.00 | 150.00 |

<!-- /result -->

</details>

### Q10. Show the per-stall statistics, but leave out the coupons that have no stall.

<details>
<summary>Show answer</summary>

```sql
SELECT
    stall_name,
    COUNT(*)                 AS number_of_coupons,
    SUM(amount_rs)           AS total_amount,
    ROUND(AVG(amount_rs), 2) AS avg_amount,
    MIN(amount_rs)           AS min_amount,
    MAX(amount_rs)           AS max_amount
FROM fest_coupons
WHERE stall_name IS NOT NULL
GROUP BY stall_name;
```

<!-- result -->

**Result** (4 rows):

| stall_name | number_of_coupons | total_amount | avg_amount | min_amount | max_amount |
|---|---|---|---|---|---|
| Food Court | 9 | 890.00 | 98.89 | 40.00 | 200.00 |
| Game Zone | 7 | 770.00 | 110.00 | 50.00 | 200.00 |
| Art Corner | 6 | 400.00 | 66.67 | 30.00 | 110.00 |
| Music Cafe | 6 | 680.00 | 113.33 | 80.00 | 150.00 |

<!-- /result -->

💡 Order: `WHERE` removes the NULL rows first → then `GROUP BY` builds the buckets.

</details>

### Q11. Group by **both** stall and student, sorted by stall name Z → A.

<details>
<summary>Show answer</summary>

```sql
SELECT
    stall_name,
    student_name,
    COUNT(*)                 AS number_of_coupons,
    SUM(amount_rs)           AS total_amount,
    ROUND(AVG(amount_rs), 2) AS avg_amount,
    MIN(amount_rs)           AS min_amount,
    MAX(amount_rs)           AS max_amount
FROM fest_coupons
GROUP BY stall_name, student_name
ORDER BY stall_name DESC;
```

<!-- result -->

**Result** (30 rows, first 5 shown):

| stall_name | student_name | number_of_coupons | total_amount | avg_amount | min_amount | max_amount |
|---|---|---|---|---|---|---|
| Music Cafe | Ananya | 1 | 120.00 | 120.00 | 120.00 | 120.00 |
| Music Cafe | Arjun | 1 | 90.00 | 90.00 | 90.00 | 90.00 |
| Music Cafe | Diya | 1 | 80.00 | 80.00 | 80.00 | 80.00 |
| Music Cafe | Neha | 1 | 150.00 | 150.00 | 150.00 | 150.00 |
| Music Cafe | Nisha | 1 | 130.00 | 130.00 | 130.00 | 130.00 |

_… 25 more rows._

<!-- /result -->

💡 Each (stall, student) pair is its own group. Every student here used one coupon, so each group has 1 row.

</details>

### Q12. Which stall collected the most money? If two stalls tie, pick the one that comes first alphabetically.

<details>
<summary>Show answer</summary>

```sql
SELECT stall_name, SUM(amount_rs) AS stall_total_rs
FROM fest_coupons
WHERE stall_name IS NOT NULL
GROUP BY stall_name
ORDER BY stall_total_rs DESC, stall_name ASC
LIMIT 1;
```

<!-- result -->

**Result** (1 row):

| stall_name | stall_total_rs |
|---|---|
| Food Court | 890.00 |

<!-- /result -->

</details>

### Q13. For each buyer in `seller_a_orders`, show their number of orders and their average quantity.

<details>
<summary>Show answer</summary>

```sql
SELECT buyer_id, COUNT(*) AS total_orders, AVG(quantity) AS avg_quantity
FROM seller_a_orders
GROUP BY buyer_id;
```

<!-- result -->

**Result** (5 rows):

| buyer_id | total_orders | avg_quantity |
|---|---|---|
| 1 | 4 | 1.2500 |
| 2 | 7 | 1.2857 |
| 3 | 5 | 11.4000 |
| 4 | 2 | 1.5000 |
| NULL | 1 | 1.0000 |

<!-- /result -->

💡 Buyer 3's average is high because order 1010 has quantity 50.

</details>

---

## Common Mistakes (errors seen in class)

### Error 1064: using WHERE after GROUP BY

```sql
SELECT stall_name, ROUND(AVG(amount_rs), 2) AS avg_amount
FROM fest_coupons
GROUP BY stall_name
WHERE avg_amount > 100;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near 'WHERE avg_amount > 100' at line 4
```

<!-- /result -->

**Fix:** use `HAVING avg_amount > 100`. `WHERE` must come **before** `GROUP BY` and can't filter groups.

### Error 1140: mixing a normal column with an aggregate, without GROUP BY

```sql
SELECT stall_name, COUNT(*) AS number_of_coupons
FROM fest_coupons;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1140 (42000): In aggregated query without GROUP BY, expression #1 of SELECT list contains nonaggregated column 'sql_practice.fest_coupons.stall_name'; this is incompatible with sql_mode=only_full_group_by
```

<!-- /result -->

**Fix:** add `GROUP BY stall_name`.

### Error 1055: selecting a column that is not in GROUP BY

```sql
SELECT stall_name, student_name, COUNT(*) AS number_of_coupons
FROM fest_coupons
GROUP BY stall_name;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1055 (42000): Expression #2 of SELECT list is not in GROUP BY clause and contains nonaggregated column 'sql_practice.fest_coupons.student_name' which is not functionally dependent on columns in GROUP BY clause; this is incompatible with sql_mode=only_full_group_by
```

<!-- /result -->

**Fix:** after `GROUP BY` you can only select the **grouped columns** or **aggregates**. Either add `student_name` to the `GROUP BY` (Q11) or remove it from the `SELECT`.

### Error 1111: an aggregate inside another aggregate

"What is the average number of orders per buyer?"
```sql
SELECT AVG(COUNT(*)) AS avg_orders
FROM seller_a_orders
GROUP BY buyer_id;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1111 (HY000): Invalid use of group function
```

<!-- /result -->

**Fix:** count first in a subquery, then average the result. See [08 · Subqueries, Q8](08-subqueries.md).

---

## Try It Yourself (extra questions, not from class)

1. For each `payment_status` in `orders`, show the number of orders and the total amount.
2. Which product has the **highest average** amount in `orders`?
3. Show the products that were ordered **5 or more times**.
4. For each month of `delivery_date`, show how many orders were delivered (hint: `GROUP BY MONTH(delivery_date)`).
5. Show the stalls that sold **more than 6** coupons **and** collected at least ₹700.

---

⬅️ [04 · Functions](04-functions.md) | [Index](README.md) | [06 · Joins](06-joins.md) ➡️
