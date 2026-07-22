# Introduction
Dive into the data job market! Focusing on data analyst roles, this project explores: Top Paying Jobs, In-Demand Skills, and where high demand meets high salary in data analytics.

SQL queries? Check them out: [project_sql folder](/project_sql/)

# Background
Driven by a quest to navigate the data analyst job market more effectively, this project was born from a desire to pinpoint top-paid and in-demand skills, streamlining others work to find optimal jobs.

### The question I wanted to answer through my SQL Queries were:
1. What are the top-paying data analyst jobs?
2. What skills are required for these top-paying jobs?
3. What skills are most in demand for data analysts?
4. Which skills are associated with higher salaries?
5. What are the most optimal skills to learn?

# Tools I Used
For my deep dive into the data analyst job market, I harnessed the power of several key tools:

- **SQL**: The backbone of my analysis, allowing me to query the database and unearth critical insights.
- **PostgreSQL**: The chosen database management system, ideal for handling the job posting data.
- **Visual Studio Code**: My go-to for database management and executing SQL queries.
- **Git & GitHub**: Essential for version control and sharing my SQL scripts and analysis, ensuring collaboration and project tracking.

# The Analysis
Each query for this project aimed at investigating specific aspects of the data analyst job market. Here's how I approached each question:

### 1. Top Paying Data Analyst Jobs
To identify the highest-paying roles, I filtered data analyst positions by average yearly salary and location, focusing on remote jobs. This query highlights the high paying opportunities in the field.
```sql
SELECT
    jp.job_id,
    jp.job_title,
    jp.job_location,
    jp.job_schedule_type,
    jp.salary_year_avg,
    jp.job_posted_date,
    cd.name
FROM
    job_postings_fact jp
LEFT JOIN
company_dim cd ON jp.company_id = cd.company_id
WHERE
    job_title_short = 'Data Analyst' AND
    job_location = 'Anywhere' AND
    salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC
LIMIT 10;
```
Here's the breakdown of the top data analyst jobs:
- **Wide Salary Range:** Top 10 paying data analyst roles span from $184,000 to $650,000, indicating significant salary potential in the field.
- **Diverse Employers:** Companies like SmartAsset, Meta, and AT&T are among those offering high salaries, showing a broad interest across different industries.
- **Job Hierarchy Affects Income:** Significant salary increases in the data analyst career path occur as you move from technical role to strategic leadership or high-level technical expertise.

![Top Paying Jobs](assets/top_paying_jobs.png)
*Bar Graph visualizing the salary for the top 10 salaries for data analyst; Google Gemini generated this graph from my SQL query results*

### 2. Skills For Top Paying Jobs
To understand what skills are required for the top-paying jobs, I joined the job postings with the skills data, providing insights into what employers value for high-compensation roles.

```SQL
WITH top_paying_jobs as (
    SELECT
        jp.job_id,
        jp.job_title,
        jp.salary_year_avg,
        cd.name
    FROM
        job_postings_fact jp
    LEFT JOIN company_dim cd ON jp.company_id = cd.company_id
    WHERE
        job_title_short = 'Data Analyst' AND
        job_location = 'Anywhere' AND
        salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10
)

SELECT
    top_paying_jobs.*,
    skills_dim.skills
FROM
    top_paying_jobs
INNER JOIN
    skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN
    skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY
    salary_year_avg DESC;
```
Here's the breakdown of the most demanded skills for the top 10 highest paying data analyst jobs:
- **SQL** ranks first with the highest frequency (8)
- **Python** follows closely in second highest frequency (7)
- **Tableau** follows in third highest frequency (6)

The core foundation for high-paying data roles centers on database management, analytical programming/data processing and data visualization. Other skills like **R**, **Snowflake**, **Pandas** and **Excel** show varying degrees of demand.

![Top Paying Jobs Skills](assets/top_paying_jobs_skills.png)
*Bar Graph visualizing the count of skills for the top 10 paying jobs for data analyst; Google Gemini generated this graph from my SQL query results*

### 3. In-Demand Skills for Data Analysts
This query helped identify the skills most frequently requested in job postings, directing focus to areas with high demand.

```sql
SELECT
    skills,
    COUNT(skills_job_dim.job_id) as demand_count
FROM
    job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    skills
ORDER BY
    demand_count DESC
LIMIT 10;
```
Here's the breakdown of the most demanded skills for data analysts:
- **SQL** and **Excel** ranked first and second. This confirms these skills have become the universal standard in the data industry for data processing and spreadsheet manipulation.
- **Tableau** had higher demands than **Power BI**. However these two Business Intelligence (BI) tools highlighting the importance of visual computing and dashboard creation capabilities. 

