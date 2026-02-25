WITH raw_calendar AS (
    SELECT
        listing_id,
        TO_TIMESTAMP(date) AS date,
        CASE 
            WHEN available IN ('t', 'true', 'TRUE', '1') THEN TRUE
            ELSE FALSE
        END AS is_available,
        NULLIF(reservation_id, 'NULL') AS reservation_id,
        {{ clean_price('price') }} AS price,
        minimum_nights,
        maximum_nights
    FROM {{ source('raw', 'raw_calendar') }}
)

SELECT
    listing_id,
    date,
    is_available,
    reservation_id,
    price,
    minimum_nights,
    maximum_nights
FROM raw_calendar