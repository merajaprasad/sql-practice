# 08 · Subqueries

<!-- db: sql_practice -->

> **Tables used:** `seller_a_products`, `seller_a_orders`, `seller_a_buyers`, `seller_a_parcels`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

A **subquery** is a query inside another query, written in brackets `( ... )`. The inner query runs first, and the outer query uses its result.

### Kinds of subqueries

| Kind | Returns | Where it's used | Example |
|------|---------|-----------------|---------|
| **Scalar** | exactly **one value** | `WHERE`, `SELECT` | `WHERE price > (SELECT AVG(price) FROM products)` |
| **List** | one column, many rows | `WHERE col IN (...)` | `WHERE buyer_id IN (SELECT buyer_id FROM orders)` |
| **Derived table** | a whole table | `FROM ( ... ) AS t` | count first, then average the counts |
| **Correlated** | one value **per outer row** | usually `SELECT` or `WHERE` | `(SELECT AVG(price) FROM products p2 WHERE p2.category = p.category)` |

- A **derived table** (subquery in `FROM`) **must have an alias**: `( ... ) AS t`.
- A **correlated** subquery uses a column from the outer query (`p.category`), so it runs again for **every outer row**.

### Correlated subquery: the idea

```
 products p                         products p2
 title    | category | price        (inner query looks at the SAME category)
 iphone   | Mobile   | 2000  ──►  MAX/AVG of Mobile category
 shoes    | shoes    | 50    ──►  MAX/AVG of shoes category
```

### ⚠️ The NOT IN + NULL trap
`x NOT IN (1, 2, NULL)` means `x != 1 AND x != 2 AND x != NULL`.
`x != NULL` is **unknown**, so the whole condition is never true and you get **0 rows**.
**Fix:** remove NULLs inside the subquery with `WHERE col IS NOT NULL`.

---

## Practice Questions

### Q1. What is the average price of all products?

<details>
<summary>Show answer</summary>

```sql
SELECT AVG(price_rupees)
FROM seller_a_products;
```

<!-- result -->

**Result** (1 row):

| AVG(price_rupees) |
|---|
| 4020.0789 |

<!-- /result -->

💡 The ₹1,00,000 Laptop pulls the average up a lot.

</details>

### Q2. Get all the products whose price is more than the average price of all products.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_products
WHERE price_rupees > (SELECT AVG(price_rupees) FROM seller_a_products);
```

<!-- result -->

**Result** (2 rows):

| product_id | product_code | title | category | price_rupees |
|---|---|---|---|---|
| 8 | SHO-111 | Laptop | Electronic | 100000 |
| 122 | BAG-222 | Trolley Bag | bag | 4499 |

<!-- /result -->

💡 You can't write `WHERE price_rupees > AVG(price_rupees)` directly, because aggregates aren't allowed in `WHERE`. The subquery calculates the average first.

</details>

### Q3. Get the kurtas that are cheaper than the overall average price, most expensive first.

<details>
<summary>Show answer</summary>

```sql
SELECT product_id, title, price_rupees
FROM seller_a_products
WHERE category = 'kurta'
  AND price_rupees < (SELECT AVG(price_rupees) FROM seller_a_products)
ORDER BY price_rupees DESC, product_id;
```

<!-- result -->

**Result** (6 rows):

| product_id | title | price_rupees |
|---|---|---|
| 108 | Festive Kurta Set | 2999 |
| 110 | Pathani Kurta | 1899 |
| 5 | Anarkali Kurta | 1799 |
| 106 | Chikankari Kurta | 1599 |
| 107 | Linen Kurta | 1299 |
| 109 | Short Kurti | 549 |

<!-- /result -->

</details>

### Q4. Show the average price of each category (1 decimal).

<details>
<summary>Show answer</summary>

```sql
SELECT category, ROUND(AVG(price_rupees), 1) AS avg_price
FROM seller_a_products
GROUP BY category;
```

<!-- result -->

**Result** (9 rows):

| category | avg_price |
|---|---|
| shoes | 1513.3 |
| dupatta | 759.0 |
| jeans | 1427.6 |
| kurta | 1690.7 |
| bag | 1440.7 |
| Electronic | 100000.0 |
| shirt | 1399.0 |
| tshirt | 649.0 |
| watch | 2749.0 |

<!-- /result -->

💡 This is a normal `GROUP BY`. Q7 shows how to put these category averages **next to every product** instead.

</details>

### Q5. Find the buyers from **Delhi** who have bought a **kurta**.

<details>
<summary>Show answer</summary>

```sql
SELECT b.buyer_id, b.buyer_name
FROM seller_a_buyers AS b
WHERE b.city = 'Delhi' AND b.buyer_id IN (
    SELECT o.buyer_id
    FROM seller_a_orders AS o
    INNER JOIN seller_a_products AS p
    ON o.product_id = p.product_id
    WHERE p.category = 'kurta')
