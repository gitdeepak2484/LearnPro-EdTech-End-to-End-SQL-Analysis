/*
============================================================
PROJECT      : LearnPro EdTech - End-to-End SQL Data Analysis
ROLE         : SQL Data Analyst
DATABASE     : EdTechLearnPro_1
ENVIRONMENT  : Microsoft SQL Server
PURPOSE      : Data Profiling, Cleaning, Validation and
               Business Analysis
============================================================

PROJECT SCOPE:
1. Database and table creation
2. Raw data staging and data validation
3. Data quality profiling
4. Data cleaning and transformation
5. SQL querying, joins and aggregations
6. CTEs, subqueries and window functions
7. Views, indexes and database objects
8. Stored procedures, functions and triggers
9. Business analysis and final insights

NOTE:
This script documents the end-to-end SQL project.
Review individual sections before execution.
============================================================
*/

/*============================================================
  SECTION 00: DATABASE SETUP
  Purpose: Create and select the project database
============================================================*/
CREATE DATABASE EdTechLearnPro_1;
use EdTechLearnPro_1

SELECT NAME FROM sys.databases WHERE name='EdTechLearnPro'

SELECT DB_NAME() AS CURRENT_DB

/*============================================================
  SECTION 01: RAW STAGING TABLE CREATION
  Purpose: Create raw tables to hold the imported source data
============================================================*/
CREATE TABLE Students_RAW
(
    StudentID NVARCHAR(MAX),
    FullName NVARCHAR(MAX),
    Email NVARCHAR(MAX),
    Phone NVARCHAR(MAX),
    City NVARCHAR(MAX),
    State NVARCHAR(MAX),
    RegistrationDate NVARCHAR(MAX),
    IsActive NVARCHAR(MAX)
)
CREATE TABLE dbo.Courses_RAW
(
    CourseID NVARCHAR(MAX),
    CourseName NVARCHAR(MAX),
    Category NVARCHAR(MAX),
    CourseFee NVARCHAR(MAX),
    DifficultyLevel NVARCHAR(MAX)
);

SELECT TABLE_NAME FROM INFORMSTION_SCHEMA.TABLES

CREATE TABLE dbo.Trainers_RAW
(
    TrainerID NVARCHAR(MAX),
    TrainerName NVARCHAR(MAX),
    Expertise NVARCHAR(MAX),
    SatisfactionScore NVARCHAR(MAX)
);

SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Trainers_RAW'

CREATE TABLE dbo.TrainerCourseMapping_RAW
(
    MappingID NVARCHAR(MAX),
    TrainerID NVARCHAR(MAX),
    CourseID NVARCHAR(MAX),
    AssignedDate NVARCHAR(MAX)
);


CREATE TABLE dbo.Enrollments_RAW
(
    EnrollmentID NVARCHAR(MAX),
    StudentID NVARCHAR(MAX),
    CourseID NVARCHAR(MAX),
    EnrollmentDate NVARCHAR(MAX),
    Discount NVARCHAR(MAX),
    PaymentStatus NVARCHAR(MAX)
);

CREATE TABLE dbo.Payments_RAW
(
    PaymentID NVARCHAR(MAX),
    EnrollmentID NVARCHAR(MAX),
    AmountPaid NVARCHAR(MAX),
    PaymentDate NVARCHAR(MAX)
);

CREATE TABLE dbo.Marketing_RAW
(
    MarketingID NVARCHAR(MAX),
    MonthYear NVARCHAR(MAX),
    Channel NVARCHAR(MAX),
    Spend NVARCHAR(MAX),
    LeadsGenerated NVARCHAR(MAX)
);

SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME LIKE '%RAW' ORDER BY TABLE_NAME

SELECT COUNT(*) AS TOTAL_ROWS FROM COURSES_RAW

/*============================================================
  SECTION 02: RAW DATA IMPORT
  Purpose: Load source CSV files into raw staging tables
============================================================*/
BULK INSERT COURSES_RAW
FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\COURSES_CSV.csv"
WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK)

BULK INSERT STUDENTS_RAW
FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\STUDENTS_CSV.csv"
WITH (FORMAT='CSV', FIRSTROW=2)

BULK INSERT TRAINERS_RAW FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\TRAINER_CSV.csv"
WITH (FORMAT='CSV' , FIRSTROW=2)

BULK INSERT [dbo].[TrainerCourseMapping_RAW] FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\TRAINER_COURSE_CSV.csv"
WITH (FORMAT='CSV' , FIRSTROW=2)

BULK INSERT [dbo].[Enrollments_RAW] FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\ENROLLMENTS_CSV.csv"
WITH (FORMAT='CSV' , FIRSTROW=2)

BULK INSERT [dbo].[Payments_RAW] FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\PAYMENTS_CSV.csv"
WITH (FORMAT='CSV' , FIRSTROW=2)


BULK INSERT [dbo].[Marketing_RAW] FROM "C:\Users\manit\OneDrive\Desktop\SQL ExclnC\assignment\MARKETING_CSV.csv"
WITH (FORMAT='CSV', FIRSTROW=2)

SELECT COUNT(*) FROM [dbo].[Courses_RAW]
SELECT COUNT(*) FROM [dbo].[Enrollments_RAW]
SELECT COUNT(*) FROM [dbo].[Payments_RAW]
SELECT COUNT(*) FROM [dbo].[Students_RAW]
SELECT COUNT(*) FROM [dbo].[TrainerCourseMapping_RAW]
SELECT COUNT(*) FROM [dbo].[Trainers_RAW]
SELECT COUNT(*) FROM [dbo].[Marketing_RAW]

/*============================================================
  SECTION 03: RAW DATA QUALITY PROFILING
  Purpose: Validate completeness, uniqueness, formats, ranges,
           relationships and business-rule consistency
============================================================*/

--------------------------------------------
-- DATA VALIDATION
----------------------------------------------
---- COURSES_RAW DATA VALIDATION
SELECT TOP 10 * FROM Courses_RAW

-- checking whether any of the five columns contain SQL NULL values.
SELECT 
SUM(CASE WHEN COURSEID IS NULL THEN 1 ELSE 0 END) AS COURSE_ID_NULLS,
SUM(CASE WHEN COURSENAME IS NULL THEN 1 ELSE 0 END) AS COURSE_ID_NULLS,
SUM(CASE WHEN CATEGORY IS NULL THEN 1 ELSE 0 END) AS COURSE_ID_NULLS,
SUM(CASE WHEN COURSEFEE IS  NULL THEN 1 ELSE 0 END) AS COURSE_ID_NULLS,
SUM(CASE WHEN DIFFICULTYLEVEL IS NULL THEN 1 ELSE 0 END) AS COURSE_ID_NULLS
FROM Courses_RAW
-- IDENTIFIER CHECK 
SELECT CourseID, COUNT(*) AS DUPOLICATE_COUNT FROM Courses_RAW
GROUP BY CourseID
HAVING  COUNT(*)>1
--- EXACT DUPLICATES CHECK 
SELECT
    CourseID,
    CourseName,
    Category,
    CourseFee,
    DifficultyLevel,
    COUNT(*) AS Duplicate_Count
FROM dbo.Courses_RAW
GROUP BY
    CourseID,
    CourseName,
    Category,
    CourseFee,
    DifficultyLevel 
HAVING COUNT(*) > 1;

SELECT 
SUM(CASE WHEN LTRIM(RTRIM(CourseID))='' THEN 1 ELSE 0 END) AS Blank_CourseID,
SUM(CASE WHEN LTRIM(RTRIM(CourseNAME))='' THEN 1 ELSE 0 END) AS Blank_CourseID,
SUM(CASE WHEN LTRIM(RTRIM(CATEGORY))='' THEN 1 ELSE 0 END) AS Blank_CourseID,
SUM(CASE WHEN LTRIM(RTRIM(COURSEFEE))='' THEN 1 ELSE 0 END) AS Blank_CourseID,
SUM(CASE WHEN LTRIM(RTRIM(DIFFICULTYLEVEL))='' THEN 1 ELSE 0 END) AS Blank_CourseID
FROM COURSES_RAW

-- CHECK any of these columns contain unnecessary spaces
SELECT CourseID,CourseNAME,CATEGORY,COURSEFEE,DIFFICULTYLEVEL FROM Courses_RAW
WHERE CourseID<>LTRIM(RTRIM(CourseID))
OR CourseNAME<> LTRIM(RTRIM(CourseNAME))
OR CATEGORY<>LTRIM(RTRIM(CATEGORY))
OR COURSEFEE<>LTRIM(RTRIM(COURSEFEE))
OR DIFFICULTYLEVEL<> LTRIM(RTRIM(DIFFICULTYLEVEL))

--TRY_CONVERT: attempts to convert text into the specified numeric data type. If conversion fails, it returns NULL instead of stopping the query with an error.
SELECT COURSEID, CourseFee FROM Courses_RAW
WHERE TRY_CONVERT(int,CourseID) IS NULL
OR TRY_CONVERT(decimal(10,2),CourseFEE) IS NULL
-- identify whether any course has a zero or negative fee.
SELECT COURSEID, CourseFee FROM Courses_RAW
WHERE TRY_CONVERT(decimal(10,2),CourseFee) <=0

-- CHECK whether two or more course records have the same course name
SELECT DISTINCT(COURSENAME),COUNT(*) AS DUPLICATE_COUSENAMES FROM Courses_RAW
GROUP BY COURSENAME
HAVING COUNT(*) > 1
---inspect the distinct difficulty levels rather than assume which values are allowed.
SELECT DISTINCT(DIFFICULTYLEVEL)  FROM Courses_RAW
GROUP BY DIFFICULTYLEVEL
-- Course distribution by difficulty
SELECT DISTINCT(DIFFICULTYLEVEL), COUNT(*) AS Course_Count FROM Courses_RAW
GROUP BY DIFFICULTYLEVEL
HAVING  COUNT(*)>1
--inspect the distinct course categories to identify any inconsistent labels.
SELECT Category
FROM dbo.Courses_RAW
GROUP BY Category
-- Course distribution by category
SELECT CATEGORY, COUNT(*) AS CATEGORY_COUNT  FROM Courses_RAW
GROUP BY Category
-- CourseFee distribution:let's examine the fee range and average fee.
SELECT 
MIN(TRY_CONVERT(INT,COURSEFEE)) AS MIN_FEE, 
MAX(TRY_CONVERT(INT,COURSEFEE)) AS MAX_FEE,
AVG(TRY_CONVERT(INT,COURSEFEE)) AS AVG_FEE
FROM Courses_RAW
-- compare average fees across categories. This will help us understand how pricing differs across the course portfolio.
SELECT
    Category,
    COUNT(*) AS Course_Count,
    AVG(TRY_CONVERT(DECIMAL(10,2), CourseFee)) AS Average_Fee,
    MIN(TRY_CONVERT(DECIMAL(10,2), CourseFee)) AS Minimum_Fee,
    MAX(TRY_CONVERT(DECIMAL(10,2), CourseFee)) AS Maximum_Fee
FROM dbo.Courses_RAW
GROUP BY Category
ORDER BY Average_Fee DESC;
--V check: DifficultyLevel and CourseFee relationship
SELECT
    DifficultyLevel,
    COUNT(*) AS Course_Count,
    AVG(TRY_CONVERT(DECIMAL(10,2), CourseFee)) AS Average_Fee,
    MIN(TRY_CONVERT(DECIMAL(10,2), CourseFee)) AS Minimum_Fee,
    MAX(TRY_CONVERT(DECIMAL(10,2), CourseFee)) AS Maximum_Fee
FROM dbo.Courses_RAW
GROUP BY DifficultyLevel
ORDER BY Average_Fee DESC;
---PInspect all course records with their fees
SELECT
    CourseID,
    CourseName,
    Category,
    DifficultyLevel,
    TRY_CONVERT(DECIMAL(10,2), CourseFee) AS CourseFee
FROM dbo.Courses_RAW
ORDER BY CourseID;
-- Check the raw column structure
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Courses_RAW'
ORDER BY ORDINAL_POSITION;
/*Key results:
- 10 total records.
- No NULL, blank or whitespace-only values.
- No duplicate CourseIDs, CourseNames or exact duplicate rows.
- No leading/trailing spaces detected.
- No invalid numeric values.
- No zero or negative course fees.
- 7 distinct categories.
- 3 difficulty levels.
- Course fees range from ₹20,000 to ₹75,000.
- Average course fee: ₹47,500.
- All five columns are NVARCHAR(MAX).
No cleaning action is required based on the checks performed so far.*/


---- Students_RAW profiling
SELECT COUNT(*) AS TOTAL_ROWS FROM STUDENTS_RAW
-- CHECK NULLS
select
SUM(CASE WHEN STUDENTID IS NULL THEN 1 ELSE 0 END) AS NULL_COUNTS,
SUM(CASE WHEN FULLNAME IS NULL THEN 1 ELSE 0 END) AS NULL_COUNTS_NAME,
SUM(CASE WHEN EMAIL IS NULL THEN 1 ELSE 0 END) AS NULLS_EMAILS,
SUM(CASE WHEN PHONE IS NULL THEN 1 ELSE 0 END) AS NULLS_EMAILS,
SUM(CASE WHEN CITY IS NULL THEN 1 ELSE 0 END) AS NULLS_EMAILS,
SUM(CASE WHEN STATE IS NULL THEN 1 ELSE 0 END) AS NULLS_EMAILS,
SUM(CASE WHEN RegistrationDate IS NULL THEN 1 ELSE 0 END) AS NULLS_EMAILS,
SUM(CASE WHEN IsActive IS NULL THEN 1 ELSE 0 END) AS NULLS_EMAILS
FROM STUDENTS_RAW

-- CHECK IDENTIFER UNIQUENESS
SELECT STUDENTID, COUNT(*) AS TOTAL_COUNT FROM Students_RAW
GROUP BY STUDENTID
HAVING COUNT(*)> 1

-- Exact duplicate student records
SELECT
    StudentID, FullName, Email, Phone, City, State,
    RegistrationDate, IsActive,
    COUNT(*) AS Duplicate_Count
FROM dbo.Students_RAW
GROUP BY
    StudentID, FullName, Email, Phone, City, State,
    RegistrationDate, IsActive
HAVING COUNT(*) > 1;

-- DUPLICATE EMAIL CHECK
SELECT Email, COUNT(*) AS Email_Count
FROM dbo.Students_RAW
GROUP BY Email
HAVING COUNT(*) > 1;
-- DUPLICATE PHONE CHECK
SELECT Phone, COUNT(*) AS Phone_Count
FROM dbo.Students_RAW
GROUP BY Phone
HAVING COUNT(*) > 1;
-- check: Blank or whitespace-only values
SELECT
    SUM(CASE WHEN LTRIM(RTRIM(StudentID)) = '' THEN 1 ELSE 0 END) AS Blank_StudentID,
    SUM(CASE WHEN LTRIM(RTRIM(FullName)) = '' THEN 1 ELSE 0 END) AS Blank_FullName,
    SUM(CASE WHEN LTRIM(RTRIM(Email)) = '' THEN 1 ELSE 0 END) AS Blank_Email,
    SUM(CASE WHEN LTRIM(RTRIM(Phone)) = '' THEN 1 ELSE 0 END) AS Blank_Phone,
    SUM(CASE WHEN LTRIM(RTRIM(City)) = '' THEN 1 ELSE 0 END) AS Blank_City,
    SUM(CASE WHEN LTRIM(RTRIM(State)) = '' THEN 1 ELSE 0 END) AS Blank_State,
    SUM(CASE WHEN LTRIM(RTRIM(RegistrationDate)) = '' THEN 1 ELSE 0 END) AS Blank_RegistrationDate,
    SUM(CASE WHEN LTRIM(RTRIM(IsActive)) = '' THEN 1 ELSE 0 END) AS Blank_IsActive
FROM dbo.Students_RAW;

-- check: Leading and trailing spaces
SELECT
    StudentID,
    FullName,
    Email,
    Phone,
    City,
    State
FROM dbo.Students_RAW
WHERE
    StudentID <> LTRIM(RTRIM(StudentID))
    OR FullName <> LTRIM(RTRIM(FullName))
    OR Email <> LTRIM(RTRIM(Email))
    OR Phone <> LTRIM(RTRIM(Phone))
    OR City <> LTRIM(RTRIM(City))
    OR State <> LTRIM(RTRIM(State));

-- verify that STUDENTID every value can be converted into an integer.
SELECT STUDENTID FROM STUDENTS_RAW
WHERE TRY_CONVERT(INT,STUDENTID) IS NULL
-- check: Positive StudentID values. StudentID may be numeric but still contain an invalid value such as 0 or a negative number.
SELECT StudentID
FROM dbo.Students_RAW
WHERE TRY_CONVERT(INT, StudentID) <= 0;
-- check: Email format validation
SELECT StudentID, Email
FROM dbo.Students_RAW
WHERE Email NOT LIKE '%@%';

--check: Phone number length and records other than digits
SELECT StudentID, Phone
FROM dbo.Students_RAW
WHERE LEN(Phone) <> 10 OR Phone LIKE '%[^0-9]%';
-- verify whether all 900 registration dates can be converted into SQL Server's DATE data type.
seLECT REGISTRATIONDATE FROM STUDENTS_RAW
WHERE TRY_CONVERT(date, RegistrationDate) IS NULL
-- identify the earliest and latest student registration dates. T
SELECT MIN(TRY_CONVERT(DATE, RegistrationDate)) AS Earliest_Registration, MAX(TRY_CONVERT(date, RegistrationDate)) AS LATEST_REGISTATN FROM Students_RAW

-- check: IsActive DISTINCT values
SELECT DISTINCT ISACTIVE FROM STUDENTS_RAW
SELECT ISACTIVE, COUNT(*) AS TOTAL_COUNT FROM STUDENTS_RAW
GROUP BY ISACTIVE
--check whether every value is either 0 or 1
SELECT STUDENTID, ISACTIVE FROM Students_RAW
WHERE ISACTIVE NOT IN ('0','1')
--- understand where the students are located.
SELECT DISTINCT City,COUNT(*) AS TOTAL_ENROLLS FROM Students_RAW
GROUP BY CITY
ORDER BY TOTAL_ENROLLS
-- check: State distribution
selECT STATE, COUNT(*) TOTAL_COUNT FROM Students_RAW
GROUP BY STATE
ORDER BY TOTAL_COUNT
-=-- verify whether each city is consistently associated with the same state.
SELECT CITY, COUNT(DISTINCT STATE) TOTAL_ENROLLS FROM Students_RAW
GROUP BY City
HAVING COUNT(DISTINCT State)>1
-- verify that no student has a registration date later than the current date.
SELECT  StudentID FROM Students_RAW
WHERE TRY_CONVERT(date, RegistrationDate)>CAST(GETDATE() AS DATE)
--check: RegistrationDate distribution by year. This is useful for identifying registration trends and checking whether the date range is reasonable.
SELECT YEAR(TRY_CONVERT(date, RegistrationDate)) AS Registration_Year,
COUNT(*) AS TOTRAL_ENROLLS
FROM Students_RAW
GROUP BY YEAR(TRY_CONVERT(date, RegistrationDate))
ORDER BY TOTRAL_ENROLLS
---- check: Registration dates outside the expected range
-- 1ST CHECK EARLIEST DATE
SELECT StudentID, MIN(RegistrationDate) FROM Students_RAW
GROUP BY StudentID
SELECT StudentID, RegistrationDate
FROM dbo.Students_RAW
WHERE TRY_CONVERT(DATE, RegistrationDate) < '2024-01-01'
-- check: FullName consistency
SELECT TOP 20 FullName
FROM dbo.Students_RAW
ORDER BY FullName;
-- objective was to check whether every FullName follows this pattern: Student_ + numeric value
-- [_] MEANS THE ACTUAL UNDERSCORE CHARACTER MUST APPEAR
-- SUBSTRING(expression, start, length) - expression: the text we want to extract.- start: the position from which extraction begins. - length: the maximum number of characters to extract.
-- We wanted to find names that either:
-- 1. Do not start with the expected Student_ pattern, or
-- 2. Have a suffix that is not numeric.
SELECT StudentID, FullName
FROM Students_RAW
WHERE FullName NOT LIKE 'Student[_]%' OR TRY_CONVERT(INT, SUBSTRING(FullName, 9, LEN(FullName))) IS NULL

-- check: FullName uniqueness
SELECT FULLNAME, COUNT(*) AS TOTAL_COUNT FROM Students_RAW
GROUP BY FullName
HAVING COUNT(*) > 1
--- check: RegistrationDate and StudentID relationship
-- whether student identifiers follow any relationship with registration dates.?
SELECT TOP 15 StudentID, FullName, RegistrationDate
FROM dbo.Students_RAW
ORDER BY TRY_CONVERT(DATE, RegistrationDate), TRY_CONVERT(INT, StudentID)

-- Our observed rule was: StudentID = Days since 2024-01-01 + 1001
SELECT STUDENTID, FULLNAME, RegistrationDate
FROM Students_RAW
WHERE TRY_CONVERT(INT, STUDENTID) <> DATEDIFF(DAY,'2024-01-01', TRY_CONVERT(DATE,RegistrationDate))+ 1001
-- check: Verify the StudentID sequence itself

SELECT MIN(TRY_CONVERT(int, STUDENTID)) AS Minimum_StudentID,
MAX(TRY_CONVERT(int, STUDENTID)) AS MAX_STUDENTID,
COUNT(DISTINCT STUDENTID) AS Unique_StudentIDs,
MAX(TRY_CONVERT(INT, StudentID)) - MIN(TRY_CONVERT(INT, StudentID)) + 1 AS Expected_Sequence_Count
FROM STUDENTS_RAW

-- check: Students_RAW column data types
SELECT COLUMN_NAME, DATA_TYPE,CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Students_RAW'
ORDER BY ORDINAL_POSITION

-=---- -=---- Next dataset: Trainers_RAW
select COUNT(*) AS TOTAL_ROWS FROM Trainers_RAW

SELECT TOP 10 *
FROM dbo.Trainers_RAW

-- check: NULL values
SELECT COUNT(*) AS TOTAL_ROWS,
SUM(CASE WHEN TRAINERID IS NULL THEN 1 ELSE 0 END) AS NULL_TRAINERIDS,
SUM(CASE WHEN TRAINERNAME IS NULL THEN 1 ELSE 0 END) AS NULL_TRAINERNAME,
SUM(CASE WHEN EXPERTISE IS NULL THEN 1 ELSE 0 END) AS NULL_EXPERTISE,
SUM(CASE WHEN SATISFACTIONSCORE IS NULL THEN 1 ELSE 0 END) AS NULL_SATISFACTIONSCORE
FROM Trainers_RAW

-- check: Duplicate TrainerID
SELECT TRAINERID, COUNT(*) AS DUPLICATES FROM Trainers_RAW
GROUP BY TrainerID
HAVING COUNT(*) >1

-- check: Exact duplicate trainer records
SELECT TrainerID, TrainerName, Expertise, SatisfactionScore,COUNT(*) AS Duplicate_Count
FROM dbo.Trainers_RAW
GROUP BY TrainerID,TrainerName,Expertise,SatisfactionScore
HAVING COUNT(*) > 1
-- check: Duplicate TrainerName values
SELECT TrainerName, COUNT(*) AS Name_Count
FROM dbo.Trainers_RAW
GROUP BY TrainerName
HAVING COUNT(*) > 1;

-- check: Blank or whitespace-only values
SELECT
    SUM(CASE WHEN LTRIM(RTRIM(TrainerID)) = '' THEN 1 ELSE 0 END) AS Blank_TrainerID,
    SUM(CASE WHEN LTRIM(RTRIM(TrainerName)) = '' THEN 1 ELSE 0 END) AS Blank_TrainerName,
    SUM(CASE WHEN LTRIM(RTRIM(Expertise)) = '' THEN 1 ELSE 0 END) AS Blank_Expertise,
    SUM(CASE WHEN LTRIM(RTRIM(SatisfactionScore)) = '' THEN 1 ELSE 0 END) AS Blank_SatisfactionScore
FROM dbo.Trainers_RAW;

-- check: Leading and trailing spaces
SELECT TrainerID, TrainerName, Expertise FROM Trainers_RAW
WHERE TrainerID <> LTRIM(RTRIM(TrainerID)) OR TrainerName<>LTRIM(RTRIM(TrainerName)) OR Expertise<>LTRIM(RTRIM(Expertise))

-- check: Validate TrainerID numeric values
SELECT TRAINERID FROM Trainers_RAW
WHERE TRY_CONVERT(int,TrainerID) IS NULL
-- check: Positive TrainerID values
SELECT TrainerID
FROM dbo.Trainers_RAW
WHERE TRY_CONVERT(INT, TrainerID) <= 0

