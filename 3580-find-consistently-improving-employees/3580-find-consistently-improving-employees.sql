
WITH first_table AS (
    SELECT
        p.employee_id,
        e.name,
        p.review_date,
        p.rating
    FROM performance_reviews AS p
    JOIN employees AS e
        ON p.employee_id = e.employee_id
),

second_table AS (
    SELECT
        employee_id,
        name,
        review_date,
        rating,

        COUNT(*) OVER(
            PARTITION BY employee_id
        ) AS rating_count,

        ROW_NUMBER() OVER(
            PARTITION BY employee_id
            ORDER BY review_date DESC
        ) AS row_rank

    FROM first_table
),

third_table AS (
    SELECT
        employee_id,
        name,
        rating_count,

        MAX(CASE WHEN row_rank = 1 THEN rating END) AS latest_rating,

        MAX(CASE WHEN row_rank = 2 THEN rating END) AS middle_rating,

        MAX(CASE WHEN row_rank = 3 THEN rating END) AS earliest_rating

    FROM second_table
    GROUP BY employee_id, name, rating_count
)

SELECT
    employee_id,
    name,
    latest_rating - earliest_rating AS improvement_score

FROM third_table

WHERE rating_count >= 3
AND earliest_rating < middle_rating
AND middle_rating < latest_rating

ORDER BY improvement_score DESC, name ASC;
