
WITH PostPerformance AS (

    SELECT
        p.content_id,
        c.platform,

        CASE
            WHEN s.content_id IS NOT NULL
            THEN 'Sponsored'
            ELSE 'Non-Sponsored'
        END AS content_type,

        e.views,

        (e.likes + e.shares + e.comments_count)
            AS total_interactions,

        100.0 *
        (e.likes + e.shares + e.comments_count)
        / NULLIF(e.views, 0)
            AS engagement_rate_pct

    FROM post p

    INNER JOIN engagement e
        ON p.content_id = e.content_id

    INNER JOIN creator c
        ON p.creator_id = c.creator_id

    LEFT JOIN sponsorship s
        ON p.content_id = s.content_id

    WHERE e.views > 0
      AND e.likes IS NOT NULL
      AND e.likes >= 0
      AND e.shares IS NOT NULL
      AND e.shares >= 0
      AND e.comments_count IS NOT NULL
      AND e.comments_count >= 0

)

SELECT
    content_type,

    COUNT(*) AS total_posts,

    SUM(total_interactions) AS total_interactions,

    ROUND(AVG(total_interactions), 2)
        AS avg_interactions,

    ROUND(AVG(engagement_rate_pct), 2)
        AS avg_engagement_rate_pct

FROM PostPerformance

GROUP BY content_type

ORDER BY content_type;
