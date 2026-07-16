/*

Gold layer: benchmarking metrics.
Question I am answering: 
"how does this layoff event compare to its peer (Industyr and Stage) group?" 

Created 2 tables, a benchmark and a summary to use as the foundation for the dashboard.

*/


REPLACE TABLE gold_layoffs_benchmark AS
SELECT
    company,
    hq_city,
    country,
    industry,
    stage,
    layoff_date,
    laid_off_count,
    pct_laid_off,
    funds_raised_mm,

    -- Peer group medians, computed independently of any single row
    median(pct_laid_off) OVER (PARTITION BY industry)         AS industry_median_pct,
    median(pct_laid_off) OVER (PARTITION BY industry, stage)  AS peer_group_median_pct,

    -- Where this event ranks in severity within its industry (0 = mildest, 1 = most severe)
    percent_rank() OVER (
        PARTITION BY industry
        ORDER BY pct_laid_off
    )                                                          AS industry_percentile_rank,

    -- How many comparable events exist to benchmark against
    count(*) OVER (PARTITION BY industry, stage)               AS peer_group_size,

    -- Simple flag for dashboard filtering/highlighting
    pct_laid_off > median(pct_laid_off) OVER (PARTITION BY industry, stage) AS above_peer_median
FROM silver_layoffs
WHERE pct_laid_off IS NOT NULL;


-- A second gold table: sector-level rollup for an "industry overview" view,
-- so the dashboard isn't only ever framed around one company at a time.
REPLACE TABLE gold_industry_stage_summary AS
SELECT
    industry,
    stage,
    count(*)                AS event_count,
    median(pct_laid_off)     AS median_pct_laid_off,
    sum(laid_off_count)      AS total_laid_off,
    min(layoff_date)         AS earliest_event,
    max(layoff_date)         AS latest_event
FROM silver_layoffs
GROUP BY industry, stage;