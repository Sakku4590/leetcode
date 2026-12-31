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
third_table as (select store_id,store_name,product_name,location,quantity,
    row_number()over(partition by store_id order by price desc) as exp_product,
    row_number()over(partition by store_id order by price asc) as chp_product
from second_table),

fourth_table as(
    select store_id,store_name, location,
    max(
        case when exp_product = 1 then product_name end
    ) as most_exp_product,
    max(
        case when chp_product = 1 then product_name end
    ) as cheapest_product,
    max(
        case when exp_product = 1 then quantity end
    ) as expencive_quantity,
    max(
        case when chp_product = 1 then quantity end
    )as chepest_quantity
    
    from third_table
    group by store_id
)

select 
    store_id,
    store_name,
    location,
    most_exp_product,
    cheapest_product,
    round((chepest_quantity/expencive_quantity),2) as imbalance_ratio
from fourth_table
where expencive_quantity < chepest_quantity
order by imbalance_ratio desc,store_name asc


    