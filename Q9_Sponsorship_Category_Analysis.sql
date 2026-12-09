
WITH CategoryPerformance AS (
    SELECT
        c.platform,
        s.sponsor_category,
        s.content_id,

        (e.likes + e.shares + e.comments_count)
            AS total_interactions,

        100.0 *
        (e.likes + e.shares + e.comments_count)
        / NULLIF(e.views, 0)
            AS engagement_rate_pct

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
      AND s.sponsor_category IS NOT NULL
      AND TRIM(s.sponsor_category) <> ''
),

CategorySummary AS (
    SELECT
        platform,
        sponsor_category,

        COUNT(*) AS total_sponsored_posts,

        AVG(total_interactions)
            AS avg_interactions,

        AVG(engagement_rate_pct)
            AS avg_engagement_rate_pct

    FROM CategoryPerformance

    GROUP BY
        platform,
        sponsor_category
),

CategoryRanking AS (
    SELECT
        platform,
        sponsor_category,
        total_sponsored_posts,
        avg_interactions,
        avg_engagement_rate_pct,

        RANK() OVER (
            PARTITION BY platform
            ORDER BY avg_engagement_rate_pct DESC
        ) AS category_rank

    FROM CategorySummary

    WHERE total_sponsored_posts >= 5
)

SELECT
    platform,
    sponsor_category,
    total_sponsored_posts,

    ROUND(avg_interactions, 2)
        AS avg_interactions,

    ROUND(avg_engagement_rate_pct, 2)
        AS avg_engagement_rate_pct,

    category_rank

FROM CategoryRanking

ORDER BY
    platform,
    category_rank,
    sponsor_category;
