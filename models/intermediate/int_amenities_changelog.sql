WITH src AS (
    SELECT * FROM {{ ref('stg_amenities_changelog') }}
),

-- Get each unique point in time when amenities changed per listing
changelog_versions AS (
    SELECT DISTINCT
        listing_id,
        changed_at
    FROM src
),

-- Using LEAD() to create valid_from / valid_to windows
-- LEAD looks ahead to the next changed_at for the same listing
-- If there is no next change, valid_to is NULL (meaning still current)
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

-- Join windows back to source to get each amenity active in that window
SELECT
    v.listing_id,

    -- Use valid_from/valid_to for historical "what did it have on date X" queries
    v.valid_from,
    v.valid_to,
    
    (v.valid_to IS NULL) AS is_current, -- if is_current = TRUE means this is the most recent amenity state for this listing
    s.amenity
FROM versioned_windows v
INNER JOIN src s
    ON  v.listing_id = s.listing_id
    AND v.valid_from  = s.changed_at