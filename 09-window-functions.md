# 09 · Window Functions

<!-- db: sql_practice -->

> **Tables used:** `shop_a_product_sales`, `employees`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

### The problem window functions solve
"Show every product **and** its category's total revenue next to it."

- `GROUP BY` **squashes** the rows: you get one row per category and lose the product rows.
- `SELECT *, SUM(revenue_rs) ... GROUP BY category_name` fails with **Error 1055**.

A **window function** calculates over a group of rows but **keeps every original row**. It just adds a new column.

```
GROUP BY category                          SUM(...) OVER (PARTITION BY category)
┌─────────────┬────────┐                   ┌──────────┬─────────────┬────────┬───────────┐
│ category    │ total  │                   │ title    │ category    │ rev    │ cat_total │
├─────────────┼────────┤                   ├──────────┼─────────────┼────────┼───────────┤
│ Clothing    │ 22.2M  │                   │ Polo Tee │ Clothing    │ 1.75M  │ 22.2M     │
│ Electronics │ 120.8M │                   │ Jacket   │ Clothing    │ 3.0M   │ 22.2M     │
└─────────────┴────────┘                   │ iPhone   │ Electronics │ 18M    │ 120.8M    │
  (rows collapsed)                         └──────────┴─────────────┴────────┴───────────┘
                                              (every row kept)
```

### Syntax

```sql
FUNCTION() OVER (
    PARTITION BY column     -- optional: split rows into groups ("windows")
    ORDER BY column         -- optional: order rows inside each window
)
```
- `OVER ()` with **no** `PARTITION BY` treats the **whole result** as one window.
- Aggregate window functions: `SUM`, `AVG`, `COUNT`, `MIN`, `MAX` ... `OVER (...)`
- Ranking window functions: `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()` (these need `ORDER BY`).

### ROW_NUMBER vs RANK vs DENSE_RANK
Salaries ordered from highest: 150k, 120k, 120k, 90k

| salary | ROW_NUMBER | RANK | DENSE_RANK |
|--------|-----------|------|------------|
| 150000 | 1 | 1 | 1 |
| 120000 | 2 | 2 | 2 |
| 120000 | 3 | 2 | 2 |
| 90000  | 4 | **4** (gap) | **3** (no gap) |

- **ROW_NUMBER**: always different numbers, even for ties: 1, 2, 3, 4.
- **RANK**: ties share a number, then it **skips**: 1, 2, 2, 4.
- **DENSE_RANK**: ties share a number, **no skip**: 1, 2, 2, 3.

### You can't use a window result in WHERE
`WHERE` runs **before** window functions are calculated. To filter on a window column (e.g. "top 2 per category"), calculate it in a subquery or CTE first, then filter in the outer query.

---

## Practice Questions

### Q1. Get the total revenue for each category.

<details>
<summary>Show answer</summary>

```sql
SELECT category_name, SUM(revenue_rs) AS total_revenue
FROM shop_a_product_sales
GROUP BY category_name
ORDER BY category_name;
```

<!-- result -->

**Result** (5 rows):

| category_name | total_revenue |
|---|---|
| Accessories | 46550000.00 |
| Clothing | 22200000.00 |
| Electronics | 120850000.00 |
| Footwear | 33100000.00 |
| Home Appliances | 37500000.00 |

<!-- /result -->

💡 `GROUP BY` gives **one row per group**, so the product rows are gone.

</details>

### Q2. Show the whole sales table **plus** a column with the total revenue of that row's category.

<details>
<summary>Show answer</summary>

