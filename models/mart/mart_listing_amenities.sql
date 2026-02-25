WITH amenities AS (
    SELECT * FROM {{ ref('int_amenities_changelog') }}
),

listings AS (
    SELECT * FROM {{ ref('stg_listings') }}
)

SELECT
    a.listing_id,
    a.amenity,
    a.valid_from,
    a.valid_to,
    a.is_current,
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