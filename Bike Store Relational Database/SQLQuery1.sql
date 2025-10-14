USE PortfolioProject2

SELECT *
FROM customers


SELECT stores.store_id, COUNT(*) AS OrdersCount
from stores
INNER JOIN orders
ON orders.store_id = stores.store_id
GROUP BY stores.store_id

select *
FROM staffs

--which employee have done the most orders

SELECT 
	first_name,
	last_name,
	staffs.staff_id,
	CASE
		WHEN COUNT(*) = 1 THEN 0
		ELSE count(*)
	END AS OrdersCount
FROM orders
RIGHT JOIN staffs
ON orders.staff_id = staffs.staff_id
GROUP BY first_name,last_name,staffs.staff_id
ORDER BY staffs.staff_id


-- what is the total revenue over time

WITH revenue_CTE AS(
SELECT 
	discount,
	list_price,
	quantity,
	product_id,
	orders.order_id,
	(quantity*(list_price *(1-discount))) as total_price
	
FROM orders
INNER JOIN order_items
ON orders.order_id = order_items.order_id
)

SELECT SUM(total_price) AS total_revenue
FROM revenue_CTE


-- What is the total number of orders per month

SELECT
	YEAR(shipped_date) AS shipped_year,
	MONTH(shipped_date) AS shipped_month,
	COUNT(*) AS Orders_number
FROM orders
INNER JOIN order_items
ON orders.order_id = order_items.order_id
GROUP BY YEAR(shipped_date),MONTH(shipped_date)
ORDER BY YEAR(shipped_date), MONTH(shipped_date)

-- what is the revenue per month

SELECT
	YEAR(shipped_date) AS shipped_year,
	MONTH(shipped_date) AS shipped_month,
	SUM(quantity*(list_price *(1-discount)))
FROM orders
INNER JOIN order_items
ON orders.order_id = order_items.order_id
GROUP BY MONTH(shipped_date), YEAR(shipped_date)
ORDER BY MONTH(shipped_date), YEAR(shipped_date);

-- what are the top best-selling 10 products by total revenue

WITH product_revenue_CTE AS(
SELECT
	product_name,
	SUM(quantity*(order_items.list_price *(1-discount))) as total_revenue
FROM order_items
INNER JOIN products
ON order_items.product_id = products.product_id
GROUP BY product_name
)

SELECT TOP 10
	product_name,
	total_revenue
FROM product_revenue_CTE
ORDER BY total_revenue DESC

