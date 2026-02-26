WITH raw_reviews AS (
    SELECT
        id,
        listing_id,
        TRY_TO_NUMBER(review_score) AS review_score, -- TRY_TO_NUMBER is used for safety; if a non-numeric value appears in the source, it returns NULL instead of an error
        TO_TIMESTAMP(review_date) AS review_date -- Cast date string to timestamp for date-based aggregations
    FROM {{ source('raw', 'raw_generated_reviews') }}
)

SELECT
    id AS review_id, -- renamed for clarity
    listing_id,
    review_score,
    review_date
FROM raw_reviews