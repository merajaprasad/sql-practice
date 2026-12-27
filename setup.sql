-- =====================================================================
--  SQL PRACTICE - SETUP SCRIPT
--  Creates the database `sql_practice` with every table used in the
--  practice files, already filled with data.
--
--  How to run:
--    MySQL Workbench : File > Open SQL Script > setup.sql > run all (⚡)
--    Terminal        : mysql -u root -p < setup.sql
--
--  Safe to re-run: it drops and recreates the `sql_practice` database.
--  It does NOT touch any other database.
-- =====================================================================

DROP DATABASE IF EXISTS sql_practice;
CREATE DATABASE sql_practice;
USE sql_practice;


-- =====================================================================
-- 1. orders  (used in: 03-select, 04-functions, 05-aggregation)
--    Electronics orders. order_date was added later with ALTER TABLE
--    and filled as delivery_date - 3 days.
-- =====================================================================
CREATE TABLE orders (
    order_id       INT PRIMARY KEY,
    product        VARCHAR(30) NOT NULL,
    amount         INT NOT NULL,
    delivery_date  DATE NOT NULL,
    payment_status VARCHAR(20) NOT NULL
);

INSERT INTO orders
(order_id, product, amount, delivery_date, payment_status)
VALUES
(1, 'iphone 18 pro', 200000, '2026-10-30', 'PAID'),
(2, 'Samsung Galaxy S26 Ultra', 155200, '2026-12-13', 'PENDING'),
(3, 'iPhone 17 Pro', 140100, '2026-08-05', 'PAID'),
(4, 'iphone 18', 109800, '2026-09-16', 'PAID'),
(5, 'iPhone 17 Pro', 145500, '2026-11-29', 'PENDING'),
(6, 'Sony WH-1000XM6', 29300, '2026-10-29', 'PAID'),
(7, 'PlayStation 6', 55300, '2026-03-23', 'PENDING'),
(8, 'Apple Watch', 42000, '2026-04-21', 'FAILED'),
(9, 'Apple Watch', 39600, '2026-07-14', 'PAID'),
(10, 'PlayStation 6', 61900, '2026-05-16', 'PENDING'),
(11, 'Canon EOS R6', 207400, '2026-03-05', 'REFUNDED'),
(12, 'Sony WH-1000XM6', 27900, '2026-05-31', 'PENDING'),
(13, 'OnePlus 15', 83600, '2026-07-05', 'PAID'),
(14, 'Canon EOS R6', 182800, '2026-12-05', 'PAID'),
(15, 'iPad Pro', 126000, '2026-04-30', 'PENDING'),
(16, 'Sony WH-1000XM6', 29800, '2026-11-22', 'PENDING'),
(17, 'Samsung Galaxy S26 Ultra', 139300, '2026-04-18', 'PAID'),
(18, 'Canon EOS R6', 237500, '2026-11-28', 'PAID'),
(19, 'Samsung Galaxy Buds', 16200, '2026-05-06', 'PAID'),
(20, 'Sony WH-1000XM6', 29700, '2026-11-24', 'PENDING'),
(21, 'MacBook Pro', 263800, '2026-01-29', 'PAID'),
(22, 'iphone 18 pro', 218300, '2026-07-25', 'PAID'),
(23, 'MacBook Pro', 280900, '2026-10-18', 'PENDING'),
(24, 'Apple Watch', 41100, '2026-09-13', 'PAID'),
(25, 'Kindle Paperwhite', 16600, '2026-03-15', 'PAID'),
(26, 'MacBook Pro', 268300, '2026-10-03', 'PAID'),
(27, 'OnePlus 15', 73300, '2026-10-26', 'PAID'),
(28, 'MacBook Pro', 287200, '2026-03-12', 'PAID'),
(29, 'iphone 18', 129200, '2026-02-26', 'PAID'),
(30, 'Samsung Galaxy S26 Ultra', 157700, '2026-08-05', 'PAID'),
(31, 'Sony WH-1000XM6', 30800, '2026-08-28', 'PAID'),
(32, 'iPhone 17 Pro', 177300, '2026-01-06', 'PENDING'),
(33, 'iphone 18', 126500, '2026-10-02', 'PENDING'),
(34, 'LG OLED TV', 140700, '2026-02-27', 'PAID'),
(35, 'Samsung Galaxy S26 Ultra', 142900, '2026-05-15', 'REFUNDED'),
(36, 'LG OLED TV', 121900, '2026-02-24', 'PENDING'),
(37, 'iPad Pro', 121200, '2026-09-17', 'PAID'),
(38, 'Samsung Galaxy S26 Ultra', 139500, '2026-03-24', 'PAID'),
(39, 'LG OLED TV', 152100, '2026-01-01', 'PAID'),
(40, 'Dell XPS 15', 154000, '2026-07-05', 'PENDING'),
(41, 'PlayStation 6', 70900, '2026-05-03', 'PAID'),
(42, 'Kindle Paperwhite', 16300, '2026-02-10', 'PAID'),
(43, 'Dell XPS 15', 197000, '2026-09-30', 'PENDING'),
(44, 'Samsung Galaxy S26 Ultra', 151900, '2026-10-09', 'PAID'),
(45, 'iPhone 17 Pro', 177800, '2026-08-05', 'REFUNDED'),
(46, 'Kindle Paperwhite', 16100, '2026-12-20', 'PAID'),
(47, 'iPad Pro', 106600, '2026-12-10', 'PAID'),
(48, 'Dell XPS 15', 201500, '2026-08-20', 'PAID'),
(49, 'MacBook Pro', 217300, '2026-01-11', 'PAID'),
(50, 'MacBook Pro', 256600, '2026-01-04', 'PAID'),
(51, 'Samsung Galaxy Buds', 15600, '2026-02-04', 'FAILED'),
(52, 'PlayStation 6', 61600, '2026-09-21', 'PAID'),
(53, 'Samsung Galaxy Buds', 17900, '2026-10-04', 'PAID'),
(54, 'Kindle Paperwhite', 17800, '2026-10-23', 'PAID'),
(55, 'LG OLED TV', 133900, '2026-07-28', 'PAID'),
(56, 'iphone 18', 125700, '2026-07-01', 'PAID'),
(57, 'Dell XPS 15', 199600, '2026-01-28', 'PAID'),
(58, 'Samsung Galaxy Buds', 15800, '2026-07-26', 'PENDING'),
(59, 'LG OLED TV', 149600, '2026-05-08', 'PAID'),
(60, 'iPhone 17 Pro', 157500, '2026-08-05', 'PAID'),
(61, 'Dell XPS 15', 166400, '2026-02-08', 'PAID'),
(62, 'PlayStation 6', 71900, '2026-02-20', 'PAID'),
(63, 'iPhone 17 Pro', 176100, '2026-02-17', 'FAILED'),
(64, 'PlayStation 6', 59800, '2026-07-28', 'PAID'),
(65, 'MacBook Pro', 277300, '2026-01-31', 'PAID'),
(66, 'iphone 18 pro', 229100, '2026-05-16', 'FAILED'),
(67, 'LG OLED TV', 133100, '2026-08-05', 'PENDING'),
(68, 'Canon EOS R6', 241200, '2026-10-12', 'PAID'),
(69, 'Dell XPS 15', 161300, '2026-06-01', 'PAID'),
(70, 'iphone 18 pro', 204700, '2026-10-05', 'PAID'),
(71, 'Apple Watch', 39000, '2026-10-27', 'PAID'),
(72, 'Kindle Paperwhite', 17600, '2026-03-22', 'PAID'),
(73, 'iPhone 17 Pro', 139800, '2026-04-06', 'PAID'),
(74, 'iphone 18', 126300, '2026-05-01', 'PAID'),
(75, 'Kindle Paperwhite', 16300, '2026-10-24', 'PAID'),
(76, 'OnePlus 15', 65500, '2026-12-03', 'PAID'),
(77, 'iPhone 17 Pro', 151100, '2026-05-14', 'PAID'),
(78, 'Canon EOS R6', 198200, '2026-05-16', 'PAID'),
(79, 'Samsung Galaxy Buds', 18700, '2026-08-23', 'PAID'),
(80, 'LG OLED TV', 152600, '2026-01-05', 'PAID'),
(81, 'OnePlus 15', 86100, '2026-02-07', 'PAID'),
(82, 'iPhone 17 Pro', 148700, '2026-06-28', 'FAILED'),
(83, 'Kindle Paperwhite', 14700, '2026-05-26', 'PAID'),
(84, 'PlayStation 6', 65800, '2026-06-04', 'PAID'),
(85, 'LG OLED TV', 141200, '2026-01-05', 'PAID'),
(86, 'iPhone 17 Pro', 150300, '2026-12-06', 'PAID'),
(87, 'Kindle Paperwhite', 14200, '2026-03-01', 'FAILED'),
(88, 'Canon EOS R6', 213300, '2026-05-20', 'PAID'),
(89, 'MacBook Pro', 266300, '2026-04-15', 'PENDING'),
(90, 'PlayStation 6', 60300, '2026-09-08', 'PAID'),
(91, 'Kindle Paperwhite', 17600, '2026-02-17', 'PAID'),
(92, 'PlayStation 6', 60600, '2026-01-02', 'PAID'),
(93, 'Samsung Galaxy S26 Ultra', 150900, '2026-05-15', 'PAID'),
(94, 'Macbook pro', 170000, '2026-11-13', 'FAILED');   -- lower-case on purpose (case-insensitive demo)