ORDER BY b.buyer_id DESC;
```

<!-- result -->

**Result** (1 row):

| buyer_id | buyer_name |
|---|---|
| 1 | Rahul |

<!-- /result -->

💡 The subquery returns a **list** of buyer ids who bought kurtas, and `IN` checks against that list.

</details>

### Q6. Show every product with the overall average price in a column next to it.

<details>
<summary>Show answer</summary>

```sql
SELECT
    title,
    price_rupees,
    (SELECT ROUND(AVG(price_rupees), 1) FROM seller_a_products) AS avg_price
FROM seller_a_products;
```

<!-- result -->

**Result** (38 rows, first 5 shown):

| title | price_rupees | avg_price |
|---|---|---|
| Running Shoes | 1199 | 4020.1 |
| Green Dupatta | 299 | 4020.1 |
| Black Jeans | 1299 | 4020.1 |
| Grey Jeans | 999 | 4020.1 |
| Anarkali Kurta | 1799 | 4020.1 |

_… 33 more rows._

<!-- /result -->

💡 A scalar subquery in `SELECT` gives the same value on every row.

</details>

### Q7. Show every product with the average price **of its own category** (correlated subquery).

<details>
<summary>Show answer</summary>

```sql
SELECT
    p.title,
    p.category,
    p.price_rupees,
    (SELECT AVG(p2.price_rupees)
     FROM seller_a_products AS p2
     WHERE p2.category = p.category) AS category_avg
FROM seller_a_products AS p;
```

<!-- result -->

**Result** (38 rows, first 5 shown):

| title | category | price_rupees | category_avg |
|---|---|---|---|
| Running Shoes | shoes | 1199 | 1513.2857 |
| Green Dupatta | dupatta | 299 | 759.0000 |
| Black Jeans | jeans | 1299 | 1427.5714 |
| Grey Jeans | jeans | 999 | 1427.5714 |
| Anarkali Kurta | kurta | 1799 | 1690.6667 |

_… 33 more rows._

<!-- /result -->

💡 The inner query uses `p.category` from the outer row, so it gives a different average per category. (File 09 does the same thing more easily with a window function.)

</details>

### Q8. What is the average number of orders per buyer? (This is the fix for error 1111 in file 05.)

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*)              AS buyers_with_orders,
    ROUND(AVG(t.orders), 1) AS avg_orders
FROM (SELECT buyer_id, COUNT(*) AS orders
      FROM seller_a_orders
      WHERE buyer_id IS NOT NULL
      GROUP BY buyer_id) AS t;
```

<!-- result -->

**Result** (1 row):

| buyers_with_orders | avg_orders |
|---|---|
| 4 | 4.5 |

<!-- /result -->

💡 Step 1 (inner): count the orders per buyer. Step 2 (outer): average those counts. `AVG(COUNT(*))` in one step is not allowed.

</details>

### Q9. Show the buyers who placed **2 or more** orders, with their order count.

<details>
<summary>Show answer</summary>

```sql
SELECT b.buyer_name, t.orders
FROM (SELECT
          buyer_id,
          COUNT(*) AS orders
      FROM seller_a_orders
      GROUP BY buyer_id) AS t
INNER JOIN seller_a_buyers AS b
ON b.buyer_id = t.buyer_id
WHERE t.orders >= 2
ORDER BY t.orders DESC, b.buyer_id;
```

