--1.List all customers

select customer_name from customer_master;

--2.Display all products with brand and category.
select product_name, brand_name, category from product_master;

--3.Show all transactions with customer names.
( joining ( customer_master + sales_tranction_header ) )

select 
    c.customer_name,
    s.transaction_id,
    s.transaction_date,
    s.store_id,
    s.net_payable_amount
from customer_master c
    join sales_transaction_header s 
    on c.customer_id = s.customer_id

--SQL QUERY:(transactions with customer names)

select customer_name, transaction_id
from
    customer_master c
    join sales_transaction_header s on c.customer_id = s.customer_id

--4.List items with product names and prices.

select distinct product_name, selling_price from product_master

---5.Find total quantity sold per product

select product_id, sum(quantity) as total_quantity
from sales_transaction_items
group by
    product_id;

--6 Find total revenue per store.

select store_id, sum(net_payable_amount) as total_revenue
from sales_transaction_header
group by
    store_id;

--7.Display transaction count per customer
select
    customer_id,
    count(*) as transaction_per_customer
from sales_transaction_header
group by
    customer_id
order by customer_id

--8 Find products sold in each store.
(
    here 4 tables
    join (
        sales_transaction_items + sales_transaction_header + store_master + product_master
    )
)

SELECT s.store_name, p.product_name
FROM
    sales_transaction_items si
    JOIN sales_transaction_header sh ON si.transaction_id = sh.transaction_id
    JOIN store_master s ON sh.store_id = s.store_id
    JOIN product_master p ON si.product_id = p.product_id
ORDER BY s.store_name, p.product_name;

--9 Show customers who made purchases

select distinct
    customer_name
from
    customer_master c
    join sales_transaction_header sth on c.customer_id = sth.customer_id

---10 Customers who have returns.
select distinct
    c.customer_name
from
    customer_master c
    join sales_transaction_header sth on c.customer_id = sth.customer_id
    join sales_returns sr on sth.transaction_id = sr.transaction_id
group by
    c.customer_name

----11 Products that were both sold and returned

--(product were sold (product_master + sales_transaction_items ))
--(product were return (product_master + sales_returns ))

--finally joining 3 tables (product_master + sales_transaction_items + sales_returns)

select distinct
    p.product_id,
    p.product_name
from
    product_master p
    join sales_transaction_items sti on p.product_id = sti.product_id
    join sales_returns sr on sr.product_id = p.product_id

--12 Total spend of each customer

select customer_id, sum(net_payable_amount) as total_spend
from sales_transaction_header
group by
    customer_id
order by customer_id

--13 Highest spending customer.

select c.customer_id, c.customer_name, sum(net_payable_amount) as total_per_customer
from
    customer_master c
    join sales_transaction_header sth on c.customer_id = sth.customer_id
group by
    c.customer_id,c,customer_name
order by total_per_customer desc
limit 1

--14 Store with highest revenue.

select s.store_id, s.store_name, sum(net_payable_amount) as total_per_customer
from
    store_master s
    join sales_transaction_header sth on s.store_id = sth.store_id
group by
    s.store_id,s.store_name
order by s.store_id
limit 1

--15 Count distinct products sold.

SELECT
    COUNT(DISTINCT product_id) AS distinct_products_sold
FROM sales_transaction_items;


--16 Total returned products per store.

( sales_returns + sales_transaction_header + store_master )

SELECT s.store_name, COUNT(*) AS total_returned_products
FROM
    sales_returns sr
    JOIN sales_transaction_header sth ON sr.transaction_id = sth.transaction_id
    JOIN store_master s ON s.store_id = sth.store_id
GROUP BY
    s.store_name;

--17 Count transactions per payment mode.
select
    payment_mode,
    count(*) as count_transaction
from sales_payments
group by
    payment_mode;

--18 Revenue by brand.
select p.brand_name, sum(line_total_amount) as total_revenue
from
    product_master p
    join sales_transaction_items sti on p.product_id = sti.product_id
group by
    p.brand_name

--19 Revenue per customer per store.

select c.customer_name, s.store_name, sum(sth.net_payable_amount) as total_per_customer
from
    customer_master c
    join sales_transaction_header sth on c.customer_id = sth.customer_id
    join store_master s on s.store_id = sth.store_id