-- check: TrainerName pattern validation
SELECT TRAINERID, TrainerName FROM Trainers_RAW
WHERE TrainerName NOT LIKE 'TRAINER[_]%' OR TRY_CONVERT(INT,SUBSTRING(TRAINERNAME,9,LEN(TrainerName))) IS NULL

-- check: TrainerID and TrainerName relationship
-- apparent relationship is: TrainerID = Numeric suffix + 4000
SELECT TrainerID, TrainerName
FROM dbo.Trainers_RAW
WHERE TRY_CONVERT(INT, SUBSTRING(TrainerName, 9, LEN(TrainerName))) <> TRY_CONVERT(INT, TrainerID) - 4000

-- check: SatisfactionScore numeric validation IS NULL GIVES ROWS WHIH CANNOT BE CONVERTED
sELECT TrainerID, SatisfactionScore FROM Trainers_RAW
WHERE TRY_CONVERT(decimal(5,2),SatisfactionScore) IS NULL

-- Check: SatisfactionScore range validation
SELECT TrainerID, SatisfactionScore
FROM dbo.Trainers_RAW
WHERE TRY_CONVERT(DECIMAL(5,2), SatisfactionScore) < 1
   OR TRY_CONVERT(DECIMAL(5,2), SatisfactionScore) > 5;

-- check: SatisfactionScore distribution
SELECT MIN(TRY_CONVERT(decimal(5,2), SatisfactionScore)) AS MIN_SCORE,
MAX(TRY_CONVERT(decimal(5,2), SatisfactionScore)) AS MAX_SCORE,
AVG(TRY_CONVERT(decimal(5,2), SatisfactionScore))  AS Average_Score
FROM Trainers_RAW

-- check: SatisfactionScore by trainer
SELECT TrainerID, TrainerName, TRY_CONVERT(DECIMAL(5,2), SatisfactionScore) AS SatisfactionScore
FROM dbo.Trainers_RAW
ORDER BY TRY_CONVERT(DECIMAL(5,2), SatisfactionScore) DESC
-- check: Expertise distribution: understand how many trainers specialize in each subject.
SELECT Expertise, COUNT(*) AS Trainer_Count FROM Trainers_RAW
GROUP BY Expertise
ORDER BY Trainer_Count DESC
-- check: SatisfactionScore by Expertise: understand whether satisfaction scores differ across trainer expertise areas.
SELECT
    Expertise,
    COUNT(*) AS Trainer_Count,
    AVG(TRY_CONVERT(DECIMAL(5,2), SatisfactionScore)) AS Average_Satisfaction,
    MIN(TRY_CONVERT(DECIMAL(5,2), SatisfactionScore)) AS Minimum_Satisfaction,
    MAX(TRY_CONVERT(DECIMAL(5,2), SatisfactionScore)) AS Maximum_Satisfaction
FROM dbo.Trainers_RAW
GROUP BY Expertise
ORDER BY Average_Satisfaction DESC;
-- check: TrainerID sequence:validate whether the identifiers form a continuous sequence from 4001 to 4010.
SELECT MIN(TRY_CONVERT(int, TrainerID)) AS Minimum_TrainerID,
MAX(TRY_CONVERT(int, TrainerID)) AS MAX_TrainerID,
COUNT(DISTINCT TrainerID) AS Unique_TrainerIDs,
MAX(TRY_CONVERT(int, TrainerID)) - MIN(TRY_CONVERT(int, TrainerID)) + 1 AS Expected_Sequence_Count
FROM Trainers_RAW

-- check: Inspect distinct Expertise values
SELECT DISTINCT Expertise
FROM dbo.Trainers_RAW
ORDER BY Expertise;

-- let's verify that all four columns are still stored as NVARCHAR(MAX).
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Trainers_RAW'
ORDER BY ORDINAL_POSITION;

------------- Next: TrainerCourseMapping_RAW
SELECT * FROM TrainerCourseMapping_RAW
-- Check for NULL values
SELECT
    SUM(CASE WHEN MappingID IS NULL THEN 1 ELSE 0 END) AS Null_MappingID,
    SUM(CASE WHEN TrainerID IS NULL THEN 1 ELSE 0 END) AS Null_TrainerID,
    SUM(CASE WHEN CourseID IS NULL THEN 1 ELSE 0 END) AS Null_CourseID,
    SUM(CASE WHEN AssignedDate IS NULL THEN 1 ELSE 0 END) AS Null_AssignedDate
FROM dbo.TrainerCourseMapping_RAW
-- Check duplicate MappingIDs
SELECT MappingID, COUNT(*) AS Duplicate_Count
FROM dbo.TrainerCourseMapping_RAW
GROUP BY MappingID
HAVING COUNT(*) > 1
-- Check exact duplicate records
SELECT MappingID, TrainerID, CourseID, AssignedDate, COUNT(*) AS Duplicate_Count
FROM dbo.TrainerCourseMapping_RAW
GROUP BY MappingID, TrainerID, CourseID, AssignedDate
HAVING COUNT(*) > 1
--Check duplicate TrainerID–CourseID combinations
SELECT TrainerID, CourseID, COUNT(*) AS Assignment_Count
FROM dbo.TrainerCourseMapping_RAW
GROUP BY TrainerID, CourseID
HAVING COUNT(*) > 1
ORDER BY Assignment_Count DESC;
-- Inspect the six repeated combinations
SELECT *
FROM dbo.TrainerCourseMapping_RAW
WHERE (TrainerID = '4008' AND CourseID = '501')
   OR (TrainerID = '4002' AND CourseID = '502')
   OR (TrainerID = '4008' AND CourseID = '502')
   OR (TrainerID = '4001' AND CourseID = '504')
   OR (TrainerID = '4006' AND CourseID = '506')
   OR (TrainerID = '4006' AND CourseID = '510')
ORDER BY TrainerID, CourseID, AssignedDate
-- Check blank or whitespace-only values
SELECT SUM(CASE WHEN NULLIF(LTRIM(RTRIM(MappingID)),'') IS NULL THEN 1 ELSE 0 END) AS Blank_MappingID,
SUM(CASE WHEN NULLIF(LTRIM(RTRIM(TrainerID)),'') IS NULL THEN 1 ELSE 0 END) AS Blank_TrainerID,
SUM(CASE WHEN NULLIF (LTRIM(RTRIM(COURSEID)),'') IS NULL THEN 1 ELSE 0 END) AS BANK_COURSEID,
SUM(CASE WHEN NULLIF(LTRIM(RTRIM(ASSIGNEDDATE)),'') IS NULL THEN 1 ELSE 0 END) AS Blank_ASSIGNEDDATE 
FROM dbo.TrainerCourseMapping_RAW
-- Check leading and trailing spaces
SELECT *
FROM dbo.TrainerCourseMapping_RAW
WHERE MappingID <> LTRIM(RTRIM(MappingID))
   OR TrainerID <> LTRIM(RTRIM(TrainerID))
   OR CourseID <> LTRIM(RTRIM(CourseID))
   OR AssignedDate <> LTRIM(RTRIM(AssignedDate));


--Validate MappingID conversion to INT: appingID should be an integer because it is an identifier.
SELECT MappingID
FROM dbo.TrainerCourseMapping_RAW
WHERE TRY_CONVERT(INT, MappingID) IS NULL
--Check whether MappingID values are positive: numeric identifier should not be zero or negative in our proposed table design.
SELECT MappingID
FROM TrainerCourseMapping_RAW
WHERE TRY_CONVERT(INT, MappingID) <= 0
--Validate TrainerID conversion to INT
SELECT TrainerID
FROM dbo.TrainerCourseMapping_RAW
WHERE TRY_CONVERT(INT, MappingID) IS NULL
-- Check whether TrainerID values are positive
SELECT TrainerID
FROM dbo.TrainerCourseMapping_RAW
WHERE TRY_CONVERT(INT, TrainerID) <= 0;

-- Validate CourseID conversion to INT
SELECT CourseID
FROM dbo.TrainerCourseMapping_RAW
WHERE TRY_CONVERT(INT, MappingID) IS NULL
-- Check whether CourseID values are positive
SELECT CourseID
FROM dbo.TrainerCourseMapping_RAW
WHERE TRY_CONVERT(INT, CourseID) <= 0
-- Validate AssignedDate conversion to DATE: check whether all assignment dates can be converted into SQL Server's DATE data type.
SELECT AssignedDate
FROM dbo.TrainerCourseMapping_RAW
WHERE TRY_CONVERT(DATE, AssignedDate) IS NULL;

-- Check the assignment date range
SELECT
    MIN(TRY_CONVERT(DATE, AssignedDate)) AS Earliest_AssignedDate,
    MAX(TRY_CONVERT(DATE, AssignedDate)) AS Latest_AssignedDate
FROM dbo.TrainerCourseMapping_RAW;
-- Check for future assignment dates: verify any assignment date is later than today's date
SELECT * FROM TrainerCourseMapping_RAW
WHERE TRY_CONVERT(DATE,AssignedDate) > CAST(GETDATE() AS date)
-- Monthly assignment distribution. understand how many trainer-course assignments occurred in each month.
SELECT YEAR(TRY_CONVERT(DATE,AssignedDate)) AS Assignment_Year,
MONTH(TRY_CONVERT(DATE,AssignedDate)) AS Assignment_Month,
DATENAME(MONTH, TRY_CONVERT(DATE, AssignedDate)) AS Month_Name,
COUNT(*) AS Total_Assignments
FROM TrainerCourseMapping_RAW
GROUP BY YEAR(TRY_CONVERT(DATE,AssignedDate)),
MONTH(TRY_CONVERT(DATE,AssignedDate)),
DATENAME(MONTH, TRY_CONVERT(DATE, AssignedDate))
ORDER BY Assignment_Year, Assignment_Month;
-- Check TrainerID referential integrity: Every TrainerID in TrainerCourseMapping_RAW should exist in Trainers_RAW.
SELECT TCM.TRAINERID, T.TRAINERID FROM TrainerCourseMapping_RAW TCM
LEFT JOIN Trainers_RAW T
ON TRY_CONVERT(int, TCM.TrainerID)=TRY_CONVERT(int,T.TRAINERID)
WHERE TCM.TRAINERID IS NULL
-- Check CourseID referential integrity: CourseID in TrainerCourseMapping_RAW should exist in Courses_RAW.
SELECT TCM.CourseID,C.COURSEID
FROM TrainerCourseMapping_RAW TCM
LEFT JOIN Courses_RAW C
ON TRY_CONVERT(INT,TCM.CourseID)=TRY_CONVERT(INT,C.COURSEID)
WHERE C.CourseID IS NULL
-- Check the number of unique trainers and courses
SELECT
    COUNT(DISTINCT TrainerID) AS Unique_Trainers,
    COUNT(DISTINCT CourseID) AS Unique_Courses,
    COUNT(*) AS Total_Mapping_Records
FROM dbo.TrainerCourseMapping_RAW;

-- Identify trainers without course assignments
-- 1ST REVIEW 2 TABLES
SELECT * FROM TRAINERS_RAW T
JOIN TrainerCourseMapping_RAW TCM
ON TRY_CONVERT(int,TCM.TRAINERID)=TRY_CONVERT(int,T.TrainerID)

SELECT t.TrainerID, t.TrainerName, t.Expertise, m.CourseID
FROM dbo.Trainers_RAW AS t
LEFT JOIN dbo.TrainerCourseMapping_RAW AS m
    ON TRY_CONVERT(INT, t.TrainerID) = TRY_CONVERT(INT, m.TrainerID)
WHERE m.TrainerID IS NULL

--  Identify courses without trainer assignments.
SELECT c.CourseID, c.CourseName, c.Category
FROM dbo.Courses_RAW AS c
LEFT JOIN dbo.TrainerCourseMapping_RAW AS m
ON TRY_CONVERT(INT, c.CourseID) = TRY_CONVERT(INT, m.CourseID)
WHERE m.CourseID IS NULL;

SELECT c.CourseID, c.CourseName, c.Category
FROM dbo.Courses_RAW AS c
LEFT JOIN dbo.TrainerCourseMapping_RAW AS m
ON TRY_CONVERT(INT, c.CourseID) = TRY_CONVERT(INT, m.CourseID)
WHERE m.MappingID IS NULL

-- Check the number of assignments per trainer: understand how many mapping records each trainer has.
SELECT T.TRAINERID, T.TRAINERNAME, T.EXPERTISE,
COUNT(M.TRAINERID) AS TOTAL_ASSIGNMENTS
FROM TRAINERS_RAW AS T
LEFT JOIN TRAINERCOURSEMAPPING_RAW AS M
ON TRY_CONVERT(INT,M.TRAINERID)=TRY_CONVERT(INT,T.TrainerID)
GROUP BY T.TRAINERID, T.TRAINERNAME, T.EXPERTISE
-- Check the number of distinct courses assigned to each trainer
SELECT  T.TRAINERID, T.TRAINERNAME,
COUNT(DISTINCT M.COURSEID) AS UNIQUE_COURSE
FROM TRAINERS_RAW AS T
LEFT JOIN  TRAINERCOURSEMAPPING_RAW AS M
ON TRY_CONVERT(INT,M.TRAINERID)=TRY_CONVERT(INT,T.TrainerID)
GROUP BY T.TRAINERID, T.TRAINERNAME
-- Check the number of trainers assigned to each course, we examined assignments from the trainer's perspective.NOW examine them from the course's perspective.
SELECT C.COURSEID,  c.CourseName,COUNT(DISTINCT M.TRAINERID) AS TRAINERS_ASSIGNED FROM Courses_RAW AS C
LEFT JOIN TRAINERCOURSEMAPPING_RAW AS M
ON TRY_CONVERT(INT,C.COURSEID)=TRY_CONVERT(INT,M.COURSEID)
GROUP BY C.COURSEID,  c.CourseName
ORDER BY TRAINERS_ASSIGNED DESC, c.CourseID;
-- Check repeated assignments by course: ONE COURSE --> HOW MANY TRAINERS ASSIGNED
SELECT
    c.CourseID,
    c.CourseName,
    COUNT(*) AS Total_Assignment_Records,
    COUNT(DISTINCT m.TrainerID) AS Unique_Trainers,
    COUNT(*) - COUNT(DISTINCT m.TrainerID) AS Additional_Assignment_Records
FROM dbo.Courses_RAW AS c
INNER JOIN dbo.TrainerCourseMapping_RAW AS m
    ON TRY_CONVERT(INT, c.CourseID) = TRY_CONVERT(INT, m.CourseID)
GROUP BY c.CourseID, c.CourseName
ORDER BY Additional_Assignment_Records DESC, c.CourseID;
-- Verify MappingID sequence continuity
SELECT
    MIN(TRY_CONVERT(INT, MappingID)) AS Minimum_MappingID,
    MAX(TRY_CONVERT(INT, MappingID)) AS Maximum_MappingID,
    COUNT(DISTINCT MappingID) AS Unique_MappingIDs,
    MAX(TRY_CONVERT(INT, MappingID))
      - MIN(TRY_CONVERT(INT, MappingID)) + 1 AS Expected_Sequence_Count
FROM dbo.TrainerCourseMapping_RAW;

-- Verify the TrainerCourseMapping_RAW column data types
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='TrainerCourseMapping_RAW'
ORDER BY ORDINAL_POSITION;


------------------------- Next table: Enrollments_RAW-----------
SELECT TOP 10 *
FROM dbo.Enrollments_RAW;

-- Check missing values: check whether any of the six columns contain NULL values across all 1,200 records.
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN EnrollmentID IS NULL THEN 1 ELSE 0 END) AS Null_EnrollmentID,
    SUM(CASE WHEN StudentID IS NULL THEN 1 ELSE 0 END) AS Null_StudentID,
    SUM(CASE WHEN CourseID IS NULL THEN 1 ELSE 0 END) AS Null_CourseID,
    SUM(CASE WHEN EnrollmentDate IS NULL THEN 1 ELSE 0 END) AS Null_EnrollmentDate,
    SUM(CASE WHEN Discount IS NULL THEN 1 ELSE 0 END) AS Null_Discount,
    SUM(CASE WHEN PaymentStatus IS NULL THEN 1 ELSE 0 END) AS Null_PaymentStatus
FROM dbo.Enrollments_RAW;

--- CHECK: Duplicate EnrollmentIDs
SELECT EnrollmentID,COUNT(*) AS Occurrence_Count
FROM dbo.Enrollments_RAW
GROUP BY EnrollmentID
HAVING COUNT(*) > 1;
-- CHECK: Exact duplicate records
SELECT StudentID, CourseID, EnrollmentDate, Discount,PaymentStatus, COUNT(*) AS Occurrence_Count
FROM dbo.Enrollments_RAW
GROUP BY StudentID, CourseID, EnrollmentDate, Discount, PaymentStatus
HAVING COUNT(*) > 1
-- CHECK:Blank or whitespace-only values: a column can contain an empty string or spaces instead of NULL.
SELECT
    SUM(CASE WHEN LTRIM(RTRIM(EnrollmentID)) = '' THEN 1 ELSE 0 END) AS Blank_EnrollmentID,
    SUM(CASE WHEN LTRIM(RTRIM(StudentID)) = '' THEN 1 ELSE 0 END) AS Blank_StudentID,
    SUM(CASE WHEN LTRIM(RTRIM(CourseID)) = '' THEN 1 ELSE 0 END) AS Blank_CourseID,
    SUM(CASE WHEN LTRIM(RTRIM(EnrollmentDate)) = '' THEN 1 ELSE 0 END) AS Blank_EnrollmentDate,
    SUM(CASE WHEN LTRIM(RTRIM(Discount)) = '' THEN 1 ELSE 0 END) AS Blank_Discount,
    SUM(CASE WHEN LTRIM(RTRIM(PaymentStatus)) = '' THEN 1 ELSE 0 END) AS Blank_PaymentStatus
FROM dbo.Enrollments_RAW;
-- CHECK: Leading and trailing spaces
SELECT
    SUM(CASE WHEN EnrollmentID <> LTRIM(RTRIM(EnrollmentID)) THEN 1 ELSE 0 END) AS EnrollmentID_Spaces,
    SUM(CASE WHEN StudentID <> LTRIM(RTRIM(StudentID)) THEN 1 ELSE 0 END) AS StudentID_Spaces,
    SUM(CASE WHEN CourseID <> LTRIM(RTRIM(CourseID)) THEN 1 ELSE 0 END) AS CourseID_Spaces,
    SUM(CASE WHEN EnrollmentDate <> LTRIM(RTRIM(EnrollmentDate)) THEN 1 ELSE 0 END) AS EnrollmentDate_Spaces,
    SUM(CASE WHEN Discount <> LTRIM(RTRIM(Discount)) THEN 1 ELSE 0 END) AS Discount_Spaces,
    SUM(CASE WHEN PaymentStatus <> LTRIM(RTRIM(PaymentStatus)) THEN 1 ELSE 0 END) AS PaymentStatus_Spaces
FROM dbo.Enrollments_RAW;
-- CHECK: Validate EnrollmentID conversion to INT: Before creating the CLEAN table, we need to verify every EnrollmentID be converted into an integer.
SELECT EnrollmentID
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(INT, EnrollmentID) IS NULL;
-- Check whether EnrollmentID values are positive
SELECT ENROLLMENTID,  TRY_CONVERT(INT, EnrollmentID) AS Converted_EnrollmentID FROM ENROLLMENTS_RAW
WHERE TRY_CONVERT(INT, EnrollmentID) <=0
-- Validate StudentID conversion to INT
SELECT StudentID
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(INT, StudentID) IS NULL;
-- Check whether StudentIDs are positive
SELECT StudentID, TRY_CONVERT(INT, StudentID) AS Converted_StudentID
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(INT, StudentID) <= 0;
--Validate CourseID conversion to INT
SELECT
    CourseID
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(INT, CourseID) IS NULL;
-- Check whether CourseIDs are positive
SELECT
    CourseID,
    TRY_CONVERT(INT, CourseID) AS Converted_CourseID
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(INT, CourseID) <= 0;
-- Validate EnrollmentDate conversion to DATE
SELECT EnrollmentDate
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(DATE, EnrollmentDate) IS NULL;
-- Check the enrollment date range
SELECT
MIN(EnrollmentDate) AS EARLIEST_DATE,
MAX(EnrollmentDate) AS LATEST_DATE FROM Enrollments_RAW
-- Check for future enrollment dates
SELECT EnrollmentID, StudentID, CourseID, EnrollmentDate
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(DATE, EnrollmentDate) > CAST(GETDATE() AS DATE);
-- Check enrollment dates before 2025
SELECT EnrollmentID, StudentID, CourseID, EnrollmentDate
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(DATE, EnrollmentDate) < '2025-01-01'
-- Analyse PaymentStatus values
SELECT DISTINCT PaymentStatus
FROM dbo.Enrollments_RAW
ORDER BY PaymentStatus;
-- Count records by PaymentStatus
SELECT PAYMENTSTATUS, COUNT(*) AS Enrollment_Count FROM Enrollments_RAW
GROUP BY PaymentStatus
ORDER BY Enrollment_Count
-- Validate allowed PaymentStatus values: check whether any records contain values outside these three expected categories.
SELECT EnrollmentID, PaymentStatus
FROM dbo.Enrollments_RAW
WHERE PaymentStatus NOT IN ('Paid', 'Partially Paid', 'Unpaid')
-- Analyse Discount values: identify the distinct discount values present in the entire dataset.
SELECT DISTINCT TRY_CONVERT(DECIMAL(10,2), Discount) AS DISCOUNT_VALUES
FROM dbo.Enrollments_RAW
ORDER BY TRY_CONVERT(DECIMAL(10,2), Discount);
-- Validate Discount conversion to DECIMAL
SELECT Discount
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(DECIMAL(10,2), Discount) IS NULL;
-- -- Check for negative discounts
SELECT Discount, TRY_CONVERT(DECIMAL(10,2), Discount) AS Converted_Discount
FROM dbo.Enrollments_RAW
WHERE TRY_CONVERT(DECIMAL(10,2), Discount) < 0
-- Check the maximum discount value
SELECT
    MAX(TRY_CONVERT(DECIMAL(10,2), Discount)) AS Maximum_Discount,
    MIN(TRY_CONVERT(DECIMAL(10,2), Discount)) AS Minimum_Discount
FROM dbo.Enrollments_RAW;
-- Check Discount distribution
SELECT TRY_CONVERT(DECIMAL(10,2), Discount) AS Discount_Value,
    COUNT(*) AS Enrollment_Count
FROM dbo.Enrollments_RAW
GROUP BY TRY_CONVERT(DECIMAL(10,2), Discount)
ORDER BY Discount_Value;
-- Check the relationship between EnrollmentID and its sequence: We are checking the pattern, not assuming that every number must exist.
SELECT MIN(TRY_CONVERT(INT,EnrollmentID)) AS Minimum_EnrollmentID,
  MAX(TRY_CONVERT(INT, EnrollmentID)) AS Maximum_EnrollmentID,
  COUNT(DISTINCT EnrollmentID) AS TOTAL_ENROLLS,
   MAX(TRY_CONVERT(INT, EnrollmentID))- MIN(TRY_CONVERT(INT,EnrollmentID)) + 1 AS Expected_Sequence_Count
  FROM Enrollments_RAW

-- Verify StudentID references against Students_RAW: referential integrity FOR creating the foreign key relationship in the CLEAN tables.
SELECT E.STUDENTID,E.EnrollmentID FROM Enrollments_RAW AS E
LEFT JOIN Students_RAW AS S
ON TRY_CONVERT(INT, e.StudentID) = TRY_CONVERT(INT, s.StudentID)
WHERE S.StudentID IS NULL
-- Check multiple enrollments by the same student in the same course
-- investigate whether a student has enrolled in the same course more than once.
SELECT StudentID, CourseID, COUNT(*) AS Enrollment_Count
FROM dbo.Enrollments_RAW
GROUP BY StudentID, CourseID
HAVING COUNT(*) > 1
ORDER BY Enrollment_Count DESC;
/*Now we need to inspect their:
- EnrollmentIDs
- EnrollmentDates
- Discounts
- PaymentStatuses*/
SELECT E.ENROLLMENTID,E.STUDENTID,E.COURSEID,E.DISCOUNT,TRY_CONVERT(DATE, e.EnrollmentDate) AS EnrollmentDate
FROM Enrollments_RAW AS E
INNER JOIN (SELECT StudentID, CourseID, COUNT(*) AS Enrollment_Count
FROM dbo.Enrollments_RAW
GROUP BY StudentID, CourseID
HAVING COUNT(*) > 1) AS D
ON E.StudentID=D.StudentID
AND E.CourseID=D.CourseID
ORDER BY e.StudentID, e.CourseID, TRY_CONVERT(DATE, e.EnrollmentDate);
-- Check repeated enrollments on the same date
SELECT StudentID, CourseID, TRY_CONVERT(DATE, EnrollmentDate) AS EnrollmentDate,
    COUNT(*) AS Enrollment_Count
