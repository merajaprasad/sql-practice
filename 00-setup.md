# 00 · Setup: Get the Practice Database Ready

<!-- db: sql_practice -->

Every practice file uses the same database, **`sql_practice`**. One script creates it, with all tables and data.

---

## Step 1: Install MySQL
- **MySQL Server 8.0 or newer**: https://dev.mysql.com/downloads/
- A client to run queries: **MySQL Workbench** (easiest), the `mysql` terminal client, or any SQL editor (DBeaver, VS Code + SQL extension ...).

## Step 2: Run `setup.sql`

**Option A: MySQL Workbench**
1. Connect to your local server.
2. `File → Open SQL Script…` → choose [`setup.sql`](setup.sql).
3. Click the ⚡ (Execute All) button.

**Option B: Terminal**
```bash
mysql -u root -p < setup.sql
```
(If your root user has no password, drop the `-p`.)

At the end, you should see a row count for each table:

| table_name | total_rows |
|------------|-----------|
| orders | 94 |
| students | 4 |
| fest_coupons | 30 |
| seller_a_products | 8 |
| seller_a_buyers | 5 |
| seller_a_orders | 19 |
| seller_a_parcels | 6 |
| org_employees | 15 |
| shop_a_product_sales | 50 |
| employees | 20 |

## Step 3: Select the database before practising
```sql
USE sql_practice;
```

> 🔁 **Messed something up?** Just run `setup.sql` again. It drops and recreates `sql_practice` from scratch, and doesn't touch any of your other databases.

---

## The Tables

### `orders`: electronics orders (files 01, 03, 04, 05)

| Column | Type | Notes |
|--------|------|-------|
| `order_id` | INT | primary key |
| `product` | VARCHAR(30) | e.g. 'MacBook Pro', 'Sony WH-1000XM6' |
| `amount` | INT | in ₹ |
| `delivery_date` | DATE | |
| `payment_status` | VARCHAR(20) | PAID / PENDING / FAILED / REFUNDED |
| `order_date` | DATE | = delivery_date − 3 days. **Order 42 is NULL** |

```sql
SELECT * FROM orders LIMIT 5;
```

<!-- result -->

**Result** (5 rows):

| order_id | product | amount | delivery_date | payment_status | order_date |
|---|---|---|---|---|---|
| 1 | iphone 18 pro | 200000 | 2026-10-30 | PAID | 2026-10-27 |
| 2 | Samsung Galaxy S26 Ultra | 155200 | 2026-12-13 | PENDING | 2026-10-27 |
| 3 | iPhone 17 Pro | 140100 | 2026-08-05 | PAID | 2026-08-02 |
| 4 | iphone 18 | 109800 | 2026-09-16 | PAID | 2026-09-13 |
| 5 | iPhone 17 Pro | 145500 | 2026-11-29 | PENDING | 2026-11-26 |

<!-- /result -->

### `students` (files 01, 04)

| Column | Type | Notes |
|--------|------|-------|
| `student_id` | INT | primary key, AUTO_INCREMENT |
| `first_name`, `last_name`, `email` | VARCHAR | all required |

### `fest_coupons`: college-fest food/game coupons (file 05)

| Column | Type | Notes |
|--------|------|-------|
| `coupon_id` | INT | primary key |
| `student_name` | VARCHAR(50) | |
| `stall_name` | VARCHAR(50) | Food Court / Game Zone / Art Corner / Music Cafe. **2 rows are NULL** |
| `amount_rs` | DECIMAL(10,2) | |

```sql
SELECT * FROM fest_coupons LIMIT 5;
```

<!-- result -->

**Result** (5 rows):

| coupon_id | student_name | stall_name | amount_rs |
|---|---|---|---|
| 1 | Aarav | Food Court | 50.00 |
| 2 | Priya | Game Zone | 100.00 |
| 3 | Rahul | Food Court | 80.00 |
| 4 | Sneha | Art Corner | 40.00 |
| 5 | Karan | Game Zone | 150.00 |

<!-- /result -->

### The `seller_a_*` tables: a small online clothing shop (files 05–08, 10)

```
seller_a_buyers (buyer_id) ◄──── seller_a_orders ────► seller_a_products (product_id)
                                       ▲
                                       │ order_id
                                 seller_a_parcels
```

