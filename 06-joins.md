# 06 · Joins

<!-- db: sql_practice -->

> **Tables used:** `seller_a_products`, `seller_a_orders`, `seller_a_buyers`, `seller_a_parcels`, `org_employees`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

### Why joins?
Data is split across tables to avoid repeating it. An order stores only the `product_id`, not the product's name and price. A **JOIN** puts related rows back together using a matching column.

```
 seller_a_orders                      seller_a_products
 order_id | ... | product_id          product_id | title          | price
 1001     |     | 1  ───────────────► 1          | Running Shoes  | 1199
 1002     |     | 2  ───────────────► 2          | Green Dupatta  | 299
 1007     |     | 99 ──► (no match)   7          | White Sneakers | 1499  ◄── (never ordered)
```

```sql
SELECT *
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id;      -- the matching rule
```

`AS o` and `AS p` are **table aliases** (short names). Write `o.product_id` to say which table a column comes from.

### Types of joins

```
 INNER JOIN           LEFT JOIN            RIGHT JOIN           FULL OUTER JOIN
   ┌───┬───┬───┐        ┌───┬───┬───┐        ┌───┬───┬───┐        ┌───┬───┬───┐
   │   │███│   │        │███│███│   │        │   │███│███│        │███│███│███│
   └───┴───┴───┘        └───┴───┴───┘        └───┴───┴───┘        └───┴───┴───┘
    A   both  B          A   both  B          A   both  B          A   both  B
```

| Join | Returns |
|------|---------|
| **INNER JOIN** (or just `JOIN`) | only the rows that **match in both** tables. This is the default join. |
| **LEFT JOIN** | **all rows from the left table** + matching rows from the right. Unmatched right-side columns become `NULL`. |
| **RIGHT JOIN** | **all rows from the right table** + matching rows from the left. Unmatched left-side columns become `NULL`. |
| **FULL OUTER JOIN** | matching rows + unmatched rows from **both** sides. ⚠️ MySQL doesn't support it, so build it with `LEFT JOIN ... UNION ... RIGHT JOIN`. |
| **SELF JOIN** | a table joined **with itself** (e.g. employee → manager, where the manager is also an employee) |
| **CROSS JOIN** | **every combination** of rows: 3 rows × 4 rows = 12 rows |

### Joining 3 tables
Join two tables, then join the result with the third:
```sql
SELECT ...
FROM A
JOIN B ON A.id = B.a_id
JOIN C ON A.id = C.a_id;
```

### Self join: employee and manager

| emp_id | name | mgr_id |
|--------|------|--------|
| 1 | Rahul | 6 |
| 2 | Amitava | 5 |
| 6 | Vaibhav | NULL |

Treat the same table as two copies, `e1` (employees) and `e2` (managers):
```sql
SELECT e1.name AS employee, e2.name AS manager
FROM employees e1
JOIN employees e2 ON e1.mgr_id = e2.emp_id;
```
To get each **pair** only once (A–B, not also B–A, and not A–A), add `e1.id < e2.id`.

### Cross join
```
 A ──► X           A-X, A-Y
 B ──► Y    =      B-X, B-Y      3 × 2 = 6 rows
 C                 C-X, C-Y
```
Example: 4 shirts × 5 sizes (S, M, L, XL, XXL) = 20 product variants.

### Data quirks in these tables (on purpose, for practice)
- Orders **1007** and **1011** point to products **99** and **100**, which don't exist.
- Order **1006** has no buyer (`buyer_id` is NULL, a guest checkout).
- Products **7** (White Sneakers), **8** (Laptop) and the 30 extra products **101–130** were never ordered (32 products in total).
- Buyer **5** (Karan) never ordered.

---

## Practice Questions

### Q1. Show each order with its product's title and price.

<details>
<summary>Show answer</summary>