<!-- result -->

**Result** (4 rows):

| buyer_name | orders |
|---|---|
| Priya | 7 |
| Amit | 5 |
| Rahul | 4 |
| Neha | 2 |

<!-- /result -->

💡 You can **join** a derived table just like a normal table.

</details>

### Q10. For every order, show how many parcels it was shipped in.

<details>
<summary>Show answer</summary>

```sql
SELECT
    o.order_id,
    (SELECT COUNT(*) FROM seller_a_parcels AS pc WHERE pc.order_id = o.order_id) AS parcels
FROM seller_a_orders AS o;
```

<!-- result -->

**Result** (19 rows, first 5 shown):

| order_id | parcels |
|---|---|
| 1001 | 1 |
| 1002 | 0 |
| 1003 | 1 |
| 1004 | 0 |
| 1005 | 2 |

_… 14 more rows._

<!-- /result -->

💡 A correlated subquery that counts parcels for each order. Unlike a join, it doesn't create duplicate rows (compare with the fan-out trap in [06 · Joins, Q20](06-joins.md)).

</details>

### Q11. How many buyers have **never** ordered? Try it with `NOT IN`.

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*) AS buyers_never_ordered
FROM seller_a_buyers
WHERE buyer_id NOT IN (SELECT buyer_id FROM seller_a_orders);
```

<!-- result -->

**Result** (1 row):

| buyers_never_ordered |
|---|
| 0 |

<!-- /result -->

💡 **0? That's wrong.** Karan (buyer 5) never ordered. The subquery's list contains a NULL (the guest order 1006), so `NOT IN` can never be true. This is the **NOT IN + NULL trap**.

</details>

### Q12. Fix Q11 and show the buyers who never ordered.

<details>
<summary>Show answer</summary>

```sql
SELECT buyer_id, buyer_name
FROM seller_a_buyers
WHERE buyer_id NOT IN (SELECT buyer_id FROM seller_a_orders
                       WHERE buyer_id IS NOT NULL);
```

<!-- result -->

**Result** (1 row):

| buyer_id | buyer_name |
|---|---|
| 5 | Karan |

<!-- /result -->

💡 Removing NULLs from the subquery fixes it.

</details>

---

## Common Mistakes

| Mistake | What happens | Fix |
|---------|--------------|-----|
| `WHERE price > AVG(price)` | Error 1111: Invalid use of group function | `WHERE price > (SELECT AVG(price) FROM ...)` |
| `AVG(COUNT(*))` | Error 1111 | count in a derived table, then `AVG` outside (Q8) |
| Derived table without an alias | Error 1248: Every derived table must have its own alias | `( ... ) AS t` |
| `NOT IN (subquery)` where the subquery can return NULL | 0 rows | add `WHERE col IS NOT NULL` in the subquery |
| Scalar subquery returns more than 1 row | Error 1242: Subquery returns more than 1 row | use `IN`, or make the subquery return one value |

Error 1248 in action:

```sql
SELECT AVG(orders)
FROM (SELECT buyer_id, COUNT(*) AS orders FROM seller_a_orders GROUP BY buyer_id);
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1248 (42000): Every derived table must have its own alias
```

<!-- /result -->

---

## Try It Yourself (extra questions, not from class)

1. Find the most expensive product using a subquery (no `ORDER BY ... LIMIT`).
2. Show the products that are more expensive than the average of **their own category**.
3. Show the orders whose quantity is above the average quantity.
4. Find the buyers who have ordered **jeans** (use `IN` with a subquery).
5. Rewrite Q12 using `NOT EXISTS` instead of `NOT IN`. (Hint: `WHERE NOT EXISTS (SELECT 1 FROM seller_a_orders o WHERE o.buyer_id = b.buyer_id)`)

---

⬅️ [07 · CASE & NULL Handling](07-case-and-null-handling.md) | [Index](README.md) | [09 · Window Functions](09-window-functions.md) ➡️
