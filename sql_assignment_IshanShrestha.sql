-- ===============================================
-- E-commerce Training Dataset (PostgreSQL)
-- Creates a fresh schema and loads sample data
-- ===============================================

DROP SCHEMA IF EXISTS training_ecom CASCADE;
CREATE SCHEMA training_ecom;

-- ---------- Tables ----------
CREATE TABLE customers (
    customer_id      SERIAL PRIMARY KEY,
    full_name        VARCHAR(100) NOT NULL,
    city             VARCHAR(60)  NOT NULL,
    signup_date      DATE         NOT NULL DEFAULT CURRENT_DATE,
    email            VARCHAR(120) UNIQUE
);

CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category     VARCHAR(60)  NOT NULL,
    unit_price   NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    active       BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    order_date  TIMESTAMP NOT NULL,
    status      VARCHAR(20) NOT NULL CHECK (status IN ('placed','shipped','delivered','cancelled'))
);

CREATE TABLE order_items (
    order_id   INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT pk_order_items PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    amount     NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    method     VARCHAR(20) NOT NULL CHECK (method IN ('card','cash','wallet')),
    paid_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------- Seed Data ----------
-- Customers
INSERT INTO customers (full_name, city, signup_date, email) VALUES
('Alice Carter','Kathmandu','2024-12-15','alice@example.com'),
('Bikash Rana','Lalitpur','2025-01-05','bikash@example.com'),
('Chhaya Shrestha','Bhaktapur','2025-02-10','chhaya@example.com'),
('Deepak Gurung','Kathmandu','2025-01-22','deepak@example.com'),
('Elina Magar','Pokhara','2024-11-30','elina@example.com'),
('Farhan Ansari','Butwal','2025-02-15','farhan@example.com'),
('Gita Adhikari','Lalitpur','2025-03-01','gita@example.com'),
('Hari Khadka','Biratnagar','2025-03-12','hari@example.com');

-- Products
INSERT INTO products (product_name, category, unit_price, active) VALUES
('USB-C Charger 30W','Electronics',1999.00, TRUE),
('Wireless Mouse','Electronics',1499.00, TRUE),
('Notebook A5','Stationery',199.00, TRUE),
('Ballpoint Pen (10-pack)','Stationery',249.00, TRUE),
('Ceramic Mug','Home',599.00, TRUE),
('Yoga Mat','Fitness',1899.00, TRUE),
('Stainless Water Bottle','Fitness',1299.00, TRUE),
('LED Desk Lamp','Home',2499.00, TRUE);

-- Orders
INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2025-03-05 10:15', 'delivered'),
(1, '2025-03-20 18:30', 'delivered'),
(2, '2025-03-18 09:42', 'shipped'),
(3, '2025-04-01 14:05', 'delivered'),
(3, '2025-04-15 16:21', 'placed'),
(4, '2025-04-10 11:00', 'cancelled'),
(5, '2025-05-02 19:45', 'delivered'),
(6, '2025-05-10 08:10', 'placed'),
(6, '2025-05-25 12:30', 'shipped'),
(7, '2025-06-05 15:00', 'delivered'),
(8, '2025-06-20 17:20', 'delivered'),
(8, '2025-07-01 10:40', 'placed');

-- Order Items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,1,1,1999.00),
(1,3,3,199.00),
(1,5,1,599.00),
(2,2,1,1499.00),
(2,7,2,1299.00),
(3,1,1,1999.00),
(3,4,2,249.00),
(4,8,1,2499.00),
(4,3,5,199.00),
(5,6,1,1899.00),
(6,2,2,1499.00),
(7,5,2,599.00),
(7,7,1,1299.00),
(8,6,1,1899.00),
(9,1,1,1999.00),
(9,3,2,199.00),
(10,2,1,1499.00),
(10,7,1,1299.00),
(10,5,1,599.00),
(11,8,1,2499.00),
(12,3,10,199.00);

-- Payments
INSERT INTO payments (order_id, amount, method, paid_at) VALUES
(1, 1999.00 + 3*199.00 + 599.00, 'card',   '2025-03-05 10:20'),
(2, 1499.00 + 2*1299.00,         'wallet', '2025-03-20 18:35'),
(3, 1999.00 + 2*249.00,          'card',   '2025-03-18 09:50'),
(4, 2499.00 + 5*199.00,          'cash',   '2025-04-01 14:10'),
(5, 1899.00,                      'wallet', '2025-04-15 16:25'),
(7, 2*599.00 + 1299.00,          'card',   '2025-05-02 19:47'),
(8, 1899.00,                      'wallet', '2025-05-10 08:12'),
(9, 1999.00 + 2*199.00,          'card',   '2025-05-25 12:35'),
(10, 1499.00 + 1299.00 + 599.00, 'card',   '2025-06-05 15:05'),
(11, 2499.00,                     'cash',   '2025-06-20 17:25');



--TASK A. WINDOW functions

