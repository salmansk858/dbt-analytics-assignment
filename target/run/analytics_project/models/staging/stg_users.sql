
  
  create view "analytics"."main"."stg_users__dbt_tmp" as (
    WITH source AS (
    SELECT * FROM raw.users
),
renamed AS (
    SELECT
        CAST(user_id AS INTEGER)    AS user_id,
        LOWER(TRIM(name))           AS user_name,
        LOWER(TRIM(email))          AS email,
        LOWER(TRIM(city))           AS city,
        CAST(created_at AS TIMESTAMP) AS created_at
    FROM source
)
SELECT * FROM renamed
  );