```sql
SELECT o.order_id, o.product_id, o.order_date, p.title, p.price_rupees
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | product_id | order_date | title | price_rupees |
|---|---|---|---|---|
| 1001 | 1 | 2026-12-01 | Running Shoes | 1199 |
| 1002 | 2 | 2026-12-02 | Green Dupatta | 299 |
| 1003 | 3 | 2026-12-03 | Black Jeans | 1299 |
| 1004 | 4 | 2026-12-04 | Grey Jeans | 999 |
| 1005 | 5 | 2026-12-05 | Anarkali Kurta | 1799 |

_… 12 more rows._

<!-- /result -->

💡 Orders 1007 and 1011 are missing because products 99 and 100 don't exist. An inner join keeps only matching rows.

</details>

### Q2. Show the product details for order 1005 only.

<details>
<summary>Show answer</summary>

```sql
SELECT o.order_id, o.product_id, o.order_date, p.title, p.price_rupees
FROM seller_a_orders o
INNER JOIN seller_a_products p
ON o.product_id = p.product_id
WHERE o.order_id = 1005;
```

<!-- result -->

**Result** (1 row):

| order_id | product_id | order_date | title | price_rupees |
|---|---|---|---|---|
| 1005 | 5 | 2026-12-05 | Anarkali Kurta | 1799 |

<!-- /result -->

💡 `AS` is optional: `seller_a_orders o` works the same as `seller_a_orders AS o`.

</details>

### Q3. How many rows does the inner join return? How many of them have a product, and how many have an order?

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*)            AS rows_returned,
    COUNT(p.product_id) AS with_product,
    COUNT(o.order_id)   AS with_order
FROM seller_a_products AS p
JOIN seller_a_orders AS o
ON p.product_id = o.product_id;
```

<!-- result -->

**Result** (1 row):

| rows_returned | with_product | with_order |
|---|---|---|
| 17 | 17 | 17 |

<!-- /result -->

💡 In an inner join, every row has both sides, so all three counts are equal.

</details>

### Q4. Inner join products with orders and show all columns.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_products AS p
INNER JOIN seller_a_orders AS o
ON o.product_id = p.product_id;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| product_id | product_code | title | category | price_rupees | order_id | buyer_id | quantity | order_date | discount_rs | delivery_days |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1001 | 1 | 1 | 1 | 2026-12-01 | 100 | 3 |
| 2 | DUP-102 | Green Dupatta | dupatta | 299 | 1002 | 2 | 2 | 2 | 2026-12-02 | NULL | 2 |
| 3 | JNS-103 | Black Jeans | jeans | 1299 | 1003 | 3 | 3 | 1 | 2026-12-03 | 150 | 0 |
| 4 | JNS-104 | Grey Jeans | jeans | 999 | 1004 | 4 | 4 | 1 | 2026-12-04 | NULL | 4 |
| 5 | KRT-105 | Anarkali Kurta | kurta | 1799 | 1005 | 1 | 5 | 2 | 2026-12-05 | 200 | 5 |

_… 12 more rows._

<!-- /result -->

</details>

### Q5. Show **all products**, with their orders if they have any (LEFT JOIN).

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON o.product_id = p.product_id;
```

<!-- result -->

**Result** (49 rows, first 5 shown):

| product_id | product_code | title | category | price_rupees | order_id | buyer_id | quantity | order_date | discount_rs | delivery_days |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1016 | 3 | 1 | 1 | 2026-02-14 | NULL | 2 |
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1010 | 3 | 1 | 50 | 2026-12-20 | 80 | 6 |
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1008 | 3 | 1 | 2 | 2026-12-08 | 120 | 3 |
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1006 | NULL | 1 | 1 | 2026-12-06 | 50 | 0 |
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1001 | 1 | 1 | 1 | 2026-12-01 | 100 | 3 |

_… 44 more rows._

<!-- /result -->

💡 The products that were never ordered (7, 8 and 101–130) appear with `NULL` order columns.

</details>

### Q6. Get the same result as Q5, but using a RIGHT JOIN.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_orders AS o
RIGHT JOIN seller_a_products AS p
ON o.product_id = p.product_id;
```

<!-- result -->

**Result** (49 rows, first 5 shown):

