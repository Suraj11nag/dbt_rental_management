WITH src AS (
    SELECT * FROM {{ ref('stg_amenities_changelog') }}
),

changelog_versions AS (
    SELECT DISTINCT
        listing_id,
        changed_at
    FROM src
),

versioned_windows AS (
    SELECT
        listing_id,
        changed_at AS valid_from,
        LEAD(changed_at) OVER (
            PARTITION BY listing_id
            ORDER BY changed_at
        ) AS valid_to
    FROM changelog_versions
)

SELECT
    v.listing_id,
    v.valid_from,
    v.valid_to,
    (v.valid_to IS NULL) AS is_current,
    s.amenity
FROM versioned_windows v
INNER JOIN src s
    ON  v.listing_id = s.listing_id
    AND v.valid_from  = s.changed_at