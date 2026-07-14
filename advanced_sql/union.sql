-- UNION


/* Practice Problem 8
Find job postings from the first quarter that have a salary greater than $70k
- Combine job posting tables from the first quarter of 2023 (Jan-Mar)
- Gets job postings with an average yearly salary > $70k */

SELECT
    q1_posting.job_title_short,
    q1_posting.job_location,
    q1_posting.job_via,
    q1_posting.job_posted_date::DATE
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) as q1_posting
WHERE
    salary_year_avg > 70000 AND
    job_title_short = 'Data Analyst'
ORDER BY
    job_posted_date;

/* Problem 1

Problem Statement
- Create a unified query categorizing job postings into two groups: those With Salary Info and those Without Salary Info.
- Return job_id, job_title, and a new column named salary_info.

Custom Field Explained
- The Concept: You need to create a "label" column that doesn't exist in the original table.
- How-To: In your SELECT statement, simply type a string in quotes followed by an alias (e.g., 'My Label' AS new_column_name).
- Example: To label a row "Active", you would write: SELECT id, 'Active' AS status FROM table.

Hint
- Union All: Use UNION ALL to combine results from two distinct queries.
- Query 1 (With Salary): Filter where salary_year_avg OR salary_hour_avg is not null.
    Label: Create a column 'With Salary Info' AS salary_info.
- Query 2 (No Salary): Filter where salary_year_avg AND salary_hour_avg are null.
    Label: Create a column 'Without Salary Info' AS salary_info */

-- Query 1
SELECT
    job_id,
    job_title,
    'With Salary Info' as salary_info
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NOT NULL
    OR salary_hour_avg IS NOT NULL;

-- Query 2
SELECT
    job_id,
    job_title,
    'Without Salary Info' as salary_info
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NULL
    AND salary_hour_avg IS NULL;

-- Union
SELECT
    job_id,
    job_title,
    'With Salary Info' as salary_info
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NOT NULL
    OR salary_hour_avg IS NOT NULL

UNION ALL

SELECT
    job_id,
    job_title,
    'Without Salary Info' as salary_info
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NULL
    AND salary_hour_avg IS NULL;

/* Problem 2
Problem Statement
Retrieve the job id, job title short, job location, job via, skill and skill type for each job posting from the first quarter (January to March). Using a subquery
to combine job postings from the first quarter (these tables were created in the Advanced Section - Practice Problem 6 Video) Only include postings with an
average yearly salary greater than $70,000.

Hint
- Use UNION ALL to combine job postings from January, February, and March into a single dataset.
- Apply a LEFT JOIN to include skills information, allowing for job postings without associated skills to be included.
- Filter the results to only include job postings with an average yearly salary above $70,000 */

SELECT
    q1.job_id,
    q1.job_title_short,
    q1.job_location,
    q1.job_via,
    sd.skills,
    sd.type
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) as q1
LEFT JOIN skills_job_dim sj ON q1.job_id = sj.job_id
LEFT JOIN skills_dim sd ON sj.skill_id = sd.skill_id
WHERE salary_year_avg > 70000;

/* Problem 3
Problem Statement
Analyze the monthly demand for skills by counting the number of job postings for each skill in the first quarter (January to March), utilizing data from separate
tables for each month. Ensure to include skills from all job postings across these months. The tables for the first quarter job postings were created in
Practice Problem 6.

Hint
- Use UNION ALL to combine job postings from January, February, and March into a consolidated dataset.
- Apply the EXTRACT function to obtain the year and month from job posting dates, even though the month will be implicitly known from the source table.
- Group the combined results by skill to summarize the total postings for each skill across the first quarter.
- Join with the skills dimension table to match skill IDs with skill names. */

WITH quarter_jobs AS (
    SELECT 
        job_id,
        EXTRACT(YEAR FROM job_posted_date) AS year,
        EXTRACT(MONTH FROM job_posted_date) AS month
    FROM january_jobs
    UNION ALL
    SELECT 
        job_id,
        EXTRACT(YEAR FROM job_posted_date) AS year,
        EXTRACT(MONTH FROM job_posted_date) AS month
    FROM february_jobs
    UNION ALL
    SELECT 
        job_id,
        EXTRACT(YEAR FROM job_posted_date) AS year,
        EXTRACT(MONTH FROM job_posted_date) AS month
    FROM march_jobs
)

SELECT 
    sd.skills,
    qj.year,
    qj.month,
    COUNT(*) AS posting_count
FROM quarter_jobs qj
INNER JOIN skills_job_dim sjd ON qj.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
GROUP BY sd.skills, qj.year, qj.month
ORDER BY sd.skills, qj.year, qj.month;

-- OR Luke Barousse's solution

-- CTE for combining job postings from January, February, and March
WITH combined_job_postings AS (
    SELECT job_id, job_posted_date
    FROM january_jobs
    UNION ALL
    SELECT job_id, job_posted_date
    FROM february_jobs
    UNION ALL
    SELECT job_id, job_posted_date
    FROM march_jobs
),
-- CTE for calculating monthly skill demand based on the combined postings
monthly_skill_demand AS (
    SELECT
        skills_dim.skills,  
        EXTRACT(YEAR FROM combined_job_postings.job_posted_date) AS year,  
        EXTRACT(MONTH FROM combined_job_postings.job_posted_date) AS month,  
        COUNT(combined_job_postings.job_id) AS postings_count 
    FROM
        combined_job_postings
    INNER JOIN skills_job_dim ON combined_job_postings.job_id = skills_job_dim.job_id  
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id  
    GROUP BY
        skills_dim.skills, 
        year, 
        month
)
-- Main query to display the demand for each skill during the first quarter
SELECT
    skills,  
    year,  
    month,  
    postings_count 
FROM
    monthly_skill_demand
ORDER BY
    skills, 
    year,
    month;  