-- SUBQUERIES AND CTEs

/* Scenarios Subqueries
I only want to look at companies that don’t require a degree so I can target those specifically in my job search. 

- We want to look at companies that don’t require degrees
- Why? Search for jobs that don’t need a degree
- Order by the company name alphabetically

Query:
- Subquery creates a list of `company_id`s from the `job_postings` table
    - where there’s no degree needed/mentioned
    - when `job_no_degree_mentioned`  is `true`
- Main query uses subquery (located in the `WHERE`  clause) to get names of companies that don’t require a degree
*/

SELECT 
	name as company_name
FROM 
	company_dim 
WHERE company_id IN (
    SELECT 
			company_id 
    FROM 
			job_postings_fact 
    WHERE 
			job_no_degree_mention = true
)
ORDER BY
    name ASC;

/* Scenarios CTEs

Find the companies that have the most job openings. 

- Get the total number of job postings per company id
- Return the total number of jobs with the company name
- Order from the most job postings to the least (`DESC`)
- Why? Look at which companies have the most job posting
*/

WITH company_job_count AS (
    SELECT 
			company_id, 
			COUNT(*) AS total_jobs 
    FROM 
			job_postings_fact 
    GROUP BY 
			company_id
)
SELECT 
	company_dim.name as company_name, 
	company_job_count.total_jobs 
FROM company_dim
LEFT JOIN company_job_count ON company_dim.company_id = company_job_count.company_id
ORDER BY
    total_jobs DESC

/* Practice Problem 7
Question:
- Find the count of the number of remote job postings per skill
    - Display the top 5 skills in descending order by their demand in remote jobs
    - Include skill ID, name, and count of postings requiring the skill
    - Why? Identify the top 5 skills in demand for remote jobs

Solution:
- `remote_job_skills` CTE counts how many times each skill is associated with a remote job posting from the `job_postings` table
- The main query joins CTE with the `skills` table to get the actual skill names associated with each `skill_id`
- The result is ordered by the `skill_count` from the largest amount of skills to the least
- Use `LIMIT`; we only get the top 5 skills
*/

WITH remote_job_skills AS (
SELECT 
        sd.skill_id,
        COUNT(*) AS skill_count
    FROM 
        job_postings_fact jp
    INNER JOIN skills_job_dim sd ON jp.job_id = sd.job_id
    WHERE 
        jp.job_work_from_home = TRUE
        AND job_title = 'Data Analyst'
    GROUP BY 
        sd.skill_id
)
SELECT 
    r.skill_id,
    s.skills AS skill_name,
    r.skill_count
FROM 
    remote_job_skills r
INNER JOIN skills_dim s ON r.skill_id = s.skill_id
ORDER BY 
    r.skill_count DESC
LIMIT 5;

/* Problem 1
Identify the top 5 skills that are most frequently mentioned in job postings. Use a subquery to find the skill IDs with the highest counts in the skills_job_dim
table and then join this result with the skills_dim table to get the skill names.

Hint
- Focus on creating a subquery that identifies and ranks (ORDER BY in descending order) the top 5 skill IDs by their frequency (COUNT) of mention in job postings.
- Then join this subquery with the skills table (skills_dim) to match IDs to skill names.
*/

-- Subquery
SELECT
    skill_id,
    COUNT(*) AS total_mention
FROM    
    skills_job_dim
GROUP BY
    skill_id
ORDER BY
    skill_count DESC
LIMIT 5;

-- Into Main Query
SELECT 
    top_skills.skill_id,
    skills_dim.skills,
    top_skills.total_mention
FROM (
    SELECT
        skill_id,
        COUNT(*) AS total_mention
    FROM
        skills_job_dim
    GROUP BY
        skill_id
    ORDER BY
        total_mention DESC
    LIMIT 5
) AS top_skills
INNER JOIN
    skills_dim ON top_skills.skill_id = skills_dim.skill_id
ORDER BY
    top_skills.total_mention DESC;

-- Or
SELECT
    skills_dim.skills
FROM
    skills_dim
INNER JOIN (
    SELECT 
        skill_id,
        COUNT(job_id) AS total_mention
    FROM skills_job_dim
    GROUP BY
        skill_id
    ORDER BY
        total_mention DESC
    LIMIT 5
) AS top_skills ON skills_dim.skill_id = top_skills.skill_id
ORDER BY
    top_skills.skill_count DESC;

