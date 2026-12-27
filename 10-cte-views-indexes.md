# 10 · CTEs, Views & Indexes

<!-- db: sql_practice -->

> **Tables used:** `seller_a_orders`, `seller_a_products`, `seller_a_buyers`, `shop_a_product_sales`, `employees`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`
> This file **creates a view and two indexes**. The last question removes them so you can run the file again.

---

## Theory

### CTE: Common Table Expression
A **CTE** is a temporary, **named result set** defined with `WITH`. It exists only while that **one** statement runs.

```sql
WITH cte_name AS (
    SELECT ...            -- step 1: build an intermediate result
)
SELECT ...
FROM cte_name;            -- step 2: use it like a table
```

Several CTEs, separated by commas (a later one can use an earlier one):
```sql
WITH first_step AS ( ... ),
     second_step AS ( SELECT ... FROM first_step ... )
SELECT ... FROM second_step;
```

**CTE vs subquery in FROM:** both do the same job. A CTE gives the step a **name** and puts it **at the top**, so long queries read from top to bottom like a recipe.

### VIEW
A **view** is a **virtual table**: a `SELECT` query saved in the database under a name.
- It does **not** store data. Every time you query it, it runs the saved query on the current data.
- Use it to hide complex joins and reuse the same logic everywhere.

```sql
CREATE VIEW view_name AS SELECT ...;
SELECT * FROM view_name;
DROP VIEW view_name;
```

### INDEX
An **index** is like the index at the back of a book. MySQL can jump straight to the matching rows instead of reading the whole table (a **full table scan**).

```sql
CREATE INDEX index_name ON table_name(column);
DROP INDEX index_name ON table_name;
```

| ✅ Pros | ❌ Cons |
|--------|--------|
| Makes **reads** (`SELECT ... WHERE`) much faster | Makes **writes** (`INSERT`/`UPDATE`/`DELETE`) slower, because the index must be updated too |
| | Uses extra disk space |

- MySQL **automatically** creates an index for the **PRIMARY KEY** and for **UNIQUE** columns.
- ⚠️ If you wrap an indexed column in a **function** (`WHERE YEAR(joining_date) = 2022`), the index **can't** be used. Write a range instead: `WHERE joining_date >= '2022-01-01' AND joining_date <= '2022-12-31'`.

### Reading EXPLAIN
`EXPLAIN SELECT ...` shows **how** MySQL plans to run a query, without running it.

| Column | What to look at |
|--------|-----------------|
| `type` | `ALL` = full table scan (slow on big tables) · `ref` / `const` = index lookup (fast) · `range` = index range scan |
| `possible_keys` | indexes MySQL **could** use |
| `key` | the index MySQL **actually chose** (`NULL` = none) |
| `rows` | roughly how many rows MySQL expects to read |

> **Note:** we write `EXPLAIN FORMAT=TRADITIONAL` so everyone sees the same table layout. On MySQL 8 a plain `EXPLAIN` already shows this layout. Newer MySQL versions show a "tree" layout by default.

---

## Practice Questions

### Q1. List the (unique) buyer ids who bought a **kurta** (ignore guest orders).

<details>
<summary>Show answer</summary>

```sql
SELECT DISTINCT o.buyer_id
FROM seller_a_orders AS o
JOIN seller_a_products AS p
ON o.product_id = p.product_id
WHERE p.category = 'kurta' AND o.buyer_id IS NOT NULL;
```

<!-- result -->

**Result** (3 rows):

| buyer_id |
|---|
| 1 |
| 4 |
| 2 |

<!-- /result -->

💡 `SELECT DISTINCT` removes duplicate rows. A buyer who bought 2 kurtas appears once.

</details>

### Q2. Using Q1 as a CTE, count how many kurta buyers there are in each city.

<details>
<summary>Show answer</summary>

```sql
WITH my_cte AS (
    SELECT DISTINCT o.buyer_id
    FROM seller_a_orders AS o
    JOIN seller_a_products AS p ON o.product_id = p.product_id
    WHERE p.category = 'kurta' AND o.buyer_id IS NOT NULL
)
SELECT b.city, COUNT(*) AS buyers
FROM seller_a_buyers AS b
JOIN my_cte AS k ON b.buyer_id = k.buyer_id
GROUP BY b.city
ORDER BY buyers DESC, b.city;
```

<!-- result -->

**Result** (3 rows):

| city | buyers |
|---|---|
| Delhi | 1 |
| Mumbai | 1 |
| Pune | 1 |

<!-- /result -->

</details>

### Q3. Using a CTE, count the "big" orders (order value ≥ ₹1500).

<details>
<summary>Show answer</summary>

```sql
WITH big AS (
    SELECT o.order_id, o.quantity * p.price_rupees AS order_value_rs
    FROM seller_a_orders AS o
    INNER JOIN seller_a_products AS p
    ON o.product_id = p.product_id
)
SELECT COUNT(*) AS big_orders
FROM big
WHERE order_value_rs >= 1500;
```

<!-- result -->

**Result** (1 row):

| big_orders |
|---|
| 8 |

<!-- /result -->

💡 The CTE calculates `order_value_rs` once. The outer query can then filter on it by name.

</details>

### Q4. For **March 2026** orders, show the number of orders and gross revenue for the **kurta** and **jeans** categories.

<details>
<summary>Show answer</summary>

```sql
WITH march_orders AS (
    SELECT o.quantity, p.category, p.price_rupees
    FROM seller_a_orders AS o
    JOIN seller_a_products AS p
    ON o.product_id = p.product_id
    WHERE o.order_date BETWEEN '2026-03-01' AND '2026-03-31'
)
SELECT category, COUNT(*) AS orders, SUM(quantity * price_rupees) AS gross_rs
FROM march_orders
WHERE category IN ('kurta', 'jeans')
GROUP BY category
ORDER BY gross_rs DESC;
```

<!-- result -->

**Result** (2 rows):

| category | orders | gross_rs |
|---|---|---|
| kurta | 3 | 7196 |
| jeans | 3 | 5595 |

<!-- /result -->

</details>

### Q5. Define two CTEs: `march_orders` and `first_half_march_orders` (1–15 March). Then report from the **first-half** CTE.

<details>
<summary>Show answer</summary>

In class, the second CTE was defined but the final `SELECT` still read from `march_orders`:
```sql
WITH march_orders AS (
    SELECT o.quantity, p.category, p.price_rupees, o.order_date
    FROM seller_a_orders AS o
    JOIN seller_a_products AS p
    ON o.product_id = p.product_id
    WHERE o.order_date BETWEEN '2026-03-01' AND '2026-03-31'
),
first_half_march_orders AS (
    SELECT *
    FROM march_orders
    WHERE order_date BETWEEN '2026-03-01' AND '2026-03-15'
)
SELECT category, COUNT(*) AS orders, SUM(quantity * price_rupees) AS gross_rs
FROM march_orders
WHERE category IN ('kurta', 'jeans')
GROUP BY category
ORDER BY gross_rs DESC;
```

<!-- result -->

**Result** (2 rows):

| category | orders | gross_rs |
|---|---|---|
| kurta | 3 | 7196 |
| jeans | 3 | 5595 |

<!-- /result -->

💡 It gives the same result as Q4 because `first_half_march_orders` is **never used**. To report on the first half, read from the second CTE:

```sql
WITH march_orders AS (
    SELECT o.quantity, p.category, p.price_rupees, o.order_date
    FROM seller_a_orders AS o
    JOIN seller_a_products AS p
    ON o.product_id = p.product_id
    WHERE o.order_date BETWEEN '2026-03-01' AND '2026-03-31'
),
first_half_march_orders AS (
    SELECT *
    FROM march_orders
    WHERE order_date BETWEEN '2026-03-01' AND '2026-03-15'
)
SELECT category, COUNT(*) AS orders, SUM(quantity * price_rupees) AS gross_rs
FROM first_half_march_orders
WHERE category IN ('kurta', 'jeans')
GROUP BY category
ORDER BY gross_rs DESC;
```

<!-- result -->

**Result** (2 rows):

| category | orders | gross_rs |
|---|---|---|
| kurta | 2 | 5397 |
| jeans | 1 | 1299 |

<!-- /result -->

💡 This shows CTEs **chaining**: the second CTE reads from the first.

</details>

### Q6. Using a CTE, show the products that sold more units than their category's average. (The CTE fix for error 3593 in file 09.)

<details>
<summary>Show answer</summary>

```sql
WITH with_avg AS (
    SELECT title, category_name, units_sold,
           AVG(units_sold) OVER (PARTITION BY category_name) AS category_avg
    FROM shop_a_product_sales
)
SELECT title, category_name, units_sold, category_avg
FROM with_avg
WHERE units_sold > category_avg;
```

<!-- result -->

**Result** (19 rows, first 5 shown):

| title | category_name | units_sold | category_avg |
|---|---|---|---|
| Samsung SSD 1TB | Accessories | 260 | 230.8333 |
| Boat Airdopes | Accessories | 500 | 230.8333 |
| Apple AirPods Pro | Accessories | 240 | 230.8333 |
| Logitech Wireless Mouse | Accessories | 400 | 230.8333 |
| Nike Dri-FIT T-Shirt | Clothing | 400 | 285.0000 |

_… 14 more rows._

<!-- /result -->

</details>

### Q7. Create a view `v_order_value` showing each order's id, date, buyer city and order value (keep guest orders).

<details>
<summary>Show answer</summary>

```sql
CREATE VIEW v_order_value AS
SELECT o.order_id, o.order_date, b.city,
       o.quantity * p.price_rupees AS order_value_rs
