-- Q1. Каков общий доход от клиентов мужского и женского пола?
SELECT gender, SUM(purchase_amount) as revenue
FROM customer
GROUP BY gender

-- Q2. Кто из клиентов воспользовался скидкой, но все равно потратил больше средней суммы покупки?
SELECT customer_id, purchase_amount
FROM customer
WHERE discount_applied = 'Yes' AND purchase_amount >=
	(SELECT AVG(purchase_amount) FROM customer)

-- Q3. Какие 5 товаров имеют самый высокий средний рейтинг по отзывам?
SELECT item_purchased, ROUND(AVG(review_rating::numeric), 2) as "Average product rating"
FROM customer
GROUP BY item_purchased
ORDER BY AVG(review_rating) DESC
LIMIT 5;

-- Q4. Сравнить средние суммы покупок при стандартной и экспресс-доставке
SELECT shipping_type, ROUND(AVG(purchase_amount), 2)
FROM customer
WHERE shipping_type in ('Standard', 'Express')
GROUP BY shipping_type

-- Q5. Тратят ли подписчики больше? Сравнить средний расход и общий доход подписчиков и тех, кто не оформил подписку
SELECT subscription_status, 
COUNT(customer_id) AS total_customers,
ROUND(AVG(purchase_amount), 2) AS avg_spend,
ROUND(SUM(purchase_amount), 2) AS total_revenue
FROM customer
GROUP BY subscription_status
ORDER BY total_revenue, avg_spend DESC;

-- Q6. На какие 5 товаров приходится наибольший процент покупок со скидкой?
SELECT item_purchased,
ROUND(100* SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ElSE 0 END)/COUNT(*), 2) AS discount_rate
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate DESC
LIMIT 5;

-- Q7. Разделить клиентов на три группы: новые, постоянные и лояльные в зависимости от общего количества их предыдущих покупок, и покажить количество клиентов в каждой группе
WITH customer_type AS (
	SELECT customer_id, previous_purchases,
	CASE 
		WHEN previous_purchases = 1 THEN 'Новый'
		WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Постоянный'
		ELSE 'Лояльный'
		END AS customer_segment
	FROM customer
)

SELECT customer_segment, COUNT(*) AS "Number of customers"
FROM customer_type
GROUP BY customer_segment
ORDER BY COUNT(*) DESC

-- Q8. Какие три самых популярных товара представлены в каждой категории?
WITH item_counts AS (
	SELECT category,
	item_purchased,
	COUNT(customer_id) AS total_orders,
	ROW_NUMBER() OVER(PARTITION BY category ORDER BY COUNT(customer_id) DESC) AS item_rank
	FROM customer
	GROUP BY category, item_purchased
)

SELECT item_rank, category, item_purchased, total_orders
FROM item_counts
WHERE item_rank <= 3;

-- Q9. Подписку с большей вероятностью оформляют постоянные покупатели (совершившие более 5 покупок)?
SELECT subscription_status,
COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status

-- Q10. Каков вклад каждой возрастной группы в общий доход?
SELECT age_group,
SUM(purchase_amount) AS total_revenue
from customer
GROUP BY age_group
ORDER BY total_revenue DESC;





