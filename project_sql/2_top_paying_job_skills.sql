-- Query 2: Identify the specific technical skills required for the top 10 highest-paying Data Analyst roles

WITH top_paying_jobs AS (
    SELECT 
        job_id,
        job_title,
        salary_year_avg,
        name AS company_name
    FROM 
        job_postings_fact
    LEFT JOIN company_dim 
        ON job_postings_fact.company_id = company_dim.company_id
    WHERE 
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    ORDER BY 
        salary_year_avg DESC
    LIMIT 10 )

SELECT 
    top_paying_jobs.*,
    skills_dim.skills AS skill_name
FROM
    top_paying_jobs
INNER JOIN
    skills_job_dim ON
    top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN
    skills_dim ON
    skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY
    salary_year_avg DESC;

/*Top-Paying Data Analyst Skills (2023)
Core Stack - 
SQL: 100% (8/8 jobs) — Mandatory foundation.
Python: 87.5% (7/8 jobs) — Primary scripting tool.
Tableau: 75.0% (6/8 jobs) — Leading BI tool (outpaces Power BI at 25%).
R: 50.0% (4/8 jobs) — Statistical analysis.

Takeaway
Top-paying roles ($200k+) require SQL + Python + Tableau paired with cloud engineering and Agile practices.*/
