
  
  create view "analytics"."main"."stg_orders__dbt_tmp" as (
    WITH source AS (
    SELECT * FROM raw.orders
),
renamed AS (
    SELECT
        CAST(order_id AS INTEGER)       AS order_id,
        CAST(user_id AS INTEGER)        AS user_id,
        CAST(amount AS DECIMAL(10,2))   AS amount,
        LOWER(TRIM(status))             AS order_status,
        CAST(order_date AS DATE)        AS order_date
    FROM source
)
SELECT * FROM renamed
  );