-- order_date column added later in class (ALTER TABLE), then filled
ALTER TABLE orders ADD COLUMN order_date DATE;

UPDATE orders SET order_date = DATE_SUB(delivery_date, INTERVAL 3 DAY) WHERE order_id > 0;
UPDATE orders SET order_date = NULL         WHERE order_id = 42;   -- one missing date (NULL demo)
UPDATE orders SET order_date = '2026-10-27' WHERE order_id = 2;


-- =====================================================================
-- 2. students  (used in: 04-functions)
-- =====================================================================
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(30) NOT NULL,
    last_name  VARCHAR(30) NOT NULL,
    email      VARCHAR(50) NOT NULL
);

INSERT INTO students (first_name, last_name, email)
VALUES
('Anisha', 'Rathi', 'anisha@gmail.com'),
('Guru', 'Prasad', 'guru@gmail.com'),
('Palak', 'Shah', 'palak@gmail.com'),
('Abhishek', 'Srivastava', 'abhishek@gmail.com');


-- =====================================================================
-- 3. fest_coupons  (used in: 05-aggregation)
--    College fest coupons. Two coupons have no stall (NULL).
-- =====================================================================
CREATE TABLE fest_coupons (
    coupon_id    INT PRIMARY KEY,
    student_name VARCHAR(50),
    stall_name   VARCHAR(50),
    amount_rs    DECIMAL(10,2)
);

