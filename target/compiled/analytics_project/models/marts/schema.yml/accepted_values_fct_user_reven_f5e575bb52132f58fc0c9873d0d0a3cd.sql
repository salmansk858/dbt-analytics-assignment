
    
    

with all_values as (

    select
        customer_segment as value_field,
        count(*) as n_records

    from "analytics"."main"."fct_user_revenue"
    group by customer_segment

)

select *
from all_values
where value_field not in (
    'no_orders','one_time_buyer','occasional_buyer','frequent_buyer'
)


