
-- 1. SALARY SUMMARY BY JOB ROLE
-- Purpose:
-- Compare annual and hourly salary across four job categories.
--
-- Metrics:
-- - Number of salary records
-- - Mean salary
-- - Median salary
-- - First quartile (Q1)
-- - Third quartile (Q3)
--
-- Annual and hourly salaries are kept separate.

CREATE OR REPLACE VIEW vw_dashboard_salary_by_role AS

WITH salary_data AS (

    SELECT
        job_title_short AS job_category,
        'Annual' AS salary_type,
        salary_year_avg AS salary
    FROM job_postings_fact
    WHERE job_title_short IN (
        'Business Analyst',
        'Data Analyst',
        'Data Engineer',
        'Data Scientist'
    )
    AND salary_year_avg IS NOT NULL

    UNION ALL

    SELECT
        job_title_short AS job_category,
        'Hourly' AS salary_type,
        salary_hour_avg AS salary
    FROM job_postings_fact
    WHERE job_title_short IN (
        'Business Analyst',
        'Data Analyst',
        'Data Engineer',
        'Data Scientist'
    )
    AND salary_hour_avg IS NOT NULL
)

SELECT
    job_category,
    salary_type,

    COUNT(*) AS salary_records,

    ROUND(AVG(salary)::NUMERIC, 2) AS mean_salary,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY salary)::NUMERIC,
        2
    ) AS median_salary,

    ROUND(
        PERCENTILE_CONT(0.25)
        WITHIN GROUP (ORDER BY salary)::NUMERIC,
        2
    ) AS q1_salary,

    ROUND(
        PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY salary)::NUMERIC,
        2
    ) AS q3_salary,

    ROUND(STDDEV(salary)::NUMERIC, 2) AS std_salary

FROM salary_data

GROUP BY
    job_category,
    salary_type;


-- 2. DATA ANALYST ANNUAL SALARY DISTRIBUTION
-- Purpose:
-- Show the distribution of annual salaries for Data Analyst.
--
-- Bin width: USD 10,000
-- Each row represents one salary interval.
-- Outliers are retained.

CREATE OR REPLACE VIEW vw_dashboard_da_salary_distribution AS

WITH da_salary AS (

    SELECT
        salary_year_avg AS salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
),

salary_bins AS (

    SELECT
        FLOOR(salary / 10000) * 10000 AS bin_start,
        COUNT(*) AS job_postings
    FROM da_salary
    GROUP BY
        FLOOR(salary / 10000) * 10000
)

SELECT
    bin_start,

    bin_start + 9999 AS bin_end,

    '$' || TO_CHAR(bin_start, 'FM999,999')
    || ' - $' ||
    TO_CHAR(bin_start + 9999, 'FM999,999') AS salary_range,

    job_postings

FROM salary_bins

ORDER BY
    bin_start;