INSERT INTO fest_coupons
(coupon_id, student_name, stall_name, amount_rs)
VALUES
(1, 'Aarav', 'Food Court', 50),
(2, 'Priya', 'Game Zone', 100),
(3, 'Rahul', 'Food Court', 80),
(4, 'Sneha', 'Art Corner', 40),
(5, 'Karan', 'Game Zone', 150),
(6, 'Ananya', 'Music Cafe', 120),
(7, 'Rohan', 'Food Court', 60),
(8, 'Meera', 'Art Corner', 70),
(9, 'Arjun', 'Music Cafe', 90),
(10, 'Isha', 'Game Zone', 50),
(11, 'Vikram', 'Food Court', 100),
(12, 'Neha', 'Music Cafe', 150),
(13, 'Aditya', 'Art Corner', 30),
(14, 'Pooja', 'Game Zone', 200),
(15, 'Sahil', 'Food Court', 40),
(16, 'Diya', 'Music Cafe', 80),
(17, 'Manav', 'Game Zone', 120),
(18, 'Riya', 'Food Court', 150),
(19, 'Kabir', 'Art Corner', 90),
(20, 'Tanya', 'Music Cafe', 110),
(21, 'Yash', 'Food Court', 200),
(22, 'Aditi', 'Game Zone', 70),
(23, 'Dev', 'Art Corner', 60),
(24, 'Nisha', 'Music Cafe', 130),
(25, 'Varun', 'Food Court', 90),
(26, 'Simran', NULL, 50),
(27, 'Harsh', NULL, 100),
(28, 'Kriti', 'Game Zone', 80),
(29, 'Om', 'Food Court', 120),
(30, 'Ira', 'Art Corner', 110);


