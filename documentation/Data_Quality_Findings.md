# LearnPro EdTech — Data Quality Findings

This document summarizes material data-quality observations established during the SQL analysis. These are findings from the supplied project data, not assumptions about the source system.

## Payments

| Check | Finding | Interpretation / action |
|---|---|---|
| Payment record count | 1,200 records were profiled | Use this as the reported profiling population. |
| Payment date before enrollment date | 180 records | Investigate date sequencing and source-system rules; preserve source values until resolved. |
| Payment date after enrollment date | 1,020 records | These records passed the reported date-order comparison. |
| Same-day payment and enrollment | None identified in the reported check | Confirm whether same-day payments are expected in the business process. |
| Payment date range | 2025-01-01 to 2028-04-14 | Future-dated records should not be treated as historical actuals without validation. |
| Payment status counts | Paid: 400; Partially Paid: 427; Unpaid: 373 | Status and AmountPaid did not consistently align in the profiling results. |
| Amounts on Unpaid records | Positive AmountPaid values were observed | Reconcile status labels against transaction-level payment records. |

## Marketing attribution

- Marketing contains channel, spend and leads generated.
- Students and Enrollments do not contain a reliable channel or campaign attribution key.
- Channel-level CPL can be calculated from the Marketing table.
- Actual channel-level CAC, enrollment conversion and ROI cannot be reliably established from the available relationships.

## Trainer-course mapping

- 10 trainers were present.
- 9 trainers had course assignments, representing 90% assignment coverage.
- 30 mapping records represented 24 distinct trainer-course combinations in the reported analysis.
- Python Full Stack had no mapped trainer in the analyzed mapping data.
- Trainer satisfaction scores are trainer-level measures, not direct course-level student feedback.

## Reporting cautions

1. Recorded AmountPaid totals are not automatically recognized revenue or independently verified cash collections.
2. The source data did not establish a currency designation; amounts should be shown without an assumed currency symbol.
3. December 2026 is a partial month in the payment trend and should not be compared directly with complete months.
4. Course payment comparisons use payment records dated in 2025; they do not necessarily represent all enrollments created in 2025.
5. Course-level trainer averages are derived from mapped trainer scores and do not establish causal trainer impact on student satisfaction.

## Recommended controls

- Reconcile payment statuses, amounts, dates and enrollment references.
- Flag future-dated payment records in historical reporting.
- Add campaign/channel attribution fields to the enrollment funnel.
- Validate trainer-course mapping completeness and duplicates.
- Capture direct course-level student feedback.
- Maintain a documented exception log and data-quality remediation process.
