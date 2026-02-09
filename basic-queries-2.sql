-- SQL Queries - Finding Nth Highest Salaries
-- Created: February 9, 2026
-- Purpose: Queries to find 2nd highest, 3rd highest, and nth highest salaries

-- ========================================
-- Query 1: Find 2nd Highest Salary
-- ========================================

-- Input: Table "employees"
/*
employees table:
+----+----------+------------+--------+
| id | name     | department | salary |
+----+----------+------------+--------+
| 1  | John     | IT         | 75000  |
| 2  | Sarah    | HR         | 65000  |
| 3  | Mike     | Finance    | 80000  |
| 4  | Emily    | IT         | 90000  |
| 5  | David    | HR         | 70000  |
| 6  | Lisa     | Finance    | 85000  |
| 7  | Tom      | IT         | 95000  |
+----+----------+------------+--------+
*/

-- Method 1: Using LIMIT and OFFSET (MySQL, PostgreSQL)
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;

-- Method 2: Using subquery with MAX
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Method 3: Using ROW_NUMBER() window function
SELECT salary AS second_highest_salary
FROM (
    SELECT salary, 
           ROW_NUMBER() OVER (ORDER BY salary DESC) as rank
    FROM employees
) ranked
WHERE rank = 2;

-- Method 4: Using DENSE_RANK() - better when there are duplicate salaries
SELECT DISTINCT salary AS second_highest_salary
FROM (
    SELECT salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) as dense_rank
    FROM employees
) ranked
WHERE dense_rank = 2;

-- Method 5: Using NOT IN (less efficient)
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary NOT IN (SELECT MAX(salary) FROM employees);

-- Output:
/*
+----------------------+
| second_highest_salary|
+----------------------+
| 90000                |
+----------------------+

Note: Salaries in descending order: 95000, 90000, 85000, 80000, 75000, 70000, 65000
*/


-- ========================================
-- Query 2: Find 3rd Highest Salary
-- ========================================

-- Input: Same "employees" table
/*
employees table:
+----+----------+------------+--------+
| id | name     | department | salary |
+----+----------+------------+--------+
| 1  | John     | IT         | 75000  |
| 2  | Sarah    | HR         | 65000  |
| 3  | Mike     | Finance    | 80000  |
| 4  | Emily    | IT         | 90000  |
| 5  | David    | HR         | 70000  |
| 6  | Lisa     | Finance    | 85000  |
| 7  | Tom      | IT         | 95000  |
+----+----------+------------+--------+
*/

-- Method 1: Using LIMIT and OFFSET
SELECT DISTINCT salary AS third_highest_salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 2;

-- Method 2: Using subquery approach
SELECT MAX(salary) AS third_highest_salary
FROM employees
WHERE salary < (
    SELECT MAX(salary) 
    FROM employees 
    WHERE salary < (SELECT MAX(salary) FROM employees)
);

-- Method 3: Using ROW_NUMBER()
SELECT salary AS third_highest_salary
FROM (
    SELECT salary,
           ROW_NUMBER() OVER (ORDER BY salary DESC) as rank
    FROM employees
) ranked
WHERE rank = 3;

-- Method 4: Using DENSE_RANK() - recommended for duplicate handling
SELECT DISTINCT salary AS third_highest_salary
FROM (
    SELECT salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) as dense_rank
    FROM employees
) ranked
WHERE dense_rank = 3;

-- Method 5: Generic Nth highest using CTE (N=3)
WITH RankedSalaries AS (
    SELECT DISTINCT salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) as salary_rank
    FROM employees
)
SELECT salary AS third_highest_salary
FROM RankedSalaries
WHERE salary_rank = 3;

-- Output:
/*
+----------------------+
| third_highest_salary |
+----------------------+
| 85000                |
+----------------------+

Note: Salaries in descending order: 95000, 90000, 85000, 80000, 75000, 70000, 65000
*/


-- ========================================
-- Query 3: Find 2nd Highest Salary in Each Department
-- ========================================

-- Input: Table "employees" with departments
/*
employees table:
+----+----------+------------+--------+
| id | name     | department | salary |
+----+----------+------------+--------+
| 1  | John     | IT         | 75000  |
| 2  | Sarah    | HR         | 65000  |
| 3  | Mike     | Finance    | 80000  |
| 4  | Emily    | IT         | 90000  |
| 5  | David    | HR         | 70000  |
| 6  | Lisa     | Finance    | 85000  |
| 7  | Tom      | IT         | 95000  |
| 8  | Alice    | Finance    | 92000  |
| 9  | Bob      | HR         | 60000  |
| 10 | Carol    | IT         | 88000  |
+----+----------+------------+--------+
*/