| order_id | buyer_id | product_id | quantity | order_date | discount_rs | delivery_days | product_code | title | category | price_rupees |
|---|---|---|---|---|---|---|---|---|---|---|
| 1016 | 3 | 1 | 1 | 2026-02-14 | NULL | 2 | 1 | SHO-101 | Running Shoes | shoes | 1199 |
| 1010 | 3 | 1 | 50 | 2026-12-20 | 80 | 6 | 1 | SHO-101 | Running Shoes | shoes | 1199 |
| 1008 | 3 | 1 | 2 | 2026-12-08 | 120 | 3 | 1 | SHO-101 | Running Shoes | shoes | 1199 |
| 1006 | NULL | 1 | 1 | 2026-12-06 | 50 | 0 | 1 | SHO-101 | Running Shoes | shoes | 1199 |
| 1001 | 1 | 1 | 1 | 2026-12-01 | 100 | 3 | 1 | SHO-101 | Running Shoes | shoes | 1199 |

_… 44 more rows._

<!-- /result -->

💡 `A LEFT JOIN B` gives the same rows as `B RIGHT JOIN A`. Only the column order changes.

</details>

### Q7. Show **all orders**, with their product if it exists (products on the left, RIGHT JOIN).

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_products AS p
RIGHT JOIN seller_a_orders AS o
ON o.product_id = p.product_id;
```

<!-- result -->

**Result** (19 rows, first 5 shown):

| product_id | product_code | title | category | price_rupees | order_id | buyer_id | quantity | order_date | discount_rs | delivery_days |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SHO-101 | Running Shoes | shoes | 1199 | 1001 | 1 | 1 | 1 | 2026-12-01 | 100 | 3 |
| 2 | DUP-102 | Green Dupatta | dupatta | 299 | 1002 | 2 | 2 | 2 | 2026-12-02 | NULL | 2 |
| 3 | JNS-103 | Black Jeans | jeans | 1299 | 1003 | 3 | 3 | 1 | 2026-12-03 | 150 | 0 |
| 4 | JNS-104 | Grey Jeans | jeans | 999 | 1004 | 4 | 4 | 1 | 2026-12-04 | NULL | 4 |
| 5 | KRT-105 | Anarkali Kurta | kurta | 1799 | 1005 | 1 | 5 | 2 | 2026-12-05 | 200 | 5 |

_… 14 more rows._

<!-- /result -->

💡 Orders 1007 and 1011 now appear with `NULL` product columns.

</details>

### Q8. FULL OUTER JOIN: show all products **and** all orders, matched where possible. (MySQL has no FULL JOIN.)

<details>
<summary>Show answer</summary>

```sql
SELECT p.product_id, p.title, o.order_id, o.product_id AS order_product_id
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id

UNION

SELECT p.product_id, p.title, o.order_id, o.product_id AS order_product_id
FROM seller_a_products AS p
RIGHT JOIN seller_a_orders AS o
ON p.product_id = o.product_id;
```

<!-- result -->

**Result** (51 rows, first 5 shown):

| product_id | title | order_id | order_product_id |
|---|---|---|---|
| 1 | Running Shoes | 1016 | 1 |
| 1 | Running Shoes | 1010 | 1 |
| 1 | Running Shoes | 1008 | 1 |
| 1 | Running Shoes | 1006 | 1 |
| 1 | Running Shoes | 1001 | 1 |

_… 46 more rows._

<!-- /result -->

💡 This gives LEFT JOIN rows + RIGHT JOIN rows. `UNION` removes the duplicate matching rows. Look for the products with no order (7, 8, 101–130) **and** orders 1007 and 1011 (no product). 17 matched + 32 products with no order + 2 orders with no product = 51 rows.

</details>

### Q9. Find the products that have **never been ordered**.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id
WHERE o.order_id IS NULL
ORDER BY o.order_id;
```

<!-- result -->

**Result** (32 rows, first 5 shown):

| product_id | product_code | title | category | price_rupees | order_id | buyer_id | quantity | order_date | discount_rs | delivery_days |
|---|---|---|---|---|---|---|---|---|---|---|
| 7 | SHO-107 | White Sneakers | shoes | 1499 | NULL | NULL | NULL | NULL | NULL | NULL | NULL |
| 8 | SHO-111 | Laptop | Electronic | 100000 | NULL | NULL | NULL | NULL | NULL | NULL | NULL |
| 101 | SHO-201 | Trail Running Shoes | shoes | 2499 | NULL | NULL | NULL | NULL | NULL | NULL | NULL |
| 102 | SHO-202 | Canvas Sneakers | shoes | 999 | NULL | NULL | NULL | NULL | NULL | NULL | NULL |
| 103 | SHO-203 | Leather Boots | shoes | 3299 | NULL | NULL | NULL | NULL | NULL | NULL | NULL |