| Skills | demand_count |
| :--- | :---: |
| **SQL** | 92.628 |
| **Excel** | 67.031 |
| **Python** | 57.326 |
| **Tableau** | 46.554 |
| **Power BI** | 39.468 |

*Table of the demand for the top 5 skills in data analyst job postings*

### 4. Skills Based on Salary
Exploring the average salaries associated with different skills revealed which skills are the highest paying.

```sql
SELECT
    skills,
    ROUND(AVG(salary_year_avg),0) as avg_salary
FROM
    job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst' AND
    salary_year_avg IS NOT NULL
GROUP BY
    skills
ORDER BY
    avg_salary DESC
LIMIT 25;
```
Here's a breakdown of the results for top paying skills for Data Analysts:
- **High Premiums for Cloud Computing, Big Data and ML/AI:** Proficiency with Cloud (AWS, Azure), Big Data (Spark, Kafka) and Machine Learning (PyTorch, TensorFlow) dominate the top of the list. This demonstrates a strong trend that companies are willing to pay a premium for the ability to handle large-scale data and emerging technologies.
- **Hybrid Skills Offers Huge Benefits:** The combination of DevOps/Infrastructure (Terraform, Kubernetes) with data skills generates high salaries. This indicates a shift in the role of data analysts toward a stronger technical profile

| skills | avg_salary |
| :--- | :--- |
| svn | 400,000 |
| solidity | 179,000 |
| couchbase | 160,515 |
| datarobot | 155,486 |
| golang | 155,000 |
| mxnet | 149,000 |
| dplyr | 147,633 |
| vmware | 147,500 |
| terraform | 146,734 |
| twilio | 138,500 |

*Table of the average salary for the top 10 paying skills for data analysts*

### 5. Most Optimal Skills to Learn
Combining insights from demand and salary data, this query aimed to pinpoint skills that are both in high demand and have high salaries, offering a strategic focus for skill development.

```SQL
SELECT
    skills_dim.skills,
    COUNT(skills_job_dim.job_id) AS demand_count,
    ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary
FROM
    job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst' 
    AND salary_year_avg IS NOT NULL
GROUP BY
    skills_dim.skills
HAVING
    COUNT(skills_job_dim.job_id) > 10
ORDER BY
    demand_count DESC,
    avg_salary DESC
LIMIT 25;
```
| Skills | demand_count | avg_salary |
|---|:---:|:---:|
| **SQL** | 3,083 | 96,435 |
| **Excel** | 2,143 | 86,419 |
| **Python** | 1,840 | 101,512 |
| **Tableau** | 1,659 | 97,978 |
| **R** | 1,073 | 98,708 |
| **Power BI** | 1,044 | 92,324 |
| **SAS** | 1,000 | 93,707 |
| **Word** | 527 | 82,941 |
| **PowerPoint** | 524 | 88,316 |
| **SQL Server** | 336 | 96,191 |

*Table of the most optimal skills for data analyst sorted by salary*

Here's a breakdown of the results for optimal skills for Data Analysts:
- **Three Core Skills:** SQL, Excel, and Python dominate the market, making them a key foundation for every data analyst. SQL ranks first with 3,083 requests, confirming that database manipulation skills are a fundamental requirement for a data analyst.
- **Highest-Paying Cloud & Big Data Specialties:** High-level technical skills like Spark and Snowflake offer the highest average salaries, far surpassing traditional analytics tools.
- **Business Intelligence and Visualization Tools**: Tableau (1,659) and Power BI (1,044) recorded 2,703 demands. This confirming that the ability to visualize data using one of these two tools is an industry standard that Data Analysts must have.

# What I Learned
Throughout this project, I honed several key SQL techniques and skills:

- **Complex Query Construction**: Learning to build advanced SQL queries that combine multiple tables and employ functions like **`WITH`** clauses for temporary tables.
- **Data Aggregation**: Utilizing **`GROUP BY`** and aggregate functions like **`COUNT()`** and **`AVG()`** to summarize data effectively.
- **Analytical Thinking**: Developing the ability to translate real-world questions into actionable SQL queries that got insightful answers.

# Conclusions

### Insights
- **Remote Salaries Reach $650k:** The remote job market offers extreme compensation opportunities for experienced data analysts.
- **SQL Is a Foundational Skill:** It's the most in-demand skill and a prerequisite for accessing high-paying positions.
- **Specialization Brings a Premium:** Niche skills like SVN and Solidity provide the highest average financial returns.
- **SQL is the Best Return on Investment Strategy:** Combining the highest job volume with strong pay rates, making it a top upskilling priority.

### Closing Thoughts
Throughout this project, I not only honed my SQL analysis skills but also mapped the real needs of the data analyst job market. The key findings from this study provide a clear picture of the high-value skills that data professionals need to prioritize. Amidst intense competition, the ability to continuously learn and adapt to industry trends is key to excelling.
