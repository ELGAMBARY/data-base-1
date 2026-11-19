# Executed Student 5 SQL testing report — Team 147

**Amir Tarek — 61-5649**

Student Name: Amir Tarek
Student ID: 61-5649
Team: 147 — Student: 5
Course: CSEN501 - Database 1

Executed on **19 November 2026**, after the user explicitly authorized terminal access to the local SQL Server. This report supersedes the earlier static-only report.

## Actual result

**The final complete suite executed 262 cases: 262 PASS, 0 FAIL, 0 SKIP. All 17 Student 5 objects compiled successfully.** The independent public/metadata script also executed 41 cases: 41 PASS, 0 FAIL, 0 SKIP. These overlap the complete suite and are not 41 additional unique requirements/cases. The combined deployment smoke test separately passed.

The complete suite comprises 17 metadata/API contracts, 221 behavior/edge/error/transaction cases, 21 Student 5 public-guide unit cases and 3 comparison-helper controls. The 21 public-guide cases cover all 17 assigned requirements and use the original official #Rows comparison algorithm in the local helper copy. This is an actual Student-5-only SQL Server execution, not an official whole-team grader score.

The 17 compilation checks, the 25-table schema check and owned-database cleanup checks are additional successful runner checks, not included in the headline 262 count. The full final detail output contains 281 PASS records and 2 informational records in total. Results are saved under Testing/ExecutionResults; no static check is counted as a passed SQL case.

## Environment and safety

| Item | Observed value |
| --- | --- |
| Execution environment | Local Windows 11 Home, not a cloud-only sandbox |
| SQL Server | localhost\SQLEXPRESS |
| Edition / version | Express Edition (64-bit) / 17.0.1000.7 |
| Server time recorded at final complete run | 11/19/2026 11:05:03 PM +04:00 |
| Client | PowerShell with System.Data.SqlClient; Windows integrated authentication |
| Working branch / source baseline | STUDENT-5(AMIR), based on commit 0d650ed6927e78f3dd8130b578157a06923f472b |
| Only disposable database used | LocalDeliveryMarketplace_Team_147_S5_TEST |
| Original project database | LocalDeliveryMarketplace_Team_147 was not targeted by setup/reset/drop/DML |
| GUI / Visual Studio automation | Not used |

Before every run the client checked master metadata and refused to proceed if the disposable database already existed. Each run created a NEW database of exactly the authorized test name, saved its database ID, verified database context before fixtures, and dropped only that owned database. No SINGLE_USER/ROLLBACK IMMEDIATE, production reset or whole-team grader was used. The final complete, public and combined-bootstrap evidence confirms cleanup succeeded.

DB_ID for the original LocalDeliveryMarketplace_Team_147 was NULL in this connection before and after the runs; it was not present/visible under that exact name on the connected instance. This is recorded honestly rather than claiming a data fingerprint was taken from an existing production database. No statement created, dropped, reset or modified that original name.

Student 4's original SQL file, guide PDF and original public ZIP remain byte-for-byte unchanged. Only the unchanged createAllTables batch was copied into the isolated scripts; Student 4's other implementations and destructive reset/drop procedures were not deployed.

## Per-requirement actual SQL results

The contracts/behavior count includes one executed metadata/API contract for each object. Public-guide counts are separate. The three helper controls are outside the 17 requirement rows below.

| Requirement | Object | Compilation | Contracts + behavior passed | Public-guide passed | Failed | Skipped | Final status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 4.2(c) | BusinessRatingsSummary | PASS | 5 | 1 | 0 | 0 | PASS |
| 4.2(f) | RiderPerformanceSummary | PASS | 5 | 1 | 0 | 0 | PASS |
| 4.2(h) | ZoneDeliveryPerformance | PASS | 4 | 1 | 0 | 0 | PASS |
| 4.4(m) | TopRiders | PASS | 9 | 1 | 0 | 0 | PASS |
| 4.5(g) | BusinessFeedbackOverview | PASS | 12 | 1 | 0 | 0 | PASS |
| 4.6(l) | Submit_Feedback | PASS | 22 | 2 | 0 | 0 | PASS |
| 4.6(m) | Rate_Rider | PASS | 14 | 2 | 0 | 0 | PASS |
| 4.6(q) | Recommended_Products | PASS | 21 | 1 | 0 | 0 | PASS |
| 4.7(a) | Set_Rider_Availability | PASS | 10 | 1 | 0 | 0 | PASS |
| 4.7(b) | My_Active_Deliveries | PASS | 11 | 1 | 0 | 0 | PASS |
| 4.7(c) | Mark_Picked_Up | PASS | 22 | 2 | 0 | 0 | PASS |
| 4.7(d) | Mark_Delivered | PASS | 25 | 2 | 0 | 0 | PASS |
| 4.7(e) | My_Earnings | PASS | 19 | 1 | 0 | 0 | PASS |
| 4.7(f) | My_Rating_Summary | PASS | 12 | 1 | 0 | 0 | PASS |
| 4.7(g) | My_Delivery_History | PASS | 16 | 1 | 0 | 0 | PASS |
| 4.8(b) | Reconcile_Order_Totals | PASS | 18 | 1 | 0 | 0 | PASS |
| 4.8(d) | Platform_Health_Snapshot | PASS | 13 | 1 | 0 | 0 | PASS |

