WITH calendar AS (
    SELECT * FROM {{ ref('stg_calendar') }}
),

listings AS (
    SELECT * FROM {{ ref('stg_listings') }}
)

SELECT
    c.listing_id,
    c.date AS calendar_date,
    c.is_available,
    c.reservation_id,
    (c.reservation_id IS NOT NULL) AS is_reserved,
    c.price AS nightly_price,
    c.minimum_nights,
    c.maximum_nights,
    l.listing_name,
    l.host_id,
    l.host_name,
    l.neighborhood,
    l.property_type,
    l.room_type,
    l.accommodates,
    l.bedrooms,
    l.beds,
    l.review_scores_rating,
    l.number_of_reviews,
    CASE
        WHEN c.reservation_id IS NOT NULL THEN c.price
        ELSE 0
    END AS revenue_usd
FROM calendar c
LEFT JOIN listings l
    ON c.listing_id = l.listing_id