-- DATE FUNCTIONS

-- Practice Problem 6
-- Create 3 tables: Jan 2023 Jobs, Feb 2023 Jobs, Mar 2023 Jobs

-- January
CREATE TABLE january_jobs as
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT (MONTH FROM job_posted_date) = 1;

-- February
CREATE TABLE february_jobs as
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT (MONTH FROM job_posted_date) = 2;

-- March
CREATE TABLE march_jobs as
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT (MONTH FROM job_posted_date) = 3;

/* Problem 1
Find the average salary both yearly (salary_year_avg) and hourly (salary_hour_avg) for job postings using the job_postings_fact table that were posted after June 1, 2023.
Group the results by job schedule type. Order by the job_schedule_type in ascending order.

Hint:
- Calculate average salaries by using the AVG function on both salary_year_avg and salary_hour_avg.
- Filter postings with WHERE for dates after June 1, 2023,
- Group the results with job_schedule_type.
- Use job_schedule_type for ORDER BY
*/

SELECT
    job_schedule_type,
    AVG(salary_year_avg) AS avg_yearly_salary,
    AVG(salary_hour_avg) AS avg_yearly_hourly
FROM
    job_postings_fact
WHERE
    job_posted_date:: DATE > '2023-06-01'
GROUP BY
    job_schedule_type
ORDER BY
    job_schedule_type;

/* Problem 2
Count the number of job postings for each month, adjusting the job_posted_date to be in 'America/New_York' time zone before extracting the month.
Assume the job_posted_date is stored in UTC. Group by and order by the month.

Hint
- Use the EXTRACT(MONTH FROM ...) function to get the month from job_posted_date and wihtin this EXTRACT convert it to the 'America/New_York' time zone using AT TIME ZONE
(don’t forget to assume default is in ‘UTC’).
- COUNT the number of job postings
- GROUP BY the extracted month
- ORDER BY the month
*/

SELECT
    COUNT(job_id) AS job_posted_count,
    EXTRACT (MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'America/New York') as job_posted_month
FROM
    job_postings_fact
GROUP BY
    job_posted_month
ORDER BY
    job_posted_month;

/* Problem 3
Find companies (include company name) that have posted jobs offering health insurance, where these postings were made in the second quarter of 2023.
Use date extraction to filter by quarter. And order by the job postings count from highest to lowest.

Hint
- Join job_postings_fact and company_dim on company_id to match jobs to companies.
- Use the WHERE clause to filter for jobs with job_health_insurance column.
- Use EXTRACT(QUARTER FROM job_posted_date) to filter for postings in the second quarter.
- Group results by company_name.
- Count the number of job postings per company with COUNT(job_id).
- Use HAVING to include only companies with at least one job posting.
- ORDER BY the job postings count in descending order to get highest → lowest.
*/

SELECT
    c.name,
    COUNT(j.job_id) as job_posting_count
FROM
    job_postings_fact as j
INNER JOIN
    company_dim as c ON j.company_id = c.company_id
WHERE
    j.job_health_insurance = TRUE
    AND EXTRACT (QUARTER FROM j.job_posted_date) = 2
    AND EXTRACT (YEAR FROM j.job_posted_date) = 2023
GROUP BY
    c.name
HAVING
    COUNT(j.job_id) >= 1
ORDER BY
    job_posting_count DESC;