_… 27 more rows._

<!-- /result -->

💡 A very common pattern: **LEFT JOIN + `WHERE right_side IS NULL`** finds the rows that have no match.

</details>

### Q10. How many products have never been ordered?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*) AS rows_found
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id
WHERE o.order_id IS NULL;
```

<!-- result -->

**Result** (1 row):

| rows_found |
|---|
| 32 |

<!-- /result -->

</details>

### Q11. For each product, compare `COUNT(*)` with `COUNT(o.order_id)`. Which one gives the real number of orders?

<details>
<summary>Show answer</summary>

```sql
SELECT
    p.product_id,
    COUNT(*)          AS joined_rows,
    COUNT(o.order_id) AS real_orders
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id
GROUP BY p.product_id
ORDER BY p.product_id;
```

<!-- result -->

**Result** (38 rows, first 5 shown):

| product_id | joined_rows | real_orders |
|---|---|---|
| 1 | 5 | 5 |
| 2 | 1 | 1 |
| 3 | 3 | 3 |
| 4 | 3 | 3 |
| 5 | 4 | 4 |

_… 33 more rows._

<!-- /result -->

💡 For products with no orders (7, 8, 101–130), `COUNT(*)` = 1 (the NULL-filled row) but `COUNT(o.order_id)` = 0. After a LEFT JOIN, count a column from the right table.

</details>

### Q12. Show each order with the buyer's name, the buyer's city and the product title (3 tables).

<details>
<summary>Show answer</summary>

```sql
SELECT o.order_id, b.buyer_name, b.city, p.title
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
INNER JOIN seller_a_buyers AS b
ON o.buyer_id = b.buyer_id;
```

<!-- result -->

**Result** (16 rows, first 5 shown):

| order_id | buyer_name | city | title |
|---|---|---|---|
| 1001 | Rahul | Delhi | Running Shoes |
| 1002 | Priya | Mumbai | Green Dupatta |
| 1003 | Amit | Bangalore | Black Jeans |
| 1004 | Neha | Pune | Grey Jeans |
| 1005 | Rahul | Delhi | Anarkali Kurta |

_… 11 more rows._

<!-- /result -->

</details>

### Q13. How many rows does the 3-table inner join return?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*) AS rows_returned
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
INNER JOIN seller_a_buyers AS b
ON o.buyer_id = b.buyer_id;
```

<!-- result -->

**Result** (1 row):

| rows_returned |
|---|
| 16 |

<!-- /result -->

💡 19 orders − 2 with a missing product − 1 guest order = 16.

</details>

### Q14. Same as Q12, but keep the guest order (no buyer) too.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
LEFT JOIN seller_a_buyers AS b
ON o.buyer_id = b.buyer_id;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | buyer_id | product_id | quantity | order_date | discount_rs | delivery_days | product_code | title | category | price_rupees | buyer_name | city |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1001 | 1 | 1 | 1 | 2026-12-01 | 100 | 3 | 1 | SHO-101 | Running Shoes | shoes | 1199 | 1 | Rahul | Delhi |
| 1002 | 2 | 2 | 2 | 2026-12-02 | NULL | 2 | 2 | DUP-102 | Green Dupatta | dupatta | 299 | 2 | Priya | Mumbai |
| 1003 | 3 | 3 | 1 | 2026-12-03 | 150 | 0 | 3 | JNS-103 | Black Jeans | jeans | 1299 | 3 | Amit | Bangalore |
| 1004 | 4 | 4 | 1 | 2026-12-04 | NULL | 4 | 4 | JNS-104 | Grey Jeans | jeans | 999 | 4 | Neha | Pune |
| 1005 | 1 | 5 | 2 | 2026-12-05 | 200 | 5 | 5 | KRT-105 | Anarkali Kurta | kurta | 1799 | 1 | Rahul | Delhi |