All twelve views/table-valued functions were checked for exact output names/order and SQL Server-inferred data types. All input parameter names/order/types and stored-procedure output-parameter absence were checked against sys.parameters. Procedures were actually invoked and their RETURN codes were asserted; the view/TVF results were compared with expected rows inside SQL Server.

## Initial failures, exact causes and corrections

The first complete execution did not pass: **259 PASS / 3 FAIL**. Those failures and the follow-up diagnostics are preserved; they have not been erased or relabeled as successes.

| Failed case in initial run | Actual error / observation | Confirmed cause | Correction and executed regression |
| --- | --- | --- | --- |
| Mark_Picked_Up — Committable SQL error rolls back only procedure work | Assertion 51000: A committable failure must preserve the caller transaction. Focused SQL diagnosis: RETURN=-1, XACT_STATE=-1, @@TRANCOUNT=1. | The test trigger ran with XACT_ABORT enabled, so its injected error left an uncommittable transaction. The test incorrectly demanded XACT_STATE=1. This did not establish a defect in Mark_Picked_Up. | Add SET XACT_ABORT OFF only inside the committable-error fault trigger. Keep the separate doomed-transaction test unchanged. Focused regression returned -1 / state 1 / count 1 and verified the savepoint and full-record snapshots. Final complete suite passed. |
| Mark_Delivered — Committable SQL error rolls back only procedure work | Same assertion 51000; focused SQL diagnosis: RETURN=-1, XACT_STATE=-1, @@TRANCOUNT=1. | Same incorrect fault-injection setup, not a demonstrated defect in the procedure. | Same test-only trigger correction. Focused regression returned -1 / state 1 / count 1 and verified unchanged caller records. Final complete suite passed. |
| Test harness — Raw public #Rows predicate: empty EXCEPT serializes as [] | Assertion 51000: Empty JSON behavior differs; recheck the public helper finding. Actual diagnostic produced NULL; the original equal EXCEPT comparison also yielded missing=NULL and extra=NULL. | The test and earlier static report incorrectly assumed a non-NULL empty JSON array in this expression. The suspected official #Rows bug was not reproduced on this server. | Withdraw the earlier bug claim. Restore the original official comparison logic in the locally scoped helper. Require equal/empty sets to pass and a genuine mismatch to be rejected; directly assert the original EXCEPT predicate. All three controls and all 21 public-guide unit cases passed. |

The focused diagnosis repeated the two transaction assertions before correcting their test setup (2 FAIL, retained as history). The next five focused probes passed. The final complete run redeployed all 17 current definitions into a fresh test DB and reran every case, including the related transaction/error/rollback regressions.

**No new functional change to any of the 17 Student 5 implementations was necessary after execution.** My_Earnings already had the earlier approved three-column correction; actual results now confirm it. This update adds the exact combined attribution comment “Amir Tarek — 61-5649” to every original implementation, while preserving its SQL logic and the existing required student header. No other student's code was modified.

The distinction between committable and doomed transactions follows SQL Server's transaction state, not just the error's label. Microsoft's [XACT_ABORT documentation](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-xact-abort-transact-sql?view=sql-server-ver17) describes trigger defaults and the different error behavior. The observations above come from the actual diagnostic executions.

## Execution history and counts