FROM dbo.Enrollments_RAW
GROUP BY StudentID, CourseID, TRY_CONVERT(DATE, EnrollmentDate)
HAVING COUNT(*) > 1
ORDER BY Enrollment_Count DESC;

-- Analyse the number of courses taken by each student
SELECT StudentID,
    COUNT(DISTINCT CourseID) AS Unique_Courses
FROM dbo.Enrollments_RAW
GROUP BY StudentID
ORDER BY Unique_Courses DESC;
-- Distribution of students by number of distinct courses
SELECT UNIQUE_COURSES, COUNT(*) FROM (
select STUDENTID, COUNT(DISTINCT COURSEID) AS UNIQUE_COURSES FROM Enrollments_RAW GROUP BY StudentID
) AS A
GROUP BY UNIQUE_COURSES
ORDER BY Unique_Courses;
-- Identify students who have no enrollment records
SELECT s.StudentID, s.FullName
FROM dbo.Students_RAW AS s
WHERE NOT EXISTS
( SELECT 1 FROM dbo.Enrollments_RAW AS e WHERE e.StudentID = s.StudentID
);

-- Enrollment distribution by month
SELECT
    YEAR(TRY_CONVERT(DATE, EnrollmentDate)) AS Enrollment_Year,
    MONTH(TRY_CONVERT(DATE, EnrollmentDate)) AS Enrollment_Month,
    COUNT(*) AS Total_Enrollments
FROM dbo.Enrollments_RAW
GROUP BY
    YEAR(TRY_CONVERT(DATE, EnrollmentDate)),
    MONTH(TRY_CONVERT(DATE, EnrollmentDate))
ORDER BY
    Enrollment_Year,
    Enrollment_Month;


--------------------- next table: Payments_RAW ----------------
-- Check 1: Identify NULL values in Payments_RAW
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(CASE WHEN PaymentID IS NULL THEN 1 END) AS Null_PaymentID,
    COUNT(CASE WHEN EnrollmentID IS NULL THEN 1 END) AS Null_EnrollmentID,
    COUNT(CASE WHEN AmountPaid IS NULL THEN 1 END) AS Null_AmountPaid,
    COUNT(CASE WHEN PaymentDate IS NULL THEN 1 END) AS Null_PaymentDate
FROM dbo.Payments_RAW;
-- check: Duplicate PaymentID records
SELECT PaymentID,  COUNT(*) AS Occurrence_Count
FROM dbo.Payments_RAW
GROUP BY PaymentID
HAVING COUNT(*) > 1;

-- check: Exact duplicate payment records
SELECT EnrollmentID, AmountPaid, PaymentDate, COUNT(*) AS Occurrence_Count
FROM dbo.Payments_RAW
GROUP BY EnrollmentID, AmountPaid, PaymentDate
HAVING COUNT(*) > 1;
-- check: Blank or whitespace-only values
SELECT
    COUNT(CASE WHEN LTRIM(RTRIM(PaymentID)) = '' THEN 1 END) AS Blank_PaymentID,
    COUNT(CASE WHEN LTRIM(RTRIM(EnrollmentID)) = '' THEN 1 END) AS Blank_EnrollmentID,
    COUNT(CASE WHEN LTRIM(RTRIM(AmountPaid)) = '' THEN 1 END) AS Blank_AmountPaid,
    COUNT(CASE WHEN LTRIM(RTRIM(PaymentDate)) = '' THEN 1 END) AS Blank_PaymentDate
FROM dbo.Payments_RAW;

-- check: Leading and trailing spaces
SELECT
    COUNT(CASE WHEN PaymentID <> LTRIM(RTRIM(PaymentID)) THEN 1 END) AS PaymentID_Space_Rows,
    COUNT(CASE WHEN EnrollmentID <> LTRIM(RTRIM(EnrollmentID)) THEN 1 END) AS EnrollmentID_Space_Rows,
    COUNT(CASE WHEN AmountPaid <> LTRIM(RTRIM(AmountPaid)) THEN 1 END) AS AmountPaid_Space_Rows,
    COUNT(CASE WHEN PaymentDate <> LTRIM(RTRIM(PaymentDate)) THEN 1 END) AS PaymentDate_Space_Rows
FROM dbo.Payments_RAW;

--check: Validate PaymentID conversion to INT
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(TRY_CONVERT(INT, PaymentID)) AS Valid_PaymentID,
    COUNT(*) - COUNT(TRY_CONVERT(INT, PaymentID)) AS Invalid_PaymentID
FROM dbo.Payments_RAW;
-- check: Validate PaymentID values are positive
SELECT
    COUNT(*) AS Non_Positive_PaymentIDs
FROM dbo.Payments_RAW
WHERE TRY_CONVERT(INT, PaymentID) <= 0;

---check: Validate EnrollmentID conversion to INT
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(TRY_CONVERT(INT, EnrollmentID)) AS Valid_EnrollmentID,
    COUNT(*) - COUNT(TRY_CONVERT(INT, EnrollmentID)) AS Invalid_EnrollmentID
FROM dbo.Payments_RAW;
--check: Validate EnrollmentID values are positive
SELECT
    COUNT(*) AS Non_Positive_EnrollmentIDs
FROM dbo.Payments_RAW
WHERE TRY_CONVERT(INT, EnrollmentID) <= 0;
-- check: Validate AmountPaid conversion to DECIMAL
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(TRY_CONVERT(DECIMAL(10,2), AmountPaid)) AS Valid_AmountPaid,
    COUNT(*) - COUNT(TRY_CONVERT(DECIMAL(10,2), AmountPaid)) AS Invalid_AmountPaid
FROM dbo.Payments_RAW;
--check: Identify zero or negative payment amounts
SELECT
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(10,2), AmountPaid) = 0 THEN 1 END) AS Zero_Amount_Rows,
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(10,2), AmountPaid) < 0 THEN 1 END) AS Negative_Amount_Rows
FROM dbo.Payments_RAW;
--check: Validate PaymentDate conversion to DATE
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(TRY_CONVERT(DATE, PaymentDate)) AS Valid_PaymentDates,
    COUNT(*) - COUNT(TRY_CONVERT(DATE, PaymentDate)) AS Invalid_PaymentDates
FROM dbo.Payments_RAW;
-- check: Identify the payment date range
SELECT
    MIN(TRY_CONVERT(DATE, PaymentDate)) AS Earliest_PaymentDate,
    MAX(TRY_CONVERT(DATE, PaymentDate)) AS Latest_PaymentDate
FROM dbo.Payments_RAW;
/*our Enrollments_RAW dataset contains enrollment dates only from 2025-01-01 to 2025-12-31.
A payment date in April 2028 is substantially later than the enrollment period*/

-- check: Identify payment dates outside the expected enrollment period
SELECT COUNT(*) AS Payments_After_2025
FROM dbo.Payments_RAW
WHERE TRY_CONVERT(DATE, PaymentDate) > '2025-12-31';
/*enrollment dataset covers January–December 2025
835 out of 1,200 payment records (69.58%) have payment dates after December 31, 2025. 
Only 365 records (30.42%) have payment dates on or before December 31, 2025.*/

/*We need to separate:
- Payments after 2025 but already made.
- Payments dated after the current date, which require investigation.
*/
-- check: Identify payment dates in the future
SELECT
    COUNT(*) AS Future_PaymentDate_Rows
FROM dbo.Payments_RAW
WHERE TRY_CONVERT(DATE, PaymentDate) > CAST(GETDATE() AS DATE);

-- check: Inspect future-dated payment records
SELECT 
    PaymentID,
    EnrollmentID,
    AmountPaid,
    TRY_CONVERT(DATE, PaymentDate) AS Payment_Date
FROM dbo.Payments_RAW
WHERE TRY_CONVERT(DATE, PaymentDate) > CAST(GETDATE() AS DATE)
ORDER BY TRY_CONVERT(DATE, PaymentDate);
-- Compare payment dates with enrollment dates
SELECT TOP 20 P.PaymentID, E.ENROLLMENTID,
TRY_CONVERT(DATE,E.EnrollmentDate) AS Enrollment_Date,
    TRY_CONVERT(DATE, p.PaymentDate) AS Payment_Date,
    DATEDIFF(DAY,E.EnrollmentDate,P.PaymentDate) AS Days_Between_Enrollment_And_Payment
FROM Payments_RAW AS P
INNER JOIN Enrollments_RAW AS E
ON E.EnrollmentID=P.EnrollmentID
WHERE TRY_CONVERT(DATE, p.PaymentDate) > CAST(GETDATE() AS DATE)
ORDER BY p.PaymentID

--Quantify the payment delays across all 505 future-dated records: We need to calculate the min, max, and avg delay across all 505 future-dated payments.
SELECT COUNT(*) AS Total_Future_Payments,
MIN(DATEDIFF(DAY,TRY_CONVERT(DATE,E.ENROLLMENTDATE),TRY_CONVERT(DATE,P.PAYMENTDATE))) AS Minimum_Delay_Days,
MAX(DATEDIFF(DAY,TRY_CONVERT(DATE,E.ENROLLMENTDATE),TRY_CONVERT(DATE,P.PAYMENTDATE))) AS Maximum_Delay_Days,
AVG(CAST(DATEDIFF(DAY,TRY_CONVERT(DATE,E.ENROLLMENTDATE),TRY_CONVERT(DATE,P.PAYMENTDATE)) AS DECIMAL(10,2))) AS Average_Delay_Days
FROM Payments_RAW AS P
INNER JOIN Enrollments_RAW AS E ON P.EnrollmentID = E.EnrollmentID
WHERE TRY_CONVERT(DATE, P.PaymentDate) > CAST(GETDATE() AS DATE);

--check: Examine payment dates across the entire dataset
-- understand whether the remaining 695 records follow a different date pattern.
SELECT YEAR(TRY_CONVERT(DATE,PAYMENTDATE)) PAYMENT_YEAR,
 MONTH(TRY_CONVERT(DATE, PaymentDate)) AS Payment_Month,
COUNT(*) AS Payment_Count,
MIN(TRY_CONVERT(DATE, PaymentDate)) AS First_Payment_Date,
MAX(TRY_CONVERT(DATE, PaymentDate)) AS Last_Payment_Date
FROM Payments_RAW
GROUP BY YEAR(TRY_CONVERT(DATE,PAYMENTDATE)), MONTH(TRY_CONVERT(DATE, PaymentDate)) 
ORDER BY Payment_Year, Payment_Month;
/*pattern: the payment dates cover a continuous calendar period from January 1, 2025, through April 14, 2028.
importantly, the number of payment records in each month exactly matches the number of calendar days in that month.
Every calendar day from January 1, 2025, to April 14, 2028, has exactly one payment record.
The 505 future-dated records are part of the same continuous daily sequence.
*/

-- check: Determine whether PaymentID follows the same sequence as PaymentDate
/*We have established that payment dates advance by exactly one day for every record. Now we want to see whether PaymentID also increases in exactly the same order.*/
WITH PAYMENT_SEQUENCE AS (
SELECT TRY_CONVERT(int,PAYMENTID) AS PaymentID,
TRY_CONVERT(date,PaymentDate) AS PAYMENTDATE,
ROW_NUMBER() OVER(ORDER BY TRY_CONVERT(INT,PAYMENTID)) AS ID_Sequence,
ROW_NUMBER() OVER(ORDER BY TRY_CONVERT(DATE,PAYMENTDATE)) AS DATE_SEQUENCE
FROM Payments_RAW
)
SELECT COUNT(*) AS TOTAL_PAYMENTS,
    SUM(CASE WHEN ID_Sequence = Date_Sequence THEN 1 ELSE 0 END) AS Sequence_Matches,
    SUM(CASE WHEN ID_Sequence <> Date_Sequence THEN 1 ELSE 0 END) AS Sequence_Mismatches
FROM PAYMENT_SEQUENCE
/*We had discovered that:
- Payment dates cover 1,200 consecutive calendar days.
- Every calendar day has exactly one payment record.
- PaymentID increases in the same order as PaymentDate.
- 505 payment records are dated in the future.
- The average enrollment-to-payment delay for those 505 records is 758.59 days.
All 1,200 payment records have matching sequence positions when ordered by PaymentID and PaymentDate.*/


-- Let's inspect the relationship directly
SELECT TOP 10 PaymentID, EnrollmentID, AmountPaid, PaymentDate
FROM dbo.Payments_RAW
ORDER BY TRY_CONVERT(INT, PaymentID);
/*PaymentID increases by 1 in every row.
EnrollmentID also increases by 1.
PaymentDate advances by exactly one calendar day.
The first payment date is 1 January 2025.*/

-- check: Does each enrollment have only one payment record?
SELECT
    EnrollmentID,
    COUNT(*) AS Payment_Count
FROM dbo.Payments_RAW
GROUP BY EnrollmentID
HAVING COUNT(*) > 1;

-- check: Verify Payments-to-Enrollments referential integrity
-- Every payment should belong to an existing enrollment. For example, if Payments_RAW contains EnrollmentID = 2500, that enrollment must also exist in Enrollments_RAW.
SELECT P.PAYMENTID,E.EnrollmentID FROM Payments_RAW AS P
LEFT JOIN Enrollments_RAW E
ON E.EnrollmentID=P.EnrollmentID
WHERE E.EnrollmentID IS NULL
-- check: Are any payment dates earlier than their enrollment dates?
-- A payment dated before the corresponding enrollment could indicate an incorrect date or a source-data issue.
SELECT  P.PaymentID, P.EnrollmentID,TRY_CONVERT(date,P.PAYMENTDATE) AS Payment_Date,
TRY_CONVERT(date, E.EnrollmentDate) AS Enrollment_Date FROM Payments_RAW AS P
INNER JOIN Enrollments_RAW AS E
ON E.EnrollmentID=P.ENROLLMENTID
WHERE TRY_CONVERT(DATE, P.PaymentDate) < TRY_CONVERT(DATE, E.EnrollmentDate);
-- check: Count payment dates before, on, and after enrollment
SELECT
    COUNT(*) AS Total_Payment_Records,
    SUM(CASE WHEN TRY_CONVERT(DATE, P.PaymentDate) < TRY_CONVERT(DATE, E.EnrollmentDate) THEN 1 ELSE 0 END) AS Payment_Before_Enrollment,
    SUM(CASE WHEN TRY_CONVERT(DATE, P.PaymentDate) = TRY_CONVERT(DATE, E.EnrollmentDate) THEN 1 ELSE 0 END) AS Payment_On_Enrollment_Date,
    SUM(CASE WHEN TRY_CONVERT(DATE, P.PaymentDate) > TRY_CONVERT(DATE, E.EnrollmentDate) THEN 1 ELSE 0 END) AS Payment_After_Enrollment
FROM dbo.Payments_RAW AS P
INNER JOIN dbo.Enrollments_RAW AS E ON P.EnrollmentID = E.EnrollmentID;
-- check: How many days early are these 180 payments: we also need to understand the severity of the mismatch.
SELECT COUNT(*) AS TOTAL_PAYMENTS,
MIN(DATEDIFF(DAY,TRY_CONVERT(DATE,E.EnrollmentDate),TRY_CONVERT(DATE, P.PaymentDate))) AS Minimum_Days_Before,
MAX(DATEDIFF(DAY,TRY_CONVERT(DATE,E.EnrollmentDate),TRY_CONVERT(DATE, P.PaymentDate))) AS MAX_Days_Before,
AVG(CAST(DATEDIFF(DAY, TRY_CONVERT(DATE, E.EnrollmentDate), TRY_CONVERT(DATE, P.PaymentDate)) AS DECIMAL(10,2))) AS Average_Days_Before
FROM Payments_RAW AS P
INNER JOIN Enrollments_RAW AS E  ON P.EnrollmentID = E.EnrollmentID
WHERE TRY_CONVERT(DATE, P.PaymentDate) < TRY_CONVERT(DATE, E.EnrollmentDate);

-- check: Profile the AmountPaid values
SELECT
    COUNT(*) AS Total_Payments,
    MIN(TRY_CONVERT(DECIMAL(10,2), AmountPaid)) AS Minimum_Amount,
    MAX(TRY_CONVERT(DECIMAL(10,2), AmountPaid)) AS Maximum_Amount,
    AVG(TRY_CONVERT(DECIMAL(10,2), AmountPaid)) AS Average_Amount,
    SUM(TRY_CONVERT(DECIMAL(12,2), AmountPaid)) AS Total_Amount_Paid
FROM dbo.Payments_RAW;
/*If we don't investigate unusually high or low payment amounts, they could distort averages and lead to misleading financial conclusions.
*/

-- check: Identify unusually high or low payment amounts (IQR outlier check)
/*IQR : statistical method used to identify potential outliers in numerical data. IQR measures the spread of the middle 50% of our data.
IQR = Q3-Q1
Lower=Q1-(1.5 * IQR)
Upper=Q3+(1.5* IQR)
PERCENTILE_CONT = calculates a percentile using continuous distribution. needs to be sorted 1st.
But to calculate a percentile, SQL Server needs to know the position of each value in an ordered sequence so USE WITHIN GROUP.
Without it, SQL Server cannot determine the ordered positions needed for the percentile calculation.
Suppose we want to calculate the 25th percentile (Q1): SQL Server must first consider the values in ascending order.
over() : This tells SQL Server to calculate the percentile across the entire result set.
*/

WITH Payment_Quartiles AS
(SELECT DISTINCT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY TRY_CONVERT(DECIMAL(10,2), AmountPaid)) OVER () AS Q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY TRY_CONVERT(DECIMAL(10,2), AmountPaid)) OVER () AS Q3 FROM dbo.Payments_RAW
),
Outlier_Limits AS
(SELECT Q1,Q3,
        Q3 - Q1 AS IQR,
        Q1 - 1.5 * (Q3 - Q1) AS Lower_Limit,
        Q3 + 1.5 * (Q3 - Q1) AS Upper_Limit FROM Payment_Quartiles
)
SELECT Q1,Q3,
    IQR,
    Lower_Limit,
    Upper_Limit,
    -- count the payment records that fall below the lower boundary.
    (SELECT COUNT(*) FROM dbo.Payments_RAW WHERE TRY_CONVERT(DECIMAL(10,2), AmountPaid) < Lower_Limit) AS Lower_Outliers,
    -- count payment records above the upper boundary.
    (SELECT COUNT(*) FROM dbo.Payments_RAW WHERE TRY_CONVERT(DECIMAL(10,2), AmountPaid) > Upper_Limit) AS Upper_Outliers
FROM Outlier_Limits;
--
-- check: Compare AmountPaid with PaymentStatus: BCOZ positive amount for an Unpaid enrollment deserves investigation.
SELECT E.PaymentStatus,
    COUNT(*) AS Total_Records,
    MIN(TRY_CONVERT(DECIMAL(10,2), P.AmountPaid)) AS Minimum_Amount,
    MAX(TRY_CONVERT(DECIMAL(10,2), P.AmountPaid)) AS Maximum_Amount,
    AVG(TRY_CONVERT(DECIMAL(10,2), P.AmountPaid)) AS Average_Amount,
    SUM(TRY_CONVERT(DECIMAL(12,2), P.AmountPaid)) AS Total_Amount
FROM dbo.Enrollments_RAW AS E
INNER JOIN dbo.Payments_RAW AS P ON E.EnrollmentID = P.EnrollmentID
GROUP BY E.PaymentStatus
ORDER BY E.PaymentStatus;

-- check: Inspect individual Unpaid records against course fees- JOIN ENROLLMENTS, PAYMENTS, COURSES

SELECT TOP 20
    E.EnrollmentID,
    E.PaymentStatus,
    E.CourseID,
    C.CourseName,
    TRY_CONVERT(DECIMAL(10,2), C.CourseFee) AS CourseFee,
    TRY_CONVERT(DECIMAL(10,2), E.Discount) AS Discount,
    TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) AS AmountPaid,
    TRY_CONVERT(DATE, P.PaymentDate) AS PaymentDate
FROM dbo.Enrollments_RAW AS E
INNER JOIN dbo.Payments_RAW AS P
    ON E.EnrollmentID = P.EnrollmentID
INNER JOIN dbo.Courses_RAW AS C
    ON E.CourseID = C.CourseID
WHERE E.PaymentStatus = 'Unpaid'
ORDER BY TRY_CONVERT(INT, E.EnrollmentID);
-- check: Compare AmountPaid with CourseFee across all payment statuses
/*classify each payment into three groups:
1. AmountPaid is greater than CourseFee.
2. AmountPaid is equal to CourseFee.
3. AmountPaid is less than CourseFee.*/
SELECT E.PAYMENTSTATUS,
COUNT(*) AS TOTAL_RECORDS,
SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), P.AmountPaid)>TRY_CONVERT(decimal(10,2), C.COURSEFEE) THEN 1 ELSE 0 END) AS Amount_Above_CourseFee,
SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) = TRY_CONVERT(DECIMAL(10,2), C.CourseFee) THEN 1 ELSE 0 END) AS Amount_Equal_CourseFee,
SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) < TRY_CONVERT(DECIMAL(10,2), C.CourseFee) THEN 1 ELSE 0 END) AS Amount_Below_CourseFee
FROM dbo.Enrollments_RAW AS E INNER JOIN Payments_RAW AS P
ON E.EnrollmentID=P.EnrollmentID
INNER JOIN Courses_RAW C ON C.CourseID=E.CourseID
GROUP BY E.PaymentStatus
ORDER BY E.PaymentStatus;
/*Estimated_Net_Fee = CourseFee * (1 - Discount / 100.0)
Example:
- CourseFee = ₹70,000
- Discount = 30%
Estimated_Net_Fee = 70,000 * (1 - 30/100) = 49,000
*/
-- check: Compare AmountPaid with the discounted course fee
SELECT TOP 20
    E.EnrollmentID,
    E.PaymentStatus,
    C.CourseName,
    TRY_CONVERT(DECIMAL(10,2), C.CourseFee) AS CourseFee,
    TRY_CONVERT(DECIMAL(10,2), E.Discount) AS Discount,
    TRY_CONVERT(DECIMAL(10,2), C.CourseFee) * (1 - TRY_CONVERT(DECIMAL(10,2), E.Discount) / 100.0) AS Estimated_Net_Fee,
    TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) AS AmountPaid
FROM dbo.Enrollments_RAW AS E
INNER JOIN dbo.Payments_RAW AS P
    ON E.EnrollmentID = P.EnrollmentID
INNER JOIN dbo.Courses_RAW AS C
    ON E.CourseID = C.CourseID
ORDER BY TRY_CONVERT(INT, E.EnrollmentID);
-- check: Compare AmountPaid with estimated net fee across all 1,200 records
WITH Payment_Comparison AS
(SELECT E.PaymentStatus,
        TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) AS AmountPaid,
        TRY_CONVERT(DECIMAL(10,2), C.CourseFee) * (1 - TRY_CONVERT(DECIMAL(10,2), E.Discount) / 100.0) AS Estimated_Net_Fee
    FROM dbo.Enrollments_RAW AS E
    INNER JOIN dbo.Payments_RAW AS P ON E.EnrollmentID = P.EnrollmentID
    INNER JOIN dbo.Courses_RAW AS C ON E.CourseID = C.CourseID
)
SELECT PaymentStatus,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN AmountPaid > Estimated_Net_Fee THEN 1 ELSE 0 END) AS Amount_Above_Net_Fee,
    SUM(CASE WHEN AmountPaid = Estimated_Net_Fee THEN 1 ELSE 0 END) AS Amount_Equal_Net_Fee,
    SUM(CASE WHEN AmountPaid < Estimated_Net_Fee THEN 1 ELSE 0 END) AS Amount_Below_Net_Fee
FROM Payment_Comparison
GROUP BY PaymentStatus
ORDER BY PaymentStatus;
/*Finding 1 — No payment amount exactly matches the estimated net fee.

Finding 2 — 502 records have amounts above the estimated net fee.

Finding 3 — 698 records have amounts below the estimated net fee.

Finding 4 — All three payment statuses contain both higher and lower amounts.

Even the Unpaid category has:
- 155 records above the estimated net fee.
- 218 records below the estimated net fee.

-- some records are marked Unpaid while containing positive amounts, we cannot confidently assume that the entire sum represents collected revenue.
That is why this checks matters: it helps us assess whether the payment data is trustworthy enough for financial analysis.
*/


