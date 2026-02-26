WITH amenities AS (
    SELECT * FROM {{ ref('int_amenities_changelog') }}
),

listings AS (
    SELECT * FROM {{ ref('stg_listings') }}
)

SELECT
    a.listing_id,
    a.amenity,
    a.valid_from, -- valid_from: the date this amenity became active for this listing
    a.valid_to, -- valid_to: the date this amenity was removed. NULL means still active today
    a.is_current, -- is_current: TRUE when valid_to is NULL (most recent state).
    l.listing_name,
    l.neighborhood,
    l.property_type,
    l.room_type,
    l.accommodates,
    l.host_id,
    l.host_name
FROM amenities a
LEFT JOIN listings l
    ON a.listing_id = l.listing_id