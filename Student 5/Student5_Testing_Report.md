# Student 5 testing report — Team 147

**Student Name: Amir Tarek**

**Student ID: 61-5649**

**Team: 147 — Student: 5**

**Course: CSEN501 - Database 1**

Updated after authorized correction: **19 November 2026**. Scope: the 17 current Student 5 implementations and the explicitly supplied Student 4 schema, official testing guide and public-test ZIP.

## Finding and execution status

**The confirmed My_Earnings output-interface mismatch has been corrected.** It now returns exactly completed_deliveries, total_delivery_fees and total_earnings, in that order. All 17 implementations have been reviewed against the supplied schema and official public expectations. No other definite Student 5 implementation defect was identified in this review; this is a static result, not an executed SQL test result.

**SQL Server compilation, createAllTables execution, integration tests, SSDT build, official grader and concurrency testing: NOT EXECUTED.** No independent SQL Server runtime/connection is exposed in the permitted coding workspace. The Windows host/local SQL Server was not probed or connected to, in accordance with the restrictions. No GUI, Visual Studio or desktop automation was used.

The user authorized corrections, attribution and GitHub publication. Every one of the 17 implementation files now starts with the exact Amir Tarek / 61-5649 student header. The same header is included in every Student 5 SQL testing file. My_Earnings is the only implementation whose SQL behavior changed during this update; its extra rider_id projection was removed. The other 16 implementations changed only by adding the requested comment header. Student 4 and all supplied original guide/archive files remain unchanged. Database creation/testing occurs only if the prepared scripts are later executed.

## Sources examined

- Complete Student 4 SQL file, including createAllTables, its 25 table definitions/constraints and the remaining objects. Only the schema-bootstrap procedure is copied into the new test scripts; unrelated Student 4 implementations and destructive reset/drop routines are not imported.
- All 44 pages of the official Public Tests Guide were extracted and read; page 41 was also rendered and visually checked for the My_Earnings table. Relevant Student 5 pages: 6–8, 21, 27–28, 36–42 and 44; setup/error-code guidance: 3–5.
- All 17 current Student 5 definitions, including their parameter order, table/column references, joins, aggregates, error codes and transaction paths.
- All three original archive entries: grader.py, public_tests.sql and seed_data.sql. The supplied ZIP matches the previously supplied grader/seed/public files byte for byte. Original archive/files remain unchanged.

Source paths:

- Student 4: C:\Users\97150\OneDrive\سطح المكتب\student 4 team 147.sql
- Guide: C:\Users\97150\OneDrive\سطح المكتب\asem5\Data Base 1\Data Project - Google Drive_files\CSEN501 - Milestone 2 - Public Tests Guide (Lab manual).pdf
- ZIP: C:\Users\97150\OneDrive\سطح المكتب\asem5\Data Base 1\Data Project - Google Drive_files\CSEN501 - Milestone 2 - Public test script (Lab manual).zip

| Source | SHA-256 |
| --- | --- |
| Student 4 SQL | 89b9a7fb5a7179f7f656fca148f6593ae323194757d9a699f4bb837bf3560cbf |
| Official guide PDF | 80067f6ca0e5127c6b27f0534a25abbb850d07cc39b566c134922109b7945ad5 |
| Official ZIP | 4987f7b5ab0596b5f7b9bbacb3a0f29f32656b3f6e7f76f653f818e702effda2 |
| grader.py archive entry | b357d878f098812019806d89a6caff1683eb1b6fbe5bbfdb794323f86364684e |
| public_tests.sql archive entry | c137f99237b8283634ff4f287aa7f23e521d0606836e12286f2143faf2ec2969 |
| seed_data.sql archive entry | 038083531054165ee40a9a5baefc5a47dabb2155abe4ef9b07f9222d473595c4 |

## Per-requirement assessment

“Compatible by inspection” means the inspected source is consistent with the public case, not that it passed. Every compilation and runtime result below is NOT EXECUTED. Public result comparisons in the prepared runner use the documented adapter described later.

