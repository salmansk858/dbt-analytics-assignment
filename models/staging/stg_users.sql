WITH source AS (
    SELECT * FROM raw.users
),
renamed AS (
    SELECT
        CAST(user_id AS INTEGER)        AS user_id,
        LOWER(TRIM(city))               AS city,
        CAST(signup_date AS DATE)       AS created_at
    FROM source
)
SELECT * FROM renamed
