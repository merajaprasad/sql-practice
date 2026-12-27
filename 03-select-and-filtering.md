# 03 · SELECT & Filtering

<!-- db: sql_practice -->

> **Tables used:** `orders`
> **Before you start:** run [`setup.sql`](setup.sql) once, then `USE sql_practice;`

---

## Theory

### The shape of a SELECT query

```sql
SELECT column1, column2      -- which columns (or * for all)
FROM table_name              -- which table
WHERE condition              -- which rows (filter)
ORDER BY column ASC|DESC     -- sort
LIMIT n;                     -- how many rows to return
```

### Comparison & logical operators

| Operator | Meaning | Example |
|----------|---------|---------|
| `=` | equal | `payment_status = 'PAID'` |
| `!=` or `<>` | not equal | `product != 'Apple Watch'` |
| `>` `<` `>=` `<=` | greater / less | `amount > 100000` |
| `AND` | both conditions true | `a > 1 AND b < 5` |
| `OR` | at least one true | `a = 1 OR b = 2` |
| `IN (...)` | matches any value in a list | `order_id IN (10, 20, 30)` |
| `BETWEEN a AND b` | in a range, **both ends included** | `amount BETWEEN 1000 AND 2000` |
| `LIKE` | pattern match on text | `product LIKE '%book%'` |
| `IS NULL` / `IS NOT NULL` | check for an empty value | `order_date IS NULL` |

⚠️ `AND` runs before `OR`. Use **parentheses** when you mix them:
`WHERE product = 'iphone 18' OR (amount >= 250000 AND amount <= 280000)`

### LIKE wildcards

| Wildcard | Meaning | Pattern | Matches |
|----------|---------|---------|---------|
| `%` | any number of characters (even zero) | `'%book%'` | Mac**book** Pro |
| `_` | exactly **one** character | `'%XM_'` | Sony WH-1000**XM6** |

Real-life example: searching hotels on a travel site for "marriot" should find *JW Marriot*, *Courtyard by Marriot*, *Marriot XYZ* ...
```sql
SELECT * FROM hotels WHERE name LIKE '%marriot%';
```

### ORDER BY & LIMIT
- `ORDER BY col` sorts **ascending** (smallest first) by default. Add `DESC` for largest first.
- `ORDER BY col1, col2` sorts by `col1` first. When two rows tie on `col1`, it sorts them by `col2`.
- `LIMIT n` keeps only the first *n* rows, so it's useful for "top 5" questions.

### NULL
`NULL` means "no value / unknown". It is **not** zero and **not** an empty string.
You can't compare it with `=`. You must use `IS NULL` or `IS NOT NULL`.

---

## Practice Questions

### Q1. Get all orders for the product `'MacBook Pro'`.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product = 'MacBook Pro';
```

<!-- result -->

**Result** (9 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 21 | MacBook Pro | 263800 | 2026-01-29 | PAID | 2026-01-26 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 28 | MacBook Pro | 287200 | 2026-03-12 | PAID | 2026-03-09 |
| 49 | MacBook Pro | 217300 | 2026-01-11 | PAID | 2026-01-08 |
| 50 | MacBook Pro | 256600 | 2026-01-04 | PAID | 2026-01-01 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |
| 94 | Macbook pro | 170000 | 2026-11-13 | FAILED | 2026-11-10 |

<!-- /result -->

</details>

### Q2. Get the order with id 10.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE order_id = 10;
```

<!-- result -->

**Result** (1 row):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 10 | PlayStation 6 | 61900 | 2026-05-16 | PENDING | 2026-05-13 |

<!-- /result -->

</details>

### Q3. Get all orders whose payment is `'PENDING'`.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE payment_status = 'PENDING';
```

<!-- result -->

**Result** (17 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING | 2026-10-27 |
| 5 | iPhone 17 Pro | 145500 | 2026-11-29 | PENDING | 2026-11-26 |
| 7 | PlayStation 6 | 55300 | 2026-03-23 | PENDING | 2026-03-20 |
| 10 | PlayStation 6 | 61900 | 2026-05-16 | PENDING | 2026-05-13 |
| 12 | Sony WH-1000XM6 | 27900 | 2026-05-31 | PENDING | 2026-05-28 |

_… 12 more rows._

<!-- /result -->

</details>

### Q4. How many orders are there in total?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*)
FROM orders;
```

<!-- result -->

**Result** (1 row):

| COUNT(*) |
|---|
| 94 |

<!-- /result -->

</details>

### Q5. Show all orders sorted from the most expensive to the cheapest.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
ORDER BY amount DESC;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 28 | MacBook Pro | 287200 | 2026-03-12 | PAID | 2026-03-09 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |

_… 89 more rows._

<!-- /result -->

</details>