| Requirement | SQL object | Static review | Compilation | Public compatibility | Execution result | Problem / explanation | Recommended correction |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 4.2(c) | BusinessRatingsSummary | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Business starts the LEFT JOIN chain; actual feedback IDs are counted; decimal AVG and all statuses retained. | None identified by static review. |
| 4.2(f) | RiderPerformanceSummary | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Every Rider retained through its Users FK; only Delivered deliveries count or contribute ratings; assigned Zone used. | None identified by static review. |
| 4.2(h) | ZoneDeliveryPerformance | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Zone starts the query; Orders.zone_id determines grouping; conditional COUNT/AVG retain empty zones and ignore NULL time. | None identified by static review. |
| 4.4(m) | TopRiders | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Delivered completion-date filter, inclusive dates, deterministic count/rider-ID ranking and TOP (5); zero/invalid ranges excluded. | None identified by static review. |
| 4.5(g) | BusinessFeedbackOverview | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Grouped Business LEFT JOINs return NULL/zero for an existing empty business and no row for NULL/unknown ID. | None identified by static review. |
| 4.6(l) | Submit_Feedback | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Input validation precedes Delivered/duplicate checks; INSERT leaves identity/date to defaults; duplicate-key catch returns -2, fallback -1. | None identified in current source; run whitespace/default/atomic-insert cases. |
| 4.6(m) | Rate_Rider | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Delivered only; single conditional UPDATE of an unrated Delivery; duplicate -2, wrong status -4, invalid -1, missing Delivery -9. | None identified in current source; run no-overwrite and rejection snapshot cases. |
| 4.6(q) | Recommended_Products | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Counts ordered product occurrences by category across actual Orders; unseen available products of Active businesses in active-address zone; TOP (10). | None identified; confirm occurrence-versus-quantity and top-ten boundary cases at runtime. |
| 4.7(a) | Set_Rider_Availability | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Only Rider.is_available changes; repeated state is success; NULL -1; existing non-rider Users ID -3. | None identified; verify unrelated riders/deliveries/orders remain unchanged. |
| 4.7(b) | My_Active_Deliveries | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Assigned/Picked Up only; customer address follows Orders->Cart->Address even after address deactivation; zone follows Orders. | None identified by static review. |
| 4.7(c) | Mark_Picked_Up | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Assigned->Picked Up atomically updates SubOrder, pickup time and parent status; entry transaction count/savepoint ownership preserved. | No additional confirmed defect in current source; run rollback and nested-transaction cases. |
| 4.7(d) | Mark_Delivered | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Picked Up->Delivered; uses one completion timestamp and DATEDIFF(MINUTE); validates pickup timestamp; recomputes parent status atomically. | No additional confirmed defect in current source; run failure injection, partial/final completion and transaction cases. |
| 4.7(e) | My_Earnings | Confirmed mismatch corrected; statically rechecked | NOT EXECUTED | Three-column contract now matches by inspection | NOT EXECUTED | Removed only rider_id from the output; kept rider filtering/grouping, inclusive completion-date range, Delivered status, decimal sums and 80% calculation. | No further confirmed correction identified; execute contract and functional tests. |
| 4.7(f) | My_Rating_Summary | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Existing Rider retained; averages/counts non-NULL ratings and sums five CASE star counts without an unrequested SubOrder status filter. | None identified by static review. |
| 4.7(g) | My_Delivery_History | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Delivered/Cancelled rows only, inclusive assigned_at DATE filter, exact stored timestamps and tracking_time, no extra filters. | None identified by static review. |
| 4.8(b) | Reconcile_Order_Totals | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Aggregates SubOrders once, includes cancelled amounts, subtracts stored discount once, retains missing Payment as NULL; widened arithmetic preserves cents. | None identified in current source; confirm cents, missing payments, duplicate avoidance and wide totals at runtime. |
| 4.8(d) | Platform_Health_Snapshot | No definite defect identified | NOT EXECUTED | Compatible by inspection; unverified | NOT EXECUTED | Independent scalar aggregates prevent join multiplication; Active available riders only; today uses SQL Server GETDATE; output always one row. | None identified; fixed public zero-today values require a day outside seed event dates. |

## Corrected issue: My_Earnings

The extra rider_id output was removed after explicit user authorization. Guide page 41 and PU-4.7.e now agree with the current function's exact output order:

1. completed_deliveries
2. total_delivery_fees
3. total_earnings

The function still takes @rider_id INT, @from_date DATE and @to_date DATE in that order. It retains the rider filter and GROUP BY r.rider_id, Delivered-only status, inclusive delivered_at date range, zero summary for an existing rider with no qualifying deliveries, and empty-table handling for NULL/invalid input ranges. Both monetary outputs remain DECIMAL(10,2); earnings are 80% of the qualifying delivery fees. TRY_CAST/HAVING continues to guard an aggregate outside that return range.

For rider 12 in September 2026 the official expected row remains (2,40.00,32.00). That is expected data from the guide, not a result obtained by running the function here.

All current copies are synchronized: the original My_Earnings.sql, Team_147_Student5_Test.sql, Student5_Complete_Tests.sql, Testing/Student5IntegrationTests.sql and Testing/Student5PublicTests.sql now contain the corrected definition. All contract/public expectations require three columns; My_EarningsTests.sql comments also show three-column expected rows and use the schema's valid Blacklisted account status. No official grader/seed/public source was edited.

## Attribution and scope of changes

All 17 original implementation files begin with exactly:

```sql
-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
```

The same header is present on all 36 SQL files under Student 5, including individual and combined test files. The headers are comments outside SQL statements; no name/ID column, parameter or output value was added. Student 4's createAllTables batch is copied unchanged and attributed separately in the combined script. No other student's name or ID was removed or replaced.

This update changes My_Earnings' output projection only. The working branch also contained earlier authorized corrections that were not yet committed: transaction/savepoint handling in Mark_Picked_Up and Mark_Delivered, protected My_Earnings money conversion, and Unicode whitespace validation in Submit_Feedback. They are retained in the current snapshots and included in the Student 5 commit; their runtime verification remains pending.

## Public testing infrastructure finding

