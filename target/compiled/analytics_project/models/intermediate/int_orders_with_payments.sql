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
        COUNT(p.payment_id)         AS payment_count,
        SUM(p.payment_amount)       AS total_payment_amount,
        AVG(p.payment_amount)       AS avg_payment_amount
    FROM orders o
    LEFT JOIN payments p ON o.order_id = p.order_id
    GROUP BY o.order_id, o.user_id, o.order_status, o.order_date
)
SELECT * FROM order_payments