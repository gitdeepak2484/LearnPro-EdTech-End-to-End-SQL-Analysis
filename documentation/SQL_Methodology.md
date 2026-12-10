# LearnPro EdTech — SQL Methodology

## 1. Database and staging
Create the project database and raw staging tables. Import the supplied source files into raw tables so that source records remain available for comparison.

## 2. Data profiling and validation
Profile row counts, null values, duplicates, data types, value distributions, date ranges, key uniqueness and referential relationships. Investigate exceptions before deciding whether records should be corrected, excluded or retained.

## 3. Cleaned data layer
Create structured cleaned tables and apply documented transformations and validation rules. Preserve traceability to the raw data and avoid silently changing questionable source values.

## 4. Relational analysis
Use joins to connect students, courses, enrollments, payments, trainers and trainer-course mappings. Check join cardinality and unmatched records to avoid duplicated or missing measures.

## 5. Analytical SQL
Use GROUP BY and aggregate functions for summaries; CASE expressions for conditional classification; subqueries and CTEs for staged logic; and window functions for ranking and month-over-month comparisons.

## 6. Database objects
Use views to encapsulate reusable queries, indexes to support access patterns, stored procedures for repeatable operations, user-defined functions for reusable logic, and triggers where database-side event handling is required.

## 7. Business analysis
The final analytical tasks cover:
- Cost per Lead by marketing channel
- Marketing CAC and ROI limitations
- Monthly enrollment heatmap by city
- Course performance by recorded payment measures
- Trainer allocation and satisfaction indicators
- Month-over-month recorded payment trends

## 8. Metric definitions and constraints
- **CPL:** Total marketing spend divided by total leads generated.
- **CAC:** Acquisition cost divided by acquired customers. Channel-level CAC requires reliable attribution between marketing and enrolled students.
- **Marketing ROI:** Requires attributable returns/value and an agreed cost basis. A comparison of total recorded payments with total marketing spend is not ROI.
- **Recorded payment amount:** Sum of AmountPaid in the selected payment records; not automatically recognized revenue or verified cash collection.

## Execution note
The SQL script contains environment-specific database and import references. Review database existence, file paths, permissions and batch boundaries before executing it in another SQL Server environment.