```sql
SELECT
    *,
    SUM(revenue_rs) OVER (PARTITION BY category_name) AS total_revenue
FROM shop_a_product_sales;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| product_id | title | category_name | units_sold | revenue_rs | total_revenue |
|---|---|---|---|---|---|
| 21 | Ray-Ban Sunglasses | Accessories | 190 | 3800000.00 | 46550000.00 |
| 46 | TP-Link WiFi Router | Accessories | 180 | 1800000.00 | 46550000.00 |
| 5 | Sony WH-1000XM5 | Accessories | 120 | 3600000.00 | 46550000.00 |
| 6 | Apple Watch Series 10 | Accessories | 175 | 8750000.00 | 46550000.00 |
| 45 | Samsung SSD 1TB | Accessories | 260 | 5200000.00 | 46550000.00 |

_… 45 more rows._

<!-- /result -->

💡 Every product row stays, and the category total repeats on each row of that category.

</details>

### Q3. For each product, show its units sold, its category's total units, and its % share of the category (1 decimal).

<details>
<summary>Show answer</summary>

```sql
SELECT title, units_sold,
    SUM(units_sold) OVER (PARTITION BY category_name) AS category_units,
    ROUND(100.0 * units_sold /
          SUM(units_sold) OVER (PARTITION BY category_name), 1) AS pct_of_category
FROM shop_a_product_sales
ORDER BY units_sold DESC, product_id;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| title | units_sold | category_units | pct_of_category |
|---|---|---|---|
| Boat Airdopes | 500 | 2770 | 18.1 |
| Logitech Wireless Mouse | 400 | 2770 | 14.4 |
| Nike Dri-FIT T-Shirt | 400 | 2280 | 17.5 |
| Polo T-Shirt | 350 | 2280 | 15.4 |
| H&M Casual Shirt | 320 | 2280 | 14.0 |

_… 45 more rows._

<!-- /result -->

</details>

### Q4. Show every product with the **grand total** of units sold (all products together).

<details>
<summary>Show answer</summary>

```sql
SELECT category_name, title, units_sold,
    SUM(units_sold) OVER () AS shown_units
FROM shop_a_product_sales;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| category_name | title | units_sold | shown_units |
|---|---|---|---|
| Electronics | iPhone 17 Pro | 150 | 8945 |
| Electronics | Samsung Galaxy S25 | 200 | 8945 |
| Electronics | MacBook Air M4 | 85 | 8945 |
| Electronics | Dell XPS 15 | 60 | 8945 |
| Accessories | Sony WH-1000XM5 | 120 | 8945 |

_… 45 more rows._

<!-- /result -->

💡 `OVER ()` with no `PARTITION BY` means all rows form one window.

</details>

### Q5. Number the products inside each category by revenue (highest first), using ROW_NUMBER, RANK and DENSE_RANK side by side.

<details>
<summary>Show answer</summary>

```sql
SELECT category_name, title, revenue_rs,
    ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY revenue_rs DESC) AS row_no,
    RANK()       OVER (PARTITION BY category_name ORDER BY revenue_rs DESC) AS rank_no,
    DENSE_RANK() OVER (PARTITION BY category_name ORDER BY revenue_rs DESC) AS dense_no
FROM shop_a_product_sales;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| category_name | title | revenue_rs | row_no | rank_no | dense_no |
|---|---|---|---|---|---|
| Accessories | Apple Watch Series 10 | 8750000.00 | 1 | 1 | 1 |
| Accessories | Apple AirPods Pro | 6000000.00 | 2 | 2 | 2 |
| Accessories | Samsung SSD 1TB | 5200000.00 | 3 | 3 | 3 |
| Accessories | American Tourister Suitcase | 4750000.00 | 4 | 4 | 4 |
| Accessories | Ray-Ban Sunglasses | 3800000.00 | 5 | 5 | 5 |

_… 45 more rows._

<!-- /result -->

💡 No two products in the same category have the same revenue, so all three columns match here. Ties are where they differ. See Q8, where two employees have the same salary.

</details>

### Q6. (Recap) How many employees are in each department?

<details>
<summary>Show answer</summary>

```sql
SELECT department, COUNT(*) AS total_employees
FROM employees
GROUP BY department;
```

<!-- result -->

**Result** (6 rows):

| department | total_employees |
|---|---|
| Engineering | 6 |
| HR | 3 |
| Finance | 3 |
| Sales | 3 |
| Marketing | 3 |
| Operations | 2 |

<!-- /result -->

</details>

### Q7. (Recap) What is the average salary in each department?

<details>
<summary>Show answer</summary>

```sql
SELECT department, AVG(salary) AS average_salary
FROM employees
GROUP BY department;
```

