WITH raw_listings AS (
    SELECT
        id,
        name,
        host_id,
        host_name,
        TO_TIMESTAMP(host_since) AS host_since, -- Cast date strings to proper timestamps
        host_location,
        host_verifications,
        neighborhood,
        property_type,
        room_type,
        accommodates,
        bathrooms_text,
        bedrooms,
        beds,
        amenities,
        {{ clean_price('price') }} AS price, -- Strip "$" and cast to number using the clean_price macro
        number_of_reviews,
        TO_TIMESTAMP(first_review) AS first_review,
        TO_TIMESTAMP(last_review) AS last_review,
        review_scores_rating
    FROM {{ source('raw', 'raw_listings') }}
)

SELECT
    id AS listing_id, -- renamed for consistency across all models
    name AS listing_name, -- renamed for clarity
    host_id,
    host_name,
    host_since,
    host_location,
    host_verifications,
    neighborhood,
    property_type,
    room_type,
    accommodates,
    bathrooms_text,
    bedrooms,
    beds,
    amenities,
    price,
    number_of_reviews,
    first_review,
    last_review,
    review_scores_rating
FROM raw_listings