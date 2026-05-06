/*=========================
Q1.	Who worked more than 25 hours in any pay period and the employee’s last name includes the character 's'? 
Print the employee's [employee ID], [Full name] (Last name + First Name) as ‘Full Name’, [Supervisor Name], [Hours]. 
*/
SELECT 
    E.EmpId AS [Employee ID],
    CONCAT(E.Last,' ',E.First) AS [Full Name],
    S.SupervisorName,
    P.Hours
FROM Payroll P
JOIN Employee E 
    ON P.EmpId = E.EmpId
JOIN Supervisor S 
    ON E.SupervisorID = S.SupervisorID
WHERE P.Hours > 25
AND E.Last LIKE '%s%';

/*=========================
Q2.	I want to enter an employee's ID and find their job code, manager’s name, and cell number. 
(No duplicate records)
*/
DECLARE @EmpId INT = 33982;

SELECT 
    E.JobCode,
    J.Position,
    S.SupervisorName,
    S.SupervisorCell
FROM Employee E
JOIN Supervisor S 
    ON E.SupervisorID = S.SupervisorID
JOIN Job J
    ON E.JobCode = J.JobCode
WHERE E.EmpId = @EmpId;

/*=========================
Q3.	Given a committee name 'OH&S', I’d like a list of people who work on it and their job description
*/
SELECT 
    CONCAT(E.First,' ',E.Last) AS FullName,
    J.Position
FROM Committee C
JOIN EmployeeCommittee EC 
    ON C.CommitteeId = EC.CommitteeId
JOIN Employee E 
    ON EC.EmpId = E.EmpId
JOIN Job J 
    ON E.JobCode = J.JobCode
WHERE C.CommitteeName = 'OH&S'
ORDER BY FullName;

/*=========================
Q4.	Given a supervisor's last name, e.g., ‘Muktadir’, provide a list of employees being supervised and their job codes.
*/
SELECT 
    E.EmpId,
    CONCAT(E.First,' ',E.Last) AS FullName,
    E.JobCode
FROM Employee E
JOIN Supervisor S 
    ON E.SupervisorID = S.SupervisorID
WHERE S.SupervisorName LIKE '%Muktadir%';

/*5=========================
Q5.	Create a view to show the employee ID, employee’s full name, committee ID, meeting night, 
committee name, supervisor id and supervisor’s name, 
where the condition is the meeting night is ‘Tues’. No duplicate records.
*/
CREATE VIEW EmployeeComitteeView AS
SELECT
    E.EmpId,
    CONCAT(E.Last,' ',E.First) AS FullName,
    C.CommitteeId,
    C.MeetingNight,
    C.CommitteeName,
    S.SupervisorID,
    S.SupervisorName
FROM Employee E
JOIN Supervisor S 
    ON E.SupervisorID = S.SupervisorID
JOIN EmployeeCommittee EC 
    ON E.EmpId = EC.EmpId
JOIN Committee C 
    ON EC.CommitteeId = C.CommitteeId
WHERE C.MeetingNight = 'Tues';

/*=========================
Q6.	Write a query to show each employee’s full name, and the number of years they are working in the company.
*/
SELECT 
    CONCAT(E.Last,' ',E.First) AS FullName,
    DATEDIFF(YEAR, E.HireDate, GETDATE()) 
    - CASE 
        WHEN DATEADD(YEAR, DATEDIFF(YEAR, E.HireDate, GETDATE()), E.HireDate) > GETDATE()
        THEN 1 ELSE 0 
      END AS YearsWorked
FROM Employee E;

/*=========================
Q7.	List the number of employees under each supervisor. 
Use Python Notebook to connect to your database in MSSQL Server, run the query, 
show the imported data in Pandas DataFrame format, and create a bar graph 
where the supervisor’s names will be on the X-axis and a number of employees managed on the Y-axis.
*/
SELECT 
    S.SupervisorName,
    COUNT(E.EmpId) AS NumberOfEmployees
FROM Supervisor S
LEFT JOIN Employee E 
    ON S.SupervisorID = E.SupervisorID
GROUP BY S.SupervisorName
ORDER BY NumberOfEmployees DESC;

/*=========================
Q8.	Write a query calculating the Person Hours Worked (as mentioned above) and total earnings in CAD using the Payrate CAD. 
Using the ML Services and “sp_execute_external_script” procedure, 
convert each employee's total earnings to USD and send the employee’s name 
and USD earnings back to MS SQL Server OutputDataSet.
*/
EXEC sp_configure 'external scripts enabled', 1;
RECONFIGURE;

EXEC sp_execute_external_script
@language = N'Python',
@script = N'
import pandas as pd

df = InputDataSet

usd_rate = 0.74
df["EarningsUSD"] = df["TotalEarningsCAD"] * usd_rate

OutputDataSet = df[["FullName","EarningsUSD"]]
',
@input_data_1 = N'
SELECT 
    CONCAT(e.Last, '' '', e.First) AS FullName,
    CAST(SUM((p.Hours + p.OT) * j.PayRateCAD) AS FLOAT) AS TotalEarningsCAD
FROM Employee e
JOIN Payroll p ON e.EmpId = p.EmpId
JOIN Job j ON e.JobCode = j.JobCode
GROUP BY e.Last, e.First
'
WITH RESULT SETS ((FullName VARCHAR(100), EarningsUSD FLOAT));


SELECT 
    W.PeriodID,
    W.PayWeekEndDate,
    SUM(P.Hours + P.OT) AS PersonHoursWorked
FROM WeeklyStats W
JOIN Payroll P
    ON W.PeriodID = P.PeriodID
GROUP BY 
    W.PeriodID,
    W.PayWeekEndDate
ORDER BY W.PeriodID;