# 07 · CASE & NULL Handling (COALESCE, NULLIF)

<!-- db: sql_practice -->

> **Tables used:** `seller_a_orders`, `seller_a_products`, `seller_a_buyers`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

### CASE: if / else-if / else inside SQL

```sql
CASE
    WHEN condition_1 THEN result_1
    WHEN condition_2 THEN result_2
    ...
    ELSE default_result
END AS new_column
```
- Conditions are checked **top to bottom**, and the **first true one wins**.
- With no `ELSE` and no matching condition, the result is **NULL**.

Example bucket rule:
```
order value >= 3000          → 'large'
order value >= 1000 (< 3000) → 'medium'
otherwise (< 1000)           → 'small'
```
You don't need `>= 1000 AND < 3000` in the second line. If the value were ≥ 3000, the first line would already have caught it.

### Counting with CASE (conditional aggregation)
`SUM(CASE WHEN condition THEN 1 ELSE 0 END)` counts the rows where the condition is true. You can count several categories in a single query.

### NULL rules to remember
- `NULL` means **unknown**. Any comparison with NULL (`NULL > 100`, `NULL = NULL`) is **unknown**, which is neither true nor false. A `WHERE` keeps only rows where the condition is **true**.
- So `WHERE NOT (discount_rs > 100)` **skips** rows where `discount_rs` is NULL.
- Arithmetic with NULL gives NULL: `1799 - NULL = NULL`.
- `AVG(col)` and `COUNT(col)` **skip NULLs**.

### COALESCE and NULLIF

| Function | Returns | Typical use |
|----------|---------|-------------|
| `COALESCE(a, b)` | `a`, unless `a` is NULL, then `b` | replace NULL with a default: `COALESCE(discount_rs, 0)` |
| `NULLIF(a, b)` | `NULL` if `a = b`, otherwise `a` | turn a "fake" value into NULL: `NULLIF(delivery_days, 0)` |

In this data, `discount_rs` NULL means **no coupon**, and `delivery_days = 0` means **not recorded**.

---

## Practice Questions

### Q1. Label each order `'large'` (value ≥ 3000), `'medium'` (≥ 1000) or `'small'`.

<details>
<summary>Show answer</summary>

```sql
SELECT
    o.order_id,
    o.quantity * p.price_rupees AS order_value_rs,
    CASE WHEN o.quantity * p.price_rupees >= 3000 THEN 'large'
         WHEN o.quantity * p.price_rupees >= 1000 THEN 'medium'
         ELSE 'small' END AS size_bucket
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
ORDER BY o.order_id;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | order_value_rs | size_bucket |
|---|---|---|
| 1001 | 1199 | medium |
| 1002 | 598 | small |
| 1003 | 1299 | medium |
| 1004 | 999 | small |
| 1005 | 3598 | large |

_… 12 more rows._

<!-- /result -->

</details>

### Q2. How many orders fall into each size bucket?

<details>
<summary>Show answer</summary>

```sql
SELECT size_bucket, COUNT(*) AS orders
FROM (SELECT
          CASE WHEN o.quantity * p.price_rupees >= 3000 THEN 'large'
               WHEN o.quantity * p.price_rupees >= 1000 THEN 'medium'
               ELSE 'small' END AS size_bucket
      FROM seller_a_orders AS o
      INNER JOIN seller_a_products AS p
      ON o.product_id = p.product_id) AS t
GROUP BY size_bucket
ORDER BY orders DESC;
```

<!-- result -->

**Result** (3 rows):

| size_bucket | orders |
|---|---|
| medium | 11 |
| small | 3 |
| large | 3 |

<!-- /result -->

💡 The inner query builds the bucket column, and the outer query groups by it. This is a **subquery in FROM** (see file 08).

</details>

### Q3. Label only the large orders, with no `ELSE`. What do the other orders show?

<details>
<summary>Show answer</summary>

```sql
SELECT
    o.order_id,
    o.quantity * p.price_rupees AS order_value_rs,
    CASE WHEN o.quantity * p.price_rupees >= 3000 THEN 'large' END AS size_bucket
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
ORDER BY o.order_id;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | order_value_rs | size_bucket |
|---|---|---|
| 1001 | 1199 | NULL |
| 1002 | 598 | NULL |
| 1003 | 1299 | NULL |
| 1004 | 999 | NULL |
| 1005 | 3598 | large |

_… 12 more rows._

<!-- /result -->

💡 Without `ELSE`, non-matching rows get **NULL**.

</details>

### Q4. In one query, count: all orders, orders with a discount over ₹100, orders with a discount up to ₹100, and orders with no coupon.

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*) AS all_orders,
    SUM(CASE WHEN discount_rs > 100  THEN 1 ELSE 0 END) AS over_100,
    SUM(CASE WHEN discount_rs <= 100 THEN 1 ELSE 0 END) AS up_to_100,
    SUM(CASE WHEN discount_rs IS NULL THEN 1 ELSE 0 END) AS no_coupon
FROM seller_a_orders;
```

<!-- result -->

**Result** (1 row):

| all_orders | over_100 | up_to_100 | no_coupon |
|---|---|---|---|
| 19 | 5 | 6 | 8 |

<!-- /result -->

💡 over_100 + up_to_100 + no_coupon = all_orders. NULL needs its own `IS NULL` check because it fails both `> 100` and `<= 100`.

</details>

### Q5. Count the orders with quantity over 10 and the orders with quantity up to 10.

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*) AS all_orders,
    SUM(CASE WHEN quantity > 10  THEN 1 ELSE 0 END) AS over_10,
    SUM(CASE WHEN quantity <= 10 THEN 1 ELSE 0 END) AS up_to_10
FROM seller_a_orders;
```