FROM seller_a_orders AS o
INNER JOIN seller_a_products AS p
ON o.product_id = p.product_id
LEFT JOIN seller_a_buyers AS b ON o.buyer_id = b.buyer_id;
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

### Q8. Read everything from the view.

<details>
<summary>Show answer</summary>

```sql
SELECT * FROM v_order_value;
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | order_date | city | order_value_rs |
|---|---|---|---|
| 1001 | 2026-12-01 | Delhi | 1199 |
| 1002 | 2026-12-02 | Mumbai | 598 |
| 1003 | 2026-12-03 | Bangalore | 1299 |
| 1004 | 2026-12-04 | Pune | 999 |
| 1005 | 2026-12-05 | Delhi | 3598 |

_… 12 more rows._

<!-- /result -->

💡 You query a view exactly like a table. The join is hidden inside it.

</details>

### Q9. Look at the `employees` table.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM employees;
```

<!-- result -->

**Result** (20 rows, first 5 shown):

| employee_id | name | email | department | designation | salary | joining_date | city | manager_id |
|---|---|---|---|---|---|---|---|---|
| 1 | Aarav Sharma | aarav@company.com | Engineering | Software Engineer | 85000.00 | 2021-01-15 | Bangalore | 101 |
| 2 | Priya Verma | priya@company.com | HR | HR Manager | 95000.00 | 2020-03-10 | Mumbai | 102 |
| 3 | Rahul Gupta | rahul@company.com | Engineering | Senior Engineer | 120000.00 | 2019-06-20 | Delhi | 101 |
| 4 | Sneha Mehta | sneha@company.com | Finance | Accountant | 65000.00 | 2022-02-11 | Pune | 103 |
| 5 | Arjun Singh | arjun@company.com | Sales | Sales Executive | 55000.00 | 2023-04-05 | Chennai | 104 |

