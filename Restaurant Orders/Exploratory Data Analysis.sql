-- view data
SELECT *
FROM menu_items;

SELECT *
FROM order_details;

-- 1. Explore the items
# how many distinct items do we have?
SELECT COUNT(DISTINCT item_name) AS items_count
FROM menu_items;

# what are the most expensive items?
SELECT *
FROM menu_items
ORDER BY price DESC
LIMIT 5;

# what are the least expensive items?
SELECT *
FROM menu_items
ORDER BY price
LIMIT 5;

# how many dishes are there for each category and what is the average price of dish?
SELECT category, COUNT(*) AS num_dishes, AVG(price) AS avg_price
FROM menu_items
GROUP BY category;

-- explore the orders table
SELECT *
FROM order_details;

# total number of orders
SELECT COUNT(DISTINCT order_id)
FROM order_details;

# total number of items ordered
SELECT COUNT(*)
FROM order_details;

# convert order_date and order_time to date and time data types so we can perform aggregation
SELECT order_date, STR_TO_DATE(order_date, '%m/%d/%Y') AS order_date
FROM order_details;

UPDATE order_details
SET order_date = STR_TO_DATE(order_date, '%m/%d/%Y');

ALTER TABLE order_details
MODIFY COLUMN order_date DATE;

SELECT order_time, STR_TO_DATE(order_time, '%h:%i:%s %p')
FROM order_details;

UPDATE order_details
SET order_time = STR_TO_DATE(order_time, '%h:%i:%s %p');

ALTER TABLE order_details
MODIFY COLUMN order_time TIME;

# what is the date range of my table?
SELECT MIN(order_date), MAX(order_date) 
FROM order_details;

# which day of the week has the most orders? Monday (2), then Friday (6)
select dayofweek(order_date), count(*) as order_count
from order_details
group by dayofweek(order_date)
order by order_count desc;

# which hours of the day are the most popular (having the most orders)? Midday around 12/1pm followed by 5/6pm
select hour(order_time), count(*) as order_count
from order_details
group by hour(order_time)
order by order_count desc;

# which orders had the most items?
select order_id, order_date, order_time, count(item_id) as item_count
from order_details
group by order_id, order_date, order_time
order by item_count desc;

# how many orders had more than 11 items? 
with order_counts as 
(
select order_id, order_date, order_time, count(item_id) as item_count
from order_details
group by order_id, order_date, order_time
having item_count > 11
order by item_count desc
)
select count(*) 
from order_counts;

-- Analyse customer behaviour

# join tables using the item_id attribute
CREATE TEMPORARY TABLE orders_enriched
SELECT *
FROM order_details od
LEFT JOIN menu_items mi
	ON od.item_id = mi.ï»¿menu_item_id
;

ALTER TABLE orders_enriched
DROP COlUMN Ï»¿menu_item_id;

# what were the least and most ordered items? what categories were they in?
SELECT item_name, category, COUNT(*) AS item_count
FROM orders_enriched
GROUP BY item_name, category 
ORDER BY item_count DESC;

SELECT item_name, category, COUNT(*) AS item_count
FROM orders_enriched
GROUP BY item_name, category 
ORDER BY item_count ASC;

# top five orders that spent the most money
SELECT order_id, SUM(price) AS order_price
FROM orders_enriched
GROUP BY order_id
ORDER BY order_price DESC
LIMIT 5;

# find order_id = 440, the highest spending order
SELECT category, COUNT(*) AS num_items
FROM orders_enriched
WHERE order_id = 440
GROUP BY category;
# this tells us the highest spending order ordered mostly italian

# let's find the distribution of items across categories for the top 10 orders 
SELECT order_id FROM
(SELECT order_id, SUM(price) AS order_price
FROM orders_enriched
GROUP BY order_id
ORDER BY order_price DESC
LIMIT 10) AS subquery_table
;

# again, the most ordered category was italian
SELECT category, COUNT(*) AS num_items
FROM orders_enriched
WHERE order_id IN (440,2075,1957,330,2675,4482,1274,2188,3473,3583)
GROUP BY category;