-- Method 1: Using DENSE_RANK() partitioned by department
SELECT department, salary AS second_highest_salary
FROM (
    SELECT department, 
           salary,
           DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) as rank
    FROM employees
) ranked
WHERE rank = 2;

-- Method 2: Using ROW_NUMBER() with PARTITION BY
SELECT department, salary AS second_highest_salary
FROM (
    SELECT DISTINCT department, 
           salary,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) as row_num
    FROM (SELECT DISTINCT department, salary FROM employees) as distinct_salaries
) ranked
WHERE row_num = 2;

-- Method 3: Using correlated subquery
SELECT DISTINCT e1.department, e1.salary AS second_highest_salary
FROM employees e1
WHERE 1 = (
    SELECT COUNT(DISTINCT e2.salary)
    FROM employees e2
    WHERE e2.department = e1.department 
    AND e2.salary > e1.salary
);

-- Method 4: With employee names
SELECT e.department, e.name, e.salary
FROM (
    SELECT department, 
           name,
           salary,
           DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) as salary_rank
    FROM employees
) e
WHERE salary_rank = 2
ORDER BY department, salary DESC;

-- Method 5: Using CTE for better readability
WITH DepartmentRankedSalaries AS (
    SELECT 
        department,
        salary,
        DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) as salary_rank
    FROM employees
)
SELECT 
    department,
    salary AS second_highest_salary
FROM DepartmentRankedSalaries
WHERE salary_rank = 2
ORDER BY department;

-- Output:
/*
Result 1 (Department-wise 2nd highest):
+------------+----------------------+
| department | second_highest_salary|
+------------+----------------------+
| Finance    | 85000                |
| HR         | 65000                |
| IT         | 90000                |
+------------+----------------------+

Result 2 (With employee names):
+------------+-------+--------+
| department | name  | salary |
+------------+-------+--------+
| Finance    | Lisa  | 85000  |
| HR         | Sarah | 65000  |
| IT         | Emily | 90000  |
+------------+-------+--------+

Breakdown by department:
- Finance: 92000 (Alice), 85000 (Lisa), 80000 (Mike)
- HR: 70000 (David), 65000 (Sarah), 60000 (Bob)
- IT: 95000 (Tom), 90000 (Emily), 88000 (Carol), 75000 (John)
*/


-- ========================================
-- BONUS: Generic Nth Highest Salary Function/Query
-- ========================================

-- Find any Nth highest salary (change N value)
-- Example: N = 4 for 4th highest salary
WITH RankedSalaries AS (
    SELECT DISTINCT salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) as salary_rank
    FROM employees
)
SELECT salary AS nth_highest_salary
FROM RankedSalaries
WHERE salary_rank = 4;  -- Change this number for different N

-- Generic Nth highest per department
WITH DepartmentRankedSalaries AS (
    SELECT 
        department,
        salary,
        DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) as salary_rank
    FROM employees
)
SELECT 
    department,
    salary AS nth_highest_salary
FROM DepartmentRankedSalaries
WHERE salary_rank = 3  -- Change this number for different N
ORDER BY department;


-- ========================================
-- Query 4: Find Bottom 2 Salaries
-- ========================================

-- Input: Table "employees"
/*
employees table:
+----+----------+------------+--------+
| id | name     | department | salary |
+----+----------+------------+--------+
| 1  | John     | IT         | 75000  |
| 2  | Sarah    | HR         | 65000  |
| 3  | Mike     | Finance    | 80000  |
| 4  | Emily    | IT         | 90000  |
| 5  | David    | HR         | 70000  |
| 6  | Lisa     | Finance    | 85000  |
| 7  | Tom      | IT         | 95000  |
| 8  | Alice    | Finance    | 92000  |
| 9  | Bob      | HR         | 60000  |
| 10 | Carol    | IT         | 88000  |
+----+----------+------------+--------+
*/

-- Method 1: Using ORDER BY ASC with LIMIT (Simple and efficient)
SELECT DISTINCT salary
FROM employees
ORDER BY salary ASC
LIMIT 2;

-- Method 2: Using DENSE_RANK() with ASC order (Better for flexibility)
SELECT DISTINCT salary, salary_rank
FROM (
    SELECT salary,
           DENSE_RANK() OVER (ORDER BY salary ASC) as salary_rank
    FROM employees
) ranked
WHERE salary_rank <= 2
ORDER BY salary ASC;

-- Output:
/*
Method 1 Result:
+--------+
| salary |
+--------+
| 60000  |
| 65000  |
+--------+

Method 2 Result:
+--------+-------------+
| salary | salary_rank |
+--------+-------------+
| 60000  | 1           |
| 65000  | 2           |
+--------+-------------+

Note: These are the 2 lowest salaries from all employees
All salaries in ascending order: 60000, 65000, 70000, 75000, 80000, 85000, 88000, 90000, 92000, 95000
*/