--1. **Monthly Customer Rank by Spend**
--   - For each month (based on `order_date`), rank customers by **total order value** in that month 
--   using `RANK()`.
--   - Output: month (YYYY-MM), customer_id, total_monthly_spend, rank_in_month.

select to_char(o.order_date, 'YYYY-MM') as month,o.customer_id, sum(oi.quantity*oi.unit_price) as 
total_monthly_spend, rank() 
over(partition by to_char(o.order_date, 'YYYY-MM') order by sum(oi.quantity*oi.unit_price) desc) as rank_in_month
from 
orders o join 
order_items oi on oi.order_id = o.order_id
group by month, o.customer_id 
order by month, rank_in_month ;


--2. **Share of Basket per Item**
--   - For each order, compute each item's **revenue share** in that order:
--     `item_revenue / order_total` using `SUM() OVER (PARTITION BY order_id)`.

select order_id,  sum(quantity*unit_price) over(partition by order_id) as revenue,  from order_items oi ;



--3. **Time Between Orders (per Customer)**
--   - Show days since the **previous order** for each customer using `LAG(order_date)` and `AGE()`.

SELECT o.customer_id, c.full_name,o.order_id,o.order_date,
LAG(o.order_date) OVER (PARTITION BY o.customer_id  ORDER BY o.order_date) AS prev_order_date,
EXTRACT( DAY FROM AGE(o.order_date, LAG(o.order_date) OVER ( PARTITION BY o.customer_id  ORDER BY o.order_date))) AS days_since_prev_order
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.customer_id, o.order_date;



--4. **Product Revenue Quartiles**
--   - Compute total revenue per product and assign **quartiles** using `NTILE(4)` over total revenue.

SELECT p.product_id, p.product_name,
SUM(oi.quantity * oi.unit_price) AS total_revenue,
NTILE(4) OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS revenue_quartile
FROM order_items oi
JOIN products p 
ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;


--5. **First and Last Purchase Category per Customer**
--   - For each customer, show the **first** and **most recent** product category they've bought using 
--   `FIRST_VALUE` and `LAST_VALUE` over `order_date`.


