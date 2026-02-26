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

    -- Availability window details
    r.run_start, -- first available date in this block
    r.run_end, -- last available date in this block
    r.run_days, -- total days in this block
    r.min_nights, -- owner's minimum stay requirement
    r.max_nights, -- owner's maximum stay allowed
    r.max_bookable_nights, -- The actual max a guest could book in this window after applying rules

    -- Rank listings by their longest single available window
    -- DENSE_RANK used so tied listings share a rank and no ranks are skipped
    DENSE_RANK() OVER (
        ORDER BY r.max_bookable_nights DESC
    ) AS max_stay_rank
FROM runs r
LEFT JOIN listings l
    ON r.listing_id = l.listing_id