# Employee Payroll Database — SQL Normalization (0NF → 3NF)

> Database: Microsoft SQL Server  
> Authors: Evelyn George, Gracious Akokadike  
> Design: Full normalization from 0NF through 3NF with ERD, SQL queries, and Python integration

---

## Project Overview

This project designs and implements a fully normalised **Employee Payroll relational database** from scratch. Starting from a flat unnormalized table (0NF), the schema is progressively normalized through 1NF, 2NF, and 3NF. The final database is implemented in Microsoft SQL Server, queried via T-SQL, and connected to Python for data analysis and visualization.

---

## Normalization Journey

### 0NF → 1NF
- Repeating payroll rows per employee removed — each pay period becomes its own row
- Committee membership columns unpivoted — one row per employee-committee pair
- Composite key `(EmpId, PayWeekEndDate)` declared

### 1NF → 2NF (7 tables produced)
Partial dependencies resolved by extracting:

| Extracted Table | Reason |
|---|---|
| `Job` | `Position`, `PayrateCAD` depend on `JobCode`, not `EmpId` |
| `Supervisor` | `SupervisorCell` depends on `Supervisor`, not `EmpId` |
| `WeeklyStats` | `DaysAvailable` depends on `PayWeekEndDate`, not the full key |
| `Committee` | `CommitteeName`, `MeetingNight` depend on `CommitteeId` only |

### 2NF → 3NF
Transitive dependencies resolved:

| Change | Reason |
|---|---|
| `Supervisor` name PK → surrogate `SupervisorID` | Mutable string key replaced for stability |
| `PayWeekEndDate` PK → surrogate `PeriodID` | Simplifies referencing pay periods |
| `PersonHoursWorked` removed from storage | Computed value — calculated dynamically in queries instead |

---

## Final 3NF Schema (7 Tables)

```
Employee_Payroll3NF
├── Supervisor          PK: SupervisorID
│                       SupervisorName, SupervisorCell
├── Job                 PK: JobCode
│                       Position, PayrateCAD
├── Employee            PK: EmpId
│                       SIN, Last, First, Address, BirthDate, HireDate, IncTax
│                       FK: JobCode → Job, SupervisorID → Supervisor
├── WeeklyStats         PK: PeriodID
│                       PayWeekEndDate, PeriodDays
├── Payroll             PK: (PeriodID, EmpId)
│                       Hours, OT, DaysAvailable
│                       FK: PeriodID → WeeklyStats, EmpId → Employee
├── Committee           PK: CommitteeId
│                       CommitteeName, MeetingNight
└── EmployeeCommittee   PK: (CommitteeId, EmpId)   ← junction table
                        FK: CommitteeId → Committee, EmpId → Employee
```

---

## SQL Queries Implemented

| # | Query Description |
|---|---|
| 1 | Employees who worked >25 hours with 's' in last name — Full Name, Supervisor, Hours |
| 2 | Look up employee by ID — returns job code, manager name, and cell number (no duplicates) |
| 3 | List all members of the OH&S committee and their job descriptions |
| 4 | Given a supervisor's last name, list all supervised employees and their job codes |
| 5 | View: employee full name, committee, meeting night, supervisor — filtered by meeting night |
| 6 | Each employee's full name and years of service |
| 7 | Number of employees under each supervisor — visualised in Python as a bar chart |
| 8 | Person Hours Worked + earnings in CAD; converted to USD using ML Services |

---

## Python Integration

The Python notebook connects to SQL Server via `pyodbc`, runs queries, and produces:

- **Q7:** Bar chart — Supervisor names vs number of employees managed
- **Q8:** Earnings in CAD + USD conversion using `sp_execute_external_script`

---

## Key Design Decisions

**1. Scaling problem** — In 0NF, every new pay period duplicated all employee data. In 3NF, a new period adds one row to `WeeklyStats` and one per employee to `Payroll`. No personal or job data is repeated.

**2. Supervisors managing multiple departments** — `Supervisor` stored once with `SupervisorID`. Any employee across any job code references the same FK — no duplication.

**3. Many-to-many committees** — `EmployeeCommittee` junction table with composite PK `(CommitteeId, EmpId)` allows employees to belong to multiple committees without redundancy.

**4. PersonHoursWorked removed** — Storing computed values violates design principles. Calculated dynamically: `SUM(Hours + OT)` grouped by `PeriodID`.

---

## Repository Structure

```
├── SQLQuery1.sql                          # CREATE tables + INSERT data
├── SQLQueries_Questions.sql               # 8 SQL query solutions
├── Python_File_1_SQL.ipynb                # Python — SQL connection, queries, charts
├── Python_File_Major_Assignment_1_SQL.pdf # Exported notebook with outputs
├── Normalization_Report.pdf               # Full 0NF → 3NF normalization report
├── EXCEL_0NF-3NF.xlsx                     # Normalization stages spreadsheet
├── ERD_&_Queries_Result.pptx              # ERD diagrams and query result slides
└── README.md
```

---

## Sample Data

**12 employees | 5 supervisors | 9 job roles | 2 pay periods | 3 committees**

---

## How to Run

1. Run `SQLQuery1.sql` in SSMS to create and populate the database
2. Run `SQLQueries_Questions.sql` to execute the 8 query solutions
3. Open `Python_File_1_SQL.ipynb` for Python-connected analysis

---

## Tech Stack

| Tool | Purpose |
|---|---|
| Microsoft SQL Server | Database engine |
| T-SQL | DDL, DML, Views, Aggregations |
| SQL Server ML Services | USD conversion via `sp_execute_external_script` |
| Python (`pyodbc`) | Database connection |
| Pandas | DataFrame display |
| Matplotlib | Bar chart visualisation |