-- =====================================================================
-- 4. seller_a_products / seller_a_buyers / seller_a_orders / seller_a_parcels
--    (used in: 06-joins, 07-case-null, 08-subqueries, 10-cte-views)
--    A small online clothing seller.
-- =====================================================================
CREATE TABLE seller_a_products (
    product_id   INT PRIMARY KEY,
    product_code VARCHAR(20),
    title        VARCHAR(100),
    category     VARCHAR(30),
    price_rupees INT
);

CREATE TABLE seller_a_buyers (
    buyer_id   INT PRIMARY KEY,
    buyer_name VARCHAR(50),
    city       VARCHAR(50)
);

-- NOTE: discount_rs and delivery_days were used in class but never
-- created in the class files, so they are added here for practice.
CREATE TABLE seller_a_orders (
    order_id      INT PRIMARY KEY,
    buyer_id      INT NULL,          -- NULL = guest checkout (no buyer)
    product_id    INT NOT NULL,
    quantity      INT,
    order_date    DATE,
    discount_rs   INT NULL,          -- NULL = no coupon used
    delivery_days INT NULL           -- 0 = not recorded, NULL = not delivered
);

INSERT INTO seller_a_products
(product_id, product_code, title, category, price_rupees)
VALUES
(1, 'SHO-101', 'Running Shoes', 'shoes', 1199),
(2, 'DUP-102', 'Green Dupatta', 'dupatta', 299),
(3, 'JNS-103', 'Black Jeans', 'jeans', 1299),
(4, 'JNS-104', 'Grey Jeans', 'jeans', 999),
(5, 'KRT-105', 'Anarkali Kurta', 'kurta', 1799),
(6, 'BAG-106', 'Laptop Bag', 'bag', 899),
(7, 'SHO-107', 'White Sneakers', 'shoes', 1499),
(8, 'SHO-111', 'Laptop', 'Electronic', 100000);   -- never ordered

