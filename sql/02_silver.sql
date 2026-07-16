/*
Silver layer: cleaned and standardized.

Location HQ stripped down to just the city.
Industry and Stage blank values changed to 'Unknown' 
# Laid Off and % blanks turned into NULLS rather than 0
AI blanks transfomed to 'Unspecified'
*/

REPLACE TABLE silver_layoffs AS
SELECT
    "Company"                                      AS company,
    trim(split_part("Location HQ", ',', 1))         AS hq_city,
    nullif("Country", '')                           AS country,
    coalesce(nullif("Industry", ''), 'Unknown')     AS industry,
    coalesce(nullif("Stage", ''), 'Unknown')        AS stage,
    try_cast("# Laid Off" AS INTEGER)               AS laid_off_count,
    try_cast("%" AS DOUBLE)                         AS pct_laid_off,
    try_cast("Date" AS DATE)                        AS layoff_date,
    try_cast("$ Raised (mm)" AS DOUBLE)             AS funds_raised_mm,
    nullif("Source", '')                            AS source_url,
    coalesce(nullif("AI", ''), 'Unspecified')       AS ai_related
FROM bronze_layoffs
WHERE "Company" IS NOT NULL AND "Company" != '';