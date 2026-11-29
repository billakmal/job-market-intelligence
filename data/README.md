# Dataset Documentation

This folder contains documentation related to the dataset used in the Job Market Intelligence project.

The raw dataset is not included in this repository due to its size. Users must download the original dataset separately before running the analysis.

## Data Source

- **Dataset:** Data Jobs Dataset
- **Source:** [Luke Barousse – SQL Data Analytics Course](https://lukeb.co/sql_project_csvs)
- **Platform:** Google Drive
- **Coverage:** Data-related job postings
- **Dataset size:** Approximately 788,000 job postings

## Database Structure

The dataset is organized into four main tables:

| Table | Description |
|---|---|
| `job_postings_fact` | Contains job posting information, including job title, location, employment type, salary, and posting date. |
| `company_dim` | Contains company information associated with job postings. |
| `skills_dim` | Contains the list of skills identified in job postings. |
| `skills_job_dim` | Maps job postings to their required skills. |

These tables are connected through relational keys and are used to support job demand, salary, and skill analysis.

## Data Preparation

Before conducting the analysis, the dataset was imported into PostgreSQL.

The following steps were performed:

1. Download the dataset from the original source.
2. Import the CSV files into PostgreSQL.
3. Verify table row counts and column structures.
4. Check missing values, duplicate records, and table relationships.
5. Prepare the database for SQL analysis and Python exploration.

## Notes

- Raw CSV files are intentionally excluded from this repository.
- The database must be prepared locally before executing the SQL queries.
- Database connection credentials should be configured through environment variables and must not be committed to GitHub.