_… 12 more rows._

<!-- /result -->

💡 Order 1006 now appears with `NULL` buyer columns.

</details>

### Q15. Show the revenue (quantity × price) for each city, highest first.

<details>
<summary>Show answer</summary>

```sql
SELECT
    b.city,
    SUM(o.quantity * p.price_rupees) AS revenue_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
INNER JOIN seller_a_buyers AS b
ON o.buyer_id = b.buyer_id
GROUP BY b.city
ORDER BY revenue_rs DESC, b.city ASC;
```

<!-- result -->

**Result** (4 rows):

| city | revenue_rs |
|---|---|
| Bangalore | 67843 |
| Delhi | 7895 |
| Mumbai | 6593 |
| Pune | 4597 |

<!-- /result -->

</details>

### Q16. For each category, show how many products it has and how many orders.

<details>
<summary>Show answer</summary>

```sql
SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS products,
    COUNT(o.order_id)            AS orders
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY p.category;
```

<!-- result -->

**Result** (9 rows):

| category | products | orders |
|---|---|---|
| bag | 6 | 1 |
| dupatta | 5 | 1 |
| Electronic | 1 | 0 |
| jeans | 7 | 6 |
| kurta | 6 | 4 |
| shirt | 2 | 0 |
| shoes | 7 | 5 |
| tshirt | 2 | 0 |
| watch | 2 | 0 |

<!-- /result -->

💡 `COUNT(DISTINCT p.product_id)` is needed because a product appears once per order after the join.

</details>

### Q17. Show the **kurta** revenue for each city.

<details>
<summary>Show answer</summary>

```sql
SELECT
    b.city,
    SUM(o.quantity * p.price_rupees) AS kurta_revenue_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
INNER JOIN seller_a_buyers AS b
ON o.buyer_id = b.buyer_id
WHERE p.category = 'kurta'
GROUP BY b.city
ORDER BY kurta_revenue_rs DESC, b.city ASC;
```

<!-- result -->

**Result** (3 rows):

| city | kurta_revenue_rs |
|---|---|
| Delhi | 5397 |
| Pune | 3598 |
| Mumbai | 1799 |

<!-- /result -->

</details>

### Q18. Revenue per city, but keep the guest order's revenue too.

<details>
<summary>Show answer</summary>

```sql
SELECT
    b.city,
    SUM(o.quantity * p.price_rupees) AS revenue_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
LEFT JOIN seller_a_buyers AS b
ON o.buyer_id = b.buyer_id
GROUP BY b.city
ORDER BY revenue_rs DESC, b.city ASC;
```

<!-- result -->

**Result** (5 rows):

| city | revenue_rs |
|---|---|
| Bangalore | 67843 |
| Delhi | 7895 |
| Mumbai | 6593 |
| Pune | 4597 |
| NULL | 1199 |

<!-- /result -->

💡 The guest order shows up under city `NULL`.

</details>

### Q19. After joining orders with products, show the number of rows, the number of real orders and the total revenue.

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*)                         AS rows_returned,
    COUNT(DISTINCT o.order_id)       AS real_orders,
    SUM(o.quantity * p.price_rupees) AS revenue_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p ON o.product_id = p.product_id;
```

<!-- result -->

**Result** (1 row):

| rows_returned | real_orders | revenue_rs |
|---|---|---|
| 17 | 17 | 88127 |

<!-- /result -->

</details>

### Q20. Now also join `seller_a_parcels`. What happens to the row count and the revenue? (The "fan-out" trap.)

<details>
<summary>Show answer</summary>

```sql
SELECT
    COUNT(*)                         AS rows_returned,
    COUNT(DISTINCT o.order_id)       AS real_orders,
    SUM(o.quantity * p.price_rupees) AS revenue_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
