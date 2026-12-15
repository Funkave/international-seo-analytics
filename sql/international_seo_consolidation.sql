-- International SEO | Daily cross-brand Search Console consolidation
-- Based on Luca Cavenago's professional reporting methodology.
-- New SQL and fictional example data prepared with ChatGPT assistance.
-- Run as one GoogleSQL query in BigQuery Studio (EU). No tables required.
-- For production, replace each source CTE with an explicit selection of
-- these same columns from an authorized searchdata_url_impression table.
-- Append one complete reporting day to your historical reporting table.

WITH
  settings AS (
    SELECT DATE '2026-11-02' AS reporting_date
    -- Production: DATE_SUB(CURRENT_DATE('America/Los_Angeles'), INTERVAL 3 DAY)
  ),

  -- Fictional high-volume brand A: repeated export keys and low-volume queries.
  property_a AS (
    SELECT * FROM UNNEST([
      STRUCT(DATE '2026-11-02' AS data_date, 'planning template' AS query,
        'https://example.com/templates' AS url, 'gbr' AS country,
        'MOBILE' AS device, 'web' AS search_type, 60 AS impressions, 6 AS clicks, 240 AS sum_position),
      (DATE '2026-11-02', 'planning template', 'https://example.com/templates', 'gbr', 'MOBILE', 'web', 50, 4, 350),
      (DATE '2026-11-02', 'planning template', 'https://example.com/templates', 'gbr', 'DESKTOP', 'web', 200, 30, 400),
      (DATE '2026-11-02', 'weekly planner', 'https://example.com/planner', 'gbr', 'MOBILE', 'web', 90, 9, 180),
      (DATE '2026-11-02', CAST(NULL AS STRING), 'https://example.com/templates', 'gbr', 'MOBILE', 'web', 300, 20, 600),
      (DATE '2026-11-01', 'planning template', 'https://example.com/templates', 'gbr', 'MOBILE', 'web', 1000, 100, 2000)
    ])
  ),
  property_b AS (
    SELECT * FROM UNNEST([
      STRUCT(DATE '2026-11-01' AS data_date, 'wochenplan vorlage' AS query,
        'https://example.net/vorlagen' AS url, 'deu' AS country,
        'MOBILE' AS device, 'web' AS search_type, 150 AS impressions, 15 AS clicks, 450 AS sum_position),
      (DATE '2026-11-02', 'wochenplan vorlage', 'https://example.net/vorlagen', 'aut', 'DESKTOP', 'web', 120, 6, 600),
      (DATE '2026-11-02', 'wochenplan vorlage', 'https://example.net/vorlagen', 'deu', 'MOBILE', 'image', 500, 35, 1000)
    ])
  ),
  -- Fictional smaller brand C: retain named web queries regardless of volume.
  property_c AS (
    SELECT * FROM UNNEST([
      STRUCT(DATE '2026-11-01' AS data_date, 'modele planning' AS query,
        'https://example.org/modeles' AS url, 'fra' AS country,
        'DESKTOP' AS device, 'web' AS search_type, 250 AS impressions, 20 AS clicks, 1000 AS sum_position),
      (DATE '2026-11-02', 'modele planning', 'https://example.org/modeles', 'fra', 'MOBILE', 'web', 100, 5, 800),
      (DATE '2026-11-02', 'planning equipe', 'https://example.org/equipe', 'fra', 'DESKTOP', 'web', 12, 2, 36)
    ])
  ),

  combined AS (
    SELECT 'brand_a' AS property_id, * FROM property_a
    UNION ALL
    SELECT 'brand_b' AS property_id, * FROM property_b
    UNION ALL
    SELECT 'brand_c' AS property_id, * FROM property_c
  )

SELECT
  property_id, data_date, query, url, country, device,
  SUM(impressions) AS impressions,
  SUM(clicks) AS clicks,
  SUM(sum_position) AS sum_position,
  SAFE_DIVIDE(SUM(clicks), SUM(impressions)) AS ctr,
  SAFE_DIVIDE(SUM(sum_position), SUM(impressions)) + 1 AS avg_position
FROM combined
CROSS JOIN settings AS s
WHERE data_date = s.reporting_date
  AND NULLIF(TRIM(query), '') IS NOT NULL
  AND LOWER(search_type) = 'web'
GROUP BY property_id, data_date, query, url, country, device
HAVING SUM(impressions) >= CASE WHEN property_id = 'brand_c' THEN 0 ELSE 100 END
ORDER BY data_date, property_id, impressions DESC, query, url, country, device;