_… 15 more rows._

<!-- /result -->

</details>

### Q10. Check how MySQL finds an employee by email, **before** creating any index.

<details>
<summary>Show answer</summary>

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM employees
WHERE email = 'sahil@company.com';
```

<!-- result -->

**Result** (1 row):

| id | select_type | table | partitions | type | possible_keys | key | key_len | ref | rows | filtered | Extra |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIMPLE | employees | NULL | const | email | email | 602 | const | 1 | 100.00 | NULL |

<!-- /result -->

💡 `key = email`: there's **already** an index! The `email` column is `UNIQUE`, and MySQL automatically indexes UNIQUE columns.

</details>

### Q11. Create an index on `email` anyway (as done in class), then list all indexes on the table.

<details>
<summary>Show answer</summary>

```sql
CREATE INDEX idx_email_employees ON employees(email);
SHOW INDEX FROM employees;
```

<!-- result -->

**Result** (3 rows):

| Table | Non_unique | Key_name | Seq_in_index | Column_name | Collation | Cardinality | Sub_part | Packed | Null | Index_type | Comment | Index_comment | Visible | Expression |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| employees | 0 | PRIMARY | 1 | employee_id | A | 1 | NULL | NULL |  | BTREE |  |  | YES | NULL |
| employees | 0 | email | 1 | email | A | 1 | NULL | NULL |  | BTREE |  |  | YES | NULL |
| employees | 1 | idx_email_employees | 1 | email | A | 20 | NULL | NULL |  | BTREE |  |  | YES | NULL |

<!-- /result -->

💡 MySQL creates it without complaining, but now `email` has **two** indexes: `email` (from `UNIQUE`) and `idx_email_employees`. The second one adds nothing for reads and only slows down writes.

</details>

### Q12. Check how MySQL finds employees by `joining_date` (no index on it yet).

<details>
<summary>Show answer</summary>

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM employees
WHERE joining_date = '2021-05-14';
```

<!-- result -->

**Result** (1 row):

| id | select_type | table | partitions | type | possible_keys | key | key_len | ref | rows | filtered | Extra |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIMPLE | employees | NULL | ALL | NULL | NULL | NULL | NULL | 20 | 10.00 | Using where |

<!-- /result -->

💡 `type = ALL`, `key = NULL`: a **full table scan**. MySQL reads all 20 rows.

