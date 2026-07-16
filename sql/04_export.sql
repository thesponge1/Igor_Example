/* 

Exports tables from 03_gold.sql to CSV files be be used in Tableau.

*/

COPY gold_layoffs_benchmark
TO 'data/processed/layoffs_benchmark.csv'
(HEADER, DELIMITER ',');

COPY gold_industry_stage_summary
TO 'data/processed/industry_stage_summary.csv'
(HEADER, DELIMITER ',');