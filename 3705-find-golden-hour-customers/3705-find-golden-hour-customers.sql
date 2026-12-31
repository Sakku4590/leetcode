
WITH first_table AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN TIME(order_timestamp) BETWEEN '11:00:00' AND '14:00:00'
                  OR TIME(order_timestamp) BETWEEN '18:00:00' AND '21:00:00'
                THEN 1
                ELSE 0
            END
        ) AS peak_hour_orders,

        COUNT(order_rating) AS rating_count,

        ROUND(AVG(order_rating), 2) AS average_rating

    FROM restaurant_orders
    GROUP BY customer_id
)

SELECT
    customer_id,
    total_orders,

    ROUND(
        peak_hour_orders * 100.0 / total_orders, 0
    ) AS peak_hour_percentage,

    average_rating

FROM first_table

WHERE total_orders >= 3
  AND peak_hour_orders * 100.0 / total_orders >= 60
  AND rating_count * 100.0 / total_orders >= 50
  AND average_rating >= 4.0

ORDER BY average_rating DESC, customer_id DESC;
