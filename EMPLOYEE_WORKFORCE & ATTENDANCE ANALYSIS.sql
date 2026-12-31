DROP DATABASE IF EXISTS Employee_Attendance;
CREATE DATABASE Employee_Attendance;
USE Employee_Attendance;

CREATE TABLE employee_attendance(
    Employee_ID        VARCHAR(50),
    Employee_Name      VARCHAR(100),
    Department         VARCHAR(50),
    Designation        VARCHAR(100),
    Location           VARCHAR(50),
    Employment_Type    VARCHAR(30),
    Joining_Date       DATE NULL,
    Attendance_Date    DATE,
    Attendance_Status  VARCHAR(30),
    Late_Minutes       INT,
    Overtime_Hours     INT,
    Basic_Salary       DECIMAL(12,2),
    Allowance          DECIMAL(12,2),
    Work_Email         VARCHAR(150) NULL,
    Employee_Status    VARCHAR(20),
    Invalid_Date BOOLEAN,
    Total_Salary       DECIMAL(12,2),
    Email_Name_Match  BOOLEAN
);

-- A. WORKFORCE OVERVIEW
-- ---------------------

-- 1.total no of employees are in the organization
SELECT COUNT(DISTINCT Employee_ID) AS Total_Employees
FROM employee_attendance;

-- 2.total no of employees in each department
SELECT Department, COUNT(DISTINCT Employee_ID) AS employees
FROM employee_attendance
GROUP BY Department
ORDER BY employees DESC;

-- 3.Which department has the largest workforce?
SELECT Department,
       COUNT(DISTINCT Employee_ID) AS employees
FROM employee_attendance
WHERE Department <> 'Unknown'
GROUP BY Department
ORDER BY employees DESC
LIMIT 1;

-- to check whether employees have multiple employee type
SELECT Employee_ID,
    COUNT(DISTINCT Employment_Type ) AS Type_Count
FROM employee_attendance
GROUP BY Employee_ID
HAVING COUNT(DISTINCT Employment_Type) > 1;

-- 4. distribution of employment types
SELECT Employment_Type,
       COUNT(DISTINCT Employee_ID) AS employees,
       ROUND(100.0 * COUNT(DISTINCT Employee_ID) /
             (SELECT COUNT(DISTINCT Employee_ID) FROM Employee_attendance), 2) AS pct_of_workforce
FROM Employee_attendance
GROUP BY Employment_Type
ORDER BY employees DESC;

-- to check whether employees have multiple locations
SELECT
    Employee_ID,
    COUNT(DISTINCT Location) AS Location_Count
FROM employee_attendance
GROUP BY Employee_ID
HAVING COUNT(DISTINCT Location) > 1;

-- 5. workforce distributed across locations
SELECT Location,
       COUNT(DISTINCT Employee_ID) AS employees,
       ROUND(100.0 * COUNT(DISTINCT Employee_ID) /
             (SELECT COUNT(DISTINCT Employee_ID) FROM employee_attendance), 2) AS pct_of_workforce
FROM employee_attendance
GROUP BY Location
ORDER BY employees DESC; 

 -- 6. percentage of employees they are currently active
 SELECT Employee_Status,
       COUNT(DISTINCT Employee_ID) AS employees,
       ROUND(100.0 * COUNT(DISTINCT Employee_ID) /
             (SELECT COUNT(DISTINCT Employee_ID) FROM employee_attendance), 2) AS pct_of_employees
FROM employee_attendance
GROUP BY Employee_Status
ORDER BY employees DESC;

-- B. ATTENDANCE ANALYSIS
-- -----------------------

-- 7.  overall attendance rate
SELECT
    COUNT(*) AS total_records,
    SUM(Attendance_Status IN ('Present', 'Work From Home', 'Half Day')) AS attended_records,
    ROUND(100.0 * SUM(Attendance_Status IN ('Present', 'Work From Home', 'Half Day')) / COUNT(*), 2) AS attendance_rate
FROM employee_attendance;

