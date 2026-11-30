-- Top 5 products in each category by revenue, ranked with ROW_NUMBER()
with per_product as (
    select
        p.category,
        p.product_name,
        sum(f.quantity)     as units_sold,
        sum(f.total_amount) as revenue
    from {{ ref('fact_sales') }}  f
    join {{ ref('dim_product') }} p on f.product_id = p.product_id
    group by p.category, p.product_name
)
select
    category,
    row_number() over (partition by category order by revenue desc) as rank_in_category,
    product_name,
    units_sold,
    revenue
from per_product
qualify rank_in_category <= 5
order by category, rank_in_category
