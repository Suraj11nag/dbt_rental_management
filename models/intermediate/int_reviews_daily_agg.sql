WITH reviews AS (
    SELECT * FROM {{ ref('stg_review') }}
)

SELECT
    listing_id,
    review_date,

    -- Daily aggregates
    COUNT(*) AS reviews_on_date,
    ROUND(AVG(review_score), 2) AS avg_score_on_date,
    MIN(review_score) AS min_score_on_date,
    MAX(review_score) AS max_score_on_date,

    -- Running cumulative average score up to and including this date
    ROUND(
        AVG(avg_score_on_date) OVER (
            PARTITION BY listing_id
            ORDER BY review_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
    2) AS cumulative_avg_score,
    
    -- Running total review count up to and including this date
    SUM(reviews_on_date) OVER (
        PARTITION BY listing_id
        ORDER BY review_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_review_count
FROM reviews
GROUP BY 1, 2