-- check — PAY-33: Check payment records against the enrollment's payment status
SELECT
    E.PaymentStatus,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) = 0 THEN 1 ELSE 0 END) AS Zero_Amount,
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) > 0 THEN 1 ELSE 0 END) AS Positive_Amount,
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,2), P.AmountPaid) < 0 THEN 1 ELSE 0 END) AS Negative_Amount
FROM dbo.Enrollments_RAW AS E
INNER JOIN dbo.Payments_RAW AS P
    ON E.EnrollmentID = P.EnrollmentID
GROUP BY E.PaymentStatus
ORDER BY E.PaymentStatus;
-- check — PAY-34: Check whether PaymentID and EnrollmentID have a one-to-one relationship
SELECT
    EnrollmentID,
    COUNT(*) AS Payment_Count
FROM dbo.Payments_RAW
GROUP BY EnrollmentID
HAVING COUNT(*) > 1;
/*We have 1,200 payment records, and none of the enrollment IDs has multiple payment records. This supports one-enrollment-to-one-payment relationship,*/

-- check: Find enrollments without payment records: This matters because missing payment records can lead to incomplete financial reporting.
SELECT E.EnrollmentID, E.StudentID, E.CourseID, E.PaymentStatus
FROM dbo.Enrollments_RAW AS E
LEFT JOIN dbo.Payments_RAW AS P ON E.EnrollmentID = P.EnrollmentID
WHERE P.EnrollmentID IS NULL;

-- check — PAY-35: Identify payments referencing invalid EnrollmentIDs
SELECT P.PaymentID, P.EnrollmentID, P.AmountPaid, P.PaymentDate
FROM dbo.Payments_RAW AS P
LEFT JOIN dbo.Enrollments_RAW AS E ON P.EnrollmentID = E.EnrollmentID
WHERE E.EnrollmentID IS NULL;
-- check — PAY-36: Check whether PaymentID values are sequential and continuous
select MIN(TRY_CONVERT(int,PaymentID))AS Minimum_PaymentID,
MAX(TRY_CONVERT(int,PaymentID)) AS Maximum_PaymentID,
    COUNT(DISTINCT TRY_CONVERT(INT, PaymentID)) AS Unique_PaymentIDs,
MAX(TRY_CONVERT(int,PaymentID))  - MIN(TRY_CONVERT(int,PaymentID)) + 1 AS Expected_Sequence_Count,
 COUNT(*) AS Total_Records
FROM Payments_RAW

-- Check whether PaymentID and EnrollmentID follow a consistent relationship\
/*For example, your first records showed:
PaymentID	EnrollmentID	Difference
3001	2001	1000
3002	2002	1000
3003	2003	1000
THIS IS PATTERN INVESTIGATION
*/

SELECT COUNT(*) AS Total_Records,
SUM(CASE WHEN TRY_CONVERT(INT, PaymentID)- TRY_CONVERT(INT, EnrollmentID) = 1000 THEN 1 ELSE 0 END) AS Difference_Of_1000,
SUM(CASE WHEN TRY_CONVERT(INT, PaymentID) - TRY_CONVERT(INT, EnrollmentID) <> 1000 THEN 1 ELSE 0 END) AS Other_Differences,
MIN(TRY_CONVERT(INT, PaymentID) - TRY_CONVERT(INT, EnrollmentID)) AS Minimum_Difference,
MAX(TRY_CONVERT(INT, PaymentID) - TRY_CONVERT(INT, EnrollmentID)) AS Maximum_Difference
FROM dbo.Payments_RAW;
-- check — PAY-38: Check the relationship between PaymentDate and PaymentID
WITH Payment_Date_Pattern AS
(SELECT TRY_CONVERT(INT, PaymentID) AS PaymentID,
        TRY_CONVERT(DATE, PaymentDate) AS PaymentDate,
        ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(INT, PaymentID)) AS ID_Rank,
        ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(DATE, PaymentDate)) AS Date_Rank FROM dbo.Payments_RAW
)
SELECT COUNT(*) AS Total_Records,
SUM(CASE WHEN ID_Rank = Date_Rank THEN 1 ELSE 0 END) AS Matching_Ranks,
SUM(CASE WHEN ID_Rank <> Date_Rank THEN 1 ELSE 0 END) AS Non_Matching_Ranks
FROM Payment_Date_Pattern;

--check — PAY-39: Identify payment dates that occur before their enrollment dates
SELECT
    P.PaymentID,
    P.EnrollmentID,
    TRY_CONVERT(DATE, E.EnrollmentDate) AS Enrollment_Date,
    TRY_CONVERT(DATE, P.PaymentDate) AS Payment_Date,
    DATEDIFF(
        DAY,
        TRY_CONVERT(DATE, E.EnrollmentDate),
        TRY_CONVERT(DATE, P.PaymentDate)
    ) AS Days_Between
FROM dbo.Payments_RAW AS P
INNER JOIN dbo.Enrollments_RAW AS E
    ON P.EnrollmentID = E.EnrollmentID
WHERE TRY_CONVERT(DATE, P.PaymentDate)
    < TRY_CONVERT(DATE, E.EnrollmentDate)
ORDER BY Days_Between;

----------------------- NEXT TABLE: Marketing profiling-------------------------
-- check total records, NULLs, blank values and duplicate MarketingIDs together.

SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN MonthYear IS NULL THEN 1 ELSE 0 END) AS Null_MonthYear,
    SUM(CASE WHEN Channel IS NULL THEN 1 ELSE 0 END) AS Null_Channel,
    SUM(CASE WHEN Spend IS NULL THEN 1 ELSE 0 END) AS Null_Spend,
    SUM(CASE WHEN LeadsGenerated IS NULL THEN 1 ELSE 0 END) AS Null_LeadsGenerated,
    SUM(CASE WHEN LTRIM(RTRIM(MonthYear)) = '' THEN 1 ELSE 0 END) AS Blank_MonthYear,
    SUM(CASE WHEN LTRIM(RTRIM(Channel)) = '' THEN 1 ELSE 0 END) AS Blank_Channel,
    SUM(CASE WHEN LTRIM(RTRIM(Spend)) = '' THEN 1 ELSE 0 END) AS Blank_Spend,
    SUM(CASE WHEN LTRIM(RTRIM(LeadsGenerated)) = '' THEN 1 ELSE 0 END) AS Blank_LeadsGenerated
FROM dbo.Marketing_RAW;
-- Correct MKT-02: Identify exact duplicate records
SELECT MonthYear, Channel, Spend, LeadsGenerated, COUNT(*) AS Duplicate_Count
FROM dbo.Marketing_RAW
GROUP BY MonthYear, Channel, Spend, LeadsGenerated
HAVING COUNT(*) > 1
ORDER BY MonthYear, Channel

-- MKT-03: Check repeated MonthYear–Channel combinations
SELECT MonthYear, Channel,
    COUNT(*) AS Record_Count,
    SUM(TRY_CONVERT(DECIMAL(18,2), Spend)) AS Total_Spend,
    SUM(TRY_CONVERT(INT, LeadsGenerated)) AS Total_Leads
FROM dbo.Marketing_RAW
GROUP BY MonthYear, Channel
HAVING COUNT(*) > 1
ORDER BY MonthYear, Channel;

-- MKT-04: Validate MonthYear format and date conversion
SELECT MONTHYEAR FROM Marketing_RAW
GROUP BY MonthYear
-- Next: Validate MonthYear conversion
-- IS NOT NULL: identifies successful conversions. IS NULL: identifies unsuccessful conversions.
SELECT COUNT(*) AS TOTAL_RECORDS,
SUM(CASE WHEN TRY_CONVERT(date, MONTHYEAR+'-01') IS NOT NULL THEN 1 ELSE 0 END) AS Valid_MonthYear,
SUM(CASE WHEN TRY_CONVERT(DATE, MonthYear + '-01') IS NULL THEN 1 ELSE 0 END) AS Invalid_MonthYear
FROM Marketing_RAW
-- MKT-05: Validate Spend and LeadsGenerated: check whether these values are numeric, OR contain negative values,OR contain zero values.
SELECT COUNT(*) AS Total_Records,
SUM(CASE WHEN TRY_CONVERT(decimal(18,2),Spend) IS NULL THEN 1 ELSE 0 END) AS INVALID_SPEND,
SUM(CASE WHEN TRY_CONVERT(INT,LeadsGenerated) IS NULL THEN 1 ELSE 0 END) AS INVALID_LEADS,
SUM(CASE WHEN TRY_CONVERT(decimal(18,2),Spend)<0 THEN 1 ELSE 0 END) AS Negative_Spend,
SUM(CASE WHEN TRY_CONVERT(INT,LeadsGenerated)<0 THEN 1 ELSE 0 END) AS Negative_LEADS,
SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,2), Spend) = 0 THEN 1 ELSE 0 END) AS Zero_Spend,
SUM(CASE WHEN TRY_CONVERT(INT, LeadsGenerated) = 0 THEN 1 ELSE 0 END) AS Zero_Leads
FROM Marketing_RAW

-- MKT-06: Check the marketing channel distribution
SELECT Channel, COUNT(*) AS Total_Records
FROM dbo.Marketing_RAW
GROUP BY Channel
ORDER BY Total_Records DESC;
-- MKT-07: Check for inconsistent channel names
SELECT DISTINCT
    Channel,
    LEN(Channel) AS Channel_Length,
    LEN(LTRIM(RTRIM(Channel))) AS Trimmed_Length
FROM dbo.Marketing_RAW
ORDER BY Channel;
/*A channel could have 12 records but still be missing a particular month if another month is duplicated. 
We need to validate actual monthly coverage, not just total counts.*/
-- MKT-08: Check monthly data coverage
SELECT CHANNEL,
COUNT(DISTINCT MonthYear) AS Distinct_Months,
MIN(MonthYear) AS First_Month,
MAX(MonthYear) AS Last_Month,
COUNT(*) AS Total_Records   
FROM Marketing_RAW
GROUP BY Channel
ORDER BY Channel;
/*Interpretation
- Every channel has 12 distinct months.
- All channels cover January–December 2025.
- Each channel has exactly 12 records.
- No missing or repeated channel-month combinations*/

-- check — MKT-09: Marketing spend and lead distribution. inspect the numerical ranges and averages by channel. This gives baseline for later business analysis and helps identify unusual values.
SELECT
    Channel,
    COUNT(*) AS Total_Records,
    MIN(TRY_CONVERT(DECIMAL(18,2), Spend)) AS Minimum_Spend,
    MAX(TRY_CONVERT(DECIMAL(18,2), Spend)) AS Maximum_Spend,
    AVG(TRY_CONVERT(DECIMAL(18,2), Spend)) AS Average_Spend,
    SUM(TRY_CONVERT(DECIMAL(18,2), Spend)) AS Total_Spend,
    MIN(TRY_CONVERT(INT, LeadsGenerated)) AS Minimum_Leads,
    MAX(TRY_CONVERT(INT, LeadsGenerated)) AS Maximum_Leads,
    AVG(TRY_CONVERT(DECIMAL(18,2), LeadsGenerated)) AS Average_Leads,
    SUM(TRY_CONVERT(INT, LeadsGenerated)) AS Total_Leads
FROM dbo.Marketing_RAW
GROUP BY Channel
ORDER BY Total_Spend DESC;

/*============================================================
  SECTION 04: CLEAN TABLE CREATION AND DATA TRANSFORMATION
  Purpose: Create typed CLEAN tables and load validated data
============================================================*/
=================================================================================================================================================
----------- CREATE CLEAN TABLES -----------------

CREATE TABLE Students_CLEAN
(
    StudentID INT NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    Phone CHAR(10) NOT NULL,
    City NVARCHAR(100) NOT NULL,
    State NVARCHAR(100) NOT NULL,
    RegistrationDate DATE NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Students_CLEAN_IsActive DEFAULT (1),

    CONSTRAINT PK_Students_CLEAN PRIMARY KEY (StudentID),
    CONSTRAINT UQ_Students_CLEAN_Email UNIQUE (Email),
    CONSTRAINT UQ_Students_CLEAN_Phone UNIQUE (Phone),
    CONSTRAINT CK_Students_CLEAN_IsActive CHECK (IsActive IN (0,1))
)
INSERT INTO dbo.Students_CLEAN
SELECT TRY_CONVERT(INT, StudentID), FullName, Email, Phone, City, State,
    TRY_CONVERT(DATE, RegistrationDate),TRY_CONVERT(BIT, IsActive)
FROM dbo.Students_RAW;
-- Validate Students_CLEAN record count
SELECT
    (SELECT COUNT(*) FROM dbo.Students_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.Students_CLEAN) AS CLEAN_Count;

------------------------------ CREATE COURSE_CLEAN -------------------------
CREATE TABLE Courses_CLEAN
(
    CourseID INT NOT NULL,
    CourseName NVARCHAR(150) NOT NULL,
    Category NVARCHAR(100) NOT NULL,
    CourseFee DECIMAL(10,2) NOT NULL,
    DifficultyLevel NVARCHAR(30) NOT NULL,

    CONSTRAINT PK_Courses_CLEAN PRIMARY KEY (CourseID),
    CONSTRAINT UQ_Courses_CLEAN_CourseName UNIQUE (CourseName),
    CONSTRAINT CK_Courses_CLEAN_CourseFee CHECK (CourseFee > 0),
    CONSTRAINT CK_Courses_CLEAN_Difficulty CHECK (DifficultyLevel IN ('Beginner', 'Intermediate', 'Advanced'))
);

INSERT INTO dbo.Courses_CLEAN
SELECT TRY_CONVERT(INT, CourseID),
    CourseName,Category,
    TRY_CONVERT(DECIMAL(10,2), CourseFee),
    DifficultyLevel
FROM dbo.Courses_RAW;
-- VALIDATE INSERTION
SELECT (SELECT COUNT(*) FROM dbo.Courses_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.Courses_CLEAN) AS CLEAN_Count;

-------------- CRETE TRAINERS_CLEAN-=-----------------------
CREATE TABLE dbo.Trainers_CLEAN
(
    TrainerID INT NOT NULL,
    TrainerName NVARCHAR(100) NOT NULL,
    Expertise NVARCHAR(100) NOT NULL,
    SatisfactionScore DECIMAL(3,2) NOT NULL,

    CONSTRAINT PK_Trainers_CLEAN PRIMARY KEY (TrainerID),
    CONSTRAINT CK_Trainers_CLEAN_Satisfaction CHECK (SatisfactionScore BETWEEN 1 AND 5)
);
INSERT INTO dbo.Trainers_CLEAN
SELECT
    TRY_CONVERT(INT, TrainerID),
    TrainerName,
    Expertise,
    TRY_CONVERT(DECIMAL(3,2), SatisfactionScore)
FROM dbo.Trainers_RAW;
-- VALIDATE INSERTION
SELECT
    (SELECT COUNT(*) FROM dbo.Trainers_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.Trainers_CLEAN) AS CLEAN_Count;

---------------------------- TrainerCourseMapping_CLEAN ------------------------
CREATE TABLE dbo.TrainerCourseMapping_CLEAN
(
    MappingID INT NOT NULL,
    TrainerID INT NOT NULL,
    CourseID INT NOT NULL,
    AssignedDate DATE NOT NULL,

    CONSTRAINT PK_TrainerCourseMapping_CLEAN PRIMARY KEY (MappingID),
    CONSTRAINT FK_Mapping_CLEAN_Trainer FOREIGN KEY (TrainerID) REFERENCES dbo.Trainers_CLEAN(TrainerID),
    CONSTRAINT FK_Mapping_CLEAN_Course FOREIGN KEY (CourseID) REFERENCES dbo.Courses_CLEAN(CourseID)
);
INSERT INTO dbo.TrainerCourseMapping_CLEAN
SELECT
    TRY_CONVERT(INT, MappingID),
    TRY_CONVERT(INT, TrainerID),
    TRY_CONVERT(INT, CourseID),
    TRY_CONVERT(DATE, AssignedDate)
FROM dbo.TrainerCourseMapping_RAW;
-- Validate:
SELECT
    (SELECT COUNT(*) FROM dbo.TrainerCourseMapping_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.TrainerCourseMapping_CLEAN) AS CLEAN_Count;

----------------------------- Enrollments_CLEAN ------------------ 
CREATE TABLE dbo.Enrollments_CLEAN
(
    EnrollmentID INT NOT NULL,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    EnrollmentDate DATE NOT NULL,
    Discount DECIMAL(5,2) NOT NULL,
    PaymentStatus NVARCHAR(30) NOT NULL,

    CONSTRAINT PK_Enrollments_CLEAN PRIMARY KEY (EnrollmentID),
    CONSTRAINT FK_Enrollments_CLEAN_Student FOREIGN KEY (StudentID) REFERENCES dbo.Students_CLEAN(StudentID),
    CONSTRAINT FK_Enrollments_CLEAN_Course FOREIGN KEY (CourseID) REFERENCES dbo.Courses_CLEAN(CourseID),
    CONSTRAINT CK_Enrollments_CLEAN_Discount CHECK (Discount BETWEEN 0 AND 50),
    CONSTRAINT CK_Enrollments_CLEAN_Status CHECK (PaymentStatus IN ('Paid', 'Partially Paid', 'Unpaid'))
);
--- Insert records
INSERT INTO dbo.Enrollments_CLEAN
SELECT
    TRY_CONVERT(INT, EnrollmentID),
    TRY_CONVERT(INT, StudentID),
    TRY_CONVERT(INT, CourseID),
    TRY_CONVERT(DATE, EnrollmentDate),
    TRY_CONVERT(DECIMAL(5,2), Discount),
    PaymentStatus
FROM dbo.Enrollments_RAW;
-- Validate
SELECT
    (SELECT COUNT(*) FROM dbo.Enrollments_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.Enrollments_CLEAN) AS CLEAN_Count;

-----------------------------  Payments_CLEAN --------------
CREATE TABLE dbo.Payments_CLEAN
( PaymentID INT NOT NULL, EnrollmentID INT NOT NULL, AmountPaid DECIMAL(10,2) NOT NULL,PaymentDate DATE NOT NULL,

    CONSTRAINT PK_Payments_CLEAN PRIMARY KEY (PaymentID),
    CONSTRAINT UQ_Payments_CLEAN_Enrollment UNIQUE (EnrollmentID),
    CONSTRAINT FK_Payments_CLEAN_Enrollment FOREIGN KEY (EnrollmentID) REFERENCES dbo.Enrollments_CLEAN(EnrollmentID),
    CONSTRAINT CK_Payments_CLEAN_Amount CHECK (AmountPaid > 0)
);
-- Insert records
INSERT INTO dbo.Payments_CLEAN
SELECT
    TRY_CONVERT(INT, PaymentID),
    TRY_CONVERT(INT, EnrollmentID),
    TRY_CONVERT(DECIMAL(10,2), AmountPaid),
    TRY_CONVERT(DATE, PaymentDate)
FROM dbo.Payments_RAW;

-- Validate
SELECT
    (SELECT COUNT(*) FROM dbo.Payments_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.Payments_CLEAN) AS CLEAN_Count;

---------------------- Marketing_CLEAN ----------------------------
CREATE TABLE dbo.Marketing_CLEAN
(
    MarketingID INT IDENTITY(1,1) NOT NULL,
    MonthYear DATE NOT NULL,
    Channel NVARCHAR(100) NOT NULL,
    Spend DECIMAL(18,2) NOT NULL,
    LeadsGenerated INT NOT NULL,

    CONSTRAINT PK_Marketing_CLEAN PRIMARY KEY (MarketingID),
    CONSTRAINT CK_Marketing_CLEAN_Spend CHECK (Spend >= 0),
    CONSTRAINT CK_Marketing_CLEAN_Leads CHECK (LeadsGenerated >= 0),
    CONSTRAINT UQ_Marketing_CLEAN_Month_Channel UNIQUE (MonthYear, Channel)
);
INSERT INTO dbo.Marketing_CLEAN
(MonthYear,Channel,Spend,LeadsGenerated)
SELECT
    TRY_CONVERT(DATE, MonthYear + '-01'),
    Channel,
    TRY_CONVERT(DECIMAL(18,2), Spend),
    TRY_CONVERT(INT, LeadsGenerated)
FROM dbo.Marketing_RAW;
-- Validate
SELECT
    (SELECT COUNT(*) FROM dbo.Marketing_RAW) AS RAW_Count,
    (SELECT COUNT(*) FROM dbo.Marketing_CLEAN) AS CLEAN_Count;

/*============================================================
  SECTION 05: CLEAN DATA VALIDATION AND DATA QUALITY REPORT
  Purpose: Reconcile RAW and CLEAN tables, validate relationships
           and document data quality findings
============================================================*/
------------------------------------ --------------------------------------------
-- Validate all seven CLEAN tables
SELECT 'Students' AS TableName, (SELECT COUNT(*) FROM dbo.Students_RAW) AS RAW_Count, (SELECT COUNT(*) FROM dbo.Students_CLEAN) AS CLEAN_Count
UNION ALL
SELECT 'Courses', (SELECT COUNT(*) FROM dbo.Courses_RAW), (SELECT COUNT(*) FROM dbo.Courses_CLEAN)
UNION ALL
SELECT 'Trainers', (SELECT COUNT(*) FROM dbo.Trainers_RAW), (SELECT COUNT(*) FROM dbo.Trainers_CLEAN)
UNION ALL
SELECT 'TrainerCourseMapping', (SELECT COUNT(*) FROM dbo.TrainerCourseMapping_RAW), (SELECT COUNT(*) FROM dbo.TrainerCourseMapping_CLEAN)
UNION ALL
SELECT 'Enrollments', (SELECT COUNT(*) FROM dbo.Enrollments_RAW), (SELECT COUNT(*) FROM dbo.Enrollments_CLEAN)
UNION ALL
SELECT 'Payments', (SELECT COUNT(*) FROM dbo.Payments_RAW), (SELECT COUNT(*) FROM dbo.Payments_CLEAN)
UNION ALL
SELECT 'Marketing', (SELECT COUNT(*) FROM dbo.Marketing_RAW), (SELECT COUNT(*) FROM dbo.Marketing_CLEAN);
---------------------------------------------------------------------------------------------------------------------
-- FINAL Check referential integrity
SELECT 'TRAINERCOURSE_Mapping - Invalid TrainerID' AS CheckName, COUNT(*) AS IssueCount
FROM dbo.TrainerCourseMapping_CLEAN m
LEFT JOIN dbo.Trainers_CLEAN t ON m.TrainerID = t.TrainerID
WHERE t.TrainerID IS NULL

UNION ALL

SELECT 'TRAINERCOURSE_Mapping - Invalid CourseID', COUNT(*)
FROM dbo.TrainerCourseMapping_CLEAN m
LEFT JOIN dbo.Courses_CLEAN c ON m.CourseID = c.CourseID
WHERE c.CourseID IS NULL

UNION ALL

SELECT 'Enrollment - Invalid StudentID', COUNT(*)
FROM dbo.Enrollments_CLEAN e
LEFT JOIN dbo.Students_CLEAN s ON e.StudentID = s.StudentID
WHERE s.StudentID IS NULL

UNION ALL

SELECT 'Enrollment - Invalid CourseID', COUNT(*)
FROM dbo.Enrollments_CLEAN e
LEFT JOIN dbo.Courses_CLEAN c ON e.CourseID = c.CourseID
WHERE c.CourseID IS NULL

UNION ALL

SELECT 'Payment - Invalid EnrollmentID', COUNT(*)
FROM dbo.Payments_CLEAN p
LEFT JOIN dbo.Enrollments_CLEAN e ON p.EnrollmentID = e.EnrollmentID
WHERE e.EnrollmentID IS NULL;
-------------------------------------------------------------------------------------------------------------------
-- RAW vs CLEAN value validation:  student's StudentID was transferred correctly, but their City or RegistrationDate was changed accidentally.
SELECT 'Students' AS TableName, COUNT(*) AS MismatchedRecords
FROM dbo.Students_RAW r
INNER JOIN dbo.Students_CLEAN c ON TRY_CONVERT(INT, r.StudentID) = c.StudentID
WHERE r.FullName <> c.FullName OR r.Email <> c.Email OR r.Phone <> c.Phone
   OR r.City <> c.City OR r.State <> c.State
   OR TRY_CONVERT(DATE, r.RegistrationDate) <> c.RegistrationDate
   OR TRY_CONVERT(BIT, r.IsActive) <> c.IsActive

UNION ALL

