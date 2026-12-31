# Write your MySQL query statement below
with first_table as(
    select 
        * 
    from customer_transactions
    where customer_id in(
        select customer_id
        from customer_transactions
        group by customer_id
        having count(transaction_type = 'purchase') >= 3
    )
),

second_table as(
    select 
        *,
        max(transaction_date) as last_active_date,
        min(transaction_date) as first_active_date,
        count(*) as total_transaction,
        sum(case when transaction_type = 'refund' then 1 else 0 end) as refund_count
    from first_table
    group by customer_id
),

third_table as(
    select 
        customer_id,
        (refund_count / total_transaction) * 100 as refund_rate,
        DATEDIFF(last_active_date , first_active_date) as total_active_date
    from second_table
    group by customer_id
)
select 
    customer_id
from third_table
where refund_rate < 20 and total_active_date >= 30
order by customer_id asc