-- 8. percentage of records are Present, Absent, Leave, WFH and Half Day
SELECT  Attendance_Status, COUNT(*) AS records,
        ROUND(100.0 * COUNT(*)/(SELECT COUNT(*) FROM employee_attendance),2) AS pct_of_records
        FROM employee_attendance
GROUP BY Attendance_Status
ORDER BY  records DESC;

-- 9. department with highest attendance rate
SELECT Department,COUNT(*) AS records,
    ROUND(100.0 * SUM(Attendance_Status IN ('Present', 'Work From Home', 'Half Day')) / COUNT(*),
2) AS attendance_rate
FROM employee_attendance
GROUP BY Department
ORDER BY attendance_rate DESC LIMIT 1;

-- 10 Department with lowest attendance rate
SELECT Department,COUNT(*) AS records,
    ROUND(100.0 * SUM(Attendance_Status IN ('Present', 'Work From Home', 'Half Day')) / COUNT(*),
2) AS attendance_rate
FROM employee_attendance
GROUP BY Department
ORDER BY attendance_rate ASC LIMIT 1;

-- 11 location has the highest absenteeism
SELECT Location, COUNT(*) AS total_records,
    SUM(Attendance_Status = 'Absent') AS absent_records,
    ROUND(100.0 * SUM(Attendance_Status = 'Absent') / COUNT(*), 2) AS absenteeism_rate
FROM employee_attendance
WHERE Location <> 'Unknown'
GROUP BY Location
ORDER BY absenteeism_rate DESC
LIMIT 1;

-- 12 Are attendance patterns different across departments?
SELECT
    Department,COUNT(*) AS total_records,
    SUM(Attendance_Status IN ('Present', 'Work From Home', 'Half Day')) AS attended_records,
    ROUND(100.0 * SUM(Attendance_Status IN ('Present', 'Work From Home', 'Half Day')) / COUNT(*), 2
) AS attendance_rate
FROM employee_attendance
GROUP BY Department
ORDER BY attendance_rate DESC;
-- Customer Support has the strongest attendance rate, while Sales has the lowest.

-- 13. Are there particular periods with unusually high absenteeism?
SELECT MONTHNAME(Attendance_Date) AS month,
    COUNT(*) AS total_records,
    SUM(Attendance_Status = 'Absent') AS absent_records,
    ROUND(100.0 * SUM(Attendance_Status = 'Absent') / COUNT(*),2) AS absenteeism_rate
FROM employee_attendance
GROUP BY MONTH(Attendance_Date), MONTHNAME(Attendance_Date)
ORDER BY MONTH(Attendance_Date);
-- September has the highest absenteeism rate at 20.00%.
-- February has the lowest absenteeism rate at 8.43%

-- C. LATE ARRIVALS
-- -------------------
-- 14. Which department has the highest average late minutes?
SELECT Department, ROUND(AVG(Late_Minutes), 2) AS average_late_minutes
FROM employee_attendance
WHERE Department IS NOT NULL
  AND Department <> 'Unknown'
GROUP BY Department
ORDER BY average_late_minutes DESC;
-- HR department has the highest average late minute, at 7.22 

-- 15 Which location has the highest average lateness?
SELECT Location, ROUND(AVG(Late_Minutes), 2) AS average_late_minutes
FROM employee_attendance
WHERE Location IS NOT NULL
  AND Location <> 'Unknown'
GROUP BY Location
ORDER BY average_late_minutes DESC;
-- Calicut has the highest average late minutes at 7.47 minutes

-- 16. How many employees have frequent late arrivals?
SELECT Employee_ID,COUNT(*) AS late_count 
FROM employee_attendance
WHERE Late_Minutes > 0
GROUP BY Employee_ID
ORDER BY late_count DESC;
-- EMP2054, EMP2187 ,EMP2944, EMP2732, EMP2717, EMP2639	 are late at twice.

-- 17.  Are late arrivals concentrated among particular departments?
SELECT Department,COUNT(*) AS total_records,
    SUM(Late_Minutes > 0) AS late_records,
    ROUND(100.0 * SUM(Late_Minutes > 0) / COUNT(*), 2) AS late_arrival_rate
FROM employee_attendance
GROUP BY Department
ORDER BY late_arrival_rate DESC;
-- HR recorded the highest late-arrival rate of 96.11%
-- late-arrival records are widespread across all departments