In the supplied public_tests.sql, #Rows constructs @missing and @extra using FOR JSON PATH, INCLUDE_NULL_VALUES. It then treats either non-NULL string as a mismatch. An empty difference is expected to serialize as [] rather than NULL; consequently the original predicate can report a false failure even for identical or empty results. This is an identified comparator-code issue with a SQL-runtime reproducer prepared, **not an observed grader failure here**. Check the university-provided helper with the teaching team if this occurs.

The new runner copies the 21 Student 5 public unit cases with their ORIGINAL inputs, output column lists, expected values and procedure return codes. Only helper plumbing changes: names are scoped to audit_public, Begin reloads the same official seed, End is handled by the outer runner, Fail raises an assertion error, DbState uses deterministic full-row snapshots, and Rows compares row counts plus EXISTS(EXCEPT) in both directions. Three explicit HARNESS_CONTROL cases exercise equal/empty sets, a known genuine mismatch, and the empty-JSON predicate diagnostic. No official file is rewritten. This local adapter's results must be described as guide-based checks, **not the official grader score**.

## Schema and relationship review

The supplied createAllTables contains exactly 25 CREATE TABLE statements: Zone, Users, User_Phone, Admin, Partner, Rider, Customer, Address, Card, Business, Business_Phone, Restaurant, Pharmacy, Blacklist, Product, Favorite_Business, Favorite_Product, Voucher, Cart, CartItem, Orders, SubOrder, Delivery, Payment, Feedback. Both new SQL files contain a runtime table-count assertion; the complete runner also compares the full table-name set and checks enabled/trusted foreign-key and CHECK constraints. **Creation of those 25 tables has not yet executed.**

All referenced base tables and inspected column names exist in that schema. Parameter types/order match the original supplied requirement signatures; output names/order now match the official guide for all 12 views/TVFs, including the corrected My_Earnings. No schema change or extra application table/column is proposed.

The important join/cardinality facts are consistent with the source: Rider.rider_id references Users.user_id; Delivery.suborder_id is unique; Feedback.suborder_id is unique; Payment.order_id and Orders.cart_id are unique; SubOrder is unique by (order_id,business_id). Accordingly per-delivery/per-feedback aggregates do not multiply records through those joins. ZoneDeliveryPerformance follows Zone->Orders->SubOrder->Delivery; it never groups by Rider.zone_id. My_Active_Deliveries reads the address stored on the order's Cart rather than the customer's current active-address flag.

| Object | Base-table dependencies |
| --- | --- |
| BusinessRatingsSummary | Business, Feedback, SubOrder |
| RiderPerformanceSummary | Delivery, Rider, SubOrder, Users, Zone |
| ZoneDeliveryPerformance | Delivery, Orders, SubOrder, Zone |
| TopRiders | Delivery, Rider, SubOrder, Users |
| BusinessFeedbackOverview | Business, Feedback, SubOrder |
| Submit_Feedback | Feedback, SubOrder |
| Rate_Rider | Delivery, SubOrder |
| Recommended_Products | Address, Business, Cart, CartItem, Customer, Orders, Product |
| Set_Rider_Availability | Rider, Users |
| My_Active_Deliveries | Address, Business, Cart, Customer, Delivery, Orders, SubOrder, Users, Zone |
| Mark_Picked_Up | Delivery, Orders, SubOrder |
| Mark_Delivered | Delivery, Orders, SubOrder |
| My_Earnings | Delivery, Rider, SubOrder |
| My_Rating_Summary | Delivery, Rider |
| My_Delivery_History | Business, Delivery, SubOrder |
| Reconcile_Order_Totals | Orders, Payment, SubOrder |
| Platform_Health_Snapshot | Business, Delivery, Feedback, Orders, Rider, SubOrder, Users |

The official seed contains valid-looking rows for all 25 tables. Offline checks of its supplied PK/UNIQUE/FK/CHECK relationships and integer-cent financial totals found no inconsistency in those inspected data. All eight Orders and Payments agree with SUM(SubOrder.total_price + delivery_fee) minus the stored discount, including cancelled SubOrders and original refunded-order amounts. **This is arithmetic/constraint inspection of script data, not loading the seed into SQL Server.** SQL Server remains the authority for actual constraint enforcement, collation, conversions and metadata.

### Output types: avoid false mismatch claims

The public expected-table scaffolding uses some wider strings and narrower numeric types than the expressions naturally infer. That alone is not a contract error: first_name VARCHAR(30) plus one space plus last_name VARCHAR(30) produces VARCHAR(61), although public expected tables allow VARCHAR(101). ROW_NUMBER returns BIGINT even though the public expected seed table uses INT. AVG of DECIMAL(p,2) returns DECIMAL(38,6); displaying 3.500000 instead of 3.50 does not change the value. Reconcile_Order_Totals deliberately returns expected_total as DECIMAL(38,2) so wide aggregates retain cents. The guide specifies column names/values; its #Cols checks names/order, not an exact width/precision contract. Metadata tests distinguish inferred types from the sample expected tables.

