/* 

Bronze layer: raw ingestion, no transformation.
Loads the CSV output from raw data
Usually this would be the python code but I wanted to just create a CSV file to 
get things moving quicker.

*/

CREATE OR REPLACE TABLE bronze_layoffs AS
SELECT *
FROM read_csv_auto('data/raw/layoffs_raw.csv', header = true, all_varchar = true);