-- HR Workforce Intelligence & Employee Retention Analysis
-- SQL Server syntax. Load HR_Data into dbo.EmployeeData before running.
-- Synthetic portfolio dataset only.

-- 1. Overall workforce and attrition KPIs
SELECT
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    SUM(CASE WHEN Attrition = 'No' THEN 1 ELSE 0 END) AS retained_employees,
    CAST(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*), 0) AS DECIMAL(6,2)) AS attrition_rate_pct
FROM dbo.EmployeeData;

-- 2. Department-level attrition: compare rates, not only exit counts
SELECT
    Department,
    COUNT(*) AS employee_count,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    CAST(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*), 0) AS DECIMAL(6,2)) AS attrition_rate_pct
FROM dbo.EmployeeData
GROUP BY Department
ORDER BY attrition_rate_pct DESC;

-- 3. Overtime and attrition association
SELECT
    OverTime,
    COUNT(*) AS employee_count,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    CAST(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*), 0) AS DECIMAL(6,2)) AS attrition_rate_pct
FROM dbo.EmployeeData
GROUP BY OverTime
ORDER BY attrition_rate_pct DESC;

-- 4. Job satisfaction and attrition
SELECT
    JobSatisfaction,
    COUNT(*) AS employee_count,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    CAST(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*), 0) AS DECIMAL(6,2)) AS attrition_rate_pct
FROM dbo.EmployeeData
GROUP BY JobSatisfaction
ORDER BY CASE JobSatisfaction
    WHEN 'Low' THEN 1 WHEN 'Medium' THEN 2
    WHEN 'High' THEN 3 WHEN 'Very High' THEN 4 ELSE 5 END;

-- 5. Age-band analysis
SELECT
    CASE
        WHEN Age BETWEEN 21 AND 29 THEN '21-29'
        WHEN Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN Age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50-60'
    END AS age_band,
    COUNT(*) AS employee_count,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    CAST(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*), 0) AS DECIMAL(6,2)) AS attrition_rate_pct
FROM dbo.EmployeeData
GROUP BY CASE
    WHEN Age BETWEEN 21 AND 29 THEN '21-29'
    WHEN Age BETWEEN 30 AND 39 THEN '30-39'
    WHEN Age BETWEEN 40 AND 49 THEN '40-49'
    ELSE '50-60' END
ORDER BY age_band;

-- 6. Retention investigation shortlist (descriptive, not predictive)
SELECT
    Department, JobRole, OverTime, JobSatisfaction,
    COUNT(*) AS employees_in_segment,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    CAST(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
         / NULLIF(COUNT(*), 0) AS DECIMAL(6,2)) AS attrition_rate_pct
FROM dbo.EmployeeData
GROUP BY Department, JobRole, OverTime, JobSatisfaction
HAVING COUNT(*) >= 30
ORDER BY attrition_rate_pct DESC;