<!-- result -->

**Result** (6 rows):

| department | average_salary |
|---|---|
| Engineering | 108333.333333 |
| HR | 66666.666667 |
| Finance | 88333.333333 |
| Sales | 80000.000000 |
| Marketing | 78333.333333 |
| Operations | 95000.000000 |

<!-- /result -->

</details>

### Q8. Rank employees by salary (highest first) **within each department** using all three ranking functions.

<details>
<summary>Show answer</summary>

```sql
SELECT
    name,
    department,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS row_num,
    RANK()       OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_dense_rank
FROM employees;
```

<!-- result -->

**Result** (20 rows, first 5 shown):

| name | department | salary | row_num | dept_rank | dept_dense_rank |
|---|---|---|---|---|---|
| Rohan Malhotra | Engineering | 150000.00 | 1 | 1 | 1 |
| Rahul Gupta | Engineering | 120000.00 | 2 | 2 | 2 |
| Sahil Khanna | Engineering | 120000.00 | 3 | 2 | 2 |
| Vikram Shah | Engineering | 90000.00 | 4 | 4 | 3 |
| Aarav Sharma | Engineering | 85000.00 | 5 | 5 | 4 |

_… 15 more rows._

<!-- /result -->

💡 **Engineering** has ties: two people on 1,20,000 and two on 85,000. The full result shows all three behaviours clearly:
ROW_NUMBER 1,2,3,4,5,6 · RANK 1,2,2,4,5,5 · DENSE_RANK 1,2,2,3,4,4.

</details>

### Q9. Show each product's revenue rank **inside its category** and its rank **across all products**.

<details>
<summary>Show answer</summary>

```sql
SELECT
    category_name,
    title,
    revenue_rs,
    RANK() OVER (PARTITION BY category_name ORDER BY revenue_rs DESC) AS rank_in_category,
    RANK() OVER (ORDER BY revenue_rs DESC)                            AS rank_in_result
FROM shop_a_product_sales
ORDER BY category_name, rank_in_category;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| category_name | title | revenue_rs | rank_in_category | rank_in_result |
|---|---|---|---|---|
| Accessories | Apple Watch Series 10 | 8750000.00 | 1 | 6 |
| Accessories | Apple AirPods Pro | 6000000.00 | 2 | 15 |
| Accessories | Samsung SSD 1TB | 5200000.00 | 3 | 18 |
| Accessories | American Tourister Suitcase | 4750000.00 | 4 | 20 |
| Accessories | Ray-Ban Sunglasses | 3800000.00 | 5 | 30 |

_… 45 more rows._

<!-- /result -->

</details>

### Q10. Get the **top 2 best-selling products (by units) in each category**.

<details>
<summary>Show answer</summary>

```sql
SELECT
    category_name,
    title,
    units_sold,
    rn
FROM (
    SELECT category_name, title, units_sold,
           ROW_NUMBER() OVER (PARTITION BY category_name
                              ORDER BY units_sold DESC, product_id) AS rn
    FROM shop_a_product_sales) AS ranked
WHERE rn <= 2
ORDER BY category_name, rn;
```

<!-- result -->

**Result** (10 rows):

| category_name | title | units_sold | rn |
|---|---|---|---|
| Accessories | Boat Airdopes | 500 | 1 |
| Accessories | Logitech Wireless Mouse | 400 | 2 |
| Clothing | Nike Dri-FIT T-Shirt | 400 | 1 |
| Clothing | Polo T-Shirt | 350 | 2 |
| Electronics | Samsung Galaxy S25 | 200 | 1 |
| Electronics | OnePlus 13 | 180 | 2 |
| Footwear | Nike Air Max | 250 | 1 |
| Footwear | Skechers Go Walk | 190 | 2 |
| Home Appliances | Prestige Pressure Cooker | 250 | 1 |
| Home Appliances | Havells Ceiling Fan | 200 | 2 |

<!-- /result -->

💡 Calculate the row number in a subquery first, **then** filter `rn <= 2` outside. This is the classic "top N per group" pattern.

</details>

### Q11. Same as Q10, but using RANK.

<details>
<summary>Show answer</summary>

```sql
SELECT
    category_name,
    title,
    units_sold,
    rn_rank
