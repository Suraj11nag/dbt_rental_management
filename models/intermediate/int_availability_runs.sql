WITH calendar AS (
    SELECT * FROM {{ ref('stg_calendar') }}
),

-- Assign a row number to every date per listing (available or not)
all_dates AS (
    SELECT
        listing_id,
        date,
        is_available,
        minimum_nights,
        maximum_nights,
        ROW_NUMBER() OVER (
            PARTITION BY listing_id
            ORDER BY date
        ) AS rn_all
    FROM calendar
),

-- Assign a separate row number to available dates only
avail_only AS (
    SELECT
        listing_id,
        date,
        minimum_nights,
        maximum_nights,
        rn_all,
        ROW_NUMBER() OVER (
            PARTITION BY listing_id
            ORDER BY date
        ) AS rn_avail -- sequential counter across available dates only
    FROM all_dates
    WHERE is_available = TRUE
),

-- Group by the island_key to collapse each contiguous block into one row
runs AS (
    SELECT
        listing_id,
        (rn_all - rn_avail) AS island_key, -- constant within each available block
        MIN(date) AS run_start,
        MAX(date) AS run_end,
        COUNT(*) AS run_days,
        MIN(minimum_nights) AS min_nights, -- owner's minimum stay requirement
        MIN(maximum_nights) AS max_nights -- owner's maximum stay allowed
    FROM avail_only
    GROUP BY 1, 2
)

-- Apply booking rules to determine the actual max bookable stay
SELECT
    listing_id,
    run_start,
    run_end,
    run_days,
    min_nights,
    max_nights,
    -- If the available block is shorter than the minimum required stay, the block cannot be booked at all so max_bookable_nights = 0
    -- Otherwise the stay is capped at the owner's maximum nights
    CASE
        WHEN run_days < min_nights THEN 0
        ELSE LEAST(run_days, max_nights)
    END AS max_bookable_nights
FROM runs