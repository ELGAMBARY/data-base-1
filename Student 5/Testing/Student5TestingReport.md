# Student 5 testing status — Team 147

**Student Name: Amir Tarek**

**Student ID: 61-5649**

**Team: 147 — Student: 5**

**Course: CSEN501 - Database 1**

Updated 19 November 2026 after the authorized My_Earnings correction.

The current full assessment is in [Student5_Testing_Report.md](../Student5_Testing_Report.md). My_Earnings now returns exactly three columns: completed_deliveries, total_delivery_fees and total_earnings. Its inputs, Delivered/date filters and 80% fee calculation are preserved. All 17 implementation files and every Student 5 SQL testing file contain the requested student header.

Student5IntegrationTests.sql is synchronized with the canonical Student5_Complete_Tests.sql: 262 prepared assertions. Student5PublicTests.sql contains 41 metadata/public-guide/helper-control cases. Both compile the 17 current source snapshots in a newly created disposable database and check the original 25-table schema. All embedded My_Earnings copies and expected contracts use THREE columns. The original university #Rows helper finding remains documented in the main report; no official source was modified.

**SQL Server compilation, integration tests, official grader and concurrency tests: NOT EXECUTED.** Static checks and file synchronization do not establish executed SQL results. Student 4 and other students' original code remain unchanged.