SELECT 'Courses', COUNT(*)
FROM dbo.Courses_RAW r
INNER JOIN dbo.Courses_CLEAN c ON TRY_CONVERT(INT, r.CourseID) = c.CourseID
WHERE r.CourseName <> c.CourseName OR r.Category <> c.Category
   OR TRY_CONVERT(DECIMAL(10,2), r.CourseFee) <> c.CourseFee
   OR r.DifficultyLevel <> c.DifficultyLevel

UNION ALL

SELECT 'Trainers', COUNT(*)
FROM dbo.Trainers_RAW r
INNER JOIN dbo.Trainers_CLEAN c ON TRY_CONVERT(INT, r.TrainerID) = c.TrainerID
WHERE r.TrainerName <> c.TrainerName OR r.Expertise <> c.Expertise
   OR TRY_CONVERT(DECIMAL(3,2), r.SatisfactionScore) <> c.SatisfactionScore

UNION ALL

SELECT 'TrainerCourseMapping', COUNT(*)
FROM dbo.TrainerCourseMapping_RAW r
INNER JOIN dbo.TrainerCourseMapping_CLEAN c ON TRY_CONVERT(INT, r.MappingID) = c.MappingID
WHERE TRY_CONVERT(INT, r.TrainerID) <> c.TrainerID
   OR TRY_CONVERT(INT, r.CourseID) <> c.CourseID
   OR TRY_CONVERT(DATE, r.AssignedDate) <> c.AssignedDate

UNION ALL

SELECT 'Enrollments', COUNT(*)
FROM dbo.Enrollments_RAW r
INNER JOIN dbo.Enrollments_CLEAN c ON TRY_CONVERT(INT, r.EnrollmentID) = c.EnrollmentID
WHERE TRY_CONVERT(INT, r.StudentID) <> c.StudentID
   OR TRY_CONVERT(INT, r.CourseID) <> c.CourseID
   OR TRY_CONVERT(DATE, r.EnrollmentDate) <> c.EnrollmentDate
   OR TRY_CONVERT(DECIMAL(5,2), r.Discount) <> c.Discount
   OR r.PaymentStatus <> c.PaymentStatus

UNION ALL

SELECT 'Payments', COUNT(*)
FROM dbo.Payments_RAW r
INNER JOIN dbo.Payments_CLEAN c ON TRY_CONVERT(INT, r.PaymentID) = c.PaymentID
WHERE TRY_CONVERT(INT, r.EnrollmentID) <> c.EnrollmentID
   OR TRY_CONVERT(DECIMAL(10,2), r.AmountPaid) <> c.AmountPaid
   OR TRY_CONVERT(DATE, r.PaymentDate) <> c.PaymentDate

UNION ALL

SELECT 'Marketing', COUNT(*)
FROM dbo.Marketing_RAW r
INNER JOIN dbo.Marketing_CLEAN c
    ON TRY_CONVERT(DATE, r.MonthYear + '-01') = c.MonthYear
    AND r.Channel = c.Channel
WHERE TRY_CONVERT(DECIMAL(18,2), r.Spend) <> c.Spend
   OR TRY_CONVERT(INT, r.LeadsGenerated) <> c.LeadsGenerated;
---------------------------------------------------------------------------------------------------------------------
------- Create the Data Quality Report table
CREATE TABLE Data_Quality_Report
(
    ReportID INT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(100) NOT NULL,
    CheckCategory NVARCHAR(100) NOT NULL,
    Finding NVARCHAR(500) NOT NULL,
    RecordCount INT NULL,
    Severity NVARCHAR(20) NOT NULL,
    ActionTaken NVARCHAR(500) NOT NULL,
    Status NVARCHAR(30) NOT NULL
);

INSERT INTO Data_Quality_Report
    (TableName, CheckCategory, Finding, RecordCount, Severity, ActionTaken, Status)
VALUES
-- Students
('Students', 'Completeness', 'No NULL values, blank values, duplicate IDs, duplicate emails or duplicate phone numbers detected.', 0, 'Low', 'No correction required.', 'Passed'),
('Students', 'Validation', 'All 900 student records passed the tested ID, email, phone and registration date checks.', 900, 'Low', 'Values preserved in Students_CLEAN.', 'Passed'),

-- Courses
('Courses', 'Uniqueness', 'All 10 CourseIDs and CourseNames were unique.', 0, 'Low', 'No correction required.', 'Passed'),
('Courses', 'Validation', 'All 10 course records passed the tested data type and positive course fee checks.', 10, 'Low', 'Values preserved in Courses_CLEAN.', 'Passed'),

-- Trainers
('Trainers', 'Validation', 'All 10 trainer records had valid IDs and satisfaction scores within the assumed 1 to 5 scale.', 10, 'Low', 'Values preserved in Trainers_CLEAN.', 'Passed'),
('Trainers', 'Relationship', 'Trainer 4007 had no course assignment in the mapping data.', 1, 'Medium', 'Retained trainer record; assignment status should be confirmed.', 'Pending Review'),

-- Trainer Course Mapping
('TrainerCourseMapping', 'Relationship', 'CourseID 505 (Python Full Stack) had no trainer assignment.', 1, 'Medium', 'Retained course record; assignment status should be confirmed.', 'Pending Review'),
('TrainerCourseMapping', 'Duplicate Combination', 'Six TrainerID and CourseID combinations appeared twice with different assignment dates.', 6, 'Low', 'Retained all records because assignment dates differed.', 'Reviewed'),

-- Enrollments
('Enrollments', 'Repeated Enrollment', '71 StudentID and CourseID combinations were repeated; dates differed and no same-day repeats were found.', 71, 'Medium', 'Retained records because they may represent re-enrollments.', 'Pending Review'),
('Enrollments', 'Discount Validation', 'Discount values ranged from 0 to 30 and passed the assignment-supported percentage limit of 50.', 0, 'Low', 'Stored discount as a percentage; applied a 0 to 50 CHECK constraint.', 'Passed'),

-- Payments
('Payments', 'Date Chronology', 'PaymentDate occurred before EnrollmentDate in 180 records.', 180, 'High', 'Preserved original dates; flagged for business clarification.', 'Pending Review'),
('Payments', 'Date Chronology', 'PaymentDate occurred after 31 December 2025 in 835 records.', 835, 'Medium', 'Preserved original dates; reviewed as a timing pattern.', 'Reviewed'),
('Payments', 'Payment Status', 'All 373 records marked Unpaid had a positive AmountPaid.', 373, 'High', 'Preserved amounts and statuses; business reconciliation required.', 'Pending Review'),
('Payments', 'Amount Validation', 'AmountPaid was above the original CourseFee in 394 records and below it in 806 records; none were equal.', 1200, 'High', 'Preserved payment amounts; did not assume they represent revenue collected.', 'Pending Review'),
('Payments', 'Relationship', 'Every enrollment had exactly one corresponding payment record.', 1200, 'Low', 'One-to-one relationship validated and enforced.', 'Passed'),

-- Marketing
('Marketing', 'Source Structure', 'Marketing_RAW contained four source columns and no MarketingID.', 72, 'Low', 'Generated MarketingID using IDENTITY in Marketing_CLEAN; documented as a surrogate key.', 'Reviewed'),
('Marketing', 'Completeness', 'All 72 marketing records passed the tested null, duplicate and conversion checks.', 72, 'Low', 'Values preserved in Marketing_CLEAN.', 'Passed'),

-- Overall CLEAN validation
('All CLEAN Tables', 'Row Count Validation', 'All seven CLEAN tables matched their corresponding RAW row counts.', 3422, 'Low', 'Validated RAW and CLEAN row counts.', 'Passed'),
('All CLEAN Tables', 'Referential Integrity', 'All five tested parent-child relationships had zero orphan records.', 0, 'Low', 'Validated foreign-key relationships.', 'Passed'),
('All CLEAN Tables', 'Value Preservation', 'All seven RAW-to-CLEAN comparisons returned zero mismatched records.', 0, 'Low', 'Validated compared values after data type conversion.', 'Passed');

--- Verify the report
SELECT Status, COUNT(*) AS FindingCount
FROM dbo.Data_Quality_Report
GROUP BY Status;

================================================================================================================================
/*============================================================
  SECTION 06: CORE SQL QUERIES AND BUSINESS QUESTIONS
  Purpose: Answer foundational business questions using SELECT,
           JOIN, filtering, grouping and aggregation
============================================================*/
------------ BUSINESS ANALYTICAL QUERIES -----------------------------

--- Question 1:  Top 5 cities by student enrollments.
/*This helps the business:
- Identify locations with stronger demand.
- Prioritize marketing campaigns.
- Understand geographical enrollment patterns.*/
SELECT S.CITY,
COUNT(E.ENROLLMENTID) AS TotalEnrollments
FROM STUDENTS_CLEAN AS S
INNER JOIN ENROLLMENTS_CLEAN AS E
ON E.STUDENTID=S.STUDENTID
GROUP BY S.CITY
orDER BY TotalEnrollments DESC

---- Question 2: Students enrolled in more than 2 courses
/*students who show stronger engagement with LearnPro by enrolling in more than two distinct courses.
This can help the business:
- Identify highly engaged students.
- Find opportunities for cross-selling additional courses.
- Design loyalty programmes or multi-course discounts.
- Understand student learning behaviour.
*/
SELECT S.STUDENTID,S.FULLNAME, COUNT(DISTINCT E.COURSEID) AS TOTALCOURSES_ENROLLED FROM ENROLLMENTS_CLEAN AS E
INNER JOIN STUDENTS_CLEAN AS S ON s.StudentID = e.StudentID
GROUP BY S.STUDENTID, S.FULLNAME
HAVING COUNT(DISTINCT COURSEID)>2
ORDER BY TOTALCOURSES_ENROLLED DESC;

------ Question 3: Students with no payment records
SELECT DISTINCT S.STUDENTID,S.FULLNAME, E.ENROLLMENTID,
P.PAYMENTID
FROM STUDENTS_CLEAN AS S
INNER JOIN ENROLLMENTS_CLEAN AS E
ON E.STUDENTID = S.STUDENTID
LEFT JOIN PAYMENTS_CLEAN AS P
ON E.ENROLLMENTID = P.ENROLLMENTID
WHERE P.PAYMENTID IS NULL

SELECT S.STUDENTID, S.FULLNAME FROM STUDENTS_CLEAN AS S
WHERE NOT EXISTS (
SELECT 1 FROM ENROLLMENTS_CLEAN AS E
INNER JOIN PAYMENTS_CLEAN AS P ON E.ENROLLMENTID=P.ENROLLMENTID
)
ORDER BY S.STUDENTID
/*No students were identified without payment records because every enrollment has a corresponding payment record.
Unpaid status: The 373 enrollment is marked Unpaid, even though a payment record exists.*/

--------Question 4 — Highest revenue-generating month
-- helps understand monthly payment patterns and identify periods of stronger payment activity.
-- WITH CURRENTDATE FILTER ANALYSIS
SELECT TOP 1
    YEAR(PaymentDate) AS RevenueYear,
    MONTH(PaymentDate) AS RevenueMonth,
    DATENAME(MONTH,PAYMENTDATE) AS MONYH_NAME,
    SUM(AmountPaid) AS RecordedPaymentAmount
FROM dbo.Payments_CLEAN
WHERE PAYMENTDATE<=CAST(GETDATE() AS DATE)
GROUP BY YEAR(PaymentDate), MONTH(PaymentDate),DATENAME(MONTH,PAYMENTDATE)
ORDER BY RecordedPaymentAmount DESC;
--- WITH FUTURE DATES INCLUDED ANALYSIS
SELECT TOP1
    YEAR(PaymentDate) AS RevenueYear,
    MONTH(PaymentDate) AS RevenueMonth,
    DATENAME(MONTH,PAYMENTDATE) AS MONYH_NAME,
    SUM(AmountPaid) AS RecordedPaymentAmount
FROM dbo.Payments_CLEAN
GROUP BY YEAR(PaymentDate), MONTH(PaymentDate),DATENAME(MONTH,PAYMENTDATE)
ORDER BY RecordedPaymentAmount DESC;
/*Finding 1 — Highest recorded-payment month

June 2026 recorded the highest monthly payment amount of 1,245,082.00 under both the current-date and all-records analyses.
Although including future-dated payment records significantly increased some monthly totals, the highest-ranking month remained unchanged.
Future-dated records were retained for separate analysis and should not be interpreted as verified historical collections.*/

-------- Question 5: Top 3 most popular courses

SELECT TOP 3 C.COURSEID,C.COURSENAME, COUNT(E.ENROLLMENTID) AS TOTAL_ENROLLS
FROM COURSES_CLEAN AS C
INNER JOIN ENROLLMENTS_CLEAN AS E ON E.COURSEID=C.COURSEID
GROUP BY C.COURSEID,C. COURSENAME ORDER BY TOTAL_ENROLLS DESC

------------ Question 6: Enrollments with discount above average discount
/*Identify enrollments receiving relatively high discounts.
Understand discount distribution.
Evaluate whether discount offers are being used extensively.*/
SELECT ENROLLMENTID, STUDENTID, COURSEID, DISCOUNT
FROM ENROLLMENTS_CLEAN
WHERE DISCOUNT > (SELECT AVG(DISCOUNT) FROM ENROLLMENTS_CLEAN)
ORDER BY DISCOUNT DESC
/*- 185 enrollments received the highest discount of 30%.
- 180 enrollments received a 25% discount.
- 167 enrollments received a 20% discount.
- No enrollment with a discount of 15% or below appeared in the result.
This means the average discount is below 20%.
*/

--------------- Next task — Q7: States with more than 10 paid enrollments
SELECT S.STATE,COUNT(E.ENROLLMENTID) AS  PaidEnrollments FROM STUDENTS_CLEAN AS S
INNER JOIN ENROLLMENTS_CLEAN AS E
ON E.STUDENTID = S.STUDENTID
WHERE e.PaymentStatus = 'Paid'
GROUP BY S.STATE
HAVING COUNT(E.ENROLLMENTID) > 10
ORDER BY PaidEnrollments DESC

------- Question 8 : examine enrollments from cities beginning with the letter A, 
--- in Gujarat or Maharashtra, where students received discounts between 10% and 20%, and the payment status is Paid or Partially Paid.
SELECT E.ENROLLMENTID,s.fullname,S.CITY ,COALESCE(s.State, 'Unknown') AS State, ,e.discount,e.paymentstatus FROM ENROLLMENTS_CLEAN AS E
INNER JOIN STUDENTS_CLEAN AS S
ON E.STUDENTID=E.STUDENTID
WHERE S.CITY LIKE 'A%' AND S.STATE IN('Gujarat','Maharashtra') 
AND E.DISCOUNT BETWEEN 10 AND 20
AND E.PAYMENTSTATUS IN ('Paid','Partially Paid')
order by e.Discount DESC;

---------Question 9:- Find students who have never enrolled in a course (NOT IN)

SELECT STUDENTID, FULLNAME FROM STUDENTS_CLEAN
WHERE STUDENTID NOT IN (SELECT STUDENTID FROM ENROLLMENTS_CLEAN)
ORDER BY STUDENTID

------------- Question 9:- Find students who have enrolled in at least one course (EXISTS)
SELECT STUDENTID,FULLNAME FROM STUDENTS_CLEAN AS S
WHERE EXISTS (SELECT 1 FROM ENROLLMENTS_CLEAN AS E WHERE E.STUDENTID=S.STUDENTID)

----- run one reconciliation query to validate all three counts: TOTAL STUDENTS, ENROLLED AND NOT ENROLLED=--------
WITH ENROLLEDSTUDENTS AS 
(
SELECT S.STUDENTID, 
CASE WHEN EXISTS (SELECT 1 FROM ENROLLMENTS_CLEAN AS E WHERE E.STUDENTID=S.STUDENTID) THEN 'ENROLLED ELSE' ELSE 'Never Enrolled'
END AS ENROLLMENTSTATUS FROM STUDENTS_CLEAN AS S
)
SELECT COUNT(*) AS TotalStudents,
SUM(CASE WHEN ENROLLMENTSTATUS ='ENROLLED ELSE' THEN 1 ELSE 0 END) AS EnrolledStudents,
SUM(CASE WHEN ENROLLMENTSTATUS='Never Enrolled' THEN 1 ELSE 0 END) AS NeverEnrolledStudents
FROM ENROLLEDSTUDENTS
/*Out of 900 registered students, 646 (71.78%) enrolled in at least one course, while 254 (28.22%) did not enroll. 
LearnPro could investigate the reasons for non-enrollment and introduce targeted onboarding campaigns to improve registration-to-enrollment conversion.*/


------ Business question 1: Which students enrolled in which courses?
SELECT S.STUDENTID, S.FULLNAME,E.ENROLLMENTID, C.COURSEID,C.COURSENAME,C.CATEGORY FROM STUDENTS_CLEAN AS S
INNER JOIN ENROLLMENTS_CLEAN AS E ON E.STUDENTID=S.STUDENTID
INNER JOIN COURSES_CLEAN AS  C ON E.CourseID = C.CourseID
ORDER BY S.STUDENTID;

------------ Business question 2: Which trainers are assigned to which courses?
/*LearnPro wants to understand:
- Which trainers are assigned to which courses?
- What is each trainer's expertise?
- How many course assignments does each trainer have?
- Which courses have no trainer assignments? */
SELECT c.CourseID, c.CourseName, t.TrainerID,
    t.TrainerName, t.Expertise, t.SatisfactionScore,m.AssignedDate
FROM dbo.Courses_CLEAN AS c
INNER JOIN dbo.TrainerCourseMapping_CLEAN AS m ON c.CourseID = m.CourseID
INNER JOIN dbo.Trainers_CLEAN AS t ON m.TrainerID = t.TrainerID
ORDER BY c.CourseName, t.TrainerName;

----------- Business question 3: evaluate trainer performance and understand how many courses each trainer is assigned
SELECT t.TrainerID,t.TrainerName,t.Expertise,t.SatisfactionScore,
    COUNT(DISTINCT m.CourseID) AS AssignedCourses,
    COUNT(m.MappingID) AS TotalAssignmentRecords
FROM dbo.Trainers_CLEAN AS t
LEFT JOIN dbo.TrainerCourseMapping_CLEAN AS m ON t.TrainerID = m.TrainerID
GROUP BY t.TrainerID,t.TrainerName,t.Expertise,t.SatisfactionScore
ORDER BY AssignedCourses DESC, t.TrainerID;

-------- Business question 4 : Identify courses without assigned trainers
SELECT c.CourseID, c.CourseName, m.TrainerID
FROM dbo.Courses_CLEAN AS c
LEFT JOIN dbo.TrainerCourseMapping_CLEAN AS m
ON c.CourseID = m.CourseID
WHERE m.CourseID IS NULL
ORDER BY c.CourseID;

-------- Business question 5: Show all trainer-course assignment records, while retaining every trainer, including trainers without assignments.
SELECT T.TRAINERID, T.TRAINERNAME,T.EXPERTISE, M.COURSEID, M.ASSIGNEDDATE FROM TRAINERCOURSEMAPPING_CLEAN AS M
RIGHT JOIN TRAINERS_CLEAN AS T
ON m.TrainerID = t.TrainerID
ORDER BY T.TRAINERID

----------Business question 6:- Trainers who have assignments. + Trainers who have no assignments. + Mapping records that do not have a matching trainer.
SELECT T.TRAINERID, T.TRAINERNAME, T.EXPERTISE, M.COURSEID, M.ASSIGNEDDATE FROM TRAINERS_CLEAN AS T
FULL OUTER JOIN TrainerCourseMapping_CLEAN AS m
ON t.TrainerID = m.TrainerID
ORDER BY t.TrainerID;
------- What are all possible trainer-course combinations?
SELECT t.TrainerID, t.TrainerName, c.CourseID, c.CourseName
FROM dbo.Trainers_CLEAN AS t
CROSS JOIN dbo.Courses_CLEAN AS c
ORDER BY t.TrainerID, c.CourseID;

--------- Business question 7: Which students share the same city?
SELECT S1.STUDENTID,S1.FULLNAME, S2.STUDENTID AS OTHERSTUDENT, S2.FULLNAME AS OTHERSTUDENTNAME FROM STUDENTS_CLEAN AS S1
INNER JOIN STUDENTS_CLEAN AS S2 ON S1.CITY=S2.CITY AND S1.STUDENTID<S2.STUDENTID
ORDER BY S1.CITY, S1.STUDENTID

----------Business question 8: 
/*LearnPro wants to identify:
- Which student enrolled?
- Which course did the student select?
- Which trainer is assigned to that course?*/
SELECT S.STUDENTID,S.FULLNAME, C.COURSEID,C.COURSENAME, T.TRAINERID,T.TRAINERNAME FROM STUDENTS_CLEAN AS S
INNER JOIN ENROLLMENTS_CLEAN AS E ON S.STUDENTID= E.STUDENTID
INNER JOIN COURSES_CLEAN AS C ON E.COURSEID=C.COURSEID 
INNER JOIN TRAINERCOURSEMAPPING_CLEAN AS TC ON TC.COURSEID=C.COURSEID
INNER JOIN dbo.Trainers_CLEAN AS T ON TC.TrainerID = T.TrainerID
ORDER BY s.StudentID, c.CourseName, T.TrainerName;

-- VALIDATION OF ABOVE QUERY RESULT : 
WITH EnrollmentCounts AS
(SELECT CourseID, COUNT(*) AS TotalEnrollments FROM dbo.Enrollments_CLEAN
GROUP BY CourseID
),
TrainerCounts AS
(SELECT CourseID, COUNT(*) AS TotalTrainerAssignments FROM TrainerCourseMapping_CLEAN
GROUP BY CourseID   
)
SELECT C.CourseID,C.CourseName,E.TotalEnrollments,
ISNULL(T.TotalTrainerAssignments, 0) AS TotalTrainerAssignments,E.TotalEnrollments *
CASE WHEN T.TotalTrainerAssignments IS NULL THEN 1 ELSE T.TotalTrainerAssignments END AS ExpectedJoinedRows
FROM dbo.Courses_CLEAN AS C
INNER JOIN EnrollmentCounts AS E ON C.CourseID = E.CourseID
LEFT JOIN TrainerCounts AS T ON C.CourseID = T.CourseID
ORDER BY ExpectedJoinedRows DESC;

--------Business question 9:  Trainer performance with number of assigned courses
/*Each trainer's name and expertise.
Their satisfaction score.
How many distinct courses they are assigned to.
How many trainer assignment records exist.*/
SELECT T.TRAINERID, T.TRAINERNAME,T.EXPERTISE, T.SATISFACTIONSCORE, COUNT(DISTINCT TCM.COURSEID) AS COURSES_ASSGNED,
COUNT(TCM.MappingID) AS TotalAssignmentRecords FROM TRAINERS_CLEAN AS T
LEFT JOIN TRAINERCOURSEMAPPING_CLEAN TCM ON T.TRAINERID=TCM.TRAINERID
GROUP BY T.TRAINERID, T.TRAINERNAME,T.EXPERTISE, T.SATISFACTIONSCORE
ORDER BY TotalAssignmentRecords 
/*Finding 1: Trainer_1 has the widest course allocation.
- Assigned to 5 distinct courses.
- Has 6 assignment records.
- This indicates the broadest course coverage among the trainers.
Finding 2: Trainer_9 has the highest satisfaction score.
- Satisfaction score: 4.48.
- Assigned to 4 distinct courses.
- Has 4 assignment records.
Finding 3: Trainer_7 has no course assignments.
- Expertise: SQL.
- Assigned courses: 0.
- Assignment records: 0.
Finding 4: Repeated assignment records exist.
For example:
- Trainer_6: 3 distinct courses but 5 assignment records.
- Trainer_8: 4 distinct courses but 6 assignment records.
This means some trainers have been assigned to the same course more than once, potentially on different dates.*/


