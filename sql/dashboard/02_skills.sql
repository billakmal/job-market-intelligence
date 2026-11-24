
-- 1. TOP SKILLS FOR DATA ANALYST
-- Purpose:
-- Identify the most demanded skills for Data Analyst roles.
-- Percentage denominator: all Data Analyst job postings.

CREATE OR REPLACE VIEW vw_dashboard_da_top_skills AS

WITH da_jobs AS (
    SELECT DISTINCT
        job_id
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

total_da_jobs AS (
    SELECT COUNT(*) AS total_jobs
    FROM da_jobs
),

normalized_skills AS (
    SELECT DISTINCT
        sj.job_id,
        LOWER(TRIM(s.skills)) AS skill
    FROM skills_job_dim sj
    JOIN skills_dim s
        ON sj.skill_id = s.skill_id
    JOIN da_jobs d
        ON sj.job_id = d.job_id
    WHERE s.skills IS NOT NULL
)

SELECT
    ns.skill,
    COUNT(DISTINCT ns.job_id) AS total_postings,
    ROUND(
        COUNT(DISTINCT ns.job_id) * 100.0
        / NULLIF(td.total_jobs, 0),
        2
    ) AS percentage_of_da_jobs

FROM normalized_skills ns
CROSS JOIN total_da_jobs td

GROUP BY
    ns.skill,
    td.total_jobs

ORDER BY
    total_postings DESC;


-- 2. SKILL DEMAND BY JOB CATEGORY
-- Purpose:
-- Compare skill demand across Business Analyst, Data Analyst,
-- Data Engineer, and Data Scientist.
--
-- Percentage denominator: all job postings within each category.
-- A job posting may contain multiple skills.

CREATE OR REPLACE VIEW vw_dashboard_skill_by_category AS

WITH job_categories AS (
    SELECT DISTINCT
        job_id,
        job_title_short
    FROM job_postings_fact
    WHERE job_title_short IN (
        'Business Analyst',
        'Data Analyst',
        'Data Engineer',
        'Data Scientist'
    )
),

category_totals AS (
    SELECT
        job_title_short,
        COUNT(DISTINCT job_id) AS total_jobs
    FROM job_categories
    GROUP BY job_title_short
),

normalized_skills AS (
    SELECT DISTINCT
        sj.job_id,
        LOWER(TRIM(s.skills)) AS skill
    FROM skills_job_dim sj
    JOIN skills_dim s
        ON sj.skill_id = s.skill_id
    WHERE s.skills IS NOT NULL
),

selected_skills AS (
    SELECT
        job_id,
        skill
    FROM normalized_skills
    WHERE skill IN (
        'aws',
        'azure',
        'excel',
        'power bi',
        'python',
        'r',
        'spark',
        'sql',
        'tableau'
    )
),

skill_counts AS (
    SELECT
        jc.job_title_short,
        ss.skill,
        COUNT(DISTINCT jc.job_id) AS total_postings
    FROM job_categories jc
    JOIN selected_skills ss
        ON jc.job_id = ss.job_id
    GROUP BY
        jc.job_title_short,
        ss.skill
)

SELECT
    sc.job_title_short,
    sc.skill,
    sc.total_postings,
    ct.total_jobs,
    ROUND(
        sc.total_postings * 100.0
        / NULLIF(ct.total_jobs, 0),
        2
    ) AS percentage_of_category_jobs

FROM skill_counts sc
JOIN category_totals ct
    ON sc.job_title_short = ct.job_title_short

ORDER BY
    sc.skill,
    sc.job_title_short;


-- 3. DATA ANALYST SKILL COMBINATIONS
-- Purpose:
-- Identify the most frequently occurring pairs of skills
-- within Data Analyst job postings.
--
-- Percentage denominator: all Data Analyst job postings.
-- Each pair is counted once per job posting.

CREATE OR REPLACE VIEW vw_dashboard_da_skill_combinations AS

WITH da_jobs AS (
    SELECT DISTINCT
        job_id
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

total_da_jobs AS (
    SELECT COUNT(*) AS total_jobs
    FROM da_jobs
),

normalized_skills AS (
    SELECT DISTINCT
        sj.job_id,
        LOWER(TRIM(s.skills)) AS skill
    FROM skills_job_dim sj
    JOIN skills_dim s
        ON sj.skill_id = s.skill_id
    JOIN da_jobs d
        ON sj.job_id = d.job_id
    WHERE s.skills IS NOT NULL
),

skill_pairs AS (
    SELECT
        a.job_id,
        a.skill AS skill_1,
        b.skill AS skill_2
    FROM normalized_skills a
    JOIN normalized_skills b
        ON a.job_id = b.job_id
       AND a.skill < b.skill
),

pair_counts AS (
    SELECT
        skill_1,
        skill_2,
        COUNT(DISTINCT job_id) AS total_postings
    FROM skill_pairs
    GROUP BY
        skill_1,
        skill_2
)

SELECT
    pc.skill_1,
    pc.skill_2,
    pc.total_postings,
    ROUND(
        pc.total_postings * 100.0
        / NULLIF(td.total_jobs, 0),
        2
    ) AS percentage_of_da_jobs

FROM pair_counts pc
CROSS JOIN total_da_jobs td

ORDER BY
    total_postings DESC;

