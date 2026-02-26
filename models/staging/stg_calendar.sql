WITH raw_calendar AS (
    SELECT
        listing_id,
        TO_TIMESTAMP(date) AS date, -- Raw date is a string, cast to timestamp for date operations
        -- Raw source stores 't' for available and 'f' for unavailable
        -- this will handle multiple true formats in case the source system changes how it encodes this value
        CASE 
            WHEN available IN ('t', 'true', 'TRUE', '1') THEN TRUE
            ELSE FALSE
        END AS is_available,
        -- Raw source stores string 'NULL' when no reservation exists
        NULLIF(reservation_id, 'NULL') AS reservation_id, -- NULLIF converts that to a proper SQL NULL
        {{ clean_price('price') }} AS price, -- Strip "$" and cast to number using the clean_price macro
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