LEFT JOIN seller_a_parcels AS pc
ON o.order_id = pc.order_id;
```

<!-- result -->

**Result** (1 row):

| rows_returned | real_orders | revenue_rs |
|---|---|---|
| 19 | 17 | 94123 |

<!-- /result -->

💡 Orders 1005 and 1008 have **2 parcels each**, so each of them appears twice. `rows_returned` grows and **the revenue is counted twice for those orders** (wrong!). `COUNT(DISTINCT o.order_id)` still gives the right number of orders. When a join has "one-to-many" rows, be careful with `SUM` and `COUNT(*)`.

</details>

### Q21. Count products and orders **from March 2026 onwards**. Compare putting the date filter in `WHERE` vs in `ON`.

<details>
<summary>Show answer</summary>

Filter in **WHERE**:
```sql
SELECT
    COUNT(DISTINCT p.product_id) AS products_listed,
    COUNT(o.order_id)            AS march_orders
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id
WHERE o.order_date >= '2026-03-01';
```

<!-- result -->

**Result** (1 row):

| products_listed | march_orders |
|---|---|
| 5 | 15 |

<!-- /result -->

Filter in **ON**:
```sql
SELECT
    COUNT(DISTINCT p.product_id) AS products_listed,
    COUNT(o.order_id)            AS march_orders
FROM seller_a_products AS p
LEFT JOIN seller_a_orders AS o
ON p.product_id = o.product_id AND o.order_date >= '2026-03-01';
```

<!-- result -->

**Result** (1 row):

| products_listed | march_orders |
|---|---|
| 38 | 15 |

<!-- /result -->

💡 **WHERE** runs *after* the join. It throws away the NULL rows (products with no matching order), so the LEFT JOIN acts like an INNER JOIN. **ON** filters *during* the join, so every product is kept. Products with no recent order just get NULLs.

</details>

### Q22. SELF JOIN: show each employee with their manager's name.

<details>
<summary>Show answer</summary>

```sql
SELECT e1.employee_id, e1.employee_name, e1.department, e2.employee_name AS manager_name
FROM org_employees AS e1
JOIN org_employees AS e2
ON e1.manager_id = e2.employee_id;
```

<!-- result -->

**Result** (14 rows, first 5 shown):

| employee_id | employee_name | department | manager_name |
|---|---|---|---|
| 2 | Amit Verma | Engineering | Rajesh Sharma |
| 3 | Priya Mehta | HR | Rajesh Sharma |
| 4 | Rahul Kapoor | Sales | Rajesh Sharma |
| 5 | Neha Singh | Engineering | Amit Verma |
| 6 | Arjun Malhotra | Engineering | Amit Verma |

_… 9 more rows._

<!-- /result -->

💡 The CEO (no manager) is missing because an inner join drops rows with no match.

</details>

### Q23. Same as Q22, but include the CEO too.

<details>
<summary>Show answer</summary>

```sql
SELECT e1.employee_id, e1.employee_name, e1.department, e2.employee_name AS manager_name
FROM org_employees AS e1
LEFT JOIN org_employees AS e2
ON e1.manager_id = e2.employee_id;
```

<!-- result -->

**Result** (15 rows, first 5 shown):

| employee_id | employee_name | department | manager_name |
|---|---|---|---|
| 1 | Rajesh Sharma | Management | NULL |
| 2 | Amit Verma | Engineering | Rajesh Sharma |
| 3 | Priya Mehta | HR | Rajesh Sharma |
| 4 | Rahul Kapoor | Sales | Rajesh Sharma |
| 5 | Neha Singh | Engineering | Amit Verma |

_… 10 more rows._

<!-- /result -->

</details>

### Q24. Show employees and their managers from the Engineering department only.

<details>
<summary>Show answer</summary>

```sql
SELECT e1.employee_id, e1.employee_name, e1.department, e2.employee_name AS manager_name
FROM org_employees AS e1
JOIN org_employees AS e2
ON e1.manager_id = e2.employee_id
WHERE e1.department = 'Engineering';
```

<!-- result -->

**Result** (5 rows):

| employee_id | employee_name | department | manager_name |
|---|---|---|---|
| 2 | Amit Verma | Engineering | Rajesh Sharma |
| 5 | Neha Singh | Engineering | Amit Verma |
| 6 | Arjun Malhotra | Engineering | Amit Verma |
| 7 | Karan Gupta | Engineering | Neha Singh |
| 8 | Sneha Rao | Engineering | Neha Singh |

<!-- /result -->

</details>

### Q25. Find the employees who earn more than their manager.

<details>
<summary>Show answer</summary>

```sql
SELECT
    e1.employee_id,
    e1.employee_name,
    e1.salary      AS employee_salary,
    e2.employee_name AS manager_name,
    e2.salary      AS manager_salary