-- 30 more products (ids 101-130) for extra practice.
-- None of them have orders yet. id 100 is skipped on purpose:
-- order 1011 points to product 100 as a "product that doesn't exist" example.
INSERT INTO seller_a_products
(product_id, product_code, title, category, price_rupees)
VALUES
(101, 'SHO-201', 'Trail Running Shoes', 'shoes', 2499),
(102, 'SHO-202', 'Canvas Sneakers', 'shoes', 999),
(103, 'SHO-203', 'Leather Boots', 'shoes', 3299),
(104, 'SHO-204', 'Flip Flops', 'shoes', 299),
(105, 'SHO-205', 'Kolhapuri Chappal', 'shoes', 799),
(106, 'KRT-206', 'Chikankari Kurta', 'kurta', 1599),
(107, 'KRT-207', 'Linen Kurta', 'kurta', 1299),
(108, 'KRT-208', 'Festive Kurta Set', 'kurta', 2999),
(109, 'KRT-209', 'Short Kurti', 'kurta', 549),
(110, 'KRT-210', 'Pathani Kurta', 'kurta', 1899),
(111, 'JNS-211', 'Slim Fit Jeans', 'jeans', 1499),
(112, 'JNS-212', 'Bootcut Jeans', 'jeans', 1399),
(113, 'JNS-213', 'Mom Fit Jeans', 'jeans', 1699),
(114, 'JNS-214', 'Stretch Skinny Jeans', 'jeans', 1199),
(115, 'JNS-215', 'Baggy Jeans', 'jeans', 1899),
(116, 'DUP-216', 'Phulkari Dupatta', 'dupatta', 899),
(117, 'DUP-217', 'Chiffon Dupatta', 'dupatta', 349),
(118, 'DUP-218', 'Banarasi Dupatta', 'dupatta', 1999),
(119, 'DUP-219', 'Cotton Dupatta', 'dupatta', 249),
(120, 'BAG-220', 'Sling Bag', 'bag', 799),
(121, 'BAG-221', 'Tote Bag', 'bag', 649),
(122, 'BAG-222', 'Trolley Bag', 'bag', 4499),
(123, 'BAG-223', 'College Backpack', 'bag', 1199),
(124, 'BAG-224', 'Clutch Purse', 'bag', 599),
(125, 'SHT-225', 'Denim Shirt', 'shirt', 1299),
(126, 'SHT-226', 'Linen Shirt', 'shirt', 1499),
(127, 'TSH-227', 'Graphic T-Shirt', 'tshirt', 499),
(128, 'TSH-228', 'Polo T-Shirt', 'tshirt', 799),
(129, 'WAT-229', 'Smart Watch', 'watch', 3999),
(130, 'WAT-230', 'Digital Sports Watch', 'watch', 1499);

INSERT INTO seller_a_buyers
(buyer_id, buyer_name, city)
VALUES
(1, 'Rahul', 'Delhi'),
(2, 'Priya', 'Mumbai'),
(3, 'Amit', 'Bangalore'),
(4, 'Neha', 'Pune'),
(5, 'Karan', 'Hyderabad');                      -- never ordered

INSERT INTO seller_a_orders
(order_id, buyer_id, product_id, quantity, order_date, discount_rs, delivery_days)
VALUES
-- orders from class
(1001, 1,    1,   1,  '2026-12-01', 100,  3),
(1002, 2,    2,   2,  '2026-12-02', NULL, 2),
(1003, 3,    3,   1,  '2026-12-03', 150,  0),
(1004, 4,    4,   1,  '2026-12-04', NULL, 4),
(1005, 1,    5,   2,  '2026-12-05', 200,  5),
(1006, NULL, 1,   1,  '2026-12-06', 50,   0),     -- guest order (no buyer)
(1007, 2,    99,  1,  '2026-12-07', NULL, NULL),  -- product 99 does not exist
(1008, 3,    1,   2,  '2026-12-08', 120,  3),
(1009, 2,    4,   2,  '2026-12-10', NULL, 2),
(1010, 3,    1,   50, '2026-12-20', 80,   6),     -- quantity updated to 50 in class
(1011, 2,    100, 1,  '2026-12-01', NULL, NULL),  -- product 100 does not exist
-- extra Feb / March 2026 orders (added for the March queries used in class)
(1012, 1,    5,   1,  '2026-03-03', 150,  4),
(1013, 4,    5,   2,  '2026-03-10', NULL, 0),
(1014, 2,    3,   1,  '2026-03-12', 50,   3),
(1015, 3,    4,   3,  '2026-03-20', 200,  5),
(1016, 3,    1,   1,  '2026-02-14', NULL, 2),
(1017, 1,    3,   1,  '2026-03-25', 100,  0),
(1018, 2,    6,   1,  '2026-02-20', 80,   6),
(1019, 2,    5,   1,  '2026-03-28', NULL, 3);

-- Parcels: one order can be shipped in more than one parcel.
-- (Referenced in class but never created, so added here.)
CREATE TABLE seller_a_parcels (
    parcel_id INT PRIMARY KEY,
    order_id  INT,
    courier   VARCHAR(30)
);