------------- -Business question 9: Course-wise Recorded Payment Analysis (Till Current Date)
/*Which course has the highest recorded payment amount?
Which course has the lowest recorded payment amount?
How do courses compare financially?*/
SELECT C.COURSEID,C.COURSENAME,COUNT(DISTINCT E.ENROLLMENTID) AS TotalEnrollments, SUM(P.AMOUNTPAID) AS TOTAL_REV FROM COURSES_CLEAN AS C
INNER JOIN ENROLLMENTS_CLEAN AS E ON 
E.COURSEID=C.COURSEID 
INNER JOIN PAYMENTS_CLEAN AS P ON P.ENROLLMENTID=E.ENROLLMENTID
WHERE P.PAYMENTDATE <= CAST(GETDATE() AS DATE)
GROUP BY C.CourseID, C.CourseName
ORDER BY TOTAL_REV DESC;
-- Course-wise Recorded Payment Analysis (FUTURE DATES INCLUDED)
SELECT C.COURSEID,C.COURSENAME,COUNT(DISTINCT E.ENROLLMENTID) AS TotalEnrollments, SUM(P.AMOUNTPAID) AS TOTAL_REV FROM COURSES_CLEAN AS C
INNER JOIN ENROLLMENTS_CLEAN AS E ON 
E.COURSEID=C.COURSEID 
INNER JOIN PAYMENTS_CLEAN AS P ON P.ENROLLMENTID=E.ENROLLMENTID
GROUP BY C.CourseID, C.CourseName
ORDER BY TOTAL_REV DESC;
/*Finding 1: Data Science has the highest recorded payment amount (3,048,969), narrowly ahead of Data Analytics (3,044,840).

Finding 2: All records: Data Analytics ranks first with 4,747,754, followed by Power BI.
Data Science leads the current-date analysis but falls to third when all records are included.
*/


---------------Business question 10:- City-wise + Course-wise revenue summary
/*Which courses generate the highest recorded payment amount in Hyderabad?
Which courses generate the highest recorded payment amount in Ahmedabad?
How does course-level payment performance differ across cities?*/

-- Version 1: Till current date
SELECT S.City, C.CourseID, C.CourseName,
COUNT(DISTINCT E.EnrollmentID) AS TotalEnrollments,
SUM(P.AmountPaid) AS TotalRecordedPayment
FROM dbo.Students_CLEAN AS S
INNER JOIN dbo.Enrollments_CLEAN AS E ON S.StudentID = E.StudentID
INNER JOIN dbo.Courses_CLEAN AS C ON E.CourseID = C.CourseID
INNER JOIN dbo.Payments_CLEAN AS P ON E.EnrollmentID = P.EnrollmentID
WHERE P.PaymentDate <= CAST(GETDATE() AS DATE)
GROUP BY S.City,  C.CourseID, C.CourseName
ORDER BY S.City, TotalRecordedPayment DESC;

-- Version 2: All records
SELECT S.City, C.CourseID, C.CourseName,
COUNT(DISTINCT E.EnrollmentID) AS TotalEnrollments,
SUM(P.AmountPaid) AS TotalRecordedPayment
FROM dbo.Students_CLEAN AS S
INNER JOIN dbo.Enrollments_CLEAN AS E ON S.StudentID = E.StudentID
INNER JOIN dbo.Courses_CLEAN AS C ON E.CourseID = C.CourseID
INNER JOIN dbo.Payments_CLEAN AS P ON E.EnrollmentID = P.EnrollmentID
GROUP BY S.City,  C.CourseID, C.CourseName
ORDER BY S.City, TotalRecordedPayment DESC;

/*
Highest course — Till current date	Amount: Ahmedabad	Data Science	338,193
Highest course — All recordS: Ahmedabad Python Full Stack	702,447
*/


-----Business question 10:- Monthly recorded revenue
/*Because we identified inconsistencies in payment dates, payment statuses and amounts during profiling, 
we'll call this monthly recorded payment amount, not verified revenue collected.
This analysis helps identify:
- Months with the highest recorded payment amounts.
- Months with the lowest recorded payment amounts.
- Seasonal patterns in payment activity.
- Changes in payment amounts over time.*/
SELECT YEAR(PAYMENTDATE) AS RevenueYear, MONTH(PAYMENTDATE) AS RevenueMonth,
DATENAME(MONTH,PAYMENTDATE) AS MonthName, SUM(AMOUNTPAID) AS TotalRecordedPayment,
COUNT(PaymentID) AS TotalPaymentRecords,  AVG(AmountPaid) AS AveragePaymentAmount,
MIN(AmountPaid) AS MinimumPayment,MAX(AmountPaid) AS MaximumPayment
FROM dbo.Payments_CLEAN
WHERE PaymentDate <= CAST(GETDATE() AS DATE)
GROUP BY YEAR(PAYMENTDATE),MONTH(PAYMENTDATE), DATENAME(MONTH,PAYMENTDATE)
ORDER BY RevenueYear, RevenueMonth;

-- Version 2 — All records, including future dates
SELECT YEAR(PAYMENTDATE) AS RevenueYear, MONTH(PAYMENTDATE) AS RevenueMonth,
DATENAME(MONTH,PAYMENTDATE) AS MonthName, SUM(AMOUNTPAID) AS TotalRecordedPayment,
COUNT(PaymentID) AS TotalPaymentRecords,  AVG(AmountPaid) AS AveragePaymentAmount,
MIN(AmountPaid) AS MinimumPayment,MAX(AmountPaid) AS MaximumPayment
FROM dbo.Payments_CLEAN
GROUP BY YEAR(PAYMENTDATE),MONTH(PAYMENTDATE), DATENAME(MONTH,PAYMENTDATE)
ORDER BY RevenueYear, RevenueMonth;
/*Finding 1 — Highest recorded-payment month
June 2026 remains the highest month in both analyses, with 1,245,082.

Finding 2 — Future-dated records
December 2026 increases from 242,073 to 1,225,311 when future-dated records are included.

Finding 3 — Future period coverage
The all-records analysis extends through April 2028. April 2028 contains only 14 records, so it is a partial month.

Finding 4 — Average payment
December 2026's all-records average is 39,526.16 across 31 records, compared with 48,414.60 across five records in the current-date analysis.
*/

------------Business question 11:- Enrollment counts per course
/*LearnPro wants to understand how many enrollments each course has received.
This helps identify:
- The most popular courses.
- Courses attracting fewer enrollments.
- Differences in course demand.*/
SELECT C.CourseID, C.CourseName,
COUNT(E.EnrollmentID) AS TotalEnrollments,
MIN(E.EnrollmentDate) AS FirstEnrollmentDate,
MAX(E.EnrollmentDate) AS LatestEnrollmentDate
FROM dbo.Courses_CLEAN AS C
INNER JOIN dbo.Enrollments_CLEAN AS E ON C.CourseID = E.CourseID
GROUP BY C.CourseID,C.CourseName
ORDER BY TotalEnrollments DESC;
/*Finding 1: Generative AI and Cloud Foundations have the highest enrollment.
Both have 129 enrollments, making them the joint most popular courses.

Finding 2: Excel Power User has the lowest enrollment.
It has 103 enrollments, which is 26 fewer than the highest-enrollment courses.
*/

----------Business question 12: Average fee per category
/*What is the average fee for Analytics courses?
What is the average fee for AI courses?
Which category has the highest average course fee?*/

SELECT Category, COUNT(CourseID) AS TotalCourses,
AVG(CourseFee) AS AverageCourseFee,
MIN(CourseFee) AS MinimumCourseFee,
MAX(CourseFee) AS MaximumCourseFee
FROM dbo.Courses_CLEAN
GROUP BY Category
ORDER BY AverageCourseFee DESC;

------------Business question 13: Trainer satisfaction averages

SELECT TRAINERID, TRAINERNAME, Expertise, COUNT(TrainerID) AS TotalTrainerRecords,
AVG(SATISFACTIONSCORE) AS AVG_SCORE,
MIN(SatisfactionScore) AS MinimumSatisfaction,
MAX(SatisfactionScore) AS MaximumSatisfaction
FROM TRAINERS_CLEAN 
GROUP BY TrainerID, TrainerName,Expertise
ORDER BY AVG_SCORE DESC;
/*Finding 1: Trainer_9 has the highest satisfaction score.
- Expertise: Power BI
- Satisfaction: 4.48
Finding 2: Trainer_2 has the lowest satisfaction score.
- Expertise: Python
- Satisfaction: 3.50
This trainer may be worth investigating to identify opportunities for improvement.

Finding 3: Power BI trainers occupy the top five positions except Trainer_3.
Four of the top five trainers have Power BI expertise. This is an interesting descriptive observation, but it does not prove that Power BI expertise causes higher satisfaction.

Finding 4: Trainer_7 has a satisfaction score despite having no course assignments.*/

-----------Business question 14:  State-wise registration patterns
/*States contributing the most registrations.
States contributing the fewest registrations.
Geographic concentration of student registrations.*/

SELECT State, COUNT(StudentID) AS TotalRegistrations,
    MIN(RegistrationDate) AS FirstRegistrationDate,
    MAX(RegistrationDate) AS LatestRegistrationDate
FROM dbo.Students_CLEAN
GROUP BY State
ORDER BY TotalRegistrations DESC;
/*Finding 1: Maharashtra contributes the highest number of registrations.
- Registrations: 166
- Share of total registrations: 18.44%
Maharashtra is the strongest state by student registrations.

Finding 2: Telangana and Gujarat are tied.
Both have 99 registrations, making them the second-highest contributors.

Finding 3: West Bengal has the lowest registration count.
- Registrations: 82
- Share of total registrations: 9.11%

Finding 4: Geographic concentration
Maharashtra alone contributes approximately 18.44% of all registrations. 
This could be useful when considering regional marketing and student acquisition strategies.*/


/*============================================================
  SECTION 07: SUBQUERIES AND COMMON TABLE EXPRESSIONS (CTEs)
  Purpose: Solve analytical questions using reusable query logic
============================================================*/
----------- USING SUBQUERIES AND CTEs ----------------------------
--- Task 1: Courses with above-average enrollments
/*LearnPro wants to identify courses whose enrollment counts are higher than the average enrollment count across all courses.
We'll use a CTE (Common Table Expression) to calculate enrollments per course, followed by a scalar subquery to calculate the average.*/

WITH COURSEENROLLMENTS AS 
(
SELECT C.COURSEID, C.COURSENAME, COUNT(E.ENROLLMENTID) AS TOTAL_ENROLLS FROM COURSES_CLEAN AS C 
INNER JOIN ENROLLMENTS_CLEAN AS E ON E.COURSEID=C.COURSEID
GROUP BY C.COURSEID, C.COURSENAME
)
SELECT COURSEID, COURSENAME, TOTAL_ENROLLS, (SELECT AVG(CAST(Total_Enrolls AS DECIMAL(10,2))) FROM CourseEnrollments) AS Avg_Enrollments FROM COURSEENROLLMENTS
WHERE TOTAL_ENROLLS>(SELECT AVG(TOTAL_ENROLLS) AS AVG_OF_ENROLLMENTS FROM COURSEENROLLMENTS)
ORDER BY TOTAL_ENROLLS DESC

---- Task 2: Students enrolled in the most expensive course
SELECT S.STUDENTID, S.FULLNAME, E.ENROLLMENTID, C.COURSEID, C.COURSENAME, C.COURSEFEE FROM STUDENTS_CLEAN AS S
INNER JOIN ENROLLMENTS_CLEAN AS E ON E.STUDENTID= S.STUDENTID
INNER JOIN COURSES_CLEAN AS C ON C.COURSEID=E.COURSEID
WHERE C.COURSEFEE = (SELECT MAX(COURSEFEE) FROM COURSES_CLEAN)
ORDER BY S.STUDENTID
/*Business finding
LearnPro's highest-priced course is Generative AI, priced at 75,000. 
The output identifies the students and enrollment records associated with this premium-priced course.*/

-------- Task 3: Highest discount enrollment details
SELECT E.EnrollmentID,S.StudentID,S.FullName,C.CourseID,C.CourseName,C.CourseFee,
    E.Discount,E.PaymentStatus,E.EnrollmentDate FROM dbo.Enrollments_CLEAN AS E
INNER JOIN dbo.Students_CLEAN AS S ON E.StudentID = S.StudentID
INNER JOIN dbo.Courses_CLEAN AS C ON E.CourseID = C.CourseID
WHERE E.Discount =
(
SELECT MAX(Discount)
FROM dbo.Enrollments_CLEAN
)
ORDER BY E.EnrollmentID;
/*Finding 1 : Different payment statuses appear.
Your results include:
- Paid
- Partially Paid
- Unpaid
This is important: receiving a 30% discount does not necessarily mean the enrollment has been fully paid.

Finding 2 : Some students appear more than once.
For example, Student_318 appears in multiple enrollment records. This is because we are analysing enrollment records, not unique students.*/


----------- Task 4: Revenue Trend using a CTE for the Last 6 Months.
/*LearnPro wants to analyse monthly recorded payment amounts over the most recent six months.
We want to identify:
- Monthly recorded payment amounts.
- Which month has the highest amount.
- Whether payment amounts are increasing or decreasing.*/

/*Our Payments_CLEAN table contains payment dates extending to April 2028,
Therefore, we should not use MAX(PaymentDate) as the reference for the last six months. 
That would incorrectly treat future-dated records as current.
Instead, we'll use the current date and exclude future-dated payments.*/
--- VERSION 1: TILL CURRENT_DATE
WITH DATE_RANGE AS 
(
SELECT DATEADD(MONTH,-5,DATEFROMPARTS(YEAR(GETDATE()),MONTH(GETDATE()),1)) AS StartDate,
CAST(GETDATE() AS DATE) AS EndDate
),
MONTHLY_REVENUE AS
(SELECT YEAR(P.PAYMENTDATE) AS RevenueYear,
MONTH(P.PAYMENTDATE) AS RevenueMonth,
DATENAME(MONTH,P.PAYMENTDATE) AS MonthName,
COUNT(P.PAYMENTID) AS TotalPaymentRecords,
SUM(P.AmountPaid) AS TotalRecordedPayment,
AVG(P.AmountPaid) AS AveragePaymentAmount
FROM dbo.Payments_CLEAN AS P
CROSS JOIN DATE_RANGE AS D
WHERE P.PAYMENTDATE>=D.StartDate AND P.PAYMENTDATE<=D.EndDate
GROUP BY YEAR(P.PAYMENTDATE), MONTH(P.PAYMENTDATE), DATENAME(MONTH,P.PAYMENTDATE)
)
SELECT RevenueYear, RevenueMonth, MonthName, TotalPaymentRecords, TotalRecordedPayment FROM MONTHLY_REVENUE
ORDER BY RevenueYear, RevenueMonth;
/*Finding 1: November has the highest recorded payment amount.
- Recorded amount: 1,151,618
- Payment records: 30
Finding 2: August shows an increase over July.
- July: 1,007,205
- August: 1,126,529
- Increase: 119,324
Finding 3: September and October show a decline.
- September: 991,637
- October: 982,141
November then rises to 1,151,618.*/

-- VERSION 2: All records, including future dates
WITH DATE_RANGE AS 
(
  SELECT DATEADD(MONTH, -5, DATEFROMPARTS(YEAR(MAX(PaymentDate)), MONTH(MAX(PaymentDate)), 1)) AS StartDate,
  MAX(PaymentDate) AS EndDate FROM dbo.Payments_CLEAN
),
MONTHLY_REVENUE AS
(SELECT YEAR(P.PAYMENTDATE) AS RevenueYear,
MONTH(P.PAYMENTDATE) AS RevenueMonth,
DATENAME(MONTH,P.PAYMENTDATE) AS MonthName,
COUNT(P.PAYMENTID) AS TotalPaymentRecords,
SUM(P.AmountPaid) AS TotalRecordedPayment,
AVG(P.AmountPaid) AS AveragePaymentAmount
FROM dbo.Payments_CLEAN AS P
CROSS JOIN DATE_RANGE AS D
WHERE P.PAYMENTDATE>=D.StartDate AND P.PAYMENTDATE<=D.EndDate
GROUP BY YEAR(P.PAYMENTDATE), MONTH(P.PAYMENTDATE), DATENAME(MONTH,P.PAYMENTDATE)
)   
SELECT RevenueYear, RevenueMonth, MonthName, TotalPaymentRecords, TotalRecordedPayment FROM MONTHLY_REVENUE
ORDER BY RevenueYear, RevenueMonth;


/*============================================================
  SECTION 08: WINDOW FUNCTIONS
  Purpose: Apply ranking, period comparisons and row-level analysis
============================================================*/
---------Window Functions, Task 1: RANK() for monthly recorded payment amounts.
-- LearnPro wants to identify which months have the highest recorded payment amounts.AND rank those months from highest to lowest.
-- 1. Version 1 — Till current date:
WITH MONTHLY_REVENUE AS (
SELECT YEAR(PAYMENTDATE) AS YEAR_REVENUE,
MONTH(PAYMENTDATE) AS MONTH_REVENUE,
DATENAME(MONTH,PAYMENTDATE) AS MONTH_NAME,
SUM(AMOUNTPAID) AS TOTAL_RECORDED_PAYMENT
FROM PAYMENTS_CLEAN 
WHERE PAYMENTDATE<=CAST(GETDATE() AS DATE)
GROUP BY YEAR(PAYMENTDATE),MONTH(PAYMENTDATE), DATENAME(MONTH,PAYMENTDATE)
)
SELECT YEAR_REVENUE,MONTH_REVENUE, MONTH_NAME, TOTAL_RECORDED_PAYMENT,
RANK() OVER(ORDER BY TOTAL_RECORDED_PAYMENT DESC) AS REVENUE_RANK
FROM MONTHLY_REVENUE
ORDER BY REVENUE_RANK
/*Finding 1: June 2026 ranks first.
- Recorded payment amount: 1,245,082.
- It is the highest monthly amount in the results.
Finding 2: August 2025 ranks second.
- Recorded payment amount: 1,236,910.
- It is only 8,172 below June 2026.
Finding 3: January 2026 ranks third.
- Recorded payment amount: 1,222,495.
These are the strongest three months by recorded payment amount.*/

--- 2. Version 2 — All records, including future dates
WITH MONTHLY_REVENUE AS (
SELECT YEAR(PAYMENTDATE) AS YEAR_REVENUE,
MONTH(PAYMENTDATE) AS MONTH_REVENUE,
DATENAME(MONTH,PAYMENTDATE) AS MONTH_NAME,
SUM(AMOUNTPAID) AS TOTAL_RECORDED_PAYMENT
FROM PAYMENTS_CLEAN 
GROUP BY YEAR(PAYMENTDATE),MONTH(PAYMENTDATE), DATENAME(MONTH,PAYMENTDATE)
)
SELECT YEAR_REVENUE,MONTH_REVENUE, MONTH_NAME, TOTAL_RECORDED_PAYMENT,
RANK() OVER(ORDER BY TOTAL_RECORDED_PAYMENT DESC) AS REVENUE_RANK
FROM MONTHLY_REVENUE
ORDER BY REVENUE_RANK
/*January 2026 was Rank 3 in the current-date analysis but moves to Rank 4 when future-dated records are included.*/


--- --Task 2: DENSE_RANK() – Top 3 courses per month
-- LearnPro wants to identify the three most popular courses in each month based on enrollment counts.
WITH MonthlyCourseEnrollments AS
(
select YEAR(E.ENROLLMENTDATE) AS EnrollmentYear, MONTH(E.ENROLLMENTDATE) AS EnrollmentMonth,
DATENAME(MONTH,E.ENROLLMENTDATE) AS Month_Name,C.COURSEID, C.COURSENAME, COUNT(E.ENROLLMENTID) AS TotalEnrollments
FROM ENROLLMENTS_CLEAN AS E INNER JOIN COURSES_CLEAN AS C
ON E.COURSEID=C.COURSEID
GROUP BY YEAR(E.ENROLLMENTDATE),MONTH(E.ENROLLMENTDATE),DATENAME(MONTH,E.ENROLLMENTDATE),C.COURSEID, C.COURSENAME 
),
COURSE_RANKING AS
(
SELECT EnrollmentYear,EnrollmentMonth,Month_Name,COURSEID, COURSENAME,TotalEnrollments,
DENSE_RANK() OVER(PARTITION BY EnrollmentYear,EnrollmentMontH ORDER BY TotalEnrollments DESC) AS COURSE_RANK FROM MonthlyCourseEnrollments
)
SELECT EnrollmentYear,Month_Name,COURSEID, COURSENAME,TotalEnrollments,COURSE_RANK FROM COURSE_RANKING
WHERE COURSE_RANK<=3 
ORDER BY MONTH_NAME, COURSENAME
/*July is the strongest month for individual course enrollment: Excel Power User received 18 enrollments.
Python Full Stack performed strongly: It ranked first in March and second in July and September.
SQL Mastery gained popularity towards year-end: It ranked first in both November and December.
Course popularity changes by month: The overall most popular course is not necessarily the most popular course in every month.*/


--------- Task 3: LAG() – Month-over-month recorded payment comparison
-- LearnPro wants to compare the recorded payment amount of the current month with the previous month.
WITH MonthlyRevenue AS
(
SELECT YEAR(PaymentDate) AS RevenueYear,MONTH(PaymentDate) AS RevenueMonth,
DATENAME(MONTH, PaymentDate) AS MonthName,
SUM(AmountPaid) AS TotalRecordedPayment
FROM dbo.Payments_CLEAN
WHERE PaymentDate <= CAST(GETDATE() AS DATE)
GROUP BY YEAR(PaymentDate),MONTH(PaymentDate),DATENAME(MONTH, PaymentDate)
),
PreviousMonthRevenue AS
(
SELECT RevenueYear,RevenueMonth,MonthName,TotalRecordedPayment,
LAG(TotalRecordedPayment, 1) OVER(ORDER BY RevenueYear, RevenueMonth) AS PreviousMonthPayment FROM MonthlyRevenue
)
SELECT RevenueYear, RevenueMonth,MonthName,TotalRecordedPayment,
PreviousMonthPayment,TotalRecordedPayment - PreviousMonthPayment AS PaymentDifference
FROM PreviousMonthRevenue
ORDER BY RevenueYear, RevenueMonth;
/*For example, February 2025:
- February recorded payment = 893,113
- Previous month (January) = 1,080,815
- Difference = 893,113 − 1,080,815 = −187,702
This means the recorded payment amount decreased by 187,702 compared with January.

For March 2025:
- March = 1,211,624
- February = 893,113
- Difference = 1,211,624 − 893,113 = 318,511
This means the recorded payment amount increased by 318,511 compared with February.

A. Largest month-over-month increase
- March 2025: +318,511
- October 2025: +200,675
- November 2026: +169,477

B. Largest month-over-month decrease
- December 2026: −1,068,687
- July 2026: −237,877
- September 2025: −232,395
*/

-- VERSION 2: All records, including future dates
WITH MonthlyRevenue AS
( SELECT YEAR(PaymentDate) AS RevenueYear,
        MONTH(PaymentDate) AS RevenueMonth,
        DATENAME(MONTH, PaymentDate) AS MonthName,
        SUM(AmountPaid) AS TotalRecordedPayment FROM dbo.Payments_CLEAN
GROUP BY YEAR(PaymentDate), MONTH(PaymentDate),   DATENAME(MONTH, PaymentDate)
),
PreviousMonthRevenue AS
(SELECT RevenueYear,
        RevenueMonth,
        MonthName,
        TotalRecordedPayment,
        LAG(TotalRecordedPayment, 1) OVER
        ( ORDER BY RevenueYear, RevenueMonth ) AS PreviousMonthPayment FROM MonthlyRevenue
)
SELECT RevenueYear,RevenueMonth,MonthName,
    TotalRecordedPayment,PreviousMonthPayment,
    TotalRecordedPayment - PreviousMonthPayment AS PaymentDifference
FROM PreviousMonthRevenue
ORDER BY RevenueYear, RevenueMonth;


------ Task 4 — LEAD() each month's recorded payment amount with the following month's amount.
WITH MonthlyRevenue AS
(
SELECT YEAR(PaymentDate) AS RevenueYear,MONTH(PaymentDate) AS RevenueMonth,
DATENAME(MONTH, PaymentDate) AS MonthName,
SUM(AmountPaid) AS TotalRecordedPayment
FROM dbo.Payments_CLEAN
WHERE PaymentDate <= CAST(GETDATE() AS DATE)
GROUP BY
YEAR(PaymentDate),
MONTH(PaymentDate),
DATENAME(MONTH, PaymentDate)
)
SELECT RevenueYear,RevenueMonth,MonthName,
TotalRecordedPayment,
LEAD(TotalRecordedPayment, 1) OVER(ORDER BY RevenueYear, RevenueMonth) AS NextMonthPayment
FROM MonthlyRevenue
ORDER BY RevenueYear, RevenueMonth;
/*A. Highest next-month amount
The highest amount appearing in the NextMonthPayment column is 1,245,082, corresponding to June 2026. 
This is the amount recorded in June, which appears as the next month for May 2026.*/