**`seller_a_products`**: `product_id` (PK), `product_code`, `title`, `category`, `price_rupees`

```sql
SELECT * FROM seller_a_products;
```

<!-- result -->

**Result** (8 rows):

| product_id | product_code | title | category | price_rupees |
|---|---|---|---|---|
| 1 | SHO-101 | Running Shoes | shoes | 1199 |
| 2 | DUP-102 | Green Dupatta | dupatta | 299 |
| 3 | JNS-103 | Black Jeans | jeans | 1299 |
| 4 | JNS-104 | Grey Jeans | jeans | 999 |
| 5 | KRT-105 | Anarkali Kurta | kurta | 1799 |
| 6 | BAG-106 | Laptop Bag | bag | 899 |
| 7 | SHO-107 | White Sneakers | shoes | 1499 |
| 8 | SHO-111 | Laptop | Electronic | 100000 |

<!-- /result -->

**`seller_a_buyers`**: `buyer_id` (PK), `buyer_name`, `city`

```sql
SELECT * FROM seller_a_buyers;
```

<!-- result -->

**Result** (5 rows):

| buyer_id | buyer_name | city |
|---|---|---|
| 1 | Rahul | Delhi |
| 2 | Priya | Mumbai |
| 3 | Amit | Bangalore |
| 4 | Neha | Pune |
| 5 | Karan | Hyderabad |

<!-- /result -->

**`seller_a_orders`**: `order_id` (PK), `buyer_id`, `product_id`, `quantity`, `order_date`, `discount_rs`, `delivery_days`

```sql
SELECT * FROM seller_a_orders;
```

<!-- result -->

**Result** (19 rows, first 5 shown):

| order_id | buyer_id | product_id | quantity | order_date | discount_rs | delivery_days |
|---|---|---|---|---|---|---|
| 1001 | 1 | 1 | 1 | 2026-12-01 | 100 | 3 |
| 1002 | 2 | 2 | 2 | 2026-12-02 | NULL | 2 |
| 1003 | 3 | 3 | 1 | 2026-12-03 | 150 | 0 |
| 1004 | 4 | 4 | 1 | 2026-12-04 | NULL | 4 |
| 1005 | 1 | 5 | 2 | 2026-12-05 | 200 | 5 |

_… 14 more rows._

<!-- /result -->

**`seller_a_parcels`**: `parcel_id` (PK), `order_id`, `courier`. One order can be shipped in several parcels.

**Data quirks, put there on purpose so joins and NULLs have something to show:**
- Orders **1007** and **1011** refer to products **99** and **100**, which don't exist.
- Order **1006** has `buyer_id = NULL` (a guest checkout).
- Products **7** and **8** were never ordered. Buyer **5** never ordered.
- `discount_rs` **NULL** = no coupon used.
- `delivery_days` **0** = not recorded, **NULL** = not delivered.
- Orders **1005** and **1008** were shipped in **2 parcels** each.

### `org_employees`: company hierarchy (file 06, self join)

| Column | Notes |
|--------|-------|
| `employee_id` | primary key |
| `employee_name`, `department`, `designation`, `salary`, `joining_date` | |
| `manager_id` | points to another `employee_id`. NULL for the CEO |

### `shop_a_product_sales`: product sales summary (file 09)

`product_id` (PK), `title`, `category_name` (Electronics / Accessories / Footwear / Clothing / Home Appliances), `units_sold`, `revenue_rs`

### `employees` (files 09, 10)

`employee_id` (PK, AUTO_INCREMENT), `name`, `email` (UNIQUE), `department`, `designation`, `salary`, `joining_date`, `city`, `manager_id`

---

## Notes on the data
This data comes from the class notes. A few things were **added or renamed** so that every query in these files runs:
- `seller_a_orders.discount_rs` and `seller_a_orders.delivery_days`, plus the Feb/March 2026 orders (1012–1019). These were used in class queries, but the class files never created them.
- `seller_a_parcels`: the same reason.
- The self-join table was also called `employees` in class. It's renamed **`org_employees`** here, so it doesn't clash with the second `employees` table used for window functions and indexes.

---

[Index](README.md) | [01 · Database Basics](01-database-basics.md) ➡️