INSERT INTO seller_a_parcels (parcel_id, order_id, courier)
VALUES
(1, 1001, 'Delhivery'),
(2, 1005, 'BlueDart'),
(3, 1005, 'BlueDart'),
(4, 1008, 'Delhivery'),
(5, 1008, 'Ekart'),
(6, 1003, 'Ekart');


-- =====================================================================
-- 5. org_employees  (used in: 06-joins -> SELF JOIN)
--    Company hierarchy: manager_id points to another employee.
--    (Called `employees` in class; renamed so it does not clash with
--     the second employees table below.)
-- =====================================================================
CREATE TABLE org_employees (
    employee_id   INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department    VARCHAR(50),
    designation   VARCHAR(50),
    salary        DECIMAL(10,2),
    manager_id    INT,
    joining_date  DATE,
    FOREIGN KEY (manager_id) REFERENCES org_employees(employee_id)
);

INSERT INTO org_employees
(employee_id, employee_name, department, designation, salary, manager_id, joining_date)
VALUES
(1, 'Rajesh Sharma', 'Management', 'CEO', 250000, NULL, '2018-01-10'),
(2, 'Amit Verma', 'Engineering', 'Engineering Manager', 180000, 1, '2019-03-15'),
(3, 'Priya Mehta', 'HR', 'HR Manager', 150000, 1, '2019-06-20'),
(4, 'Rahul Kapoor', 'Sales', 'Sales Manager', 160000, 1, '2020-02-12'),
(5, 'Neha Singh', 'Engineering', 'Senior Developer', 120000, 2, '2020-05-18'),
(6, 'Arjun Malhotra', 'Engineering', 'Senior Developer', 115000, 2, '2021-01-25'),
(7, 'Karan Gupta', 'Engineering', 'Junior Developer', 70000, 5, '2022-07-11'),
(8, 'Sneha Rao', 'Engineering', 'Junior Developer', 75000, 5, '2023-04-05'),
(9, 'Pooja Nair', 'HR', 'HR Executive', 65000, 3, '2021-08-16'),
(10, 'Rohit Jain', 'HR', 'Recruiter', 60000, 3, '2022-09-21'),
(11, 'Vikram Joshi', 'Sales', 'Senior Sales Executive', 95000, 4, '2020-11-10'),
(12, 'Ananya Das', 'Sales', 'Sales Executive', 65000, 4, '2022-03-14'),
(13, 'Siddharth Roy', 'Sales', 'Sales Executive', 62000, 11, '2023-06-19'),
(14, 'Meera Iyer', 'Finance', 'Finance Manager', 140000, 1, '2021-04-12'),
(15, 'Aditya Bose', 'Finance', 'Finance Executive', 70000, 14, '2023-08-22');


-- =====================================================================
-- 6. shop_a_product_sales  (used in: 09-window-functions)
-- =====================================================================
CREATE TABLE shop_a_product_sales (
    product_id    INT PRIMARY KEY,
    title         VARCHAR(150),
    category_name VARCHAR(100),
    units_sold    INT,
    revenue_rs    DECIMAL(12,2)
);

