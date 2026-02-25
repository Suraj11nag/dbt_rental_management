WITH raw_reviews AS (
    SELECT
        id,
        listing_id,
        TRY_TO_NUMBER(review_score) AS review_score,
        TO_TIMESTAMP(review_date) AS review_date
    FROM {{ source('raw', 'raw_generated_reviews') }}
)

SELECT
    id AS review_id,
    listing_id,
    review_score,
    review_date
FROM raw_reviews