SELECT distinct c.customer_id,c.full_name,FIRST_VALUE(p.category) OVER (PARTITION BY c.customer_id ORDER BY o.order_date ASC) AS first_purchase_category,
LAST_VALUE(p.category) OVER (
PARTITION BY c.customer_id 
ORDER BY o.order_date ASCROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_purchase_category
FROM customers c
JOIN orders o 
ON c.customer_id = o.customer_id
JOIN order_items oi 
ON o.order_id = oi.order_id
JOIN products p 
ON oi.product_id = p.product_id
ORDER BY c.cu


-- TASK B. VIEWS AND SUBQUERIES
--1. **Create View: `vw_recent_orders_30d`**
--   - View of orders placed in the **last 30 days** from `CURRENT_DATE`, excluding `cancelled`.
--   - Columns: order_id, customer_id, order_date, status, order_total (sum of items).

create view vw_recent_orders_30d as 
select * from
(SELECT o.order_id, o.customer_id, o.order_date, o.status, 
       SUM(oi.quantity * oi.unit_price) AS total_order
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
GROUP BY o.order_id, o.customer_id, o.order_date, o.status
) st
where st.status != 'cancelled'
order by st.order_date desc;

select * from vw_recent_orders_30d;



--2. **Products Never Ordered**
--   - Using a subquery, list products that **never** appear in `order_items`.

select p.product_id, p.product_name from products p where not exists
(select distinct product_id from order_items)



--3. **Top Category by City**
--   - For each `city`, find the **single category** with the highest total revenue. Use an inner subquery or a view plus a filter on rank.

select city, category, total_revenue
from (select c.city,p.category,
sum(oi.quantity * oi.unit_price) as total_revenue,
rank() over (partition by c.city order by sum(oi.quantity * oi.unit_price) desc) as rnk 
from customers c
join orders o   on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
group by c.city, p.category) ranked
where rnk = 1
order by city;



--4. **Customers Without Delivered Orders**
--   - Using `NOT EXISTS`, list customers who have **no orders** with status `delivered`.

select * from customers c where not exists
(select * from orders o  where o.customer_id = c.customer_id and status = 'delivered')


--TASK C. FUNCTIONS 
--1. **Scalar Function: `fn_customer_lifetime_value(customer_id)`**
--    - Return total **paid** amount for the customer's delivered/shipped/placed (non-cancelled) orders.

select c.customer_id, c.full_name, 
sum(p.unit_price * oi.quantity) as fn_customer_lifetime_value
from customers c join orders o on o.customer_id = c.customer_id
join order_items oi on oi.order_id = o.order_id 
join products p on oi.product_id = p.product_id  
where o.status != 'cancelled'
group by c.customer_id 
;


--2. **Table Function: `fn_recent_orders(p_days INT)`**
--    - Return `order_id, customer_id, order_date, status, order_total` for orders in the last `p_days` days.

create function fn_recent_orders(p_days int)
returns table (
    order_id int,
    customer_id int,
    order_date timestamp,
    status varchar,
    order_total numeric
)
language sql
as $$
    select 
        o.order_id,
        o.customer_id,
        o.order_date,
        o.status,
        coalesce(sum(oi.quantity * oi.unit_price), 0) as order_total
    from orders o
    left join order_items oi on o.order_id = oi.order_id
    where o.order_date >= current_date - p_days
    group by o.order_id, o.customer_id, o.order_date, o.status
    order by o.order_date desc;
$$;





--3. **Utility Function: `fn_title_case_city(text)`**
--    - Return city name with first letter of each word capitalized (hint: split/upper/lower or use `initcap()` in PostgreSQL).

 create function fn_title_case_city(p_city text)
returns text
language sql
as $$
    select initcap(p_city);
$$;




--TASK D. PROCEDURES

--1. **`sp_apply_category_discount(p_category TEXT, p_percent NUMERIC)`**
--    - Reduce `unit_price` of **active** products in a category by `p_percent` (e.g., 10 = 10%). Prevent negative or zero prices using a `CHECK` at update time.

create procedure sp_apply_category_discount(p_category text, p_percent numeric)
language plpgsql
as $$
begin
    if p_percent <= 0 then
        raise exception 'discount percent must be greater than 0';
    end if;

    update products
    set unit_price = greatest(unit_price * (1 - p_percent / 100), 0.01)
    where category = p_category
      and active = true;
end;
$$;


--2. **`sp_cancel_order(p_order_id INT)`**
--    - Set order `status` to `cancelled` **only if** it is not already `delivered`.
--    - (Optional) Delete unpaid `payments` if any exist for that order (there shouldn’t be, but handle defensively).

create procedure sp_cancel_order(p_order_id int)
language plpgsql
as $$
begin
    -- update order status only if not delivered
    update orders
    set status = 'cancelled'
    where order_id = p_order_id
      and status != 'delivered';

    -- optionally delete unpaid payments (defensive)
    delete from payments
    where order_id = p_order_id
      and paid_at is null;
end;
$$;


--3. **`sp_reprice_stale_products(p_days INT, p_increase NUMERIC)`**
--    - For products **not ordered** in the last `p_days`, increase `unit_price` by `p_increase` percent.

create procedure sp_reprice_stale_products(p_days int, p_increase numeric)
language plpgsql
as $$
begin
    if p_increase <= 0 then
        raise exception 'increase percent must be greater than 0';
    end if;

    update products
    set unit_price = unit_price * (1 + p_increase / 100)
    where product_id not in (
        select distinct oi.product_id
        from order_items oi
        join orders o on oi.order_id = o.order_id
        where o.order_date >= current_date - p_days
    );
end;
$$;


--TASK E. JOINS, GROUPING,OPERATORS
--1. **Average Order Value by City (Delivered Only)**
--    - Output: city, avg_order_value, delivered_orders_count. Order by `avg_order_value` desc. Use `HAVING` to keep cities with at least 2 delivered orders.
--

select c.city,round(avg(p.amount), 2) as avg_order_value,count(o.order_id) as delivered_orders_count
from orders o
join customers c on o.customer_id = c.customer_id
join payments p on o.order_id = p.order_id
where o.status = 'delivered'
group by c.city
having count(o.order_id) >= 2
order by avg_order_value desc;


--2. **Category Mix per Customer**
--    - For each customer, list categories purchased and the **count of distinct orders** per category. Order by customer and count desc.
--
select c.full_name,p.category,count(distinct oi.order_id) as orders_count
from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
group by c.full_name, p.category
order by c.full_name, orders_count desc;



--3. **Set Ops: Overlapping Customers**
--    - Split customers into two sets: those who bought `Electronics` and those who bought `Fitness`. Show:
--      - `UNION` of both sets,
--      - `INTERSECT` (bought both),
--      - `EXCEPT` (bought Electronics but not Fitness).

select 'union' as set_type, customer_id, full_name
from (
    select distinct c.customer_id, c.full_name
    from customers c
    join orders o on c.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category = 'Electronics'
    union
    select distinct c.customer_id, c.full_name
    from customers c
    join orders o on c.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category = 'Fitness'
) t

union all

select 'intersect' as set_type, customer_id, full_name
from (
    select distinct c.customer_id, c.full_name
    from customers c
    join orders o on c.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category = 'Electronics'
    intersect
    select distinct c.customer_id, c.full_name
    from customers c
    join orders o on c.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category = 'Fitness'
) t

union all

select 'except' as set_type, customer_id, full_name
from (
    select distinct c.customer_id, c.full_name
    from customers c
    join orders o on c.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category = 'Electronics'
    except
    select distinct c.customer_id, c.full_name
    from customers c
    join orders o on c.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category = 'Fitness'
) t

order by set_type, customer_id;


