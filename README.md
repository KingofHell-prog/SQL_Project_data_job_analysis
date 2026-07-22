# Data Analyst Job Market Analysis (2023)

## Introduction
Welcome to my Data Analyst Job Market Analysis project! This project explores the data job market in 2023 to identify the top-paying roles, the most in-demand skills, and the optimal skill set required to maximize earning potential as a Data Analyst.

SQL Queries ? Check them out here: [project_sql_folder](/project_sql/)

---

## Background
Driven by a desire to navigate the data science landscape more effectively, this project answers critical questions for aspiring and practicing Data Analysts:
* What are the top-paying data analyst jobs?
* What skills are required for these top-paying roles?
* Which skills are most in-demand across all postings?
* Where do high demand and high salary intersect?



---

## Tools I Used
To analyze the dataset and build this project, I leveraged the following key tools:
* **SQL (PostgreSQL):** For querying, aggregating, joining tables, CTEs, and filtering job posting data.
* **VS Code:** My primary integrated development environment (IDE) for writing and executing SQL scripts.
* **Git & GitHub:** For version control and sharing my project documentation.
* **Python (Pandas, Matplotlib, Seaborn):** For data verification, summary statistics, and visual insights.

---

## The Analysis

### 1. Top-Paying Data Analyst Jobs
Identified the top 10 highest-paying remote Data Analyst roles with specified yearly salaries to understand compensation benchmarks.

```sql
-- Query 1: Retrieve top 10 highest-paying remote Data Analyst roles
SELECT 
    job_id,
    job_title,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date,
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
LIMIT 10; 
```
![Top Paying Roles](assets\1_top_paying_jobs.png)
*Bar graph visualizing the salary for the top 10 salaries for data analysts; ChatGPT generated this graph from my SQL query results*

### 2. Skills Required for Top-Paying Jobs
Analyzed the specific skill requirements for the highest-paying positions, revealing a heavy emphasis on core database querying and scripting.

```sql
-- Query 2: Identify technical skills required for top 10 highest-paying Data Analyst roles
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
    LIMIT 10
)

SELECT 
    top_paying_jobs.*,
    skills_dim.skills AS skill_name
FROM 
    top_paying_jobs
INNER JOIN skills_job_dim 
    ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim 
    ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY 
    salary_year_avg DESC;
```

![Top Paying Skills](assets\2_highest_paying_roles.png)
*Bar graph visualizing the top 10 technical skills required for the highest-paying data analyst roles; ChatGPT generated this graph from my SQL query results*

### 3. Most In-Demand Skills
Evaluated skill frequency across all Data Analyst job postings:
* **SQL** leads as the most requested skill across the board.
* **Python** and **Tableau** closely follow as essential competencies.

```sql
-- Query 3: Find top 5 most frequently requested skills across all postings
SELECT 
    skills,
    COUNT(skills_job_dim.job_id) AS demand_count
FROM 
    job_postings_fact
INNER JOIN skills_job_dim 
    ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim 
    ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE 
    job_title_short = 'Data Analyst'
GROUP BY 
    skills
ORDER BY 
    demand_count DESC
LIMIT 5;
```
| Skills | Demand Count |
| :--- | :---: |
| `sql` | 92,628 |
| `excel` | 67,031 |
| `python` | 57,326 |
| `tableau` | 46,554 |
| `power bi` | 39,468 |

*Top 5 most in-demand skills across all Data Analyst job postings by total mention volume.*

### 4. Top Skills Based on Salary
Explored which individual skills command the highest average salaries, highlighting specialized tools like **Snowflake** and cloud platforms.

```sql
-- Query 4: Calculate average yearly salary associated with each skill
SELECT 
    skills,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary
FROM 
    job_postings_fact
INNER JOIN skills_job_dim 
    ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim 
    ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE 
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
GROUP BY 
    skills
ORDER BY 
    avg_salary DESC
LIMIT 25;
```
| Skills | Average Salary ($) |
| :--- | :---: |
| `svn` | $400,000 |
| `solidity` | $179,000 |
| `couchbase` | $160,515 |
| `datarobot` | $155,486 |
| `golang` | $155,000 |
| `mxnet` | $149,000 |
| `dplyr` | $147,633 |
| `vmware` | $147,500 |
| `terraform` | $146,734 |
| `twilio` | $138,500 |
| `gitlab` | $134,126 |
| `kafka` | $129,999 |
| `puppet` | $129,820 |
| `keras` | $127,013 |
| `pytorch` | $125,226 |
| `perl` | $124,686 |

*Top highest-paying individual skills ranked by average yearly salary.*

### 5. Optimal Skills to Learn (High Demand + High Pay)
Filtered for skills with high posting volumes (>10 postings) and top-tier average pay. The optimal combination centers around:
* **SQL + Python + Tableau** combined with cloud databases and version control practices.

```sql
-- Query 5: Identify high-demand (>10 postings) and high-paying remote skills in one pass
SELECT
    skills_dim.skill_id,
    skills_dim.skills,
    COUNT(skills_job_dim.job_id) AS demand_count,
    ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim 
    ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim 
    ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = True
GROUP BY
    skills_dim.skill_id
HAVING
    COUNT(skills_job_dim.job_id) > 10
ORDER BY
    avg_salary DESC,
    demand_count DESC
LIMIT 25;
```
| Skill ID | Skills | Demand Count | Average Salary ($) |
| :---: | :--- | :---: | :---: |
| **8** | `go` | 27 | $115,320 |
| **234** | `confluence` | 11 | $114,210 |
| **97** | `hadoop` | 22 | $113,193 |
| **80** | `snowflake` | 37 | $112,948 |
| **74** | `azure` | 34 | $111,225 |
| **77** | `bigquery` | 13 | $109,654 |
| **76** | `aws` | 32 | $108,317 |
| **4** | `java` | 17 | $106,906 |
| **194** | `ssis` | 12 | $106,683 |
| **233** | `jira` | 20 | $104,918 |
| **79** | `oracle` | 37 | $104,534 |
| **185** | `looker` | 49 | $103,795 |
| **2** | `nosql` | 13 | $101,414 |

---
*High-value skills filtering for minimum demand threshold (>10 job postings) ranked by average salary.*

---
## What I Learned
Through this project, I strengthened my ability to:
* Write complex SQL queries utilizing **CTEs**, **INNER/LEFT JOINs**, and conditional aggregates.
* Optimize queries using **`HAVING`** clauses and single-pass aggregations instead of multiple CTE subqueries.
* Extract actionable business insights from unstructured job data to guide technical skill development.

---

## Conclusions
To land a high-paying Data Analyst role ($200k+), mastering basic spreadsheets is not enough. Analysts must build a strong core stack in **SQL**, **Python**, and **Tableau**, while gaining proficiency in cloud infrastructure (**AWS/Azure/Snowflake**) and Agile software development tools (**Git/Jira**).
