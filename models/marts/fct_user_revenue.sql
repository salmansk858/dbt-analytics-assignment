{{ config(materialized='table') }}

WITH users AS (
    SELECT * FROM {{ ref('stg_users') }}
),
orders_with_payments AS (
    SELECT * FROM {{ ref('int_orders_with_payments') }}
),
user_metrics AS (
    SELECT
        u.user_id,
        u.user_name,
        u.email,
        u.city,
        u.created_at                                    AS user_signup_date,
        COUNT(DISTINCT op.order_id)                     AS total_orders,
        COALESCE(SUM(op.total_payment_amount), 0)       AS total_revenue,
        COALESCE(AVG(op.total_payment_amount), 0)       AS avg_order_value,
        MIN(op.order_date)                              AS first_order_date,
        MAX(op.order_date)                              AS last_order_date,
        CASE
            WHEN COUNT(DISTINCT op.order_id) = 0 THEN 'no_orders'
            WHEN COUNT(DISTINCT op.order_id) = 1 THEN 'one_time_buyer'
            WHEN COUNT(DISTINCT op.order_id) <= 5 THEN 'occasional_buyer'
            ELSE 'frequent_buyer'
        END                                             AS customer_segment,
        CASE
            WHEN COALESCE(SUM(op.total_payment_amount), 0) = 0    THEN 'no_revenue'
            WHEN COALESCE(SUM(op.total_payment_amount), 0) < 1000 THEN 'low_value'
            WHEN COALESCE(SUM(op.total_payment_amount), 0) <= 5000 THEN 'medium_value'
            ELSE 'high_value'
        END                                             AS revenue_segment
    FROM users u
    LEFT JOIN orders_with_payments op ON u.user_id = op.user_id
    GROUP BY u.user_id, u.user_name, u.email, u.city, u.created_at
)
SELECT * FROM user_metrics
ORDER BY total_revenue DESC