/* Problem 2
Determine the size category ('Small', 'Medium', or 'Large') for each company by first identifying the number of job postings they have. Use a subquery to
calculate the total job postings per company. A company is considered 'Small' if it has less than 10 job postings, 'Medium' if the number of job postings is
between 10 and 50, and 'Large' if it has more than 50 job postings. Implement a subquery to aggregate job counts per company before classifying them based on size

Hint
- Aggregate job counts per company in the subquery. This involves grouping by company and counting job postings.
- Use this subquery in the FROM clause of your main query.
- In the main query, categorize companies based on the aggregated job counts from the subquery with a CASE statement.
- The subquery prepares data (counts jobs per company), and the outer query classifies companies based on these counts.
*/

-- Subquery
SELECT 
	cd.company_id,
    cd.name,
	COUNT(*) AS total_jobs 
FROM 
	company_dim cd
INNER JOIN
    job_postings_fact j ON cd.company_id = j.company_id
GROUP BY 
	cd.company_id,
    cd.name
;

-- Main Query
SELECT
    company_id,
    name,
    CASE
        WHEN total_jobs < 10 THEN 'Small'
        WHEN total_jobs BETWEEN 10 AND 50 THEN 'Medium'
        ELSE 'Large'
    END AS size_category
FROM (
    SELECT 
	    cd.company_id,
        cd.name,
	    COUNT(*) AS total_jobs 
    FROM 
	    company_dim cd
    INNER JOIN
        job_postings_fact j ON cd.company_id = j.company_id
    GROUP BY 
	    cd.company_id,
        cd.name
);

-- Or
-- Subquery
SELECT 
	company_id, 
	COUNT(*) AS total_jobs 
FROM 
	job_postings_fact 
GROUP BY 
	company_id;

-- Main Query
SELECT
    cd.company_id,
    cd.name,
    CASE
        WHEN total_jobs < 10 THEN 'Small'
        WHEN total_jobs BETWEEN 10 AND 50 THEN 'Medium'
        ELSE 'Large'
    END AS size_category
FROM (
    SELECT 
	    company_id, 
	    COUNT(*) AS total_jobs 
    FROM 
	    job_postings_fact 
    GROUP BY 
	    company_id
) AS company_jobs
INNER JOIN
    company_dim cd ON company_jobs.company_id = cd.company_id;

/* Problem 2
Your goal is to find the names of companies that have an average salary greater than the overall average salary across all job postings.
You'll need to use two tables: company_dim (for company names) and job_postings_fact (for salary data). The solution requires using subqueries.

Hint
Think of it as needing three pieces of information:
1. The average salary for each company.
2. The single overall average salary across all jobs.
3. The names of the companies.

You'll build this query from the inside out.
*/


/* Part 1️ (Inner Subquery): Overall Average.
Goal: Get the single, overall average salary from all job postings.
Action: Write a subquery: SELECT AVG(salary_year_avg) FROM job_postings_fact.
Use: This will go inside your WHERE clause at the very end for comparison */

SELECT
    AVG(salary_year_avg) as average_salary
FROM
    job_postings_fact;

/* Part 2 (Subquery for JOIN): Average Salary Per Company.
Goal: Get the average salary for each company.
Action: Write a subquery that selects company_id and calculates AVG(salary_year_avg). You must GROUP BY company_id here.
Use: This subquery will be treated like a temporary table that you JOIN to company_dim. */

SELECT
    company_id,
    AVG(salary_year_avg)
FROM
    job_postings_fact
GROUP BY
    company_id

/* Part 3 (Main Query): Putting It All Together.
Goal: Select company names and filter them based on the averages you calculated.
Action:
1. Start with SELECT name FROM company_dim.
2. JOIN your subquery from Part 2 to the company_dim table using company_id. This connects company names to their specific average salaries.
3. Use a WHERE clause to filter the results, keeping only rows where the company's average salary (from your Part 2 subquery) is greater than the
overall average salary (your Part 1 subquery). */

SELECT
    name
FROM (
    SELECT
        company_id,
        AVG(salary_year_avg) as avg_salary_year
    FROM
        job_postings_fact
    GROUP BY
        company_id
) as company_salary
INNER JOIN
    company_dim cd ON company_salary.company_id = cd.company_id
WHERE avg_salary_year > (
    SELECT
        AVG(salary_year_avg)
    FROM
        job_postings_fact
);

-- Or (Solution from Luke Barousse)

SELECT 
    company_dim.name
FROM 
    company_dim
INNER JOIN (
    -- Subquery to calculate average salary per company
    SELECT 
        company_id, 
        AVG(salary_year_avg) AS avg_salary
    FROM job_postings_fact
    GROUP BY company_id
    ) AS company_salaries ON company_dim.company_id = company_salaries.company_id
-- Filter for companies with an average salary greater than the overall average
WHERE company_salaries.avg_salary > (
    -- Subquery to calculate the overall average salary
    SELECT AVG(salary_year_avg)
    FROM job_postings_fact
);