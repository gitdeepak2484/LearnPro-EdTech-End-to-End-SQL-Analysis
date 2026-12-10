

\# LearnPro EdTech — End-to-End SQL Data Analysis



\## Project Overview



This project demonstrates an end-to-end SQL data analysis workflow for LearnPro EdTech using Microsoft SQL Server.



The analysis focuses on understanding business performance across student registrations, course enrollments, payments, marketing activities, and trainer allocation.



The objective is to transform structured business data into meaningful insights that can support management decision-making.



\## Business Problem



LearnPro EdTech needs a consolidated understanding of its business performance.



Key business questions include:



\- How is recorded payment activity trending over time?

\- Which marketing channels generate leads at the lowest cost?

\- Which courses perform best based on enrollment and recorded payment amounts?

\- Which cities demonstrate higher enrollment demand?

\- How are trainers allocated across courses, and what do their satisfaction scores indicate?

\- What data quality limitations should management address?



\## Project Objectives



1\. Perform data profiling and quality validation.

2\. Create raw staging and cleaned database tables.

3\. Analyze relationships across business entities.

4\. Apply SQL querying, joins, aggregations, and filtering.

5\. Use subqueries, CTEs, and window functions.

6\. Create and work with views, indexes, stored procedures, functions, and triggers.

7\. Perform business-focused analysis.

8\. Develop management insights and recommendations.



\## Tools \& Technologies



\- Microsoft SQL Server

\- SQL Server Management Studio (SSMS)

\- SQL



\## Dataset Overview



The project uses seven business datasets:



| Dataset | Description |

|---|---|

| Students | Student registration and demographic information |

| Courses | Course details, categories, and fees |

| Enrollments | Student course enrollment records |

| Payments | Payment amounts, dates, and statuses |

| Trainers | Trainer details and satisfaction scores |

| Trainer Course Mapping | Trainer-to-course assignments |

| Marketing | Marketing channels, spend, and leads |



\*\*Data availability:\*\* Original source datasets are not included in this public repository. The SQL scripts and reports are provided to demonstrate the analysis workflow and findings.



\## SQL Work Performed



\### 1. Database Development

\- Database and table creation

\- Raw staging tables

\- Primary and foreign key relationships



\### 2. Data Profiling \& Quality Validation

\- Duplicate checks

\- NULL analysis

\- Data type and format validation

\- Date validation

\- Referential integrity checks

\- Data consistency checks



\### 3. SQL Analysis

\- SELECT, WHERE, ORDER BY

\- GROUP BY and HAVING

\- Aggregate functions

\- INNER JOIN, LEFT JOIN and other joins

\- Subqueries and CTEs

\- CASE expressions

\- Window functions

\- Ranking and trend analysis



\### 4. Advanced SQL Development

\- Views

\- Indexes

\- Stored procedures

\- User-defined functions

\- Exception handling

\- Triggers



\### 5. Business Analysis

\- Marketing Cost Per Lead (CPL)

\- Course performance

\- City-wise enrollment demand

\- Trainer satisfaction indicators

\- Month-over-month recorded payment trends



\## Key Business Findings



\### Revenue and Payment Trends

\- Recorded payment amounts for 2025 totalled 13,141,779.

\- March 2025 recorded the highest month-over-month growth at 35.66%.

\- December 2026 is a partial month and should not be interpreted as a confirmed decline.



\### Marketing Effectiveness

\- Google Ads recorded the lowest CPL at 194.53.

\- Meta Ads followed at 195.18.

\- Influencer marketing generated the highest lead volume at 11,513.

\- Overall CPL was 211.25.



\### Course Performance

\- Cloud Foundations recorded the highest payment amount at 1,525,219 in the reported 2025 payment-date analysis.

\- SQL Mastery ranked second.

\- Machine Learning recorded the highest average payment per enrollment.

\- Excel Power User had the lowest recorded payment amount.



\### City-wise Demand

\- Hyderabad recorded the highest enrollment count at 141 during 2025.

\- Ahmedabad and Goa ranked second and third.

\- July recorded the highest monthly enrollment count at 124.



\### Trainer Analysis

\- Trainer\_9 recorded the highest trainer satisfaction score at 4.48.

\- Nine out of ten trainers had course assignments.

\- Python Full Stack had no mapped trainer in the analyzed mapping data.



\## Important Analytical Limitations



\- Marketing channel attribution to individual student enrollments is unavailable. Actual channel-wise CAC and ROI cannot be verified.

\- Recorded payment amounts should not automatically be interpreted as recognized revenue or verified cash collections.

\- Trainer satisfaction scores are trainer-level measures, not direct course-level student feedback.

\- Course profitability cannot be established without delivery costs and other relevant expenses.

\- Original datasets are excluded from the public repository.



\## Management Recommendations



1\. Introduce reliable marketing attribution to measure channel-level CAC and ROI.

2\. Reconcile payment dates, amounts, and payment statuses.

3\. Monitor course demand and investigate weaker course performance.

4\. Use city-level demand patterns to guide regional campaigns.

5\. Review trainer allocation and introduce course-level student feedback.

6\. Strengthen automated data quality checks and reporting governance.



\## Repository Structure



```text

LearnPro-EdTech-SQL-Analysis/

│

├── .gitignore

├── README.md

├── data/

├── sql/

│   └── LearnPro\_EdTech\_END\_TO\_END\_Analysis.sql

├── reports/

│   ├── LearnPro\_EdTech\_Final\_Business\_Insights\_Report.pdf

│   └── LearnPro\_EdTech\_Final\_Business\_Insights\_Report.docx

├── documentation/

└── screenshots/

```

## Screenshots

### Database Structure
![Database Structure](screenshots/01_Database_Structure.png)

### Data Quality
![Student Data Quality](screenshots/02_Student_Data_Quality.png)

### Marketing CPL Analysis
![Marketing CPL](screenshots/03_Marketing_CPL_Analysis.png)

### Course Performance
![Course Performance](screenshots/04_Course_Performance.png)

### City-wise Enrollment
![City-wise Enrollment](screenshots/05_City_Wise_Enrollment.png)

### Trainer Analysis
![Trainer Analysis](screenshots/06_Trainer_Analysis.png)

### Monthly Payment Trends
![Monthly Payment Trends](screenshots/07_Monthly_Payment_Trends.png)


\## Final Deliverable

The final business insights report is available in the `reports` folder in both PDF and editable Word formats.



\## Project Skills Demonstrated


SQL Development | Data Profiling | Data Quality Validation | Data Cleaning | Relational Data Analysis | Business Intelligence | Analytical Thinking | Management Reporting



