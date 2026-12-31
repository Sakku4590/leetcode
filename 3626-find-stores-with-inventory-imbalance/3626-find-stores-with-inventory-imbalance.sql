# Write your MySQL query statement below
with first_table as(select i.*,s.store_name, s.location from inventory as i
join stores as s
on i.store_id = s.store_id),

second_table as(
    select * from first_table
    where store_id in(
        select store_id
        from first_table
        group by store_id
        having count(distinct(product_name)) >= 3
    )
),

third_table as(select store_id,store_name,product_name,location,quantity,
    row_number()over(partition by store_id order by price desc,inventory_id) as exp_product,
    row_number()over(partition by store_id order by price asc,inventory_id) as chp_product
from second_table),

fourth_table as(
    select store_id,store_name,location,
    max(case when exp_product = 1 then product_name END) as most_exp_product,
    max(case when chp_product = 1 then product_name END) as cheapest_product,
    MAX(CASE
            WHEN exp_product = 1 THEN quantity
        END) AS expensive_quantity,

        MAX(CASE
            WHEN chp_product = 1 THEN quantity
        END) AS cheapest_quantity
    from third_table
    group by store_id, store_name, location
)

SELECT
    store_id,
    store_name,
    location,
    most_exp_product,
    cheapest_product,

    ROUND(
        cheapest_quantity / expensive_quantity, 2
    ) AS imbalance_ratio

FROM fourth_table

WHERE expensive_quantity < cheapest_quantity

ORDER BY imbalance_ratio DESC, store_name ASC;

    