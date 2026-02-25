
    
    

with all_values as (

    select
        revenue_segment as value_field,
        count(*) as n_records

    from "analytics"."main"."fct_user_revenue"
    group by revenue_segment

)

select *
from all_values
where value_field not in (
    'no_revenue','low_value','medium_value','high_value'
)