</details>

### Q13. Check the plan for a lookup by **primary key**.

<details>
<summary>Show answer</summary>

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM employees
WHERE employee_id = 10;
```

<!-- result -->

**Result** (1 row):

| id | select_type | table | partitions | type | possible_keys | key | key_len | ref | rows | filtered | Extra |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIMPLE | employees | NULL | const | PRIMARY | PRIMARY | 4 | const | 1 | 100.00 | NULL |

<!-- /result -->

💡 `key = PRIMARY`: the primary key is indexed by default.

</details>

### Q14. Create an index on `joining_date` and run the Q12 plan again.

<details>
<summary>Show answer</summary>

```sql
CREATE INDEX idx_joining_date_employees ON employees(joining_date);

EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM employees
WHERE joining_date = '2021-05-14';
```

<!-- result -->

**Result** (1 row):

| id | select_type | table | partitions | type | possible_keys | key | key_len | ref | rows | filtered | Extra |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIMPLE | employees | NULL | ref | idx_joining_date_employees | idx_joining_date_employees | 4 | const | 1 | 100.00 | NULL |

<!-- /result -->

💡 Now `type = ref` and `key = idx_joining_date_employees`. MySQL jumps straight to the matching row.

</details>

### Q15. Find the employees who joined in 2022 using `YEAR(joining_date)`. Is the index used?

<details>
<summary>Show answer</summary>

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM employees
WHERE YEAR(joining_date) = 2022;
```

<!-- result -->

**Result** (1 row):

| id | select_type | table | partitions | type | possible_keys | key | key_len | ref | rows | filtered | Extra |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIMPLE | employees | NULL | ALL | NULL | NULL | NULL | NULL | 20 | 100.00 | Using where |

<!-- /result -->

💡 `possible_keys = NULL`: the index **can't** be used, because the column is wrapped in a function.

</details>

### Q16. Rewrite Q15 (for 2021) as a date range. Can the index be used now?

<details>
<summary>Show answer</summary>

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM employees
WHERE joining_date >= '2021-01-01' AND joining_date <= '2021-12-31';
```

<!-- result -->

**Result** (1 row):

| id | select_type | table | partitions | type | possible_keys | key | key_len | ref | rows | filtered | Extra |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIMPLE | employees | NULL | range | idx_joining_date_employees | idx_joining_date_employees | 4 | NULL | 4 | 100.00 | Using index condition |

<!-- /result -->

💡 `type = range` and `key = idx_joining_date_employees`: the index is used now. Same question, different way of writing it, and the index works. (On very small tables MySQL sometimes still picks a full scan because it's just as cheap. Check `possible_keys` to see whether the index *could* be used.)

</details>

### Q17. Clean up: remove the two indexes and the view, so this file can be run again.

<details>
<summary>Show answer</summary>

```sql
DROP INDEX idx_email_employees ON employees;
DROP INDEX idx_joining_date_employees ON employees;
DROP VIEW v_order_value;
```

<!-- result -->

_Query OK (no rows returned)._

<!-- /result -->

</details>

---

## Common Mistakes

| Mistake | What happens | Fix |
|---------|--------------|-----|
| Ending the `WITH` with `;` and using the CTE in the **next** statement | Error 1064 (syntax), or 1146 (table doesn't exist) | A CTE lives for one statement only. Write the `SELECT` right after it, or create a VIEW. |
| `CREATE VIEW` when it already exists | Error 1050: Table already exists | `DROP VIEW v_order_value;` first, or use `CREATE OR REPLACE VIEW` |
| `WHERE YEAR(col) = 2022` on an indexed column | index not used | use a date range |
| Indexing every column | slow inserts and updates | index only the columns you often filter, join or sort on |
| Creating an index on a UNIQUE / PRIMARY KEY column | duplicate index | they're already indexed |

A CTE only exists for one statement:

```sql
WITH big AS (SELECT order_id FROM seller_a_orders);
SELECT * FROM big;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near '' at line 1
```

<!-- /result -->

---

## Try It Yourself (extra questions, not from class)

1. Using a CTE, find the **top-selling category** by total quantity in `seller_a_orders`.
2. Create a view `v_buyer_summary` with each buyer's name, city, number of orders and total spend. Query it to find the biggest spender.
3. Using two chained CTEs, find the buyers whose total spend is above the average buyer spend.
4. Create an index on `seller_a_orders(order_date)` and check with `EXPLAIN` whether `WHERE order_date = '2026-03-10'` uses it.
5. Explain in your own words why an index makes `INSERT` slower.

---

⬅️ [09 · Window Functions](09-window-functions.md) | [Index](README.md)