-- 2. Version 2 — All records, including future dates:
WITH MonthlyRevenue AS
(
SELECT YEAR(PaymentDate) AS RevenueYear,MONTH(PaymentDate) AS RevenueMonth,
DATENAME(MONTH, PaymentDate) AS MonthName,
SUM(AmountPaid) AS TotalRecordedPayment
FROM dbo.Payments_CLEAN
GROUP BY
YEAR(PaymentDate),
MONTH(PaymentDate),
DATENAME(MONTH, PaymentDate)
)
SELECT RevenueYear,RevenueMonth,MonthName,
TotalRecordedPayment,
LEAD(TotalRecordedPayment, 1) OVER(ORDER BY RevenueYear, RevenueMonth) AS NextMonthPayment
FROM MonthlyRevenue
ORDER BY RevenueYear, RevenueMonth;

------Task 5:  ROW_NUMBER() for duplicate detection.
WITH DUPLICATE_CHECK AS
(SELECT StudentID, FullName, Email,Phone,
ROW_NUMBER() OVER(PARTITION BY StudentID ORDER BY StudentID) AS RowNumber
FROM dbo.Students_RAW
)
SELECT *
FROM Duplicate_Check
WHERE RowNumber > 1;

WITH DuplicateCheck AS
(SELECT EnrollmentID,StudentID,CourseID,EnrollmentDate,Discount,PaymentStatus,
ROW_NUMBER() OVER(PARTITION BY StudentID,CourseID,EnrollmentDate,Discount,PaymentStatus ORDER BY EnrollmentID) AS RowNumber
FROM dbo.Enrollments_RAW
)
SELECT *
FROM DuplicateCheck
WHERE RowNumber > 1;


/*============================================================
  SECTION 09: VIEWS
  Purpose: Create reusable SQL views for reporting and analysis
============================================================*/
-------- Task 3: Create vw_MonthlyRevenue
/*For this view, we'll combine:
- Payments_CLEAN: contains recorded payment amounts and payment dates.
- Enrollments_CLEAN: connects each payment to an enrollment.
- Courses_CLEAN: provides the course name.
We'll calculate monthly recorded payment amounts for each course.

Why include CourseName? It makes the view more useful for course-level and monthly analysis, 
rather than only showing a company-wide monthly total.*/

CREATE VIEW VW_MONTHLY_REVENUE 
AS
SELECT YEAR(p.PaymentDate) AS PaymentYear,MONTH(p.PaymentDate) AS PaymentMonth,
DATENAME(MONTH, p.PaymentDate) AS MonthName,
C.COURSEID, C.COURSENAME, COUNT(DISTINCT E.ENROLLMENTID) AS TotalEnrollments,
SUM(p.AmountPaid) AS TotalRecordedPayment,
AVG(p.AmountPaid) AS AverageRecordedPayment
FROM PAYMENTS_CLEAN AS P
INNER JOIN ENROLLMENTS_CLEAN AS E ON p.EnrollmentID = e.EnrollmentID
INNER JOIN dbo.Courses_CLEAN c ON e.CourseID = c.CourseID
GROUP BY YEAR(p.PaymentDate),MONTH(p.PaymentDate), DATENAME(MONTH, p.PaymentDate),C.COURSEID, C.COURSENAME

SELECT * FROM VW_MONTHLY_REVENUE
/*Data Analytics has the highest cumulative recorded payment amount (4,747,754) WITH 122 ENROLLS, despite having fewer enrollments than Generative AI and Cloud Foundations.
Excel Power User has the lowest cumulative recorded payment amount (3,476,370) and the lowest enrollment count (103).
Generative AI and Cloud Foundations both have 129 enrollments, the highest among the courses.

Remember our earlier profiling:
- Some payment dates are far beyond the enrollment period.
- Some payment dates precede enrollment dates.
- Unpaid enrollment records still contain positive payment amounts.
- Payment amounts do not consistently match course fees or discounted fees.*/

---- VERSION 2: Create a second view — Till current date
CREATE VIEW VW_MONTHLY_REVENUE_TILL_CURRENT_DATE
AS
SELECT YEAR(p.PaymentDate) AS PaymentYear,MONTH(p.PaymentDate) AS PaymentMonth,
DATENAME(MONTH, p.PaymentDate) AS MonthName,
C.COURSEID, C.COURSENAME, COUNT(DISTINCT E.ENROLLMENTID) AS TotalEnrollments,
SUM(p.AmountPaid) AS TotalRecordedPayment,
AVG(p.AmountPaid) AS AverageRecordedPayment
FROM PAYMENTS_CLEAN AS P
INNER JOIN ENROLLMENTS_CLEAN AS E ON p.EnrollmentID = e.EnrollmentID
INNER JOIN dbo.Courses_CLEAN c ON e.CourseID = c.CourseID
WHERE p.PaymentDate <= CAST(GETDATE() AS DATE)
GROUP BY YEAR(p.PaymentDate),MONTH(p.PaymentDate), DATENAME(MONTH, p.PaymentDate),C.COURSEID, C.COURSENAME

SELECT * FROM VW_MONTHLY_REVENUE_TILL_CURRENT_DATE
ORDER BY PaymentYear, PaymentMonth, CourseID;

/*Metric	                        Till-current-date	        All-records
Output rows	                                      226	                382
Payment date range	                Jan 2025–Dec 2026	  Jan 2025–Apr 2028
Total enrolls/payment records                     704	              1,200
Total recorded payment amount	           25,537,316	         41,757,909
*/


---- Task 2: vw_TrainerPerformance
/*
Why are we creating this view?
LearnPro needs a reusable summary of trainer performance, including:
- Trainer name
- Expertise
- Satisfaction score
- Number of assigned courses
- Number of course assignments*/

CREATE VIEW vw_TrainerPerformance AS
SELECT T.TrainerID,T.TrainerName,T.EXPERTISE,T.SatisfactionScore,COUNT(DISTINCT M.COURSEID) AS TotalAssignedCourses,
COUNT(M.MAPPINGID) AS TotalAssignments,
CASE WHEN COUNT(M.MappingID) = 0 THEN 'Not Assigned' ELSE 'Assigned' END AS AssignmentStatus
FROM TRAINERS_CLEAN AS T
LEFT JOIN TrainerCourseMapping_CLEAN AS M ON T.TrainerID = M.TrainerID
GROUP BY T.TrainerID, T.TrainerName, T.Expertise, T.SatisfactionScore

SELECT * FROM vw_TrainerPerformance

/*Finding 1: Trainer allocation
- Total trainers: 10.
- Trainers with assignments: 9.
- Trainers without assignments: 1 (Trainer_7).
- Assignment coverage: 90%.
Finding 2: Course allocation
The view reports:
- Total assignment records: 30.
- Total distinct trainer-course combinations: 24.
For example:
- Trainer_1: 5 distinct courses but 6 assignments.
- Trainer_2: 4 distinct courses but 5 assignments.
Finding 3: Satisfaction scores
- Highest score: Trainer_9 (4.48).
- Lowest score: Trainer_2 (3.50).
*/

--- Next step: Investigate repeated trainer-course assignments
/*============================================================
  SECTION 10: INDEXING AND QUERY PERFORMANCE
  Purpose: Add indexes to support commonly used filters and joins
============================================================*/
-- 1) An index on EnrollmentDate can help SQL Server locate matching date ranges more efficiently.
CREATE NONCLUSTERED INDEX INDX_ENROLLDATE_ENROLLCLEAN ON ENROLLMENTS_CLEAN(ENROLLMENTDATE)

-- 2) enrollment connects a student to a course. We may frequently search or join enrollment records using StudentID and CourseID together.
CREATE NONCLUSTERED INDEX INDX_STUDENTID_COURSEID ON ENROLLMENTS_CLEAN(STUDENTID,COURSEID)


/*============================================================
  SECTION 11: STORED PROCEDURES
  Purpose: Encapsulate reusable database operations
============================================================*/
-----  Fetch Monthly Revenue USING A STORED PROCEDURE
-- WE WILL USE vw_MonthlyRevenue_TillCurrentDate
ALTER PROCEDURE sp_GetMonthlyRevenue(@REPORTYEAR INT, @REPORTMONTH INT)
AS
BEGIN
SET NOCOUNT ON
SELECT PAYMENTYEAR,PAYMENTMONTH,MONTHNAME,
SUM(TOTALRECORDEDPAYMENT) AS MonthlyRecordedPaymenT FROM VW_MONTHLY_REVENUE_TILL_CURRENT_DATE
WHERE @REPORTYEAR=PaymentYear AND @REPORTMONTH=PAYMENTMONTH
GROUP BY PAYMENTYEAR,PAYMENTMONTH,MONTHNAME
END

EXEC sp_GetMonthlyRevenue @REPORTYEAR=2026,@REPORTMONTH=12 
EXEC sp_GetMonthlyRevenue @ReportYear = 2026,@ReportMonth = 6;
-- THEREFORE, Management can retrieve the monthly recorded payment amount by changing the input parameters without rewriting the underlying SQL.


---- Stored Procedure 2 — Add a New Student with Validation
/*What are we going to achieve?
We will create a stored procedure that:
1. Accepts new student details.
2. Checks whether StudentID already exists.
3. Checks whether Email already exists.
4. Checks whether Phone already exists.
5. Inserts the student if validation succeeds.
6. Returns the StudentID through an OUTPUT parameter.*/

ALTER PROCEDURE SP_INSERT_NEWSTUDENT (@STUDENTID INT OUTPUT,
@FULLNAME NVARCHAR(200), @EMAIL NVARCHAR(510), @PHONE CHAR(10),
@CITY NVARCHAR(200), @STATE NVARCHAR(200), @REGISTRATIONDATE DATE, 
@ISACTIVE BIT=1)
AS
BEGIN
--Normally, SQL Server may display messages such as: (1 row affected); so SET NOCOUNT ON suppresses these row-count messages.
-- It keeps the procedure's results cleaner.
SET NOCOUNT ON
IF EXISTS (SELECT 1 FROM STUDENTS_CLEAN WHERE STUDENTID=@STUDENTID)
BEGIN
-- Generates a user-defined error message. 
RAISERROR('StudentID already exists.',16,1)
-- Immediately exits the stored procedure.
RETURN END
-- Checks whether a subquery returns at least one row. If at least one row exists, EXISTS returns TRUE. If no rows exist, EXISTS returns FALSE.
-- Checks whether the supplied StudentID/EMAIL/PHONE already exists.
IF EXISTS (SELECT 1 FROM STUDENTS_CLEAN WHERE EMAIL=@EMAIL)
BEGIN RAISERROR('Email already exists.',16,1)
RETURN END
IF EXISTS (SELECT 1 FROM STUDENTS_CLEAN WHERE PHONE=@PHONE)
BEGIN RAISERROR ('Phone already exists.',16,1)
RETURN END
INSERT INTO STUDENTS_CLEAN (StudentID, FullName, Email, Phone,City, State, RegistrationDate, IsActive)
VALUES (@StudentID, @FullName, @Email, @Phone, @City, @State, @RegistrationDate, @IsActive)
END
--- INSERTION FAILS BECZ ALREADY EXISTONG STUDENTID
DECLARE @NewStudentID INT = 1001;

EXEC SP_INSERT_NEWSTUDENT
    @STUDENTID = @NewStudentID OUTPUT,
    @FULLNAME = 'Rahul Sharma',
    @EMAIL = 'rahul.sharma.learnpro@gmail.com',
    @PHONE = '9876543210',
    @CITY = 'Hyderabad',
    @STATE = 'Telangana',
    @REGISTRATIONDATE = '2026-12-07',
    @ISACTIVE = 1;

SELECT @NewStudentID AS StudentID;

DECLARE @NewStudentID INT = 1901;

EXEC SP_INSERT_NEWSTUDENT
    @STUDENTID = @NewStudentID OUTPUT,
    @FULLNAME = 'Rahul Sharma',
    @EMAIL = 'rahul.sharma.learnpro@gmail.com',
    @PHONE = '9876543210',
    @CITY = 'Hyderabad',
    @STATE = 'Telangana',
    @REGISTRATIONDATE = '2026-12-07',
    @ISACTIVE = 1;

SELECT @NewStudentID AS StudentID;



------ Stored Procedure 3: Get Trainer Performance Above a Threshold
/*management wants to identify trainers whose satisfaction scores are above a particular threshold.
Also tell me how many trainers meet that condition

We want to save our trainer-performance logic inside SQL Server so that it can be reused.

For example:
"What are the trainers whose satisfaction score is greater than 4.0?"
SO WE WILL create a stored procedure that:
1. Accepts a satisfaction score threshold.
2. Retrieves trainers whose satisfaction score exceeds that threshold.
3. Returns the number of qualifying trainers through an OUTPUT parameter.*/
CREATE PROCEDURE USP_TRAINER_PERFORMANCE @SATISFACTIONSCORE DECIMAL(4,2), @TRAINERCOUNT INT OUTPUT
AS
BEGIN SET NOCOUNT ON
    SELECT 
        TRAINERID,
        TRAINERNAME,
        EXPERTISE,
        SATISFACTIONSCORE,
        TOTALASSIGNEDCOURSES,
        TOTALASSIGNMENTS,
        ASSIGNMENTSTATUS
    FROM vw_TrainerPerformance
    WHERE SATISFACTIONSCORE>@SATISFACTIONSCORE
    ORDER BY SatisfactionScore DESC
    SELECT @TRAINERCOUNT=COUNT(*) FROM vw_TrainerPerformance
    WHERE SATISFACTIONSCORE>@SATISFACTIONSCORE
END

DECLARE @TOTALTRAINERS INT
EXEC USP_TRAINER_PERFORMANCE @SATISFACTIONSCORE=4, @TRAINERCOUNT=@TOTALTRAINERS OUTPUT
SELECT @TOTALTRAINERS AS TotalQualifyingTrainers


/*============================================================
  SECTION 12: USER-DEFINED FUNCTIONS
  Purpose: Create reusable scalar and table-valued functions
============================================================*/
------- Task 1: Scalar Function fn_NetFeeAfterDiscount
CREATE FUNCTION fn_NetFeeAfterDiscount(@COURSEFEE DECIMAL(10,2),@DISCOUNTPERCENT DECIMAL(5,2))
RETURNS DECIMAL(10,2)
-- AS : Separates the declaration from the function body
AS
-- BEGIN	Starts the function body
BEGIN
-- RETURN	Returns the calculated value
RETURN @COURSEFEE-(@COURSEFEE*@DISCOUNTPERCENT/100)
END
-- TEST THE FUNCTION:
SELECT dbo.fn_NetFeeAfterDiscount(50000, 20)
AS NetCourseFee;

SELECT TOP 10
    C.CourseName,
    C.CourseFee,
    E.Discount,
    dbo.fn_NetFeeAfterDiscount(C.CourseFee, E.Discount) AS NetCourseFee
FROM  Courses_CLEAN AS C
INNER JOIN Enrollments_CLEAN E ON E.CourseID = C.CourseID; 


—-- Task 2: Table-Valued Function returns enrollments by course.
/*
Imagine LearnPro wants to see all students enrolled in Python Full Stack.
Instead of writing the same SELECT query every time, we create a reusable function:
SELECT *
FROM dbo.fn_GetEnrollmentsByCourse(508);
*/
CREATE FUNCTION fn_GetEnrollmentsByCourse(@COURSEID INT)
RETURNS TABLE
AS
RETURN
( SELECT ENROLLMENTID,StudentID,
        CourseID,EnrollmentDate,
        Discount,PaymentStatus
    FROM dbo.Enrollments_CLEAN
    WHERE CourseID = @COURSEID
)

-- TEST 
SELECT * FROM dbo.fn_GetEnrollmentsByCourse
((SELECT CourseID FROM dbo.Courses_CLEAN WHERE CourseName = 'Python Full Stack'));


/*============================================================
  SECTION 13: EXCEPTION HANDLING AND ERROR LOGGING
  Purpose: Handle runtime errors and record error details
============================================================*/
--- Exception Handling.
/*Part 13 — Exception Handling
1. Use TRY...CATCH inside stored procedures.
2. Log errors into an ErrorLog table.
3. Insert user-friendly error messages*/

--- Create ErrorLog table
CREATE TABLE dbo.ErrorLog
(
    ErrorLogID INT IDENTITY(1,1) PRIMARY KEY,
    ErrorProcedure NVARCHAR(128),
    ErrorNumber INT,
    ErrorSeverity INT,
    ErrorState INT,
    ErrorLine INT,
    ErrorMessage NVARCHAR(4000),
    UserFriendlyMessage NVARCHAR(500),
    ErrorDate DATETIME2 DEFAULT SYSDATETIME()
);

ALTER PROCEDURE SP_INSERT_NEWSTUDENT
(
@STUDENTID INT OUTPUT,@FULLNAME NVARCHAR(100),@EMAIL NVARCHAR(255),@PHONE CHAR(10),
@CITY NVARCHAR(100),@STATE NVARCHAR(100),@REGISTRATIONDATE DATE, @ISACTIVE BIT = 1
)
AS
BEGIN SET NOCOUNT ON
    -- This starts the block where we attempt to execute our business operations.If an error occurs, transfer control to CATCH.
    BEGIN TRY
        -- IF: Checks a condition. ; EXISTS: Checks whether the subquery returns at least one row.
        IF EXISTS (SELECT 1 FROM STUDENTS_CLEAN  WHERE STUDENTID= @STUDENTID)
        BEGIN
            -- RAISERROR deliberately generates an error.
            RAISERROR('StudentID already exists.', 16, 1)
        END
        IF EXISTS (SELECT 1 FROM STUDENTS_CLEAN  WHERE EMAIL=@EMAIL)
        BEGIN 
            RAISERROR('Email already exists.', 16, 1)
        END
        IF EXISTS (SELECT 1 FROM dbo.STUDENTS_CLEAN WHERE PHONE = @PHONE)
        BEGIN
            RAISERROR('Phone already exists.', 16, 1)
        END
        INSERT INTO dbo.STUDENTS_CLEAN
        (StudentID, FullName, Email, Phone,City, State, RegistrationDate, IsActive)
        VALUES(@STUDENTID, @FULLNAME, @EMAIL, @PHONE,@CITY, @STATE, @REGISTRATIONDATE, @ISACTIVE)
    END TRY
    -- This block executes when a catchable error occurs inside TRY.
    BEGIN CATCH
        -- It temporarily stores the message that we want to show to the user.
        DECLARE @UserFriendlyMessage NVARCHAR(500);
        SET @UserFriendlyMessage= CASE WHEN ERROR_MESSAGE()='StudentID already exists.' THEN 'StudentID already exists. Please use a different ID.'
                                  WHEN ERROR_MESSAGE()=('Email already exists.') THEN 'This email address is already registered.'
                                  WHEN ERROR_MESSAGE() = 'Phone already exists.' THEN 'This phone number is already registered.'
                                  ELSE 'Unable to add student. Please verify the details and try again.' 
                                  END 
        --- We are storing the error details in our separate ErrorLog table.
        INSERT INTO ErrorLog(ErrorProcedure,ErrorNumber,ErrorSeverity,ErrorState,ErrorLine,ErrorMessage,UserFriendlyMessage)
        VALUES(ERROR_PROCEDURE(),ERROR_NUMBER(),ERROR_SEVERITY(),ERROR_STATE(),ERROR_LINE(),ERROR_MESSAGE(),@UserFriendlyMessage)
        RAISERROR(@UserFriendlyMessage, 16, 1);
    END CATCH
END

---- Test duplicate email validation
DECLARE @TESTSTUDENTID INT = 1902;

EXEC dbo.SP_INSERT_NEWSTUDENT
    @STUDENTID = @TESTSTUDENTID OUTPUT,
    @FULLNAME = 'Test Student',
    @EMAIL = 'rahul.sharma.learnpro@gmail.com',
    @PHONE = '9876501234',
    @CITY = 'Hyderabad',
    @STATE = 'Telangana',
    @REGISTRATIONDATE = '2026-12-09',
    @ISACTIVE = 1;

--- Check ErrorLog
SELECT * FROM dbo.ErrorLog
ORDER BY ErrorLogID DESC;



---------------- Exception handling in monthly revenue procedure
ALTER PROCEDURE SP_GETMONTHLYREVENUE(@REPORTYEAR INT,@REPORTMONTH INT)
AS
BEGIN SET NOCOUNT ON
    BEGIN TRY
        IF @REPORTMONTH NOT BETWEEN 1 AND 12
        BEGIN
            RAISERROR('Invalid report month. Month must be between 1 and 12.', 16, 1);
        END
        SELECT PAYMENTYEAR, PAYMENTMONTH,MONTHNAME,
        SUM(TOTALRECORDEDPAYMENT) AS MonthlyRecordedPayment
        FROM VW_MONTHLY_REVENUE_TILL_CURRENT_DATE
        WHERE (@REPORTYEAR = PAYMENTYEAR) AND (@REPORTMONTH = PAYMENTMONTH)
        GROUP BY PAYMENTYEAR,PAYMENTMONTH,MONTHNAME
    END TRY
    BEGIN CATCH
        DECLARE @UserFriendlyMessage  NVARCHAR(500);
        SET @UserFriendlyMessage ='Unable to retrieve monthly payment details. Please try again or contact support.'
        INSERT INTO ErrorLog
        (ErrorProcedure,ErrorNumber,ErrorSeverity,ErrorState,ErrorLine,ErrorMessage,UserFriendlyMessage)
        VALUES(ERROR_PROCEDURE(),ERROR_NUMBER(),ERROR_SEVERITY(),ERROR_STATE(),ERROR_LINE(),ERROR_MESSAGE(),@UserFriendlyMessage)
        RAISERROR(@UserFriendlyMessage, 16, 1);
    END CATCH
END

---- Execute the procedure
EXEC dbo.sp_GetMonthlyRevenue @REPORTYEAR = 2026,@REPORTMONTH = 19;

/*============================================================
  SECTION 14: TRIGGERS AND AUDIT LOGGING
  Purpose: Enforce selected business rules and audit updates
============================================================*/
--------- Create discount validation trigger
/* Business requirement
LearnPro wants to prevent an enrollment from being inserted if its discount exceeds 50%.*/
ALTER TRIGGER trg_PreventDiscountAbove50 ON ENROLLMENTS_CLEAN
--- SQL Server executes the trigger 1ST, instead of directly performing the original INSERT command 1st.
INSTEAD OF INSERT
AS 
BEGIN
SET NOCOUNT ON
-- A special logical table available inside INSERT triggers. It contains the rows that the user attempted to insert.Z
IF EXISTS (SELECT 1 FROM INSERTED WHERE DISCOUNT>50)
BEGIN 
-- Generates an error and rejects the attempted insertion.
RAISERROR ('Discount cannot exceed 50 PERCENT. Enrollment insertion rejected.', 16, 1)
RETURN
END
--- If all discounts are valid, the trigger inserts the attempted rows into the actual table.
INSERT INTO dbo.Enrollments_CLEAN
    (EnrollmentID,StudentID,CourseID,EnrollmentDate,Discount,PaymentStatus)
    SELECT EnrollmentID,StudentID,CourseID,EnrollmentDate,Discount,PaymentStatus
    FROM inserted;
END

--- Test invalid discount
DECLARE @NewEnrollmentID INT;
DECLARE @StudentID INT;
DECLARE @CourseID INT;

SELECT @NewEnrollmentID = MAX(EnrollmentID) + 1 FROM dbo.Enrollments_CLEAN;

SELECT TOP 1 @StudentID = StudentID,@CourseID = CourseID FROM dbo.Enrollments_CLEAN;

INSERT INTO dbo.Enrollments_CLEAN
(EnrollmentID,StudentID,CourseID,EnrollmentDate,Discount,PaymentStatus)
VALUES(@NewEnrollmentID,@StudentID,@CourseID,'2026-12-09',50.00,'Unpaid')



------ Trigger 2 — Auto-insert AmountPaid = 0
/*Business requirement:
Whenever a new payment is inserted with PaymentStatus = 'Unpaid', LearnPro wants AmountPaid to automatically become zero.
When a new payment is inserted:
- Identify its corresponding EnrollmentID.
- Retrieve the PaymentStatus from Enrollments_CLEAN.
- If PaymentStatus is Unpaid, insert AmountPaid as 0.
- Otherwise, retain the supplied AmountPaid.
*/
CREATE TRIGGER trg_SetUnpaidAmountZero ON PAYMENTS_CLEAN
AFTER INSERT
AS 
BEGIN
SET NOCOUNT ON
UPDATE P SET AMOUNTPAID=0 FROM PAYMENTS_CLEAN P
INNER JOIN INSERTED I ON P.PAYMENTID=I.PAYMENTID
INNER JOIN ENROLLMENTS_CLEAN E ON E.ENROLLMENTID=I.ENROLLMENTID WHERE E.PAYMENTSTATUS='Unpaid'
end 
--- Select an unpaid enrollment.We need a valid EnrollmentID because Payments_CLEAN has a foreign key referencing Enrollments_CLEAN.
SELECT TOP 1
    E.EnrollmentID,
    E.PaymentStatus,
    P.PaymentID,
    P.AmountPaid
