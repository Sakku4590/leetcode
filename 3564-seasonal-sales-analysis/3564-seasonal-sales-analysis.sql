# Write your MySQL query statement below
with first_table as(select 
    case 
        when MONTHNAME(s.sale_date) IN ('December', 'January', 'February') then 'Winter'
        when MONTHNAME(s.sale_date) IN ('March', 'April', 'May') then 'Spring'
        when MONTHNAME(s.sale_date) IN ('June', 'July', 'August') then 'Summer'
    else 'Fall' END as season,
    p.category,
    sum(s.quantity) as total_quantity,
    sum(s.quantity*s.price) as total_revenue

from sales as s
left join products as p
    on s.product_id = p.product_id
group by season,p.category),

second_table as(select *,
    ROW_NUMBER() OVER(
            PARTITION BY season
            ORDER BY
                total_quantity DESC,
                total_revenue DESC,
                category ASC
        ) AS row_rank
        from first_table
    )

select season,category,total_quantity,total_revenue from second_table
where row_rank = 1
order by season asc
    
    