group by
    c.customer_id,
    s.store_name
order by total_per_customer desc;

( multiple joins ( customer + sales_transaction_header + store ) )

--20  Product revenue contribution %

--sti.line_total_amount (Total Revenue = 51000 + 750 + 1360 + 29100 + 2140 = 84,350)
--Inner SUM → per-product revenue
--Outer SUM OVER () → total revenue of all products  (WINDOWS function)
SELECT
    p.product_name,
    SUM(sti.line_total_amount) AS total_per_pdt,
    ROUND(
        SUM(sti.line_total_amount) * 100.0 / SUM(SUM(sti.line_total_amount)) OVER (),
        2
    ) AS revenue_contribution_percentage
FROM
    product_master p
    JOIN sales_transaction_items sti ON p.product_id = sti.product_id
GROUP BY
    p.product_name
ORDER BY
    revenue_contribution_percentage DESC;

--21 Customers who made at least one purchase

select sth.customer_id, c.customer_name
from
    customer_master c
    join sales_transaction_header sth on c.customer_id = sth.customer_id
group by
    sth.customer_id,
    c.customer_name

--22 Customers who never purchased.

SELECT c.customer_id, c.customer_name
FROM customer_master c
WHERE
    NOT EXISTS (
        SELECT 1
        FROM sales_transaction_header sth
        WHERE
            c.customer_id = sth.customer_id
    );

--23 Products never sold

SELECT p.product_id, p.product_name
FROM product_master p
WHERE
    NOT EXISTS (
        SELECT 1
        FROM sales_transaction_items sti
        WHERE
            sti.product_id = p.product_id
    );

--24 Stores having sales > average store revenue. (CTE LOGIC)

with
    total_store as (
        select s.store_id, s.store_name, sum(net_payable_amount) as total_per_customer
        from
            store_master s
            join sales_transaction_header sth on s.store_id = sth.store_id
        group by
            s.store_id,
            s.store_name
    )
select
    store_id,
    store_name,
    total_per_customer
from total_store
where
    total_per_customer > (
        select avg(total_per_customer) as avg_store_revenue
        from total_store
    )

--25 Customers whose spend > global avg spend.

with
    total_per as (
        select c.customer_id, c.customer_name, sum(net_payable_amount) as total_per_customer
        from
            customer_master c
            join sales_transaction_header sth on c.customer_id = sth.customer_id
        group by
            c.customer_id,
            c.customer_name
    )
select
    customer_id,
    customer_name,
    total_per_customer
from total_per
where
    total_per_customer > (
        select avg(total_per_customer) as global_avg
        from total_per
    )

--26 Products priced above avg selling price

select product_name
from product_master
where
    selling_price > (
        select avg(selling_price) as total_avg
        from product_master
    )

--27 Products priced below brand avg
--(I want the product whose price is below then the avg of brand sales)

--through product_master we create brand_price (CTE) after that (CTE + product_master)

with
    brand_price as (
        select brand_name, avg(selling_price) as avg_brand_sp
        from product_master
        group by
            brand_name
    )

select pm.product_name
from
    product_master pm
    join brand_price bp on pm.brand_name = bp.brand_name
where
    pm.selling_price < bp.avg_brand_sp

-- 28 Cheapest product

select p.product_name, sum(line_total_amount) as total_per_pdt
from
    product_master p
    join sales_transaction_items sti on p.product_id = sti.product_id
group by
    p.product_name
order by total_per_pdt asc
limit 1

--29 Costliest product

select p.product_name, sum(line_total_amount) as total_per_pdt
from
    product_master p
    join sales_transaction_items sti on p.product_id = sti.product_id
group by
    p.product_name
order by total_per_pdt desc
limit 1

--30 Transactions where items > avg item count

--(CTE) FOR COUNT AND THEN USING CTE we perform avg and where clause

WITH
    item_counts AS (
        SELECT transaction_id, COUNT(*) AS item_count
        FROM sales_transaction_items
        GROUP BY
            transaction_id
    )
SELECT transaction_id, item_count
FROM item_counts
WHERE
    item_count > (
        SELECT AVG(item_count)
        FROM item_counts
    );