FROM (
    SELECT category_name, title, units_sold,
           RANK() OVER (PARTITION BY category_name
                        ORDER BY units_sold DESC, product_id) AS rn_rank
    FROM shop_a_product_sales) AS ranked
WHERE rn_rank <= 2
ORDER BY category_name, rn_rank;
```

<!-- result -->

**Result** (10 rows):

| category_name | title | units_sold | rn_rank |
|---|---|---|---|
| Accessories | Boat Airdopes | 500 | 1 |
| Accessories | Logitech Wireless Mouse | 400 | 2 |
| Clothing | Nike Dri-FIT T-Shirt | 400 | 1 |
| Clothing | Polo T-Shirt | 350 | 2 |
| Electronics | Samsung Galaxy S25 | 200 | 1 |
| Electronics | OnePlus 13 | 180 | 2 |
| Footwear | Nike Air Max | 250 | 1 |
| Footwear | Skechers Go Walk | 190 | 2 |
| Home Appliances | Prestige Pressure Cooker | 250 | 1 |
| Home Appliances | Havells Ceiling Fan | 200 | 2 |

<!-- /result -->

💡 It's the same as Q10 here because `product_id` in the `ORDER BY` breaks every tie, so no two rows ever share a rank. Remove `product_id` and RANK could return **more than 2** rows for a category when there's a tie.

</details>

### Q12. (Trick question) This query is meant to count how many products are in the "top 3" by each method. Why are all three numbers the same?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(rn <= 3) AS by_row_number,
       COUNT(rk <= 3) AS by_rank,
       COUNT(dr <= 3) AS by_dense_rank
FROM (SELECT
          ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY units_sold DESC, product_id) AS rn,
          RANK()       OVER (PARTITION BY category_name ORDER BY units_sold DESC) AS rk,
          DENSE_RANK() OVER (PARTITION BY category_name ORDER BY units_sold DESC) AS dr
      FROM shop_a_product_sales) AS ranked;
```

<!-- result -->

**Result** (1 row):

| by_row_number | by_rank | by_dense_rank |
|---|---|---|
| 50 | 50 | 50 |

<!-- /result -->

💡 `rn <= 3` gives `1` (true) or `0` (false). Both are **non-NULL**, so `COUNT` counts **every row** (all 50). To count only the true ones, use **`SUM`**:

```sql
SELECT SUM(rn <= 3) AS by_row_number,
       SUM(rk <= 3) AS by_rank,
       SUM(dr <= 3) AS by_dense_rank
FROM (SELECT
          ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY units_sold DESC, product_id) AS rn,
          RANK()       OVER (PARTITION BY category_name ORDER BY units_sold DESC) AS rk,
          DENSE_RANK() OVER (PARTITION BY category_name ORDER BY units_sold DESC) AS dr
      FROM shop_a_product_sales) AS ranked;
```

<!-- result -->

**Result** (1 row):

| by_row_number | by_rank | by_dense_rank |
|---|---|---|
| 15 | 15 | 15 |

<!-- /result -->

💡 Now each count is 15 (3 per category × 5 categories). All three agree only because no category has a tie inside its top 3. With a tie, RANK and DENSE_RANK would let extra rows in, while ROW_NUMBER always gives exactly 3.

</details>

### Q13. (Spot the bug) This query labels its column `pct_of_category`. Is it really the % of the category?

<details>
<summary>Show answer</summary>