<!-- result -->

**Result** (1 row):

| all_orders | over_10 | up_to_10 |
|---|---|---|
| 19 | 1 | 18 |

<!-- /result -->

💡 In class, order 1010 was changed to quantity 50 with `UPDATE seller_a_orders SET quantity = 50 WHERE order_id = 1010;`. `setup.sql` already includes that change.

</details>

### Q6. Count the orders whose discount is "not over ₹100", using `WHERE NOT (discount_rs > 100)`. Does the answer match Q4?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*) AS orders_not_over_100
FROM seller_a_orders
WHERE NOT (discount_rs > 100);
```

<!-- result -->

**Result** (1 row):

| orders_not_over_100 |
|---|
| 6 |

<!-- /result -->

💡 It equals `up_to_100` from Q4, **not** `up_to_100 + no_coupon`. For NULL discounts, `discount_rs > 100` is unknown, `NOT unknown` is still unknown, and `WHERE` drops those rows.

</details>

### Q7. Show each order's gross amount, its discount, and its net amount (gross − discount). Treat "no coupon" as a ₹0 discount.

<details>
<summary>Show answer</summary>

```sql
SELECT
    o.order_id,
    o.quantity * p.price_rupees AS gross_rs,
    o.discount_rs,
    o.quantity * p.price_rupees - COALESCE(o.discount_rs, 0) AS net_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p ON o.product_id = p.product_id
ORDER BY o.order_id;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | gross_rs | discount_rs | net_rs |
|---|---|---|---|
| 1001 | 1199 | 100 | 1099 |
| 1002 | 598 | NULL | 598 |
| 1003 | 1299 | 150 | 1149 |
| 1004 | 999 | NULL | 999 |
| 1005 | 3598 | 200 | 3398 |

_… 12 more rows._

<!-- /result -->

💡 Without `COALESCE`, the orders with no coupon would show `net_rs = NULL`.

</details>

### Q8. Average delivery days: compare counting 0 ("not recorded") as a real value with ignoring it.

<details>
<summary>Show answer</summary>

```sql
SELECT
    ROUND(AVG(delivery_days), 1)             AS avg_with_zeros,
    ROUND(AVG(NULLIF(delivery_days, 0)), 1)  AS avg_recorded,
    COUNT(delivery_days)                     AS counted_before,
    COUNT(NULLIF(delivery_days, 0))          AS counted_after
FROM seller_a_orders;
```

<!-- result -->

**Result** (1 row):

| avg_with_zeros | avg_recorded | counted_before | counted_after |
|---|---|---|---|
| 2.8 | 3.7 | 17 | 13 |

<!-- /result -->

💡 `NULLIF(delivery_days, 0)` turns 0 into NULL, and `AVG`/`COUNT` skip NULLs. So the zeros no longer pull the average down.

</details>

### Q9. For **kurta** orders in **March 2026**, show the number of orders and the net revenue (after discount) per city.

<details>
<summary>Show answer</summary>

```sql
SELECT
    b.city,
    COUNT(*) AS orders,
    SUM(o.quantity * p.price_rupees - COALESCE(o.discount_rs, 0)) AS net_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p ON o.product_id = p.product_id
INNER JOIN seller_a_buyers AS b ON o.buyer_id = b.buyer_id
WHERE p.category = 'kurta' AND o.order_date BETWEEN '2026-03-01' AND '2026-03-31'
GROUP BY b.city
ORDER BY net_rs DESC, b.city;
```

<!-- result -->

**Result** (3 rows):

| city | orders | net_rs |
|---|---|---|
| Pune | 1 | 3598 |
| Mumbai | 1 | 1799 |
| Delhi | 1 | 1649 |

<!-- /result -->

</details>

---

## Common Mistakes

| Mistake | What happens | Fix |
|---------|--------------|-----|
| `CASE` with no `ELSE` | unmatched rows become NULL | add an `ELSE` |
| Conditions in the wrong order (`>= 1000` before `>= 3000`) | big orders are labelled `'medium'` because the first true condition wins | put the strictest condition first |
| `WHERE discount_rs != 100` to include "no coupon" rows | NULL rows are still dropped | add `OR discount_rs IS NULL` |
| `price - discount_rs` when the discount can be NULL | result is NULL | `price - COALESCE(discount_rs, 0)` |
| `AVG` with "0 = unknown" values | average is wrong (too low) | `AVG(NULLIF(col, 0))` |

---

## Try It Yourself (extra questions, not from class)

1. Label each product in `seller_a_products` as `'budget'` (< ₹500), `'mid'` (₹500–₹1499) or `'premium'` (≥ ₹1500).
2. Count how many products fall into each label from question 1.
3. Show each order with a `coupon_status` column: `'no coupon'`, `'small coupon'` (≤ ₹100) or `'big coupon'` (> ₹100).
4. Show each buyer's city, or `'Guest'` if the order has no buyer (hint: LEFT JOIN + `COALESCE`).
5. In one query, count the orders placed in February, March and December 2026 (three columns).

---

⬅️ [06 · Joins](06-joins.md) | [Index](README.md) | [08 · Subqueries](08-subqueries.md) ➡️