INSERT INTO shop_a_product_sales
(product_id, title, category_name, units_sold, revenue_rs)
VALUES
(1, 'iPhone 17 Pro', 'Electronics', 150, 18000000),
(2, 'Samsung Galaxy S25', 'Electronics', 200, 16000000),
(3, 'MacBook Air M4', 'Electronics', 85, 8500000),
(4, 'Dell XPS 15', 'Electronics', 60, 7200000),
(5, 'Sony WH-1000XM5', 'Accessories', 120, 3600000),
(6, 'Apple Watch Series 10', 'Accessories', 175, 8750000),
(7, 'Nike Air Max', 'Footwear', 250, 5000000),
(8, 'Adidas Ultraboost', 'Footwear', 180, 4500000),
(9, 'Puma Running Shoes', 'Footwear', 140, 2800000),
(10, 'Levi Strauss Jeans', 'Clothing', 300, 4500000),
(11, 'Samsung 4K TV', 'Electronics', 75, 9000000),
(12, 'LG Washing Machine', 'Home Appliances', 90, 5400000),
(13, 'Dyson Vacuum Cleaner', 'Home Appliances', 45, 6750000),
(14, 'Philips Air Fryer', 'Home Appliances', 160, 3200000),
(15, 'HP Pavilion Laptop', 'Electronics', 110, 7700000),
(16, 'Lenovo ThinkPad', 'Electronics', 95, 9500000),
(17, 'Logitech Wireless Mouse', 'Accessories', 400, 2000000),
(18, 'Mechanical Keyboard', 'Accessories', 220, 3300000),
(19, 'JBL Bluetooth Speaker', 'Accessories', 180, 2700000),
(20, 'Canon DSLR Camera', 'Electronics', 55, 6600000),
(21, 'Ray-Ban Sunglasses', 'Accessories', 190, 3800000),
(22, 'Woodland Leather Shoes', 'Footwear', 130, 3900000),
(23, 'Polo T-Shirt', 'Clothing', 350, 1750000),
(24, 'Peter England Shirt', 'Clothing', 280, 2240000),
(25, 'Roadster Jacket', 'Clothing', 150, 3000000),
(26, 'Wildcraft Backpack', 'Accessories', 210, 3150000),
(27, 'American Tourister Suitcase', 'Accessories', 95, 4750000),
(28, 'Prestige Pressure Cooker', 'Home Appliances', 250, 2500000),
(29, 'Bajaj Mixer Grinder', 'Home Appliances', 170, 2550000),
(30, 'Havells Ceiling Fan', 'Home Appliances', 200, 4000000),
(31, 'OnePlus 13', 'Electronics', 180, 10800000),
(32, 'Google Pixel 9 Pro', 'Electronics', 90, 8100000),
(33, 'iPad Air M3', 'Electronics', 130, 8450000),
(34, 'Samsung Galaxy Tab S10', 'Electronics', 100, 6500000),
(35, 'Apple AirPods Pro', 'Accessories', 240, 6000000),
(36, 'Boat Airdopes', 'Accessories', 500, 1500000),
(37, 'Asics Gel Nimbus', 'Footwear', 110, 4400000),
(38, 'Skechers Go Walk', 'Footwear', 190, 4750000),
(39, 'H&M Casual Shirt', 'Clothing', 320, 1920000),
(40, 'Zara Formal Trousers', 'Clothing', 210, 3150000),
(41, 'Voltas Air Conditioner', 'Home Appliances', 65, 3900000),
(42, 'Whirlpool Refrigerator', 'Home Appliances', 80, 5600000),
(43, 'Eureka Forbes Water Purifier', 'Home Appliances', 120, 3600000),
(44, 'Acer Gaming Monitor', 'Electronics', 100, 4500000),
(45, 'Samsung SSD 1TB', 'Accessories', 260, 5200000),
(46, 'TP-Link WiFi Router', 'Accessories', 180, 1800000),
(47, 'Nike Dri-FIT T-Shirt', 'Clothing', 400, 2400000),
(48, 'Adidas Track Pants', 'Clothing', 270, 3240000),
(49, 'Reebok Training Shoes', 'Footwear', 160, 4000000),
(50, 'Under Armour Sports Shoes', 'Footwear', 125, 3750000);


-- =====================================================================
-- 7. employees  (used in: 09-window-functions, 10-cte-views-indexes)
-- =====================================================================
CREATE TABLE employees (
    employee_id  INT PRIMARY KEY AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(150) UNIQUE NOT NULL,
    department   VARCHAR(50),
    designation  VARCHAR(100),
    salary       DECIMAL(10,2),
    joining_date DATE,
    city         VARCHAR(50),
    manager_id   INT
);

