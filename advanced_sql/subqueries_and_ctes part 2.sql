-- SUBQUERIES AND CTEs Part 2

/* Problem 1
Identify companies with the most diverse (unique) job titles. Use a CTE to count the number of unique job titles per company, then select companies with the
highest diversity in job titles.

Hint
- Use a CTE to count the distinct number of job titles for each company.
- After identifying the number of unique job titles per company, join this result with the company_dim table to get the company names.
- Order your final results by the number of unique job titles in descending order to highlight the companies with the highest diversity.
- Limit your results to the top 10 companies. This limit helps focus on the companies with the most significant diversity in job roles. Think about how SQL
determines which companies make it into the top 10 when there are ties in the number of unique job titles.
*/

WITH unique_job_titles as (
    SELECT
        company_id,
        COUNT(DISTINCT job_title) as unique_titles
    FROM job_postings_fact
    GROUP BY company_id
)

SELECT
    cd.name,
    u.unique_titles
FROM unique_job_titles u
INNER JOIN
    company_dim cd ON cd.company_id = u.company_id
ORDER BY
    u.unique_titles DESC
LIMIT 10;

/* Problem 2
Explore job postings by listing job id, job titles, company names, and their average salary rates, while categorizing these salaries relative to the average in their
respective countries. Include the month of the job posted date. Use CTEs, conditional logic, and date functions, to compare individual salaries with national averages.

Hint
- Define a CTE to calculate the average salary for each country. This will serve as a foundational dataset for comparison.
- Within the main query, use a CASE WHEN statement to categorize each salary as 'Above Average' or 'Below Average' based on its comparison (>) to the
country's average salary calculated in the CTE.
- To include the month of the job posting, use the EXTRACT function on the job posting date within your SELECT statement.
- Join the job postings data (job_postings_fact) with the CTE to compare individual salaries to the average. Additionally, join with the company dimension
(company_dim) table to get company names linked to each job posting. */

WITH country_avg_salary_cte as (
    SELECT
        job_country,
        AVG(salary_year_avg) as country_avg_salary
    FROM job_postings_fact
    GROUP BY job_country
)

SELECT
    jp.job_id,
    jp.job_title,
    cd.name,
    jp.salary_year_avg,
    CASE
        WHEN salary_year_avg > cas.country_avg_salary THEN 'Above Average'
        ELSE 'Below Average'
    END AS salary_category,
    EXTRACT (MONTH FROM jp.job_posted_date) as posted_month
FROM job_postings_fact jp
INNER JOIN
    country_avg_salary_cte cas ON cas.job_country = jp.job_country
INNER JOIN
    company_dim cd ON cd.company_id = jp.company_id
WHERE
    jp.salary_year_avg IS NOT NULL
ORDER BY
    posted_month;

/* Problem 3
Your goal is to calculate two metrics for each company:
1. The number of unique skills required for their job postings.
2. The highest average annual salary among job postings that require at least one skill.
Your final query should return the company name, the count of unique skills, and the highest salary. For companies with no skill-related job postings, the skill
count should be 0 and the salary should be null.

Hint
Use two Common Table Expressions (CTEs) to organize your query.

required_skills - 1st CTE:
Goal: To count the distinct skill_id for each company.
Method: Use LEFT JOIN starting from company_dim. This ensures all companies are included in your result, even if they have no job postings or required skills */

WITH required_skills AS (
    SELECT
        c.company_id,
        COUNT(DISTINCT sj.skill_id) AS unique_skill_count
    FROM company_dim c
    LEFT JOIN job_postings_fact j ON c.company_id = j.company_id -- pakai LEFT agar semua perusahaan tetap muncul
    LEFT JOIN skills_job_dim sj ON j.job_id = sj.job_id -- pakai LEFT perusahaan tanpa job/skill dapat 0
    GROUP BY
    c.company_id
)

/* max_salary - 2nd CTE:
Goal: To find the highest salary_year_avg for each company.
Constraint: This calculation must only include jobs that have at least one skill associated with them. You can achieve this by using INNER JOINs
or filtering with a WHERE clause. */

WITH max_salary AS (
    SELECT
        j.company_id,
        MAX(j.salary_year_avg) AS highest_salary
    FROM job_postings_fact j
    INNER JOIN skills_job_dim sj ON j.job_id = sj.job_id -- pakai INNER, job tanpa skill tidak dihitung
    GROUP BY j.company_id
)

-- Query Final

WITH required_skills AS (
    SELECT
        c.company_id,
        COUNT(DISTINCT sj.skill_id) AS unique_skill_count
    FROM company_dim c
    LEFT JOIN job_postings_fact j ON c.company_id = j.company_id -- pakai LEFT agar semua perusahaan tetap muncul
    LEFT JOIN skills_job_dim sj ON j.job_id = sj.job_id -- pakai LEFT perusahaan tanpa job/skill dapat 0
    GROUP BY
    c.company_id
),
max_salary AS (
    SELECT
        j.company_id,
        MAX(j.salary_year_avg) AS highest_salary
    FROM job_postings_fact j
    INNER JOIN skills_job_dim sj ON j.job_id = sj.job_id
    GROUP BY j.company_id
)

SELECT
    c.name,
    rs.unique_skill_count,
    ms.highest_salary
FROM
    company_dim c
LEFT JOIN required_skills rs ON c.company_id = rs.company_id
LEFT JOIN max_salary ms ON c.company_id = ms.company_id;