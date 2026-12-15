# International SEO Analytics

A compact GoogleSQL portfolio project based on my professional experience consolidating Google Search Console bulk exports across multiple brands.

## Business purpose

Create a lean historical SEO reporting table from multiple brands' standardized URL-level exports. Retain the brand/property, reporting date, query, URL, country and device, and aggregate additive metrics consistently. The professional workflow also consolidated separately configured localized properties; the portfolio example simplifies this to one property per fictional brand.

## Run the example

Copy [international_seo_consolidation.sql](sql/international_seo_consolidation.sql) into BigQuery Studio and run as GoogleSQL in EU. No external tables or destination dataset is required. The three source CTEs use hand-built fictional data and reserved example domains, not actual Search Console traffic or employer data.

The example uses a fixed reporting date (November 2, 2026) for reproducibility. It combines source rows with UNION ALL, aggregates once at the reporting grain, and retains named web queries with at least 100 daily impressions per reporting group for brands A and B. Brand C has no minimum threshold, demonstrating the retention of low-volume queries for a smaller or B2B brand. The threshold is a reporting choice to manage stored volume, not a Google requirement or a measure of keyword value.

## Production workflow

- Replace the three source CTEs with explicit selections of data_date, query, url, country, device, search_type, impressions, clicks and sum_position from authorized `searchdata_url_impression` exports in the same BigQuery location. Use one label per brand; avoid overlapping property scopes and duplicate source tables.
- Use `DATE_SUB(CURRENT_DATE('America/Los_Angeles'), INTERVAL 3 DAY)` as the reporting date. D-3 is a conservative operational buffer, not a guaranteed export SLA. Verify export availability for every source using ExportLog before appending.
- Append the completed reporting day once to a historical table, preferably partitioned by data_date. For reruns or corrected exports, replace the affected day's rows rather than append duplicates. This example only returns a daily batch; it does not create a destination table or automate writes.

CTR is a fraction calculated from total clicks / total impressions. Average URL position is impression-weighted: 1 + SUM(sum_position) / SUM(impressions), because the export uses zero-based positions. Recompute ratios from additive totals when rolling up. Excluding anonymous queries, non-web searches and low-volume groups means retained results are not property-wide organic search totals. See [Google's export reference](https://support.google.com/webmasters/answer/12917991), [sample queries](https://support.google.com/webmasters/answer/12917174) and [export monitoring](https://support.google.com/webmasters/answer/12919198).

## Expected sample results

With the default reporting date and thresholds, expect 5 output rows across 3 properties, totalling 542 impressions, 53 clicks and a zero-based position sum of 2,426. Brand A's mobile planning-template group combines 60 and 50 impressions into 110 impressions and 10 clicks; its separate 90-impression group is excluded. Brand C's 12-impression group is retained.

These are manually calculated expectations for the fictional sample. BigQuery execution has not yet been performed.

## Authorship and privacy

The business purpose and original analytical methodology come from my professional experience. The new SQL and fictional example data were prepared with ChatGPT assistance; no claim of unaided authorship or publication of former employer SQL, infrastructure identifiers or production data is made.

The project intentionally stops at multi-brand daily consolidation and correct SEO metrics. It is not a full SEO platform.