INSERT INTO employees
(name, email, department, designation, salary, joining_date, city, manager_id)
VALUES
('Aarav Sharma', 'aarav@company.com', 'Engineering', 'Software Engineer', 85000, '2021-01-15', 'Bangalore', 101),
('Priya Verma', 'priya@company.com', 'HR', 'HR Manager', 95000, '2020-03-10', 'Mumbai', 102),
('Rahul Gupta', 'rahul@company.com', 'Engineering', 'Senior Engineer', 120000, '2019-06-20', 'Delhi', 101),
('Sneha Mehta', 'sneha@company.com', 'Finance', 'Accountant', 65000, '2022-02-11', 'Pune', 103),
('Arjun Singh', 'arjun@company.com', 'Sales', 'Sales Executive', 55000, '2023-04-05', 'Chennai', 104),
('Neha Kapoor', 'neha@company.com', 'Marketing', 'Marketing Manager', 110000, '2018-08-17', 'Bangalore', 105),
('Rohan Malhotra', 'rohan@company.com', 'Engineering', 'Team Lead', 150000, '2017-09-12', 'Hyderabad', 101),
('Ananya Reddy', 'ananya@company.com', 'HR', 'HR Executive', 50000, '2023-01-25', 'Mumbai', 102),
('Karan Patel', 'karan@company.com', 'Finance', 'Finance Manager', 130000, '2018-11-19', 'Delhi', 103),
('Ishita Nair', 'ishita@company.com', 'Sales', 'Sales Manager', 125000, '2019-12-01', 'Pune', 104),
('Vikram Shah', 'vikram@company.com', 'Engineering', 'Software Engineer', 90000, '2021-05-14', 'Chennai', 101),
('Meera Iyer', 'meera@company.com', 'Marketing', 'Content Writer', 60000, '2022-07-21', 'Mumbai', 105),
('Aditya Rao', 'aditya@company.com', 'Operations', 'Operations Manager', 115000, '2019-02-18', 'Bangalore', 106),
('Pooja Das', 'pooja@company.com', 'Finance', 'Accountant', 70000, '2021-10-09', 'Delhi', 103),
('Sahil Khanna', 'sahil@company.com', 'Engineering', 'Senior Engineer', 120000, '2020-06-15', 'Pune', 101),
('Kavya Menon', 'kavya@company.com', 'HR', 'HR Executive', 55000, '2023-08-12', 'Chennai', 102),
('Nikhil Jain', 'nikhil@company.com', 'Sales', 'Sales Executive', 60000, '2022-04-19', 'Hyderabad', 104),
('Riya Bose', 'riya@company.com', 'Marketing', 'Marketing Executive', 65000, '2021-09-23', 'Delhi', 105),
('Varun Sethi', 'varun@company.com', 'Operations', 'Operations Executive', 75000, '2020-12-11', 'Mumbai', 106),
('Diya Kulkarni', 'diya@company.com', 'Engineering', 'Software Engineer', 85000, '2022-03-08', 'Bangalore', 101);


-- =====================================================================
-- Quick check: row counts of every table
-- =====================================================================
SELECT 'orders' AS table_name, COUNT(*) AS total_rows FROM orders
UNION ALL SELECT 'students', COUNT(*) FROM students
UNION ALL SELECT 'fest_coupons', COUNT(*) FROM fest_coupons
UNION ALL SELECT 'seller_a_products', COUNT(*) FROM seller_a_products
UNION ALL SELECT 'seller_a_buyers', COUNT(*) FROM seller_a_buyers
UNION ALL SELECT 'seller_a_orders', COUNT(*) FROM seller_a_orders
UNION ALL SELECT 'seller_a_parcels', COUNT(*) FROM seller_a_parcels
UNION ALL SELECT 'org_employees', COUNT(*) FROM org_employees
UNION ALL SELECT 'shop_a_product_sales', COUNT(*) FROM shop_a_product_sales
UNION ALL SELECT 'employees', COUNT(*) FROM employees;