| Run | Cases actually executed | Passed | Failed | Skipped | Duration (seconds) | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| Initial complete run | 262 | 259 | 3 | 0 | 35.251 | [JSON](Testing/ExecutionResults/initial-complete.json) |
| Focused diagnosis before test correction | 2 | 0 | 2 | 0 | 2.03 | [JSON](Testing/ExecutionResults/transaction-diagnostics.json) |
| Corrected injection / original helper probes | 5 | 5 | 0 | 0 | 2.209 | [JSON](Testing/ExecutionResults/focused-regressions.json) |
| Final complete regression | 262 | 262 | 0 | 0 | 33.982 | [JSON](Testing/ExecutionResults/final-complete.json) |
| Independent public/metadata regression | 41 | 41 | 0 | 0 | 7.532 | [JSON](Testing/ExecutionResults/final-public.json) |
| Combined deployment smoke | Separate bootstrap check | PASS | 0 | 0 | 1.494 | [JSON](Testing/ExecutionResults/combined-bootstrap.json) |

Across the five assertion runs there were **572 case executions including repetitions: 567 passed and 5 failed during initial/diagnostic runs**. The final verification state is **262/262 complete cases plus 41/41 overlapping independent public/metadata cases passed, with zero unresolved failures**. The combined smoke check is additional. Repeated executions and auxiliary compiler/setup checks are not being presented as additional unique functional cases.

The initial failing suite's final 51000 “Test run reported failures...” is the runner's summary signal after writing detailed results. It is not an extra failed functional case. Both final assertion runs completed with no SqlClient SQL errors.

## Executed coverage

| Object | Representative cases actually executed |
| --- | --- |
| BusinessRatingsSummary | Every business, all statuses, no SubOrders/feedback, one/multiple feedbacks, NULL average and zero count, fractional averages, feedback on cancelled SubOrders. |
| RiderPerformanceSummary | All riders including unavailable/Blacklisted, no deliveries, excluded unfinished/cancelled deliveries, Delivered-only counts and ratings, NULL ratings. |
| ZoneDeliveryPerformance | Empty zones, orders without completed deliveries, Delivered-only counts, fractional/NULL tracking times, Orders.zone_id even when rider zones differ. |
| TopRiders | Empty/one/fewer/more than five riders, ties including fifth place, sequential ranks, rider-ID tie break, completion-date boundaries, NULL/reversed dates. |
| BusinessFeedbackOverview | Empty business, SubOrders without feedback, all star levels, equal frequencies, non-Active businesses, NULL/unknown IDs, total equals star sum. |
| Submit_Feedback | Valid insert and default feedback_date/identity, NULL description, wrong statuses, duplicates/duplicate-key catch, NULL/out-of-range ratings, whitespace/NULL headlines, no-change rejection snapshots. |
| Rate_Rider | Rating boundaries, wrong statuses, duplicate/no overwrite, NULL/bad ratings, missing Delivery=-9, single-field mutation, injected update failure and unchanged snapshots. |
| Recommended_Products | Real order history versus unsubmitted carts, category occurrence counts versus quantity, deterministic top-ten cutoff, unseen products, Active business/availability/active-address-zone filters, other-zone and cancelled history, fixed discounts, invalid customer. |
| Set_Rider_Availability | Both transitions, repeated state succeeds, NULL inputs=-1, non-rider=-3, invalid ID, injected update failure; no Delivery/SubOrder/unrelated rider changes. |
| My_Active_Deliveries | Assigned/Picked Up only, exact customer/business/zone fields, original Cart address after deactivation, rider isolation, unavailable/Blacklisted rider, invalid IDs. |
| Mark_Picked_Up | Assigned transition, timestamp and exact unchanged fields, sibling status/parent BR-11 combinations, invalid/wrong-status return codes, faults at each update, caller savepoints/transaction nesting, committable and doomed errors. |
| Mark_Delivered | Picked Up transition, one delivery timestamp and DATEDIFF(MINUTE), partial/final parent completion, cancelled siblings, NULL/future pickup rejection, faults at all updates, savepoints/caller rollback and nesting. |
| My_Earnings | Exactly three output columns; zero/one/multiple completions; Delivered-only delivered_at date range; 80% fee arithmetic and cents; NULL/invalid range; unavailable/Blacklisted rider; money limit/overflow-to-empty behavior. |
| My_Rating_Summary | No deliveries/all NULL, every star, fractional average, star/count conservation, all five stars, invalid rider and status-independent stored ratings. |
| My_Delivery_History | Delivered/Cancelled only, original stored timestamps/NULLs, inclusive assigned_at range rather than completion range, multiple businesses/rider isolation, invalid parameters and duplicate prevention. |
| Reconcile_Order_Totals | Consistent data produces no rows; high/low order/payment mismatch; missing payment remains NULL; cancelled SubOrders/refunds; stored discount once; cents and wide sums; no join multiplication; read-only snapshots. |
| Platform_Health_Snapshot | Exactly one row on empty data, Active businesses, available Active riders, all-status orders today, Delivered completion dates, fractional/NULL tracking, low business feedback rather than rider rating, independent aggregate counts and no changes. |