-- 18.Is there a relationship between attendance status and late minutes?
SELECT Attendance_Status,COUNT(*) AS total_records,
    SUM(Late_Minutes > 0) AS late_records,
    ROUND(AVG(Late_Minutes), 2) AS average_late_minutes
FROM employee_attendance
GROUP BY Attendance_Status
ORDER BY average_late_minutes DESC;
-- Absent records have the highest average late minutes, 8.92 minutes

-- 	D. OVERTIME
-- -------------
-- 19. Which department records the highest overtime hours?
SELECT Department,SUM(Overtime_Hours) AS total_overtime_hours
FROM employee_attendance
WHERE Department IS NOT NULL
  AND Department <> 'Unknown'
GROUP BY Department
ORDER BY total_overtime_hours DESC;
-- IT departmet has the highest overtime, recording 805 hrs
-- Sales ranks second, with 800 hrs

-- 20.  Which employees have the highest overtime?
SELECT Employee_ID,Employee_Name,
    SUM(Overtime_Hours) AS total_overtime_hours
FROM employee_attendance
GROUP BY Employee_ID, Employee_Name
ORDER BY total_overtime_hours DESC LIMIT 10;
-- six employees share the highest total overtime, with 30 hours each

-- 21.Which locations have the highest overtime?
SELECT
    Location,
    SUM(Overtime_Hours) AS total_overtime_hours
FROM employee_attendance
WHERE Location <> 'Unknown'
GROUP BY Location
ORDER BY total_overtime_hours DESC;
-- Trivandrum has the highest overtime, 1091 hrs

-- 22.Are high overtime levels concentrated in particular departments?
SELECT Department,
    SUM(Overtime_Hours) AS total_overtime_hours,
    ROUND(AVG(Overtime_Hours), 2) AS average_overtime_hours
FROM employee_attendance
WHERE Department IS NOT NULL
AND Department <> 'Unknown'
GROUP BY Department
ORDER BY total_overtime_hours DESC;
-- department with the highest total overtime differs from the department with the highest average

-- 23. Are there employees with unusually high overtime?
SELECT Employee_ID,Employee_Name,
    SUM(Overtime_Hours) AS total_overtime_hours
FROM employee_attendance
GROUP BY Employee_ID, Employee_Name
HAVING SUM(Overtime_Hours) > (SELECT AVG(employee_overtime)
FROM (SELECT SUM(Overtime_Hours) AS employee_overtime FROM employee_attendance GROUP BY Employee_ID) AS overtime_data)
ORDER BY total_overtime_hours DESC;
-- employees whose total overtime hours were above the average overtime per employee, Among them, 7 employees recorded the highest overtime of 30 hours each.

-- 24. What could excessive overtime indicate about workforce requirements?
SELECT Department,COUNT(DISTINCT Employee_ID) AS total_employees,
    SUM(Overtime_Hours) AS total_overtime,
    ROUND(AVG(Overtime_Hours), 2) AS avg_overtime
FROM employee_attendance
WHERE Department <> 'Unknown'
GROUP BY Department
ORDER BY avg_overtime DESC;
-- IT recorded the highest total overtime of 805 hours. This may indicate increased workload or potential workforce requirements in these departments

-- E. SALARY ANALYSIS
-- -------------------
-- 25. Department with highest average salary
SELECT Department,ROUND(AVG(Total_Salary), 2) AS average_salary
FROM employee_attendance
WHERE Department IS NOT NULL
AND Department <> 'Unknown'
GROUP BY Department
ORDER BY average_salary DESC
LIMIT 1;
-- finance department has the highest average salary of 66,356.15

-- 26. Which designation has the highest average salary?
SELECT Designation,ROUND(AVG(Total_Salary), 2) AS average_salary
FROM employee_attendance
WHERE Department IS NOT NULL
AND Designation <> 'Unknown'
GROUP BY Designation
ORDER BY average_salary DESC
LIMIT 1;
-- Accountant designation hes the highest average salary of 70593.81