These type conclusions follow SQL Server expression rules; actual sys.columns metadata inspection is included in the prepared tests and remains unexecuted. See Microsoft [AVG](https://learn.microsoft.com/en-us/sql/t-sql/functions/avg-transact-sql?view=sql-server-ver17) and [ROW_NUMBER](https://learn.microsoft.com/en-us/sql/t-sql/functions/row-number-transact-sql?view=sql-server-ver17).

## Procedures and transactions

| Procedure | Reviewed RETURN codes |
| --- | --- |
| Submit_Feedback | 0 success; -1 invalid input/unexpected SQL error; -2 existing feedback/duplicate key; -4 not Delivered |
| Rate_Rider | 0 success; -1 invalid input/unexpected SQL error; -2 already rated; -4 not Delivered; -9 missing Delivery |
| Set_Rider_Availability | 0 success including an unchanged flag; -1 NULL/unknown ID/unexpected error; -3 existing user who is not a Rider |
| Mark_Picked_Up | 0 success; -1 NULL/missing Delivery/unexpected SQL error; -4 status other than Assigned |
| Mark_Delivered | 0 success; -1 NULL/missing Delivery/invalid pickup timestamp/unexpected SQL error; -4 status other than Picked Up |

All five use RETURN rather than SELECT/PRINT for the code, use NOCOUNT and catch SQL errors. The first three perform a single INSERT/UPDATE; the delivery-transition procedures use a transaction for their three table updates. Their status guards and update row-count checks are visible in source. Runtime error-code and unchanged-record assertions have not yet run.

Mark_Picked_Up and Mark_Delivered record entry @@TRANCOUNT, own a transaction only when no caller transaction exists, otherwise save a named savepoint. Ordinary rejection rolls back procedure work without committing/unwinding unrelated caller work. SQL errors under XACT_ABORT ON may make a caller transaction uncommittable; that caller must roll it back fully. The current code returns -1 and leaves that rollback to the transaction owner rather than attempting an invalid savepoint rollback. The tests explicitly enforce the caller policy and check that no partial changes can persist. This follows the transaction boundary in Microsoft's [SAVE TRANSACTION guidance](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/save-transaction-transact-sql?view=sql-server-ver17); runtime behavior still needs execution.

Parent Orders status is recalculated by the existing rule priority: all Cancelled -> Cancelled; all non-cancelled Delivered -> Delivered; any Picked Up/Delivered -> In Progress; otherwise Placed. Tests cover last completion, partial completion and cancelled/assigned/placed siblings. Mark_Delivered uses a single GETDATE value for delivered_at and tracking_time and DATEDIFF(MINUTE) from picked_up_at, not assigned_at.

Concurrency/locking under simultaneous sessions, deadlock paths, server permission failures, distributed transactions and private marking tests remain unverified. No new definite defect is asserted from those untested scenarios. A successful sequential run is not a concurrency proof.

## Deliverables and safe execution

| New file | Purpose | Effect when later executed |
| --- | --- | --- |
| Team_147_Student5_Test.sql | GO-separated schema bootstrap and all 17 current definitions, attributed to Amir Tarek 61-5649 | Creates LocalDeliveryMarketplace_Team_147_Student5_Test only when absent, creates the original 25 tables and Student 5 objects, then leaves that NEW empty test DB available. Refuses to reuse/drop an existing database. |
| Student5_Complete_Tests.sql | Self-contained schema, compilation, contract, behavior and public-guide tests | Creates a GUID-named CSEN501_S5_OfficialTest_* database, performs tests only there, then drops only the DB it created after checking its saved database ID. |
| Student5_Testing_Report.md | This report | Documentation only. |

Both SQL files snapshot the current attributed definitions, including the corrected My_Earnings, omitting the trailing smoke SELECT batches from BusinessRatingsSummary.sql and RiderPerformanceSummary.sql in the combined definition listing. The embedded definitions match the current source files, including the comment header. There are no cross-dependencies among the 17 objects beyond the supplied tables; tables are created first, then the 17 definitions.

1. Open a fresh SQL Server query session on your chosen SQL Server Express instance, using a login that can create a database. For the complete suite, it also needs to drop the database it created.
2. Execute **the entire Student5_Complete_Tests.sql file**. It is standalone; the combined bootstrap is not a prerequisite. Keep the result sets and Messages output. The script returns per-object compilation/summary results and detailed case outcomes, then raises a final error if failures exist. The corrected My_Earnings contract matches the official three-column shape by inspection; no SQL Server outcome is claimed before execution.
3. Optionally execute the **whole** Team_147_Student5_Test.sql in a separate fresh query session to inspect the combined schema/objects. GO must be supported. It deliberately refuses to overwrite its fixed test database on rerun and resets NOEXEC OFF in its final batch. Do not execute selected fragments against another database.
4. The complete suite checks its ownership/context before fixtures/deletes and does not use SINGLE_USER WITH ROLLBACK IMMEDIATE. If a crash/disconnect interrupts cleanup, its newly named test DB may remain; read the output/database name before any later manual cleanup.
5. Do not run either generated testing file as the final full-team submission. Changes made to the original implementations later require regenerating/reviewing these captured definitions before another test run.

The original grader defaults to dropping the named database, then clearing/reseeding tables. --keep skips only the initial DROP; it does not protect records from public_tests.sql resets. Therefore it was not launched, and running it against an existing project/shared database is not part of these instructions. The guide's Way 2 dropAllTables/reset instructions are likewise replaced by the isolated copies here. Once a complete team submission is assembled, the official guide's Way 1 requires a separately disposable grading database and all team dependencies; the current Student-5-only bootstrap is not that submission.

The public script contains 108 cases for the whole project. The new runner selects **21 Student 5 unit cases covering all 17 assigned requirements**, and leaves unrelated cases out. PP-1 and PP-3 also exercise Student 5 objects but require such missing out-of-scope objects as Customer_Register, CustomerLoginValidation, Add_Customer_Address, Add_Card, Issue_Voucher, Create_Cart, Add_To_Cart, Checkout_Cart, Cancel_Order, ActiveVouchers and Remove_From_Cart. Missing whole-team dependencies must not be reported as Student 5 implementation defects. Those paths were not run.

### Prepared coverage (not executed)

262 cases are embedded: **17 CONTRACT + 221 BEHAVIOR + 21 PUBLIC_GUIDE + 3 HARNESS_CONTROL**. Each case starts from fresh synthetic fixtures or the official seed inside the isolated database. Required schema/compilation checks and cleanup diagnostics are additional runner steps. PASS/FAIL rows are generated at runtime only after assertions succeed/fail; none are claimed now.

| Requirement | Contract cases | Behavior cases | Public-guide cases | Guide pages | Tests actually executed |
| --- | --- | --- | --- | --- | --- |
| BusinessRatingsSummary | 1 | 4 | 1 | 6 | None — NOT EXECUTED |
| RiderPerformanceSummary | 1 | 4 | 1 | 7 | None — NOT EXECUTED |
| ZoneDeliveryPerformance | 1 | 3 | 1 | 8 | None — NOT EXECUTED |
| TopRiders | 1 | 8 | 1 | 21 | None — NOT EXECUTED |
| BusinessFeedbackOverview | 1 | 11 | 1 | 27–28 | None — NOT EXECUTED |
| Submit_Feedback | 1 | 21 | 2 | 36 | None — NOT EXECUTED |
| Rate_Rider | 1 | 13 | 2 | 36–37 | None — NOT EXECUTED |
| Recommended_Products | 1 | 20 | 1 | 38–39 | None — NOT EXECUTED |
| Set_Rider_Availability | 1 | 9 | 1 | 40 | None — NOT EXECUTED |
| My_Active_Deliveries | 1 | 10 | 1 | 40 | None — NOT EXECUTED |
| Mark_Picked_Up | 1 | 21 | 2 | 40–41 | None — NOT EXECUTED |
| Mark_Delivered | 1 | 24 | 2 | 41 | None — NOT EXECUTED |
| My_Earnings | 1 | 18 | 1 | 41 | None — NOT EXECUTED |
| My_Rating_Summary | 1 | 11 | 1 | 42 | None — NOT EXECUTED |
| My_Delivery_History | 1 | 15 | 1 | 42 | None — NOT EXECUTED |
| Reconcile_Order_Totals | 1 | 17 | 1 | 44 | None — NOT EXECUTED |
| Platform_Health_Snapshot | 1 | 12 | 1 | 44 | None — NOT EXECUTED |

Fault injection deliberately raises errors after SubOrder, Delivery or Orders updates and after single-row INSERT/UPDATE operations; assertions require the appropriate return code, rollback and unchanged row snapshots. These triggers and reset procedures exist only in the newly created disposable database, and are removed between cases or with that database. Individual per-requirement test scripts remain NOT EXECUTED because they may target a user-selected database; only their attribution headers and the outdated My_Earnings expected-row comments were updated.

The fixed public snapshot oracle (5 Active businesses,4 available riders,0 orders today,NULL average,0 low ratings) assumes today's date is outside the seed dates in September 2026. Synthetic snapshot tests use SQL Server-relative dates and test inclusion of cancelled orders, delivered_at rather than assigned_at, low business-feedback ratings rather than rider ratings, NULL times and independent aggregates. Snapshot cases crossing midnight are marked SKIP and must be rerun away from midnight. Do not change a server clock to match the seed.

## Static verification actually performed

File reads/extraction, source hashes, exact snapshot comparisons, a lexical quote/comment/bracket/parenthesis consistency check of the 17 definitions, the two generated SQL scripts and all 262 case bodies, parameter-name/order/type comparisons, referenced-table and aliased-column checks, and manual control-flow/aggregate review were performed in JavaScript in the workspace. No lexical issue or missing inspected table/column was found. These checks are deliberately not described as T-SQL parsing, compilation or executed database tests. The compiler/behavior outcomes remain unknown until SQL Server runs the scripts.

The three SQL source features called out as potential version concerns are standard for the target SQL Server 2025 Express: CREATE OR ALTER, TRY_CAST and TRIM(characters FROM string). Submit_Feedback does not use the newer LEADING/TRAILING/BOTH keywords. Microsoft's [TRIM syntax](https://learn.microsoft.com/en-us/sql/t-sql/functions/trim-transact-sql?view=sql-server-ver17) documents the characters-list form for SQL Server 2019 and earlier.

## Current correction and verification status

**The confirmed 4.7(e) output discrepancy is addressed in the original implementation and every current embedded copy.** The public #Rows finding concerns supplied test infrastructure, so the official file remains untouched and the local adapter is documented separately. The other 16 implementations have no additional definite defect identified by static review. All 17 still need actual compilation/functional testing on SQL Server before they can be described as passing.

The configured repository is [ELGAMBARY/data-base-1](https://github.com/ELGAMBARY/data-base-1), working branch STUDENT-5(AMIR). Only Student 5 files are in scope for staging. Requested commit message: Fix Student 5 SQL code - Amir Tarek 61-5649. The commit hash and verified push status are reported in the final response after the Git operations; publication does not imply SQL tests passed.

## Current implementation snapshot manifest

- BusinessRatingsSummary.sql: fa5979c5899475056f6e3e4c5cdf1114cb19245f90c59a84fd73cf4ba90b487a
- RiderPerformanceSummary.sql: 36dffa3123a1343080594c2f95ff2018d7e4a9aa15802c15e1a10cb401ca555a
- ZoneDeliveryPerformance.sql: d00a20c11515b124d1fe696ace464b45a7546c0d79f2801835e7c325902f6a11
- TopRiders.sql: 673f4472c96d5c48fa4aea12f4094b3f6ba6231b5801bfcb3d61f45641234ec3
- BusinessFeedbackOverview.sql: b007aedb32b29f542682921259efb532ce87f71a6f253602fdc12c6904540d7b
- Submit_Feedback.sql: 1d0047beaf6199009b4f0b891d478f11430bc95bb926df1970a467e3e80cc754
- Rate_Rider.sql: fafb2cd8cadca47ac4de7b5eba96fa7ea0a836f3b7c90d6bdff58439a949c187
- Recommended_Products.sql: d6d028c6d14e4bc56e32217f8a26081ea7ccec14e03a7cc2704c7e83ef9c5525
- Set_Rider_Availability.sql: 012f80af2807eb30fde36710e1be61e3dd4fcf2f1333bd5f2b99204ae8982325
- My_Active_Deliveries.sql: dc22189678da169cfd8e6e97dce084736268f1b83d10732c868785c18fd66209
- Mark_Picked_Up.sql: 1401c05fac1b8ade4ec230e95d78555c068835d62f98db40f845438378cd688a
- Mark_Delivered.sql: 29a7bf630c2a8ecfce46abca0f824201f703bf1e7a4e6db2db8f41802bdc20b9
- My_Earnings.sql: 26a33f9eb6db70f103f80354486873c597c5cce87a97b85b1236594092fff958
- My_Rating_Summary.sql: a38a5d9ea36410d8a38b78f6cf3af15d00dde6c817bcca6459ea2d1960f683b0
- My_Delivery_History.sql: 08d339563181acefb6353438846a1ba7b2a35ce6c035a33326d1d8fa46b85987
- Reconcile_Order_Totals.sql: 87b9eb6e74ee0386ea0194bc655840e128ffaf6ea1fcef757c336e4c7e8cae10
- Platform_Health_Snapshot.sql: 6cda1c835ef7f81c2a52501214282237b1bc696e1c31d45571a90df584e15b8e

## Checks executed during this update

| Check actually run in the workspace | Result | Meaning |
| --- | --- | --- |
| JavaScript assertions for exact required student headers | PASS — 17/17 implementation files and 36/36 SQL files | Amir Tarek and 61-5649 appear in the exact opening SQL comment header. |
| Allowed implementation diff comparison | PASS — 17/17 | Only the approved My_Earnings output change and comment headers were introduced in this update. |
| Source signatures and official output-shape comparisons | PASS — 17 signatures / 12 tabular shapes | Source comparison only; no SQL Server metadata query ran. |
| Four generated test scripts versus current implementations | PASS — 68 embedded definitions | Every embedded definition and recorded SHA-256 matches the current implementation file. |
| Lexical checks and saved-file readback | PASS — 36 SQL files and 262 prepared case bodies | Quotes/comments/brackets/parentheses checked in JavaScript; not a SQL parser/compiler. |
| Supplied Student 4 SQL, guide PDF and official ZIP integrity | PASS — unchanged | Original bytes match the review baseline. |
| git diff --check (tracked and staged Student 5 changes) | PASS | No whitespace-error findings after removing Markdown hard-break trailing spaces. |
| SQL Server compilation / functional tests / official grader | NOT EXECUTED | No permitted independent SQL Server instance was accessed. |

## Test-file synchronization

The canonical complete file and Testing/Student5IntegrationTests.sql contain the same 262 cases and current definitions. Testing/Student5PublicTests.sql contains 41 cases: 17 metadata contracts, the 21 original Student 5 public expected-data cases and 3 helper controls. The official three-column My_Earnings contract is used throughout; no four-column adapted oracle remains in a current runner. Headers, signatures, snapshots and protected-source hashes are checked before staging.

## Prepared behavior case inventory

The following names identify assertions embedded in the complete test file; they are test plans, not results.

### 4.2(c) — BusinessRatingsSummary

- Every business, no feedback, all business statuses
- SubOrders without feedback preserve zero count
- Multiple ratings preserve fractions and include non-Active businesses
- One feedback is included without a SubOrder status filter

### 4.2(f) — RiderPerformanceSummary

- Every rider including Blacklisted/unavailable and no deliveries
- Assigned, Picked Up and Cancelled are not completed
- Delivered ratings, NULL ratings and Blacklisted rider
- One Delivered delivery with a NULL rider rating

### 4.2(h) — ZoneDeliveryPerformance

- Zones with no orders and with uncompleted orders
- Order zone, fractional tracking average, NULL time and status exclusions
- A Delivered row with NULL tracking still counts

### 4.4(m) — TopRiders

- No qualifying deliveries
- One rider, one completion
- Fewer than five, availability and account status do not filter
- Top five, sequential ranks, equal counts and tie at fifth
- Completion-date boundaries and exclusions
- NULL from date input returns empty
- NULL to date input returns empty
- Reversed date input returns empty

### 4.5(g) — BusinessFeedbackOverview

- Business with no SubOrders
- SubOrders without feedback
- Exactly one feedback
- All star levels, equal frequencies and count conservation
- Only five-star feedbacks
- Business status remains included: Suspended Shop
- Business status remains included: Pending Shop
- Business status remains included: Rejected Shop
- Invalid business input NULL
- Invalid business input 999999
- Existing feedback is not filtered by a Cancelled SubOrder

### 4.6(l) — Submit_Feedback

- Valid rating 5, defaults and exact supplied values
- Valid rating 1, defaults and exact supplied values
- Placed returns -4
- Assigned returns -4
- Picked Up returns -4
- Cancelled returns -4
- Duplicate returns -2 and preserves original row
- Invalid rating 0
- Invalid rating 6
- Invalid rating NULL
- NULL headline returns -1
- Empty headline returns -1
- Spaces headline returns -1
- Tabs/newlines headline returns -1
- Other whitespace headline returns -1
- NULL SubOrder ID
- Unexpected INSERT error returns -1 without changes
- Duplicate-key SQL error is mapped to -2
- Input validation precedes duplicate rejection
- Nonbreaking-space blank input where the codepage can represent it
- Mixed blank characters round-trip under the current codepage

### 4.6(m) — Rate_Rider

- Rating boundary 1 changes only rider_rating
- Rating boundary 5 changes only rider_rating
- Placed returns -4 without changes
- Assigned returns -4 without changes
- Picked Up returns -4 without changes
- Cancelled returns -4 without changes
- Repeated rating cannot overwrite the existing value
- Invalid rating 0
- Invalid rating 6
- Invalid rating NULL
- NULL SubOrder ID
- Delivered SubOrder without Delivery returns -9
- Unexpected UPDATE error returns -1 without changes

### 4.6(q) — Recommended_Products

- No previous orders, even with active unsubmitted cart
- No active address
- One historical category, at most ten recommendations
- Multiple categories, COUNT occurrences rather than SUM quantities
- Equal frequencies break ties by product_id
- Ordered products excluded including a purchased candidate
- Unsubmitted cart neither excludes a candidate nor introduces a category
- Suspended business excluded
- Unavailable product excluded
- Different business zone excluded
- Pending business excluded
- Rejected business excluded
- Active address changed; all-zone history remains relevant
- Historical orders from another zone count and products remain excluded
- Cancelled historical orders count
- Fewer than ten candidates, fixed money discounts and no duplicate products
- No eligible products
- Every eligible product was already ordered
- Invalid customer NULL
- Invalid customer 999999

### 4.7(a) — Set_Rider_Availability

- Available to unavailable; existing deliveries and statuses unchanged
- Unavailable to available; existing deliveries and statuses unchanged
- Already available; existing deliveries and statuses unchanged
- Already unavailable; existing deliveries and statuses unchanged
- NULL rider leaves all records unchanged
- NULL availability leaves all records unchanged
- Non-rider user leaves all records unchanged
- Nonexistent user leaves all records unchanged
- Unexpected UPDATE error maps to -1 atomically

### 4.7(b) — My_Active_Deliveries

- No deliveries
- Correct fields for Assigned and original inactive Cart address
- Correct fields for Picked Up and original inactive Cart address
- Both active statuses, multiple businesses and rider isolation
- Placed is excluded
- Delivered is excluded
- Cancelled is excluded
- Unavailable Blacklisted rider keeps active assignments
- Invalid rider NULL
- Invalid rider 999999

### 4.7(c) — Mark_Picked_Up

- Only SubOrder; exact timestamps, unchanged fields and BR-11 parent
- Assigned sibling; exact timestamps, unchanged fields and BR-11 parent
- Placed sibling; exact timestamps, unchanged fields and BR-11 parent
- Cancelled sibling; exact timestamps, unchanged fields and BR-11 parent
- Delivered sibling; exact timestamps, unchanged fields and BR-11 parent
- Placed is rejected with -4
- Picked Up is rejected with -4
- Delivered is rejected with -4
- Cancelled is rejected with -4
- Invalid delivery NULL returns -1
- Invalid delivery 999999 returns -1
- Atomic rollback when SubOrder UPDATE fails
- Atomic rollback when Delivery UPDATE fails
- Atomic rollback when Orders UPDATE fails
- Success respects an existing caller transaction
- Wrong status inside a caller transaction (savepoint regression)
- Missing delivery inside a caller transaction (savepoint regression)
- Committable SQL error rolls back only procedure work
- Uncommittable SQL error requires caller rollback and cannot persist partial changes
- Already-uncommittable caller is rejected without starting a transaction
- Two-level caller transaction count survives rejection

### 4.7(d) — Mark_Delivered

- Only SubOrder; exact timestamps, unchanged fields and BR-11 parent
- All Delivered siblings; exact timestamps, unchanged fields and BR-11 parent
- Assigned sibling; exact timestamps, unchanged fields and BR-11 parent
- Picked Up sibling; exact timestamps, unchanged fields and BR-11 parent
- Cancelled sibling; exact timestamps, unchanged fields and BR-11 parent
- Placed sibling; exact timestamps, unchanged fields and BR-11 parent
- Placed is rejected with -4
- Assigned is rejected with -4
- Delivered is rejected with -4
- Cancelled is rejected with -4
- Invalid delivery NULL returns -1
- Invalid delivery 999999 returns -1
- Atomic rollback when SubOrder UPDATE fails
- Atomic rollback when Delivery UPDATE fails
- Atomic rollback when Orders UPDATE fails
- Success respects an existing caller transaction
- Wrong status inside a caller transaction (savepoint regression)
- Missing delivery inside a caller transaction (savepoint regression)
- NULL pickup timestamp is invalid
- Future pickup timestamp is invalid
- Committable SQL error rolls back only procedure work
- Uncommittable SQL error requires caller rollback and cannot persist partial changes
- Already-uncommittable caller is rejected without starting a transaction
- Two-level caller transaction count survives rejection

### 4.7(e) — My_Earnings

- Existing rider with no deliveries
- Only Assigned deliveries
- Only Picked Up deliveries
- One delivery, 50.00 fees gives 40.00 earnings
- Multiple deliveries, 125.00 fees gives 100.00 earnings
- Fractional fees and decimal multiplication
- Cancelled deliveries do not contribute even with a completion timestamp
- Inclusive completion dates and NULL timestamps
- Delivered outside range despite assignment inside range
- Unavailable and Blacklisted rider is included
- NULL rider returns empty
- Unknown rider returns empty
- NULL from returns empty
- NULL to returns empty
- Reversed returns empty
- Out-of-range aggregate returns empty without a conversion error
- Largest representable fee sum preserves cents and 80 percent
- One cent beyond money limit returns empty

### 4.7(f) — My_Rating_Summary

- Existing rider has no deliveries
- All delivery ratings are NULL
- Exactly one rating 1
- Exactly one rating 5
- Every star level once and unrated delivery ignored
- Fractional average, NULLs and unavailable Blacklisted rider
- All ratings five stars
- Invalid rider NULL
- Invalid rider 999999
- Star counts conserve number of non-NULL ratings
- Existing rider ratings are summarized without SubOrder status filters

### 4.7(g) — My_Delivery_History

- No history
- Delivered row returns all stored fields
- Cancelled row retains NULL timestamps and tracking time
- Multiple businesses and statuses; other riders excluded
- Placed is excluded
- Assigned is excluded
- Picked Up is excluded
- Full assignment-day boundaries and assignment rather than completion date
- Unavailable Blacklisted rider and non-Active business are included
- NULL rider returns empty
- Unknown rider returns empty
- NULL from returns empty
- NULL to returns empty
- Reversed returns empty
- No duplicate records

### 4.8(b) — Reconcile_Order_Totals

- Correct order and payment excluded
- High order
- Low order
- High payment
- Low payment
- Missing payment is NULL, not zero
- Multiple businesses and Cancelled SubOrders included without duplication
- All Cancelled, original financial values preserved
- Stored voucher discount is subtracted once
- Decimal cents: mismatch and exact match
- Cash payment and refunds do not alter original totals
- Card payment and refunds do not alter original totals
- Wallet payment and refunds do not alter original totals
- No SubOrders: zero charge sum less stored discount
- Two mismatches return one order only
- Wide aggregate remains exact beyond order money range
- Read-only across all 25 tables

### 4.8(d) — Platform_Health_Snapshot

- Empty database still returns one row
- Mixed business statuses and all zones
- No Active businesses
- Only available riders with Active users count
- Orders today include Cancelled and end-of-day times; yesterday excluded
- Completion date, all-day boundaries, fractions, NULLs and non-Delivered exclusion
- All qualifying tracking times are NULL
- No deliveries completed today
- Business feedback 1/2 only, correct dates and full-day boundary
- Rider ratings never count as business feedback
- Independent metrics do not multiply through joins
- Read-only and exactly one row
