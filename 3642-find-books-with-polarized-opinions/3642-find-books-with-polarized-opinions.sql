# Write your MySQL query statement below
with first_table as(select 
    b.title,
    b.author,
    b.genre,
    b.pages,
    r.*
from reading_sessions as r
join books as b
    on r.book_id = b.book_id),

second_table as(
    select 
        *
    from first_table
    where book_id in(
        select book_id
        from first_table
        group by book_id
        having count(*) >= 5
    )
),

third_table as(
    select *
    from second_table
    where book_id in(
        select book_id
        from second_table
        group by book_id
        having max(session_rating) >= 4 and min(session_rating) <= 2
    )
),
fourth_table as(
    select
        book_id,
        title,
        author,
        genre,
        pages,
        max(session_rating) as maximum_rating,
        min(session_rating) as minimum_rating,
        count(book_id) as total_count,
        SUM(CASE WHEN session_rating >= 4 OR session_rating <= 2 THEN 1 ELSE 0 END) AS polarization_count
    from third_table
    group by book_id
)

select
    book_id,
    title,
    author,
    genre,
    pages,
    (maximum_rating - minimum_rating) as rating_spread,
    round((polarization_count /total_count ),2) as polarization_score
from fourth_table
group by book_id
having polarization_score >= 0.6
order by polarization_score desc, title desc