-- 27.salary distribution across departments?
SELECT Department,COUNT(DISTINCT Employee_ID) AS total_employees,
    ROUND(AVG(Total_Salary), 2) AS average_salary,
    MIN(Total_Salary) AS minimum_salary,
    MAX(Total_Salary) AS maximum_salary,
    SUM(Total_Salary) AS total_salary
FROM employee_attendance
WHERE Department IS NOT NULL
AND Department <> 'Unknown'
GROUP BY Department
ORDER BY average_salary DESC;

-- 28.Are there significant salary differences between employment types?
SELECT Employment_Type,
    COUNT(DISTINCT Employee_ID) AS total_employees,
    ROUND(AVG(Total_Salary), 2) AS average_salary,
    MIN(Total_Salary) AS minimum_salary,
    MAX(Total_Salary) AS maximum_salary
FROM employee_attendance
WHERE Employment_Type IS NOT NULL
GROUP BY Employment_Type
ORDER BY average_salary DESC;
-- there is some variation in average salary across employment types.

-- 29. Are there unusual salary values that require investigation?
SELECT
    MIN(Total_Salary) AS minimum_salary,
    MAX(Total_Salary) AS maximum_salary,
    ROUND(AVG(Total_Salary), 2) AS average_salary
FROM employee_attendance;
-- The variation in salary values suggests that further investigation may be required to identify potential unusual salary records.

-- 30. Is there any apparent relationship between designation and salary?
SELECT Designation,COUNT(DISTINCT Employee_ID) AS total_employees,
    ROUND(AVG(Total_Salary), 2) AS average_salary,
    MIN(Total_Salary) AS minimum_salary,
    MAX(Total_Salary) AS maximum_salary
FROM employee_attendance
WHERE Designation IS NOT NULL
  AND Designation <> 'Unknown'
GROUP BY Designation
ORDER BY average_salary DESC;
-- salary levels vary across different job roles and responsibilities.

-- F. EMPLOYEE & WORKFORCE PATTERNS
-- --------------------------------
-- 31. Which designations have the largest number of employees?
SELECT Designation, COUNT(DISTINCT Employee_ID) AS total_employees
FROM employee_attendance
WHERE Designation IS NOT NULL
  AND Designation <> 'Unknown'
GROUP BY Designation
ORDER BY total_employees DESC LIMIT 10;
-- Sales executive designations have the largest number of employees, 81

-- 32.  Which departments have the highest average overtime?
SELECT Department,SUM(Overtime_Hours) AS total_overtime_hours
FROM employee_attendance
WHERE Department IS NOT NULL
  AND Department <> 'Unknown'
GROUP BY Department
ORDER BY total_overtime_hours DESC;
-- IT departmet has the highest overtime, recording 805 hrs

-- 33.
SELECT Department,
    COUNT(*) AS total_records,
    SUM(Attendance_Status = 'Absent') AS absent_records,
    ROUND(100.0 * SUM(Attendance_Status = 'Absent') / COUNT(*), 2) AS absenteeism_rate,
    ROUND(AVG(Overtime_Hours), 2) AS average_overtime
FROM employee_attendance
WHERE Department IS NOT NULL
  AND UPPER(TRIM(Department)) <> 'UNKNOWN'
GROUP BY Department
ORDER BY absenteeism_rate DESC;
-- Sales recorded the highest absenteeism rate of 21.78%, while HR recorded the highest average overtime of 4.43 hours

-- 34. Are there departments that may be understaffed based on attendance and overtime patterns?
SELECT Department,
    ROUND(100.0 * SUM(Attendance_Status = 'Absent') / COUNT(*), 2) AS absenteeism_rate,
    ROUND(AVG(Overtime_Hours), 2) AS average_overtime
FROM employee_attendance
WHERE Department IS NOT NULL
AND UPPER(TRIM(Department)) <> 'UNKNOWN'
GROUP BY Department
ORDER BY average_overtime DESC;
-- HR, Operations, and Sales may require further staffing assessment
-- The patterns may indicate workload pressure or potential understaffing

-- 35. Which employees or departments require further investigation?
-- Sales, HR, and Operations require further investigation due to their higher absenteeism or overtime levels
