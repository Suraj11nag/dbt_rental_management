WITH runs AS (
    SELECT * FROM {{ ref('int_availability_runs') }}
),

listings AS (
    SELECT * FROM {{ ref('stg_listings') }}
)

SELECT
    r.listing_id,
    l.listing_name,
    l.neighborhood,
    l.property_type,
    l.room_type,
    l.accommodates,
    l.host_id,
    l.host_name,
    r.run_start,
    r.run_end,
    r.run_days,
    r.min_nights,
    r.max_nights,
    r.max_bookable_nights,
    DENSE_RANK() OVER (
        ORDER BY r.max_bookable_nights DESC
    ) AS max_stay_rank
FROM runs r
LEFT JOIN listings l
    ON r.listing_id = l.listing_id