Schema creation enforced the original PK, FK, UNIQUE and CHECK constraints. Every synthetic fixture or official seed reload occurred inside the disposable database. Fault triggers existed only there and were removed before the next case or when that database was dropped. Rejected operations were compared using deterministic full-row snapshots across all 25 tables; identity allocation counters are not part of record-state equality.

## Actual captured database values

These are actual rows returned in the final SQL Server run after loading the official seed. The full data and metadata are in [actual-output-samples.json](Testing/ExecutionResults/actual-output-samples.json), extracted from [final-complete.json](Testing/ExecutionResults/final-complete.json). They are not invented expected results.

| Object | Actual row count | Example actual values |
| --- | --- | --- |
| BusinessRatingsSummary | 8 | business 1: avg_rating=3.5, ratings_count=2; business 2: NULL,0 |
| RiderPerformanceSummary | 5 | rider 12: completed_deliveries=2, avg_rating=4.5 |
| ZoneDeliveryPerformance | 4 | zone 1: delivery_count=4, avg_tracking_time=22.5 |
| TopRiders | 4 | ranks: rider 12 (2),13 (2),15 (1),16 (1) |
| BusinessFeedbackOverview(1) | 1 | avg=3.5, count=2, five_star=1,two_star=1; other stars=0 |
| Recommended_Products(17) | 3 | product IDs 18,6,19; final prices 50,150,15 |
| My_Active_Deliveries(12) | 2 | delivery IDs 9 and 11; Picked Up and Assigned |
| My_Earnings(12,September 2026) | 1 | completed_deliveries=2,total_delivery_fees=40,total_earnings=32; no rider_id output |
| My_Rating_Summary(12) | 1 | avg=4.5,count=2,five_star=1,four_star=1 |
| My_Delivery_History(12,September 2026) | 3 | delivery IDs 1,3,6; stored tracking 30,25,NULL |
| Reconcile_Order_Totals() | 0 | Official consistent seed: empty result |
| Platform_Health_Snapshot() | 1 | Active businesses=5,available riders=4,orders_today=0,average=NULL,low ratings=0 |

SQL Server metadata confirms AVG decimal results retain fractional precision, ROW_NUMBER returns BIGINT, My_Earnings money outputs are DECIMAL(10,2), and Reconcile_Order_Totals expected_total is DECIMAL(38,2). Public sample-table scaffold widths do not imply extra output columns or change those inferred types.

## Files and reproducible commands

- Student5_Complete_Tests.sql: canonical 262-case suite; exact fixed disposable database, original official comparison logic, latest 17 definitions and captured output samples.
- Team_147_Student5_Test.sql: GO-separated deployment of the unchanged Student 4 schema and latest Student 5 definitions into the same authorized test DB; refuses to reuse it. A temporary copy added ownership-guarded cleanup for the executed smoke check.
- Testing/Student5IntegrationTests.sql: same executable suite as the canonical complete file, with a different descriptive title only.
- Testing/Student5PublicTests.sql: separately executed 41-case contract/public/helper subset.
- Testing/InvokeStudent5Tests.ps1: command-line Windows-authenticated runner; checks database absence, retains all SQL result sets/errors, records source hashes, and fails its process when SQL assertions fail.
- Testing/ExecutionResults: final and historical JSON evidence, including actual output rows and metadata.
- All 17 original SQL implementations contain the five required student information lines plus the exact comment Amir Tarek — 61-5649. Their executable logic is unchanged by this testing update.

From the repository root in PowerShell, with the disposable DB absent:

```powershell
& '.\Student 5\Testing\InvokeStudent5Tests.ps1' -SqlFile '.\Student 5\Student5_Complete_Tests.sql' -OutputPath '.\Student 5\Testing\ExecutionResults\rerun-complete.json'
```

For the independent public/metadata subset:

```powershell
& '.\Student 5\Testing\InvokeStudent5Tests.ps1' -SqlFile '.\Student 5\Testing\Student5PublicTests.sql' -OutputPath '.\Student 5\Testing\ExecutionResults\rerun-public.json'
```

If LocalDeliveryMarketplace_Team_147_S5_TEST already exists, the runner refuses to touch it. Investigate its ownership before any manual cleanup; do not rename the test target to the project database. The full suite normally drops its own new DB. The combined bootstrap normally leaves its newly created DB for inspection, so it must not be run immediately before the complete suite without addressing that intentional name collision.