-- 31  Products with return > avg returns.

--sales_retuns table (CTE) and then CTE + product_master table

WITH
    product_returns AS (
        SELECT
            product_id,
            COUNT(*) AS product_return_count
        FROM sales_returns
        GROUP BY
            product_id
    )
SELECT pr.product_id, pm.product_name, pr.product_return_count
FROM
    product_returns pr
    JOIN product_master pm ON pr.product_id = pm.product_id
WHERE
    pr.product_return_count > (
        SELECT AVG(product_return_count)
        FROM product_returns
    );

--32 Product appearing in most bills

select sti.product_id, p.product_name, count(*) as product_apper
from
    product_master p
    join sales_transaction_items sti on p.product_id = sti.product_id
group by
    sti.product_id,
    p.product_name
order by product_apper desc
limit 1

--33 Store with highest avg bill

--(avg of each store  store_id-10 (1+2+3/3))
SELECT s.store_id, s.store_name, AVG(h.net_payable_amount) AS avg_bill_amount
FROM
    sales_transaction_header h
    JOIN store_master s ON h.store_id = s.store_id
GROUP BY
    s.store_id,
    s.store_name
ORDER BY avg_bill_amount DESC
limit 1

--34 Customers whose spend > avg spend

-- avg spend of all customers and avg spend of each customer
SELECT c.customer_name, AVG(h.net_payable_amount) AS avg_bill
FROM
    customer_master c
    JOIN sales_transaction_header h ON c.customer_id = h.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING
    AVG(h.net_payable_amount) > (
        SELECT AVG(net_payable_amount)
        FROM sales_transaction_header
    );

--35 Only CASH paying customers

( sales_payments + sales_transaction_header + customer_master )

select sp.payment_mode, sth.customer_id, cm.customer_name
from
    sales_payments sp
    join sales_transaction_header sth on sp.transaction_id = sth.transaction_id
    join customer_master cm on cm.customer_id = sth.customer_id
where
    sp.payment_mode = 'CASH'
group by
    sp.payment_mode,
    sth.customer_id,
    cm.customer_name

--36 Products bought only once

select sti.product_id, p.product_name
from
    product_master p
    join sales_transaction_items sti on p.product_id = sti.product_id
group by
    sti.product_id,
    p.product_name
having
    count(*) = 1

-- 37 Customers who purchased only once
select sth.customer_id, c.customer_name
from
    customer_master c
    join sales_transaction_header sth on c.customer_id = sth.customer_id
group by
    sth.customer_id,
    c.customer_name
having
    count(*) = 1

--38 Transactions with discount > avg discount.

select distinct
    transaction_id
from sales_transaction_items
where
    discount_amount > (
        select avg(discount_amount) as avg_disc
        from sales_transaction_items
    )

--39 Brand with highest total sale

SELECT
    p.brand_name,
    SUM(sti.line_total_amount) AS total_sales_per_brand
FROM product_master p
JOIN sales_transaction_items sti
    ON p.product_id = sti.product_id
GROUP BY p.brand_name
ORDER BY total_sales_per_brand DESC
LIMIT 1;

--40 Products above category avg price
--Each product is compared only with products in the same category, not with all products.
SELECT 
    product_id,
    product_name,
    category,
    selling_price
FROM (
    SELECT *,
           AVG(selling_price) OVER (PARTITION BY category) AS category_avg
    FROM product_master
) 
WHERE selling_price > category_avg;


--41 Customers spending > 80% customers

SELECT
    customer_id,
    SUM(net_payable_amount) AS total_spend
FROM sales_transaction_header
GROUP BY customer_id
HAVING SUM(net_payable_amount) >
       (
           SELECT 0.8 * SUM(net_payable_amount)  --it gives 80% from 100%
           FROM sales_transaction_header
       );


--42 Product qty sold > avg product qty


WITH product_totals AS (
    SELECT 
        product_id,
        SUM(quantity) AS total_qty
    FROM sales_transaction_items
    GROUP BY product_id
)
SELECT 
    p.product_name,
    pt.product_id,
    pt.total_qty
FROM product_totals pt
JOIN product_master p
    ON p.product_id = pt.product_id