### Q6. Get the top 5 costliest orders.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
ORDER BY amount DESC
LIMIT 5;
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 28 | MacBook Pro | 287200 | 2026-03-12 | PAID | 2026-03-09 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |

<!-- /result -->

</details>

### Q7. Get the top 5 cheapest orders.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
ORDER BY amount
LIMIT 5;
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 87 | Kindle Paperwhite | 14200 | 2026-03-01 | FAILED | 2026-02-26 |
| 83 | Kindle Paperwhite | 14700 | 2026-05-26 | PAID | 2026-05-23 |
| 51 | Samsung Galaxy Buds | 15600 | 2026-02-04 | FAILED | 2026-02-01 |
| 58 | Samsung Galaxy Buds | 15800 | 2026-07-26 | PENDING | 2026-07-23 |
| 46 | Kindle Paperwhite | 16100 | 2026-12-20 | PAID | 2026-12-17 |

<!-- /result -->

💡 `ORDER BY amount` with no `DESC` sorts ascending (cheapest first).

</details>

### Q8. Get the top 5 `'MacBook Pro'` orders that cost more than 2,50,000, most expensive first.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product = 'MacBook Pro' AND amount > 250000
ORDER BY amount DESC
LIMIT 5;
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 28 | MacBook Pro | 287200 | 2026-03-12 | PAID | 2026-03-09 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |

<!-- /result -->

</details>

### Q9. Get the orders that are either a `'MacBook Pro'` **or** cost more than 1,00,000.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product = 'MacBook Pro' OR amount > 100000;
```

<!-- result -->

**Result** (58 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | 2026-10-27 |
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING | 2026-10-27 |
| 3 | iPhone 17 Pro | 140100 | 2026-08-05 | PAID | 2026-08-02 |
| 4 | iphone 18 | 109800 | 2026-09-16 | PAID | 2026-09-13 |
| 5 | iPhone 17 Pro | 145500 | 2026-11-29 | PENDING | 2026-11-26 |

_… 53 more rows._

<!-- /result -->

</details>

### Q10. Search for `'macbook pro'` in lower case. Does it still match `'MacBook Pro'`?

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product = 'macbook pro';
```

<!-- result -->

