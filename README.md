# International SEO Analytics

A compact GoogleSQL portfolio project based on my professional experience consolidating Google Search Console bulk exports across international website properties.

## Business purpose

Combine keyword and landing-page performance from separate properties into one reporting-ready table for international SEO analysis, retaining property, date, query, URL, country and device.

## Run the example

Copy [international_seo_consolidation.sql](sql/international_seo_consolidation.sql) into BigQuery Studio and run as GoogleSQL in EU. No external tables, billing setup or destination dataset is required for this inline example. The example uses fictional reserved domains and a small hand-built dataset, not actual Search Console traffic or employer data.

The source CTEs represent three non-overlapping properties. In an authorized real deployment, replace them with explicit selections of the same fields from the corresponding `searchdata_url_impression` tables. Keep property sources disjoint; combining overlapping domain and URL-prefix properties can double-count traffic.

The query preserves the original general UNION ALL and aggregation approach. It uses a consistent fixed date range and post-aggregation impression threshold, retains source property labels, and restricts results to named web queries. Anonymous queries, low-volume groups and other search types are excluded, so results are not property-wide totals.

CTR is a fraction calculated from total clicks / total impressions. Average URL position is impression-weighted, calculated as 1 + SUM(sum_position) / SUM(impressions) because the source export uses zero-based positions. Recompute these ratios from additive totals when rolling up. See [Google's export reference](https://support.google.com/webmasters/answer/12917991) and [sample queries](https://support.google.com/webmasters/answer/12917174).

## Expected sample results

With the default two-day date window and 100-impression threshold, expect 6 output rows across 3 properties, totalling 930 impressions, 86 clicks and a zero-based position sum of 2,840. The English mobile group for November 1 combines 60 and 50 impressions into 110 impressions, 10 clicks and an average position of approximately 6.36.

These are manually calculated expectations for the fictional sample. BigQuery execution has not yet been performed.

## Authorship and privacy

The business purpose and original analytical methodology come from my professional experience. The new SQL and fictional example data were prepared with ChatGPT assistance; no claim of unaided authorship or publication of former employer SQL, infrastructure identifiers or production data is made.

The project intentionally stops at multi-property consolidation and correct SEO metrics. It is not a full SEO platform.
