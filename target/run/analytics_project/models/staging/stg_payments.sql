
  
  create view "analytics"."main"."stg_payments__dbt_tmp" as (
    WITH source AS (
    SELECT * FROM raw.payments
),
renamed AS (
    SELECT
        CAST(payment_id AS INTEGER)         AS payment_id,
        CAST(order_id AS INTEGER)           AS order_id,
        LOWER(TRIM(payment_method))         AS payment_method,
        LOWER(TRIM(status))                 AS payment_status,
        CAST(amount AS DECIMAL(10,2))       AS payment_amount
    FROM source
)
SELECT * FROM renamed
  );
