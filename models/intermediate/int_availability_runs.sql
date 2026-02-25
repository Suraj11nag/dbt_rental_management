WITH calendar AS (
    SELECT * FROM {{ ref('stg_calendar') }}
),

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
        ) AS rn_avail
    FROM all_dates
    WHERE is_available = TRUE
),

runs AS (
    SELECT
        listing_id,
        (rn_all - rn_avail) AS island_key,
        MIN(date) AS run_start,
        MAX(date) AS run_end,
        COUNT(*) AS run_days,
        MIN(minimum_nights) AS min_nights,
        MIN(maximum_nights) AS max_nights
    FROM avail_only
    GROUP BY 1, 2
)

SELECT
    listing_id,
    run_start,
    run_end,
    run_days,
    min_nights,
    max_nights,
    CASE
        WHEN run_days < min_nights THEN 0
        ELSE LEAST(run_days, max_nights)
    END AS max_bookable_nights
FROM runs