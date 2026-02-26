
  
  create view "analytics"."main"."int_orders_with_payments__dbt_tmp" as (
    WITH orders AS (
    SELECT * FROM "analytics"."main"."stg_orders"
),
payments AS (
    SELECT * FROM "analytics"."main"."stg_payments"
    WHERE payment_status = 'success'
),
order_payments AS (
    SELECT
        o.order_id,
        o.user_id,
        o.order_status,
        o.order_date,
        o.amount                        AS order_amount,
        COUNT(p.payment_id)             AS payment_count,
        CASE 
            WHEN COUNT(p.payment_id) > 0 
            THEN o.amount ELSE 0 
        END                             AS total_payment_amount
    FROM orders o
    LEFT JOIN payments p ON o.order_id = p.order_id
    GROUP BY o.order_id, o.user_id, o.order_status, o.order_date, o.amount
)
SELECT * FROM order_payments
  );
