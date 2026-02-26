WITH raw_amenities_changelog AS (
    SELECT
        listing_id,
        TO_TIMESTAMP(change_at) AS change_at, -- Cast change timestamp from string to proper timestamp type
        PARSE_JSON(amenities) AS amenities_array -- Parse the JSON amenities array so we can flatten it below
    FROM {{ source('raw', 'raw_amenities_changelog') }}
)

SELECT
    listing_id,
    change_at AS changed_at, -- renamed for clarity
    TRIM(value::string, '"') AS amenity -- TRIM removes surrounding quotes that Snowflake sometimes includes in JSON string values
FROM raw_amenities_changelog,
LATERAL FLATTEN(input => amenities_array) -- LATERAL FLATTEN unpacks the JSON array into individual rows