/* -----------------------------------------
   CREATE DATABASE
----------------------------------------- */
CREATE DATABASE Employee_Payroll3NF;
GO

USE Employee_Payroll3NF;
GO

/* -----------------------------------------
TABLE 2: Supervisor
----------------------------------------- */
CREATE TABLE Supervisor (
    SupervisorID INT PRIMARY KEY,
    SupervisorName VARCHAR(50),
    SupervisorCell VARCHAR(20)
);


/* -----------------------------------------
TABLE 3: Job
----------------------------------------- */
CREATE TABLE Job (
    JobCode INT PRIMARY KEY,
    Position VARCHAR(50),
    PayrateCAD DECIMAL(6,2)
);


/* -----------------------------------------
TABLE 1: Employee
----------------------------------------- */
CREATE TABLE Employee (
    EmpId INT PRIMARY KEY,
    SIN CHAR(9),
    Last VARCHAR(40),
    First VARCHAR(40),
    Street VARCHAR(100),
    City VARCHAR(50),
    Prov CHAR(2),
    Postal VARCHAR(10),
    BirthDate DATE,
    HireDate DATE,
    IncTax CHAR(1),
    JobCode INT,
    SupervisorID INT,

    FOREIGN KEY (JobCode) REFERENCES Job(JobCode),
    FOREIGN KEY (SupervisorID) REFERENCES Supervisor(SupervisorID)
);


/* -----------------------------------------
TABLE 4: WeeklyStats
----------------------------------------- */
CREATE TABLE WeeklyStats (
    PeriodID INT PRIMARY KEY,
    PayWeekEndDate DATE,
    PeriodDays INT
);


/* -----------------------------------------
TABLE 5: Payroll
----------------------------------------- */
CREATE TABLE Payroll (
    PeriodID INT,
    EmpId INT,
    Hours DECIMAL(5,2),
    OT DECIMAL(5,2),
    DaysAvailable INT,

    PRIMARY KEY (PeriodID, EmpId),

    FOREIGN KEY (PeriodID) REFERENCES WeeklyStats(PeriodID),
    FOREIGN KEY (EmpId) REFERENCES Employee(EmpId)
);


/* -----------------------------------------
TABLE 6: Committee
----------------------------------------- */
CREATE TABLE Committee (
    CommitteeId INT PRIMARY KEY,
    CommitteeName VARCHAR(50),
    MeetingNight VARCHAR(10)
);


/* -----------------------------------------
TABLE 7: EmployeeCommittee
----------------------------------------- */
CREATE TABLE EmployeeCommittee (
    CommitteeId INT,
    EmpId INT,

    PRIMARY KEY (CommitteeId, EmpId),

    FOREIGN KEY (CommitteeId) REFERENCES Committee(CommitteeId),
    FOREIGN KEY (EmpId) REFERENCES Employee(EmpId)
);


/* -----------------------------------------
INSERT DATA
----------------------------------------- */


/* Supervisor */
INSERT INTO Supervisor VALUES
(1,'Abu Muktadir','306.304.4545'),
(2,'Joseph Herbert','306.304.1212'),
(3,'Melissa Jones','306.304.8878'),
(4,'James Snowdale','306.304.9091'),
(5,'Roger Federar','306.304.4100');


/* Job */
INSERT INTO Job VALUES
(3000,'Stockperson',12.99),
(5000,'Butcher',18),
(2000,'Cashier',11.99),
(1000,'Greeter',10.25),
(7000,'Pharmacist',30),
(8000,'Assistant Baker',15.5),
(4000,'Baker',17.5),
(6000,'Cleaner',13.5),
(9000,'Security Guard',9.99);


/* Employee */
INSERT INTO Employee VALUES
(97319,'516303417','Novak','Gerry','6803 Park Ave.','Moose Jaw','SK','S6H 1X7','1986-08-24','2003-07-07','N',3000,1),
(33982,'867481381','Boychuk','Robin','117 East Broadway','Moose Jaw','SK','S6H 3P5','1971-03-04','1998-10-11','Y',5000,2),
(51537,'112893584','Smith','Kim','9745 University Drive','Regina','SK','S4P 7A3','1982-11-29','2001-12-02','Y',2000,3),
(41822,'717505366','Miller','Chris','72 Railway Ave.','Pense','SK','S0T 1K4','1968-11-15','1985-02-19','Y',2000,3),
(3571,'374853129','Hashimoto','Jo','386 High Street','Tuxford','SK','S0L 8V6','1956-06-23','1980-03-20','Y',1000,3),
(85833,'466128562','Singh','Lindsey','1216 Willow Cres.','Pasqua','SK','S0H 5T8','1975-03-15','2002-07-27','Y',7000,4),
(81216,'615917448','Hansen','Jaimie','95 Lakeshore Blvd.','Caronport','SK','S0T 3S7','1983-03-04','2002-05-21','Y',8000,2),
(32177,'306114858','DaSilva','Robbie','4319 Main St.','Moose Jaw','SK','S6H 2M2','1951-02-18','1983-07-07','Y',4000,2),
(52421,'936654021','O''Day','Shelley','27 High St.','Tuxford','SK','S0L 8V6','1963-07-31','1997-11-08','Y',6000,1),
(72690,'655971502','Wong','Jodie','59 Oslo Square','Moose Jaw','SK','S6H 2H9','1987-01-01','2003-08-26','N',6000,1),
(72201,'635111876','Ramirez','Kelly','1015 Brunswick Lane','Moose Jaw','SK','S6H 4T5','1986-09-29','2003-08-26','N',3000,1),
(72262,'635666150','Nadal','Rafael','1025 Pasqua St','Regina','SK','S4S 2H4','1992-04-19','2022-08-26','N',9000,5);


/* WeeklyStats */
INSERT INTO WeeklyStats VALUES
(1,'2013-05-23',7),
(2,'2013-05-30',6);


/* Payroll */
INSERT INTO Payroll VALUES
(1,33982,40.00,0.00,7),
(2,33982,38.25,0.00,6),
(1,51537,27.00,0.00,7),
(1,41822,40.00,0.00,7),
(2,41822,38.00,1.25,6),
(1,3571,40.00,0.00,7),
(2,3571,40.00,0.00,6),
(1,85833,37.50,0.50,7),
(2,85833,22.00,0.00,6),
(1,81216,40.00,0.00,7),
(1,32177,40.00,3.70,7),
(2,32177,40.00,2.25,6),
(1,52421,22.00,0.00,7),
(2,52421,40.00,4.50,6),
(1,72690,36.00,0.00,7),
(2,72201,18.00,0.00,6),
(2,72262,18.00,0.00,6);


/* Committee */
INSERT INTO Committee VALUES
(1,'OH&S','Fri'),
(2,'Party Committee','Wed'),
(3,'Social Res. Com.','Mon');


/* EmployeeCommittee */
INSERT INTO EmployeeCommittee VALUES
(1,97319),
(1,72201),
(1,33982),
(1,32177),
(2,72690),
(2,51537),
(2,81216),
(2,41822),
(3,41822),
(3,32177),
(3,72690),
(3,97319);