FROM org_employees AS e1
JOIN org_employees AS e2
ON e1.manager_id = e2.employee_id
WHERE e1.salary > e2.salary;
```

<!-- result -->

_Empty result: 0 rows._

<!-- /result -->

💡 Nobody earns more than their manager in this data. Try `UPDATE org_employees SET salary = 130000 WHERE employee_id = 7;` and run it again.

</details>

### Q26. List every pair of employees who work in the same department (each pair only once).

<details>
<summary>Show answer</summary>

```sql
SELECT
    e1.employee_name AS emp1_name,
    e2.employee_name AS emp2_name,
    e1.department    AS department
FROM org_employees e1
JOIN org_employees e2
ON e1.department = e2.department AND e1.employee_id < e2.employee_id;
```

<!-- result -->

**Result** (20 rows, first 5 shown):

| emp1_name | emp2_name | department |
|---|---|---|
| Amit Verma | Neha Singh | Engineering |
| Amit Verma | Arjun Malhotra | Engineering |
| Amit Verma | Karan Gupta | Engineering |
| Amit Verma | Sneha Rao | Engineering |
| Priya Mehta | Pooja Nair | HR |

_… 15 more rows._

<!-- /result -->

💡 `e1.employee_id < e2.employee_id` removes self-pairs (A–A) and mirror pairs (B–A when A–B is already there).

</details>

### Q27. CROSS JOIN: how many rows do you get when you join every product with every order?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*)
FROM seller_a_products
JOIN seller_a_orders;
```

<!-- result -->

**Result** (1 row):

| COUNT(*) |
|---|
| 722 |

<!-- /result -->

💡 38 products × 19 orders = 722. In MySQL, `JOIN` with no `ON` is a cross join. You can also write `CROSS JOIN`.

</details>

---

## Common Mistakes (errors seen in class)

### Error 1052: ambiguous column

```sql
SELECT order_id, product_id, title
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1052 (23000): Column 'product_id' in field list is ambiguous
```

<!-- /result -->

**Fix:** `product_id` exists in **both** tables, so say which one: `o.product_id`.

### FULL OUTER JOIN doesn't exist in MySQL

```sql
SELECT *
FROM seller_a_products AS p
FULL OUTER JOIN seller_a_orders AS o
ON o.product_id = p.product_id;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near 'FULL OUTER JOIN seller_a_orders AS o ON o.product_id = p.product_id' at line 3
```

<!-- /result -->

**Fix:** use `LEFT JOIN ... UNION ... RIGHT JOIN` (Q8).

### Other traps
| Trap | Fix |
|------|-----|
| `COUNT(*)` after a LEFT JOIN counts NULL-filled rows | Count a right-table column: `COUNT(o.order_id)` |
| Filtering the right table in `WHERE` after a LEFT JOIN | Put the filter in `ON` (Q21) |
| `SUM` gets bigger after joining a one-to-many table | Check `COUNT(*)` vs `COUNT(DISTINCT id)` (Q20) |
| Forgetting `ON` | You get a cross join (every row × every row) |

---

## Try It Yourself (extra questions, not from class)

1. Show the buyers who have **never** placed an order (LEFT JOIN + IS NULL).
2. Show every buyer and how many orders each one placed (include buyers with 0 orders).
3. Show the total quantity sold per product title, including products with 0 sales.
4. List the orders whose product doesn't exist in the catalogue.
5. For each manager in `org_employees`, show how many people report directly to them.
6. Show every possible (buyer, product) combination for buyers from Delhi.

---

⬅️ [05 · Aggregation & GROUP BY](05-aggregation-group-by.md) | [Index](README.md) | [07 · CASE & NULL Handling](07-case-and-null-handling.md) ➡️
