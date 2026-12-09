-- SOCIALTECH CAPSTONE PROJECT
-- QUESTION 7: DATA VALIDATION

-- 01 Record Counts
SELECT 'sponsorship' AS table_name,
               COUNT(*) AS total_records
        FROM sponsorship

        UNION ALL

        SELECT 'engagement',
               COUNT(*)
        FROM engagement

        UNION ALL

        SELECT 'post',
               COUNT(*)
        FROM post

        UNION ALL

        SELECT 'creator',
               COUNT(*)
        FROM creator;

-- 02 Missing IDs
SELECT 'sponsorship' AS table_name,
               COUNT(*) AS missing_ids
        FROM sponsorship
        WHERE content_id IS NULL
           OR TRIM(CAST(content_id AS TEXT)) = ''

        UNION ALL

        SELECT 'engagement',
               COUNT(*)
        FROM engagement
        WHERE content_id IS NULL
           OR TRIM(CAST(content_id AS TEXT)) = ''

        UNION ALL

        SELECT 'post',
               COUNT(*)
        FROM post
        WHERE content_id IS NULL
           OR TRIM(CAST(content_id AS TEXT)) = ''

        UNION ALL

        SELECT 'creator',
               COUNT(*)
        FROM creator
        WHERE creator_id IS NULL
           OR TRIM(CAST(creator_id AS TEXT)) = '';

-- 03 Duplicate IDs
SELECT 'sponsorship' AS table_name,
               COUNT(*) AS duplicate_rows
        FROM (
            SELECT content_id
            FROM sponsorship
            GROUP BY content_id
            HAVING COUNT(*) > 1
        )

        UNION ALL

        SELECT 'engagement',
               COUNT(*)
        FROM (
            SELECT content_id
            FROM engagement
            GROUP BY content_id
            HAVING COUNT(*) > 1
        )

        UNION ALL

        SELECT 'post',
               COUNT(*)
        FROM (
            SELECT content_id
            FROM post
            GROUP BY content_id
            HAVING COUNT(*) > 1
        )

        UNION ALL

        SELECT 'creator',
               COUNT(*)
        FROM (
            SELECT creator_id
            FROM creator
            GROUP BY creator_id
            HAVING COUNT(*) > 1
        );

-- 04 Invalid Views
SELECT
            COUNT(*) AS invalid_views_records
        FROM engagement
        WHERE views IS NULL
           OR views <= 0;

-- 05 Invalid Likes
SELECT
            COUNT(*) AS invalid_likes_records
        FROM engagement
        WHERE likes IS NULL
           OR likes < 0;

-- 06 Invalid Shares
SELECT
            COUNT(*) AS invalid_shares_records
        FROM engagement
        WHERE shares IS NULL
           OR shares < 0;

-- 07 Invalid Comments
SELECT
            COUNT(*) AS invalid_comments_records
        FROM engagement
        WHERE comments_count IS NULL
           OR comments_count < 0;

-- 08 Missing Sponsor Info
SELECT
            COUNT(*) AS total_sponsored_posts,

            SUM(
                CASE
                    WHEN sponsor_name IS NULL
                      OR TRIM(sponsor_name) = ''
                    THEN 1 ELSE 0
                END
            ) AS missing_sponsor_names,

            SUM(
                CASE
                    WHEN sponsor_category IS NULL
                      OR TRIM(sponsor_category) = ''
                    THEN 1 ELSE 0
                END
            ) AS missing_sponsor_categories

        FROM sponsorship;

-- 09 Join Validation
SELECT
            COUNT(*) AS total_sponsorship_records,

            SUM(
                CASE
                    WHEN p.content_id IS NULL
                    THEN 1 ELSE 0
                END
            ) AS unmatched_posts,

            SUM(
                CASE
                    WHEN e.content_id IS NULL
                    THEN 1 ELSE 0
                END
            ) AS unmatched_engagement,

            SUM(
                CASE
                    WHEN c.creator_id IS NULL
                    THEN 1 ELSE 0
                END
            ) AS unmatched_creators

        FROM sponsorship s

        LEFT JOIN post p
            ON s.content_id = p.content_id

        LEFT JOIN engagement e
            ON s.content_id = e.content_id

        LEFT JOIN creator c
            ON p.creator_id = c.creator_id;

-- 10 Analysis Ready Posts
SELECT
            COUNT(*) AS valid_sponsored_posts

        FROM sponsorship s

        INNER JOIN post p
            ON s.content_id = p.content_id

        INNER JOIN creator c
            ON p.creator_id = c.creator_id

        INNER JOIN engagement e
            ON s.content_id = e.content_id

        WHERE e.views > 0

          AND e.likes IS NOT NULL
          AND e.likes >= 0

          AND e.shares IS NOT NULL
          AND e.shares >= 0

          AND e.comments_count IS NOT NULL
          AND e.comments_count >= 0

          AND s.sponsor_name IS NOT NULL
          AND TRIM(s.sponsor_name) <> '';

