-- International SEO | Multi-property Search Console consolidation
-- Analytical approach: Luca Cavenago's professional multi-property SEO reporting.
-- New implementation and fictional example data prepared with ChatGPT assistance.
-- Run as one GoogleSQL query in BigQuery Studio (EU). No tables required.
-- Example rows model the relevant fields of searchdata_url_impression.
-- In a real deployment, replace the three source CTEs with your authorized
-- Search Console bulk export tables; retain distinct, non-overlapping properties.

WITH
  settings AS (
    SELECT DATE '2026-11-01' AS start_date, DATE '2026-11-02' AS end_date,
           100 AS min_impressions
  ),

  -- Fictional export A: two rows share a reporting key.
  property_en AS (
    SELECT * FROM UNNEST([
      STRUCT(DATE '2026-11-01' AS data_date, 'planning template' AS query,
        'https://example.com/en/templates' AS url, 'gbr' AS country,
        'MOBILE' AS device, 'WEB' AS search_type, 60 AS impressions, 6 AS clicks, 240 AS sum_position),
      (DATE '2026-11-01', 'planning template', 'https://example.com/en/templates', 'gbr', 'MOBILE', 'WEB', 50, 4, 350),
      (DATE '2026-11-02', 'planning template', 'https://example.com/en/templates', 'gbr', 'DESKTOP', 'WEB', 200, 30, 400),
      (DATE '2026-11-02', 'weekly planner', 'https://example.com/en/planner', 'gbr', 'MOBILE', 'WEB', 90, 9, 180),
      (DATE '2026-11-02', CAST(NULL AS STRING), 'https://example.com/en/templates', 'gbr', 'MOBILE', 'WEB', 300, 20, 600),
      (DATE '2026-10-31', 'planning template', 'https://example.com/en/templates', 'gbr', 'MOBILE', 'WEB', 1000, 100, 2000)
    ])
  ),
  property_de AS (
    SELECT * FROM UNNEST([
      STRUCT(DATE '2026-11-01' AS data_date, 'wochenplan vorlage' AS query,
        'https://example.net/de/vorlagen' AS url, 'deu' AS country,
        'MOBILE' AS device, 'WEB' AS search_type, 150 AS impressions, 15 AS clicks, 450 AS sum_position),
      (DATE '2026-11-02', 'wochenplan vorlage', 'https://example.net/de/vorlagen', 'aut', 'DESKTOP', 'WEB', 120, 6, 600),
      (DATE '2026-11-02', 'wochenplan vorlage', 'https://example.net/de/vorlagen', 'deu', 'MOBILE', 'IMAGE', 500, 35, 1000)
    ])
  ),
  property_fr AS (
    SELECT * FROM UNNEST([
      STRUCT(DATE '2026-11-01' AS data_date, 'modele planning' AS query,
        'https://example.org/fr/modeles' AS url, 'fra' AS country,
        'DESKTOP' AS device, 'WEB' AS search_type, 250 AS impressions, 20 AS clicks, 1000 AS sum_position),
      (DATE '2026-11-02', 'modele planning', 'https://example.org/fr/modeles', 'fra', 'MOBILE', 'WEB', 100, 5, 800)
    ])
  ),

  -- Preserve the original multi-property UNION ALL approach.
  combined AS (
    SELECT 'en' AS property_id, * FROM property_en
    UNION ALL
    SELECT 'de' AS property_id, * FROM property_de
    UNION ALL
    SELECT 'fr' AS property_id, * FROM property_fr
  )

SELECT
  property_id, data_date, query, url, country, device,
  SUM(impressions) AS impressions,
  SUM(clicks) AS clicks,
  SUM(sum_position) AS sum_position,
  SAFE_DIVIDE(SUM(clicks), SUM(impressions)) AS ctr,
  -- URL impression positions are zero-based in the GSC export.
  SAFE_DIVIDE(SUM(sum_position), SUM(impressions)) + 1 AS avg_position
FROM combined
CROSS JOIN settings AS s
WHERE data_date BETWEEN s.start_date AND s.end_date
  AND NULLIF(TRIM(query), '') IS NOT NULL
  AND search_type = 'WEB'
GROUP BY property_id, data_date, query, url, country, device, s.min_impressions
HAVING SUM(impressions) >= s.min_impressions
ORDER BY data_date, property_id, impressions DESC, query, url, country, device;
