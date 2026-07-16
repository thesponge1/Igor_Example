# Layoffs Benchmarking Pipeline

This project pulls real tech layoff data and turns it into a benchmarking dashboard: given a company, how does its layoff activity compare to others in its industry and funding stage?

I built it to demonstrate an example of data engineering I have experince with: pulling data from a source, modeling it properly, and then using that data in Tableau

I am following a structure that I was used to for data engineering with is the medallion architecture where I use python to pull the data, and then sql to clean and transform the data.

## Data source

Pulled from [layoffs.fyi](https://layoffs.fyi/), which is free (in case you were worried)