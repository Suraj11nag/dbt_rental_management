WITH raw_amenities_changelog AS (
    SELECT
        listing_id,
        TO_TIMESTAMP(change_at) AS change_at,
        PARSE_JSON(amenities) AS amenities_array
    FROM {{ source('raw', 'raw_amenities_changelog') }}
)

SELECT
    listing_id,
    change_at AS changed_at,
    TRIM(value::string, '"') AS amenity
FROM raw_amenities_changelog,
LATERAL FLATTEN(input => amenities_array)