FROM dbo.Enrollments_CLEAN E
INNER JOIN dbo.Payments_CLEAN P
    ON E.EnrollmentID = P.EnrollmentID
WHERE E.PaymentStatus = 'Unpaid'
ORDER BY E.EnrollmentID;


-- Correct the CHECK constraint
ALTER TABLE dbo.Payments_CLEAN
DROP CONSTRAINT CK_Payments_CLEAN_Amount;
--- Add the corrected CHECK constraint
ALTER TABLE dbo.Payments_CLEAN
ADD CONSTRAINT CK_Payments_CLEAN_Amount
CHECK (AmountPaid >= 0);

------ Retest the trigger
BEGIN TRANSACTION;

DECLARE @NewEnrollmentID INT;
DECLARE @NewPaymentID INT;
DECLARE @StudentID INT;
DECLARE @CourseID INT;

SELECT @NewEnrollmentID = MAX(EnrollmentID) + 1 FROM dbo.Enrollments_CLEAN;
SELECT @NewPaymentID = MAX(PaymentID) + 1 FROM dbo.Payments_CLEAN;
SELECT TOP 1 @StudentID = StudentID, @CourseID = CourseID FROM dbo.Enrollments_CLEAN;

-- Create a temporary unpaid enrollment
INSERT INTO dbo.Enrollments_CLEAN
(EnrollmentID,StudentID,CourseID,EnrollmentDate,Discount,PaymentStatus)
VALUES
(@NewEnrollmentID,@StudentID,@CourseID,'2026-12-09',0,'Unpaid');

-- Attempt payment insertion with a non-zero amount
INSERT INTO dbo.Payments_CLEAN (PaymentID,EnrollmentID,AmountPaid,PaymentDate)
VALUES (@NewPaymentID,@NewEnrollmentID,5000,'2026-12-09');

-- Verify the trigger's action
SELECT P.PaymentID,E.EnrollmentID,E.PaymentStatus,P.AmountPaid
FROM dbo.Payments_CLEAN P
INNER JOIN dbo.Enrollments_CLEAN E ON P.EnrollmentID = E.EnrollmentID
WHERE P.PaymentID = @NewPaymentID;
/*You supplied AmountPaid = 5000.00, but the trigger automatically changed it to 0.00 because the corresponding enrollment had PaymentStatus = 'Unpaid'.
*/
ROLLBACK TRANSACTION;


------- Trigger 3: AuditLog
/*LearnPro wants to maintain a history whenever an existing record is updated.
For example, if a student's city changes from Hyderabad to Bangalore, the audit table should record:
Old City	New City
Hyderabad	Bangalore
            OR
LearnPro wants to preserve:
- Which payment was changed.
- The old amount.
- The new amount.
- When the change occurred.
EXAMPLE: THE ACTUAL AMOUNTPAID = 35000 FOR PAYMENTID = 30002. BUT SOMEONE EXECUTED AMOUNTPAID=40000 FOR PAYMENTID = 3002
Without an audit trigger, the original amount is overwritten. We would not know what the previous value was.
Our trigger automatically captures the change in AuditLog:

AuditLogID	PaymentID	OldAmountPaid	NewAmountPaid
1	            3002	        35000	        40000

This creates an audit trail.This is called auditing or change tracking.
*/

---- Create the AuditLog table: Why are we creating this table = The assignment requires an AFTER UPDATE trigger that records both the old and new values whenever a payment amount is updated.
CREATE TABLE dbo.AuditLog
(AuditLogID INT IDENTITY(1,1) PRIMARY KEY,
PaymentID INT,
OldAmountPaid DECIMAL(10,2),
NewAmountPaid DECIMAL(10,2),
AuditDate DATETIME2 DEFAULT SYSDATETIME()
)

CREATE TRIGGER dbo.trg_AuditPaymentAmountUpdate
ON dbo.Payments_CLEAN
-- WHO PERFORM UPDATE SQL PERFORMS IT AND EXECUTE TRIGGER ASSOCIATED WITH UPDATE COMMAND
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON;
-- This tells SQL Server to insert audit information into AuditLog.
-- AuditLogID is generated automatically through IDENTITY(1,1). AuditDate is generated automatically through DEFAULT SYSDATETIME().
INSERT INTO dbo.AuditLog
(PaymentID,OldAmountPaid,NewAmountPaid)
SELECT D.PaymentID,D.AmountPaid,I.AmountPaid FROM deleted D
INNER JOIN inserted I ON D.PaymentID = I.PaymentID
-- Old amount = 35,000 NOT EQUALS New amount = 40,000
-- NULL TO New amount = 40,000
-- New amount = 40,000 TO NULL CHNAGES
WHERE D.AmountPaid <> I.AmountPaid
OR (D.AmountPaid IS NULL AND I.AmountPaid IS NOT NULL)
OR (D.AmountPaid IS NOT NULL AND I.AmountPaid IS NULL);
END


---- Test the trigger
/*Our test will perform these actions:
1. Create a temporary enrollment with PaymentStatus = 'Paid'.
2. Insert a payment with AmountPaid = 5000.
3. Update that amount to 6000.
4. Check whether AuditLog captured both values.
5. Roll back the transaction to remove all temporary test records.*/

DECLARE @NEWENROLLMENTID INT
DECLARE @NEWPaymentID INT;
DECLARE @StudentID INT;
DECLARE @CourseID INT;

BEGIN TRY
BEGIN TRANSACTION
SELECT @NEWENROLLMENTID=ISNULL(MAX(ENROLLMENTID),0)+1 FROM ENROLLMENTS_CLEAN
SELECT @NEWPaymentID=ISNULL(MAX(PAYMENTID),0)+1 FROM PAYMENTS_CLEAN 
SELECT TOP 1 @STUDENTID=STUDENTID FROM STUDENTS_CLEAN
ORDER BY STUDENTID
SELECT TOP 1 @COURSEID=COURSEID FROM COURSES_CLEAN 
ORDER BY COURSEID
INSERT INTO ENROLLMENTS_CLEAN (EnrollmentID, StudentID, CourseID, EnrollmentDate, Discount, PaymentStatus)
VALUES (@NewEnrollmentID, @StudentID, @CourseID, CAST(GETDATE() AS DATE), 0, 'Paid');
INSERT INTO Payments_CLEAN (PaymentID, EnrollmentID, AmountPaid, PaymentDate)
VALUES(@NewPaymentID, @NewEnrollmentID, 5000, CAST(GETDATE() AS DATE));
UPDATE dbo.Payments_CLEAN
SET AmountPaid = 6000
WHERE PaymentID = @NewPaymentID;
SELECT * FROM dbo.AuditLog WHERE PaymentID = @NewPaymentID;
ROLLBACK TRANSACTION;
 PRINT 'Trigger test completed. Temporary records rolled back successfully.';
END TRY
BEGIN CATCH
IF XACT_STATE() <> 0
ROLLBACK TRANSACTION;
THROW;
END CATCH;


/*============================================================
  SECTION 15: ADVANCED BUSINESS ANALYSIS (ASSIGNMENT PART 15)
  Purpose: Analyze CAC, marketing ROI, enrollment demand,
           course performance, trainer indicators and MoM growth
============================================================*/
-------------- Task 1 — Customer Acquisition Cost (CAC)
/*1. What is CAC?
Customer Acquisition Cost (CAC) measures how much money a company spends to acquire one new customer.
Suppose LearnPro spends 100,000 on marketing and acquires 200 new students.
CAC = 100,000/200 = 500
Why is this important?
- Helps evaluate marketing efficiency.
- Identifies expensive customer acquisition channels.
- Helps management plan marketing budgets.
- Supports profitability and growth decisions.

But our Marketing table contains LeadsGenerated, not CustomersAcquired.

- Lead: A potential customer who shows interest.
- Acquired customer: Someone who actually becomes a customer, such as a student who enrolls.

Therefore, we can currently calculate Cost Per Lead (CPL), but not verified CAC.

CPL = Total Marketing Spend/Total Leads Generated
*/

----- Before calculating CAC, inspect the Marketing table
SELECT COLUMN_NAME,DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='MARKETING_CLEAN'
ORDER BY ORDINAL_POSITION

----- CALCULATE CPL
SELECT CHANNEL, SUM(SPEND) AS TotalMarketingSpend, SUM(LeadsGenerated) AS TotalLeadsGenerated,
CAST(SUM(SPEND) * 1.0 / NULLIF(SUM(LeadsGenerated),0) AS DECIMAL(10,2)) AS CostPerLead
FROM MARKETING_CLEAN
GROUP BY CHANNEL
ORDER BY CostPerLead 
/*Google Ads — Lowest CPL
- Spend: 1,696,089
- Leads: 8,719
- CPL: 19,452.79
Google Ads generates leads at the lowest cost among the six channels.

LinkedIn — Highest CPL
LinkedIn has the highest CPL at 23,584.69, indicating the highest cost per generated lead.
*/


------ Calculate actual Customer Acquisition Cost 
/*Marketing table has no CustomersAcquired column. We need to investigate whether the available tables contain a channel-to-student attribution relationship.
We need to determine whether the dataset has fields that allow us to connect:
Marketing Channel → Acquired Student → Enrollment
*/

SELECT TABLE_NAME,COLUMN_NAME,DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN
('Marketing_CLEAN','Students_CLEAN','Enrollments_CLEAN')
ORDER BY TABLE_NAME, ORDINAL_POSITION
/*There is no Channel, MarketingID, or campaign attribution field in Students_CLEAN or Enrollments_CLEAN.
Therefore, we cannot reliably identify which marketing channel acquired each student.*/

--- What can we calculate instead?
--- Registration Cost Proxy = Total Marketing Spend / New Student Registrations IN SAME PERIOD
-- Monthly new student registrations
SELECT YEAR(RegistrationDate) AS RegistrationYear,MONTH(RegistrationDate) AS RegistrationMonth,COUNT(*) AS NewStudentRegistrations
FROM dbo.Students_CLEAN
GROUP BY YEAR(RegistrationDate), MONTH(RegistrationDate)
ORDER BY RegistrationYear,RegistrationMonth;
/*2024: Every month has exactly the number of days in that month (28, 29, 30 or 31).
2025: Same pattern — exactly one registration per calendar day.
2026: January through May follow the same pattern. June has 18 registrations, and December has 1. July through November have no registrations.*/

--- 2. Next: Inspect the Marketing reporting period
SELECT YEAR(MonthYear) AS MarketingYear,MONTH(MonthYear) AS MarketingMonth,
    COUNT(*) AS MarketingRecords,SUM(Spend) AS TotalMarketingSpend,SUM(LeadsGenerated) AS TotalLeadsGenerated
FROM dbo.Marketing_CLEAN
GROUP BY YEAR(MonthYear), MONTH(MonthYear)
ORDER BY MarketingYear,MarketingMonth;

/*
Analyst's conclusion:
We should not yet treat the monthly registration counts as verified marketing conversions or use them to make a reliable CAC claim. BECAUSE THE REGISTRATION DATES SPAN CROSS 
2024 TO 2026, WHERE AS THE MARKETING PERIOD SPAN ONLY FOR 2025. SO, WE CAN NOT MATCH SAME PERIOD AND CALCULATE THE CAC

Registration Cost Proxy = 12,013,422(marketing spend in 2025) / 365(students enrolled in same period)

Overall marketing spend per recorded student registration = 32,913.48(For January–December 2025)
*/



---------- Task 2 — Marketing Channel ROI
/*ROI stands for Return on Investment.
It measures the return generated relative to the investment made.
ROI = Revenue - Investment / Investment * 100

Our marketing table has channel-wise spend, but no channel-wise acquired students or revenue attribution.
We can, however, examine overall monthly marketing spend against recorded payment amounts. This is a comparison, not verified marketing ROI
AND WE HAVE MARKETING PERIOD FOR ONLY 2025 SO WE CAN CALCULATE FOR 2025 RECORDED PAYMENTS
*/

-- Step 1 — Compare monthly marketing spend and recorded payments for 2025
WITH MONTHLY_MARKETING AS
(
SELECT YEAR(MONTHYEAR) AS REPORTYEAR,
MONTH (MONTHYEAR) AS ReportMonth,
SUM(SPEND) AS MarketingSpend
FROM MARKETING_CLEAN 
GROUP BY YEAR(MONTHYEAR),MONTH (MONTHYEAR) 
),
MONTHLY_PAYMENTS AS
(
SELECT YEAR(PAYMENTDATE) AS REPORTYEAR,
MONTH (PAYMENTDATE) AS ReportMonth,
SUM(AMOUNTPAID) AS RecordedPayments
FROM PAYMENTS_CLEAN
WHERE PaymentDate >= '2025-01-01' AND PaymentDate < '2026-01-01'
GROUP BY YEAR(PAYMENTDATE), MONTH (PAYMENTDATE)
)
SELECT M.REPORTYEAR,M.REPORTMONTH,M.MarketingSpend,
COALESCE(P.RecordedPayments,0) AS RecordedPayments,
CAST((COALESCE(P.RecordedPayments, 0) - M.MarketingSpend) * 100.0 / NULLIF(M.MarketingSpend, 0) AS DECIMAL(10,2)) AS RecordedPaymentToSpendComparisonPct
FROM MONTHLY_MARKETING AS M
LEFT JOIN MONTHLY_PAYMENTS AS P ON M.ReportYear = P.ReportYear AND M.ReportMonth = P.ReportMonth
WHERE M.ReportYear = 2025
ORDER BY M.ReportMonth;
/*August: Highest positive comparison at 105.34%. Recorded payments were more than twice the marketing spend.
February: Lowest comparison at -24.46%. Recorded payments were below marketing spend.
July: Recorded payments exceeded marketing spend by 54.44%.
March and October: Both show positive comparisons.
January and November: Recorded payments were close to marketing expenditure.*/


------------ Task 3 — 12-Month Enrollment Heatmap (Month × City)
/*Now we'll identify:
- Which cities generate the highest enrollments?
- Which months have the strongest enrollment activity?
- Which city-month combinations have unusually high or low enrollment volume?*/

-- First, let's confirm the available enrollment date range.
SELECT
    MIN(e.EnrollmentDate) AS FirstEnrollmentDate,
    MAX(e.EnrollmentDate) AS LastEnrollmentDate,
    COUNT(*) AS TotalEnrollments,
    COUNT(DISTINCT s.StudentID) AS UniqueEnrolledStudents,
    COUNT(DISTINCT s.City) AS Cities
FROM dbo.Enrollments_CLEAN E
INNER JOIN dbo.Students_CLEAN S ON E.StudentID = S.StudentID;

---Let's inspect the complete monthly enrollment distribution first, rather than guessing another 12-month period.

--- Find enrollment counts by month
SELECT YEAR(EnrollmentDate) AS EnrollmentYear,
    MONTH(EnrollmentDate) AS EnrollmentMonth,
    DATENAME(MONTH, EnrollmentDate) AS MonthName,
    COUNT(*) AS TotalEnrollments
FROM dbo.Enrollments_CLEAN
GROUP BY YEAR(EnrollmentDate), MONTH(EnrollmentDate), DATENAME(MONTH, EnrollmentDate)
ORDER BY EnrollmentYear, EnrollmentMonth;

---- We'll now use the complete calendar year 2025. for heatmap
SELECT
    S.City,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 1 THEN 1 ELSE 0 END) AS January,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 2 THEN 1 ELSE 0 END) AS February,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 3 THEN 1 ELSE 0 END) AS March,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 4 THEN 1 ELSE 0 END) AS April,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 5 THEN 1 ELSE 0 END) AS May,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 6 THEN 1 ELSE 0 END) AS June,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 7 THEN 1 ELSE 0 END) AS July,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 8 THEN 1 ELSE 0 END) AS August,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 9 THEN 1 ELSE 0 END) AS September,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 10 THEN 1 ELSE 0 END) AS October,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 11 THEN 1 ELSE 0 END) AS November,
    SUM(CASE WHEN MONTH(E.EnrollmentDate) = 12 THEN 1 ELSE 0 END) AS December,
    COUNT(E.EnrollmentID) AS TotalEnrollments
FROM dbo.Enrollments_CLEAN E
INNER JOIN dbo.Students_CLEAN S ON E.StudentID = S.StudentID
WHERE E.EnrollmentDate >= '2025-01-01' AND E.EnrollmentDate < '2026-01-01'
GROUP BY S.City
ORDER BY TotalEnrollments DESC;

/*
Overall business insights
1. Hyderabad leads: 141 enrollments, making it the highest-performing city.
2. Ahmedabad and Goa are strong markets: Both generated more than 130 enrollments.
3. July is the peak month: 124 enrollments across all cities.
4. December has geographical variation: Bangalore and Chennai both recorded strong December activity.
Performance is relatively distributed: No single city dominates the entire enrollment volume.

This analysis helps management identify high-performing markets, understand monthly enrollment trends and prioritize regional marketing and operational planning.
*/



--------- Task 4 — Top and Worst Performing Courses by Revenue.
--- First, let's calculate the course-wise recorded payment totals for 2025.
SELECT C.CourseName, COUNT(DISTINCT E.EnrollmentID) AS TotalEnrollments, SUM(P.AmountPaid) AS TotalRecordedPayments
FROM dbo.Enrollments_CLEAN E
INNER JOIN dbo.Courses_CLEAN C ON E.CourseID = C.CourseID
INNER JOIN dbo.Payments_CLEAN P ON E.EnrollmentID = P.EnrollmentID
WHERE P.PaymentDate >= '2025-01-01' AND P.PaymentDate < '2026-01-01'
GROUP BY C.CourseName
ORDER BY TotalRecordedPayments DESC;
/*Key business findings
Highest-performing course: Cloud Foundations
- Recorded payments: 1,525,219
- Enrollments: 44
- Highest recorded payment total among the ten courses.
Second: SQL Mastery
- Recorded payments: 1,494,041
- Enrollments: 39
- Strong payment performance despite fewer enrollments than Cloud Foundations.
Lowest-performing course: Excel Power User
- Recorded payments: 932,091
- Enrollments: 29
- Lowest recorded payment total.

Important comparison:
Business Analytics and Data Analytics have almost identical recorded payment totals, but they have different enrollment counts.
This tells us that payment totals alone do not explain course performance. Enrollment volume and average recorded payment per enrollment should also be considered.

*/

------ Validate average recorded payment
SELECT C.CourseName,
    COUNT(DISTINCT E.EnrollmentID) AS TotalEnrollments,
    SUM(P.AmountPaid) AS TotalRecordedPayments,
    CAST(SUM(P.AmountPaid) * 1.0 / NULLIF(COUNT(DISTINCT E.EnrollmentID), 0) AS DECIMAL(10,2) ) AS AvgRecordedPaymentPerEnrollment
FROM dbo.Enrollments_CLEAN E
INNER JOIN dbo.Courses_CLEAN C ON E.CourseID = C.CourseID
INNER JOIN dbo.Payments_CLEAN P ON E.EnrollmentID = P.EnrollmentID
WHERE P.PaymentDate >= '2025-01-01' AND P.PaymentDate < '2026-01-01'
GROUP BY C.CourseName
ORDER BY AvgRecordedPaymentPerEnrollment DESC;

/*
Finding 1 — Cloud Foundations leads in total payments.
It has the highest recorded payment amount and the highest enrollment count (44)

Finding 2 — Machine Learning leads in average payment.
Machine Learning has the highest average recorded payment per enrollment, 43,333.56, despite having only 32 enrollments.

Finding 3 — Excel Power User needs investigation.
It has the lowest total recorded payments and the lowest average recorded payment per enrollment.
Management could investigate course pricing, discount patterns, enrollment demand and payment completion.
*/


------- Task 5 — Trainer Impact on Student Satisfaction
/*Management wants to understand:
- Which trainers are associated with higher satisfaction scores?
- Which courses are assigned to those trainers?
- Do courses with highly rated trainers show stronger trainer satisfaction scores?
- Which courses have trainers who may need performance improvement?*/


--- Trainer satisfaction mapped to courses
SELECT DISTINCT
    C.CourseID,
    C.CourseName,
    T.TrainerID,
    T.TrainerName,
    T.Expertise,
    T.SatisfactionScore
FROM dbo.TrainerCourseMapping_CLEAN M
INNER JOIN dbo.Trainers_CLEAN T
    ON M.TrainerID = T.TrainerID
INNER JOIN dbo.Courses_CLEAN C
    ON M.CourseID = C.CourseID
ORDER BY
    C.CourseName,
    T.SatisfactionScore DESC;

--- Calculate course-wise trainer satisfaction
-- A course can have multiple trainers. We can use their satisfaction scores to create a course-level trainer satisfaction indicator.
WITH TrainerCourse AS
(SELECT DISTINCT M.CourseID, M.TrainerID, T.SatisfactionScore
FROM dbo.TrainerCourseMapping_CLEAN M
INNER JOIN dbo.Trainers_CLEAN T ON M.TrainerID = T.TrainerID
)
SELECT C.CourseID,C.CourseName,COUNT(TC.TrainerID) AS TotalAssignedTrainers,
    CAST(AVG(TC.SatisfactionScore) AS DECIMAL(4,2)) AS AvgTrainerSatisfaction,
    MAX(TC.SatisfactionScore) AS HighestTrainerSatisfaction,
    MIN(TC.SatisfactionScore) AS LowestTrainerSatisfaction
FROM dbo.Courses_CLEAN C
LEFT JOIN TrainerCourse TC ON C.CourseID = TC.CourseID
GROUP BY C.CourseID, C.CourseName
ORDER BY AvgTrainerSatisfaction DESC;

/*Finding 1 — SQL Mastery has the highest average trainer satisfaction.
Its average is 4.23 across three assigned trainers. This is the highest course-level trainer satisfaction indicator.

Finding 2 — Data Analytics has the lowest average among courses with assigned trainers.
Its average is 3.62 across two trainers. Management could review the trainers' feedback and teaching performance associated with this course.

Finding 4 — Python Full Stack has no trainer mapping.

Management recommendations
1. Review the trainer performance and feedback associated with Data Analytics.
2. Investigate the score variation among Machine Learning trainers.
3. Identify teaching practices that may contribute to stronger trainer satisfaction in SQL Mastery.
4. Verify the missing trainer assignment for Python Full Stack.
*/



-------------- Task 6 — Month-over-Month (MoM) Business Growth: Month-over-Month growth measures how a business metric changes compared with the previous month.
/*
MoM Growth = CurrentMonth-PreviousMonth / PreviousMonth * 100

we'll use monthly recorded payment amounts as the financial performance indicator.
Remember:
- We call this recorded payment growth, not verified revenue growth.
- We'll exclude future-dated payments.
*/



----- Step 1 — Calculate monthly recorded payment growth
WITH MonthlyPayments AS
( 
SELECT YEAR(PaymentDate) AS PaymentYear,
MONTH(PaymentDate) AS PaymentMonth,
SUM(AmountPaid) AS TotalRecordedPayments
FROM dbo.Payments_CLEAN
WHERE PaymentDate <= CAST(GETDATE() AS DATE)
GROUP BY YEAR(PaymentDate),MONTH(PaymentDate)
),
PaymentGrowth AS
(SELECT PaymentYear,PaymentMonth,
TotalRecordedPayments,
LAG(TotalRecordedPayments) OVER (ORDER BY PaymentYear, PaymentMonth) AS PreviousMonthPaymentsFROM MonthlyPayments
)
SELECT PaymentYear,
    PaymentMonth,
    TotalRecordedPayments,
    PreviousMonthPayments,
    TotalRecordedPayments - PreviousMonthPayments AS PaymentChange,
    CAST((TotalRecordedPayments - PreviousMonthPayments) * 100.0/ NULLIF(PreviousMonthPayments, 0)AS DECIMAL(10,2)) AS MoMGrowthPercentage
FROM PaymentGrowth
ORDER BY PaymentYear, PaymentMonth;

/*
Finding 1 — Strong growth in March 2025
Recorded payments increased by 35.66%, the strongest monthly growth in the dataset.
Management could investigate the marketing activities, enrollment campaigns and payment patterns during this period.

Finding 2 — July 2026 experienced a significant decline
Recorded payments decreased by 19.11% compared with June 2026.
This is a complete-month comparison and deserves further investigation.

Finding 3 — Business performance fluctuates\
There are alternating positive and negative growth rates. The business does not demonstrate consistent month-over-month growth.
*/