**Result** (9 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 21 | MacBook Pro | 263800 | 2026-01-29 | PAID | 2026-01-26 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 28 | MacBook Pro | 287200 | 2026-03-12 | PAID | 2026-03-09 |
| 49 | MacBook Pro | 217300 | 2026-01-11 | PAID | 2026-01-08 |
| 50 | MacBook Pro | 256600 | 2026-01-04 | PAID | 2026-01-01 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |
| 94 | Macbook pro | 170000 | 2026-11-13 | FAILED | 2026-11-10 |

<!-- /result -->

💡 **Yes.** By default, string comparison in MySQL is **case-insensitive** (this depends on the column's collation and can be changed).

</details>

### Q11. Get the orders that are `'iphone 18'` **or** cost between 2,50,000 and 2,80,000 (use `>=` and `<=`).

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product = 'iphone 18' OR (amount >= 250000 AND amount <= 280000);
```

<!-- result -->

**Result** (10 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 4 | iphone 18 | 109800 | 2026-09-16 | PAID | 2026-09-13 |
| 21 | MacBook Pro | 263800 | 2026-01-29 | PAID | 2026-01-26 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 29 | iphone 18 | 129200 | 2026-02-26 | PAID | 2026-02-23 |
| 33 | iphone 18 | 126500 | 2026-10-02 | PENDING | 2026-09-29 |
| 50 | MacBook Pro | 256600 | 2026-01-04 | PAID | 2026-01-01 |
| 56 | iphone 18 | 125700 | 2026-07-01 | PAID | 2026-06-28 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 74 | iphone 18 | 126300 | 2026-05-01 | PAID | 2026-04-28 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |

<!-- /result -->

💡 The parentheses keep the two amount conditions together.

</details>

### Q12. Get all orders where the product name contains `book`.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product LIKE '%book%';
```

<!-- result -->

**Result** (9 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 21 | MacBook Pro | 263800 | 2026-01-29 | PAID | 2026-01-26 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 28 | MacBook Pro | 287200 | 2026-03-12 | PAID | 2026-03-09 |
| 49 | MacBook Pro | 217300 | 2026-01-11 | PAID | 2026-01-08 |
| 50 | MacBook Pro | 256600 | 2026-01-04 | PAID | 2026-01-01 |
| 65 | MacBook Pro | 277300 | 2026-01-31 | PAID | 2026-01-28 |
| 89 | MacBook Pro | 266300 | 2026-04-15 | PENDING | 2026-04-12 |
| 94 | Macbook pro | 170000 | 2026-11-13 | FAILED | 2026-11-10 |

<!-- /result -->

💡 `%book%` means any characters, then `book`, then any characters.

</details>

### Q13. Get all orders where the product name contains `camera`.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product LIKE '%camera%';
```

<!-- result -->

_Empty result: 0 rows._

<!-- /result -->

💡 Empty! The camera is stored as `'Canon EOS R6'`, and the word "camera" isn't in that name. `LIKE` only matches the text that's actually stored.

</details>

### Q14. Get products that have `XM` followed by **exactly one** character at the end (anything can come before `XM`).

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product LIKE '%XM_';
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 6 | Sony WH-1000XM6 | 29300 | 2026-10-29 | PAID | 2026-10-26 |
| 12 | Sony WH-1000XM6 | 27900 | 2026-05-31 | PENDING | 2026-05-28 |
| 16 | Sony WH-1000XM6 | 29800 | 2026-11-22 | PENDING | 2026-11-19 |
| 20 | Sony WH-1000XM6 | 29700 | 2026-11-24 | PENDING | 2026-11-21 |
| 31 | Sony WH-1000XM6 | 30800 | 2026-08-28 | PAID | 2026-08-25 |

<!-- /result -->

💡 `'Sony WH-1000XM6'` matches because there is exactly 1 character (`6`) after `XM`. `'Sony WH-1000XM6345'` would **not** match.

</details>

### Q15. Get products whose name **ends** with `XM`.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product LIKE '%XM';
```

<!-- result -->

_Empty result: 0 rows._

<!-- /result -->

💡 No product name ends exactly with `XM`.

</details>

### Q16. Get products with exactly **one** character before `XM` and anything after it.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE product LIKE '_XM%';
```

<!-- result -->

_Empty result: 0 rows._

<!-- /result -->

💡 It would match something like `'AXM-200'`. Nothing in our table fits.

</details>

### Q17. Get orders with amount from 1,80,000 to 2,00,000 (use `>=` and `<=`).

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE amount >= 180000 AND amount <= 200000;
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | 2026-10-27 |
| 14 | Canon EOS R6 | 182800 | 2026-12-05 | PAID | 2026-12-02 |
| 43 | Dell XPS 15 | 197000 | 2026-09-30 | PENDING | 2026-09-27 |
| 57 | Dell XPS 15 | 199600 | 2026-01-28 | PAID | 2026-01-25 |
| 78 | Canon EOS R6 | 198200 | 2026-05-16 | PAID | 2026-05-13 |

<!-- /result -->

</details>

### Q18. Same question as Q17, but use `BETWEEN`.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE amount BETWEEN 180000 AND 200000;
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | 2026-10-27 |
| 14 | Canon EOS R6 | 182800 | 2026-12-05 | PAID | 2026-12-02 |
| 43 | Dell XPS 15 | 197000 | 2026-09-30 | PENDING | 2026-09-27 |
| 57 | Dell XPS 15 | 199600 | 2026-01-28 | PAID | 2026-01-25 |
| 78 | Canon EOS R6 | 198200 | 2026-05-16 | PAID | 2026-05-13 |

<!-- /result -->

💡 `BETWEEN` includes both ends, so it gives the same result as Q17.

</details>

### Q19. Get all orders delivered in October 2026.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE delivery_date >= '2026-10-01' AND delivery_date <= '2026-10-31';
```

<!-- result -->

**Result** (13 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | 2026-10-27 |
| 6 | Sony WH-1000XM6 | 29300 | 2026-10-29 | PAID | 2026-10-26 |
| 23 | MacBook Pro | 280900 | 2026-10-18 | PENDING | 2026-10-15 |
| 26 | MacBook Pro | 268300 | 2026-10-03 | PAID | 2026-09-30 |
| 27 | OnePlus 15 | 73300 | 2026-10-26 | PAID | 2026-10-23 |

_… 8 more rows._

<!-- /result -->

</details>

### Q20. How many orders were delivered in October 2026? (Use `BETWEEN`.)

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*)
FROM orders
WHERE delivery_date BETWEEN '2026-10-01' AND '2026-10-31';
```

<!-- result -->

**Result** (1 row):

| COUNT(*) |
|---|
| 13 |

<!-- /result -->

</details>

### Q21. How many orders were delivered in November 2026?

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*)
FROM orders
WHERE delivery_date BETWEEN '2026-11-01' AND '2026-11-30';
```

<!-- result -->

**Result** (1 row):

| COUNT(*) |
|---|
| 5 |

<!-- /result -->

💡 Keywords are case-insensitive, so the class version `betwEEN` works too.

</details>

### Q22. Sort orders by product name. When two orders have the same product, sort them by amount.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
ORDER BY product, amount;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 71 | Apple Watch | 39000 | 2026-10-27 | PAID | 2026-10-24 |
| 9 | Apple Watch | 39600 | 2026-07-14 | PAID | 2026-07-11 |
| 24 | Apple Watch | 41100 | 2026-09-13 | PAID | 2026-09-10 |
| 8 | Apple Watch | 42000 | 2026-04-21 | FAILED | 2026-04-18 |
| 14 | Canon EOS R6 | 182800 | 2026-12-05 | PAID | 2026-12-02 |

_… 89 more rows._

<!-- /result -->

</details>

### Q23. Show the most recently delivered orders first.

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
ORDER BY delivery_date DESC;
```

<!-- result -->

**Result** (94 rows, first 5 shown):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 46 | Kindle Paperwhite | 16100 | 2026-12-20 | PAID | 2026-12-17 |
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING | 2026-10-27 |
| 47 | iPad Pro | 106600 | 2026-12-10 | PAID | 2026-12-07 |
| 86 | iPhone 17 Pro | 150300 | 2026-12-06 | PAID | 2026-12-03 |
| 14 | Canon EOS R6 | 182800 | 2026-12-05 | PAID | 2026-12-02 |

_… 89 more rows._

<!-- /result -->

</details>

### Q24. Get orders 10, 20, 30, 40 and 50 using `OR`.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, amount, product
FROM orders
WHERE order_id = 10 OR order_id = 20 OR order_id = 30 OR order_id = 40 OR order_id = 50;
```

<!-- result -->

**Result** (5 rows):

| order_id | amount | product |
|---|---|---|
| 10 | 61900 | PlayStation 6 |
| 20 | 29700 | Sony WH-1000XM6 |
| 30 | 157700 | Samsung Galaxy S26 Ultra |
| 40 | 154000 | Dell XPS 15 |
| 50 | 256600 | MacBook Pro |

<!-- /result -->

</details>

### Q25. Same as Q24, but shorter: use `IN`.

<details>
<summary>Show answer</summary>

```sql
SELECT order_id, amount, product
FROM orders
WHERE order_id IN (10, 20, 30, 40, 50);
```

<!-- result -->

**Result** (5 rows):

| order_id | amount | product |
|---|---|---|
| 10 | 61900 | PlayStation 6 |
| 20 | 29700 | Sony WH-1000XM6 |
| 30 | 157700 | Samsung Galaxy S26 Ultra |
| 40 | 154000 | Dell XPS 15 |
| 50 | 256600 | MacBook Pro |

<!-- /result -->

💡 `IN (...)` is a short way to write many `OR`s on the same column.

</details>

### Q26. Get the orders whose `order_date` is missing (NULL).

<details>
<summary>Show answer</summary>

```sql
SELECT *
FROM orders
WHERE order_date IS NULL;
```

<!-- result -->

**Result** (1 row):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 42 | Kindle Paperwhite | 16300 | 2026-02-10 | PAID | NULL |

<!-- /result -->

</details>

### Q27. Count the orders that **do** have an `order_date`.

<details>
<summary>Show answer</summary>

```sql
SELECT COUNT(*)
FROM orders
WHERE order_date IS NOT NULL;
```

<!-- result -->

**Result** (1 row):

| COUNT(*) |
|---|
| 93 |

<!-- /result -->

</details>

---

## Common Mistakes

| Mistake | Why it's wrong | Correct |
|---------|----------------|---------|
| `WHERE order_date = NULL` | Nothing is ever `= NULL`, so you get 0 rows | `WHERE order_date IS NULL` |
| `WHERE a = 1 OR b > 5 AND c < 9` | `AND` runs first, so you may get rows you didn't expect | Add parentheses: `(a = 1 OR b > 5) AND c < 9` |
| `WHERE product = "MacBook Pro"` | Works in MySQL, but standard SQL uses double quotes for column names | Use single quotes for text: `'MacBook Pro'` |
| "Top 5" but wrong `LIMIT` | `LIMIT 10` returns 10 rows | Match the number to the question |
| `LIKE 'book'` | Without `%`, this is the same as `= 'book'` | `LIKE '%book%'` |

---

## Try It Yourself (extra questions, not from class)

1. Get all `'FAILED'` or `'REFUNDED'` orders using `IN`.
2. Get the 3 most expensive `'PAID'` orders delivered in 2026-H1 (January to June).
3. Get every order whose product name starts with `'Samsung'`.
4. Get orders whose product name has **`Pro`** anywhere in it, sorted by amount (highest first).
5. How many orders cost **less than** 20,000?
6. Get the list of **unique** product names. (Hint: `SELECT DISTINCT product ...`)

---

⬅️ [02 · Create, Insert, Update, Delete](02-create-insert-update-delete.md) | [Index](README.md) | [04 · Functions](04-functions.md) ➡️