```sql
SELECT category_name, title, units_sold,
    SUM(units_sold) OVER () AS category_units,
    ROUND(100.0 * units_sold / SUM(units_sold) OVER (), 1) AS pct_of_category
FROM shop_a_product_sales;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| category_name | title | units_sold | category_units | pct_of_category |
|---|---|---|---|---|
| Electronics | iPhone 17 Pro | 150 | 8945 | 1.7 |
| Electronics | Samsung Galaxy S25 | 200 | 8945 | 2.2 |
| Electronics | MacBook Air M4 | 85 | 8945 | 1.0 |
| Electronics | Dell XPS 15 | 60 | 8945 | 0.7 |
| Accessories | Sony WH-1000XM5 | 120 | 8945 | 1.3 |

_… 45 more rows._

<!-- /result -->

💡 **No.** `OVER ()` has no `PARTITION BY`, so the whole table is one window. `category_units` is actually the **grand total**, and the % is a share of *all* products.

</details>

### Q14. Fix the query from Q13.

<details>
<summary>Show answer</summary>

```sql
SELECT category_name, title, units_sold,
    SUM(units_sold) OVER (PARTITION BY category_name) AS category_units,
    ROUND(100.0 * units_sold / SUM(units_sold)
          OVER (PARTITION BY category_name), 1) AS pct_of_category
FROM shop_a_product_sales;
```

<!-- result -->

**Result** (50 rows, first 5 shown):

| category_name | title | units_sold | category_units | pct_of_category |
|---|---|---|---|---|
| Accessories | Ray-Ban Sunglasses | 190 | 2770 | 6.9 |
| Accessories | TP-Link WiFi Router | 180 | 2770 | 6.5 |
| Accessories | Sony WH-1000XM5 | 120 | 2770 | 4.3 |
| Accessories | Apple Watch Series 10 | 175 | 2770 | 6.3 |
| Accessories | Samsung SSD 1TB | 260 | 2770 | 9.4 |

_… 45 more rows._

<!-- /result -->

</details>

### Q15. Show the products that sold more units than **their category's average**.

<details>
<summary>Show answer</summary>

```sql
SELECT title, category_name, units_sold, category_avg
FROM (
    SELECT title, category_name, units_sold,
           AVG(units_sold) OVER (PARTITION BY category_name) AS category_avg
    FROM shop_a_product_sales) AS t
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

💡 This is the **fix** for error 3593 below. It calculates the window first, then filters outside. File 10 shows the same thing written with a CTE.

</details>

---

## Common Mistakes (errors seen in class)

### Error 1055: trying to keep all rows with GROUP BY

```sql
SELECT *, SUM(revenue_rs) AS total_revenue
FROM shop_a_product_sales
GROUP BY category_name
ORDER BY category_name;
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 1055 (42000): Expression #1 of SELECT list is not in GROUP BY clause and contains nonaggregated column 'sql_practice.shop_a_product_sales.product_id' which is not functionally dependent on columns in GROUP BY clause; this is incompatible with sql_mode=only_full_group_by
```

<!-- /result -->

**Fix:** use a window function: `SUM(revenue_rs) OVER (PARTITION BY category_name)` (Q2).

### Error 3593: window function inside WHERE

```sql
SELECT title, units_sold
FROM shop_a_product_sales
WHERE units_sold > AVG(units_sold) OVER (PARTITION BY category_name);
```

<!-- result:error -->

**Result:** ❌

```text
ERROR 3593 (HY000): You cannot use the window function 'avg' in this context.'
```

<!-- /result -->

**Fix:** `WHERE` runs before the window is calculated. Calculate it in a subquery or CTE, then filter (Q15).

### Other traps
| Trap | Fix |
|------|-----|
| `OVER ()` when you meant per group | add `PARTITION BY` (Q13 → Q14) |
| `COUNT(condition)` to count matches | use `SUM(condition)` (Q12) |
| RANK "top 2" returns 3 rows | that's a tie. Use ROW_NUMBER for exactly N rows |
| Ranking with no `ORDER BY` inside `OVER` | the ranking is meaningless. Always say what to rank by |

---

## Try It Yourself (extra questions, not from class)

1. Find the **highest-paid employee in each department** (hint: ROW_NUMBER + filter `= 1`).
2. Show each employee's salary and the **difference from their department's average**.
3. Rank all 50 products by revenue (overall). Which product is #10?
4. For each city in `employees`, show each person's salary as a % of that city's total salary.
5. Show the **2nd highest salary** in each department using DENSE_RANK.

---

⬅️ [08 · Subqueries](08-subqueries.md) | [Index](README.md) | [10 · CTE, Views & Indexes](10-cte-views-indexes.md) ➡️
