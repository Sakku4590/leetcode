# Write your MySQL query statement below
with first_table as(select t.*,d.driver_name,case
    when month(t.trip_date) in (1,2,3,4,5,6) then 'first_half'
    else 'second_half' end as half_year
from trips as t
join drivers as d
    on t.driver_id = d.driver_id),

second_table as(
    select driver_id, driver_name, half_year, distance_km, fuel_consumed
    from first_table
    WHERE driver_id IN (
        SELECT driver_id
        FROM first_table
        GROUP BY driver_id
        HAVING COUNT(DISTINCT half_year) = 2
    )
)
select
    driver_id, driver_name, 
        round(AVG(CASE WHEN half_year = 'first_half' THEN distance_km / fuel_consumed END),2) AS first_half_avg,
        round(AVG(CASE WHEN half_year = 'second_half' THEN distance_km / fuel_consumed END),2) AS second_half_avg,
        ROUND(
            AVG(CASE
                WHEN half_year = 'second_half'
                THEN distance_km / fuel_consumed
            END)
            -
            AVG(CASE
                WHEN half_year = 'first_half'
                THEN distance_km / fuel_consumed
            END), 2
        ) AS efficiency_improvement
from second_table
group by driver_id
having efficiency_improvement > 0
order by efficiency_improvement desc, driver_name asc