## Remaining NOT EXECUTED / limits

- The official whole-team grader and unrelated cases from its 108-case project suite were not launched. They include Students 1–4 dependencies and could delete/reseed an existing project database. Only all 21 Student 5 public unit cases were selected and actually run in the safe local runner.
- Cross-student paths PP-1/PP-3 depend on out-of-scope registration/cart/checkout/cancellation implementations and were not run as whole-team paths.
- The legacy individual test-query files depend on manually chosen IDs/fixtures; they were not launched as separate scripts. Their relevant normal/edge/error behavior is covered by the executed 221 behavior cases. Their unchanged “not run” comments refer to those separate manual scripts.
- SSDT/MSBuild project build, simultaneous-client race/deadlock stress, load/performance tests, other SQL Server versions/collations and unseen private marking tests were not executed.
- No all-possible-input or 100% correctness claim is made. Every available case in the final automated complete/public runners passed on this SQL Server instance; the limits above remain explicit.

## Source and execution manifest

Student 4 original SHA-256: 89b9a7fb5a7179f7f656fca148f6593ae323194757d9a699f4bb837bf3560cbf

Official guide SHA-256: 80067f6ca0e5127c6b27f0534a25abbb850d07cc39b566c134922109b7945ad5

Official ZIP SHA-256: 4987f7b5ab0596b5f7b9bbacb3a0f29f32656b3f6e7f76f653f818e702effda2

Final complete SQL file SHA-256: 4717aa891fde28e9303fe9b1d6ce20b9b3410ab6523f30eef9aa4804503cb364

Final independent public SQL file SHA-256: aca4fb8bc8ff7060be591c14800a381a460fa328bac7b345e6c40a03e08e01b7

| Current implementation | SHA-256 of deployed source file |
| --- | --- |
| BusinessRatingsSummary.sql | a589233bb5514adc82696fa1d33678bcd552b461df797f3d04730e3138df6dfc |
| RiderPerformanceSummary.sql | b41f323117837ec91579ed901c23a2ce03d1073e36b3fbfeddfaa79747a41070 |
| ZoneDeliveryPerformance.sql | d8dc9c38e40b11873605556d6eb262acfcd21a7d4c283bd2fd442e65930bcf09 |
| TopRiders.sql | 70576d3965d17f7224971cb370619e1978a61513cefac837ef30159e281bd6e7 |
| BusinessFeedbackOverview.sql | 398751887115e6c66e3714a084aa041500d7fe33bea454e57fc266f1f92df37d |
| Submit_Feedback.sql | aaa52c43bf42786b0c5bb2edf3574ab4980b64c459d57c2f576c05bcacb8c4b6 |
| Rate_Rider.sql | 00883d2e3688d11418117caa69cbf907db6ab646b7a5dc69d0f759031454aded |
| Recommended_Products.sql | 8ff9c8f11207c5a828b4c47a68c22635a43bf4bafc6c2501a79d084bf0613937 |
| Set_Rider_Availability.sql | 416e4fa7c23524cd00eab38d921ea21fc9a769ccfcc7bb74cec41c523c500395 |
| My_Active_Deliveries.sql | 1093373fc94e854c995aa27409a002c3c060d75e204ecc48cecd526530364787 |
| Mark_Picked_Up.sql | 8ea31bb815afbb54dfc9271361213ed672632cb25a6dc8c36ba25e2f20a4a43c |
| Mark_Delivered.sql | df627f4305f4bc3fb8a9577e7fc6ebcf7ae1ea63afaaac5b19b546209843f3b3 |
| My_Earnings.sql | 97b5d6943d8f9e5a53677dcbb6c022e302e1726720b2d340699264000afff26f |
| My_Rating_Summary.sql | a190e12caccb9ad15dd1ddacbe298dc51936cc7a8f1c71e32f9dfbb942281a58 |
| My_Delivery_History.sql | c531bb0dc31239b82971e401cf1984402de2df568f741d6453a67ea8353a95f4 |
| Reconcile_Order_Totals.sql | de74b1ac2d8623f1e1782c0bd7045a518acaaa048624baa889f4a30f291f6667 |
| Platform_Health_Snapshot.sql | 90728b95b722bc9347bf7c82261dd62eaf58da0f0eb25ddc596839f0e5abd64a |

Git publication is a separate final step after these results are recorded. Only relevant Student 5 files are staged; the verified commit hash and push status are supplied in the final response after pushing to STUDENT-5(AMIR). A Git push does not substitute for the actual SQL results above.