WHERE pt.total_qty > (
    SELECT AVG(total_qty) 
    FROM product_totals
);

--43 Last purchase > avg last purchase.(Find the last purchase per customer)
--here customer_id 1 purchase 2 times(01-03-2024 and 12-03-2024 so it take last purachase using max)

WITH last_purchase AS (
    SELECT 
        customer_id,
        net_payable_amount AS last_amount
    FROM sales_transaction_header s1
    WHERE transaction_date = (
        SELECT MAX(transaction_date)
        FROM sales_transaction_header s2
        WHERE s2.customer_id = s1.customer_id
    )
)
SELECT *
FROM last_purchase
WHERE last_amount > (SELECT AVG(last_amount) FROM last_purchase);

 

--44 Customers whose every bill > avg bill

--If the smallest bill of the customer is greater than the average then all bills must be greater than the average.
SELECT 
    c.customer_id,
    c.customer_name
FROM customer_master c
JOIN sales_transaction_header h
    ON c.customer_id = h.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING MIN(h.net_payable_amount) >
       (SELECT AVG(net_payable_amount)
        FROM sales_transaction_header);


--45 Products discounted > avg discount count.
--products whose discount count is greater than the average discount count.

WITH product_discount_count AS (
    SELECT 
        product_id,
        COUNT(*) AS discount_count
    FROM sales_transaction_items
    WHERE discount_amount > 0
    GROUP BY product_id
)
SELECT 
    p.product_name,
    pdc.discount_count
FROM product_discount_count pdc
JOIN product_master p ON p.product_id = pdc.product_id
WHERE pdc.discount_count > (
    SELECT AVG(discount_count)
    FROM product_discount_count
);




--46 Selling price > category avg

--windows function
SELECT product_name
FROM (
    SELECT 
        product_name,
        category,
        selling_price,
        AVG(selling_price) OVER (PARTITION BY category_id) AS category_avg
    FROM product_master
) 
WHERE selling_price > category_avg;


--47 Tax > avg same-day tax.

--windows function
SELECT
    transaction_id,
    transaction_date,
    total_tax_amount
FROM (
    SELECT
        transaction_id,
        transaction_date,
        total_tax_amount,
        AVG(total_tax_amount) OVER (PARTITION BY transaction_date) AS avg_day_tax
    FROM sales_transaction_header
) 
WHERE total_tax_amount > avg_day_tax;

--48 Return count > sale count

--2(CTE) 1 for sold_count and another return_count (CTE1 join CTE2)

WITH sold_qty AS (
    SELECT
        product_id,
        SUM(quantity) AS total_sold_qty
    FROM sales_transaction_items
    GROUP BY product_id
),
return_qty AS (
    SELECT
        product_id,
        SUM(return_quantity) AS total_return_qty
    FROM sales_returns
    GROUP BY product_id
)
SELECT
    s.product_id,
    s.total_sold_qty,
    r.total_return_qty
FROM sold_qty s
JOIN return_qty r
    ON s.product_id = r.product_id
WHERE r.total_return_qty > s.total_sold_qty;


--49 Stores having more returns than 50% stores.
--avg(1+1+0/3=0.67  So stores 10 and 11 (1 > 0.67)  )

WITH store_returns AS (
    SELECT
        s.store_id,
        s.store_name,
        COUNT(r.return_id) AS return_count
    FROM store_master s
    LEFT JOIN sales_transaction_header h
        ON h.store_id = s.store_id
    LEFT JOIN sales_returns r
        ON r.transaction_id = h.transaction_id
    GROUP BY s.store_id, s.store_name
)
SELECT
    store_id,
    store_name,
    return_count
FROM (
    SELECT
        store_id,
        store_name,
        return_count,
        AVG(return_count) OVER () AS avg_return_count
    FROM store_returns
) 
WHERE return_count > avg_return_count;

-- 50 Only-UPI customers

SELECT c.customer_id, c.customer_name
FROM customer_master c
WHERE NOT EXISTS (
    SELECT 1
    FROM sales_transaction_header h
    JOIN sales_payments p
        ON h.transaction_id = p.transaction_id
    WHERE h.customer_id = c.customer_id
      AND p.payment_mode <> 'UPI'
);

