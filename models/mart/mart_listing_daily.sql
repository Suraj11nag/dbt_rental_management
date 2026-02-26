WITH calendar AS (
    SELECT * FROM {{ ref('int_calendar') }}
),

reviews AS (
    SELECT * FROM {{ ref('int_reviews_daily_agg') }}
)

SELECT
    c.listing_id,
    c.calendar_date,

    -- Date dimensions for easy grouping in BI tools
    DATE_TRUNC('month', c.calendar_date) AS calendar_month,
    DATE_TRUNC('week', c.calendar_date) AS calendar_week,
    DATE_PART('year', c.calendar_date) AS calendar_year,
    DATE_PART('month', c.calendar_date) AS month_of_year,
    DATE_PART('dayofweek', c.calendar_date) AS day_of_week,
    (DATE_PART('dayofweek', c.calendar_date) IN (0, 6)) AS is_weekend, -- Snowflake dayofweek: 0=Sunday, 6=Saturday

    -- Listing attributes
    c.listing_name,
    c.host_id,
    c.host_name,
    c.neighborhood,
    c.property_type,
    c.room_type,
    c.accommodates,
    c.bedrooms,
    c.beds,

    
    c.is_available, -- Availability and reservation
    c.is_reserved, -- TRUE when reserved. Use AVG(is_reserved::int) for occupancy rate
    c.reservation_id,
    c.minimum_nights,
    c.maximum_nights,

    -- Pricing and revenue
    c.nightly_price,
    c.revenue_usd, -- 0 on unbooked nights
    c.review_scores_rating, -- Review metrics from listings table
    c.number_of_reviews,

    -- Daily review metrics from generated_reviews
    -- COALESCE handles dates with no reviews — returns 0 instead of NULL
    COALESCE(r.reviews_on_date, 0) AS reviews_on_date,

    r.avg_score_on_date,
    r.cumulative_avg_score, -- running average score up to this date
    r.cumulative_review_count -- running total reviews up to this date
FROM calendar c
LEFT JOIN reviews r
    ON  c.listing_id = r.listing_id
    AND c.calendar_date = r.review_date