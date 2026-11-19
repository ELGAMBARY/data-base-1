# Executed Student 5 testing status — Team 147

**Amir Tarek — 61-5649**

Student Name: Amir Tarek

Student ID: 61-5649

Team: 147 — Student: 5 — Course: CSEN501 - Database 1

Actual execution: 19 November 2026, local Windows / localhost\SQLEXPRESS, SQL Server Express 17.0.1000.7.

- Complete regression: **262 executed, 262 PASS, 0 FAIL, 0 SKIP**; all 17 objects compiled.
- Independent metadata/public regression: **41 executed, 41 PASS, 0 FAIL, 0 SKIP**; overlaps the complete suite.
- Combined schema/17-object deployment smoke: **PASS**; exactly 25 original tables, then own test DB removed.
- Only LocalDeliveryMarketplace_Team_147_S5_TEST was created/reset/dropped. The original project DB was not modified.

The initial 259/262 result and follow-up diagnostics are preserved in ExecutionResults. The three initial failures were incorrect test assumptions: committable fault triggers needed XACT_ABORT OFF, and the empty-JSON predicate did not behave as previously assumed. The original official row comparator passed its controls; the prior suspected bug claim is withdrawn. No functional change to the 17 implementations was needed. Every source file now includes the exact combined student attribution comment.

See [full report](../Student5_Testing_Report.md), [actual full results](ExecutionResults/final-complete.json), [public results](ExecutionResults/final-public.json) and [captured output rows](ExecutionResults/actual-output-samples.json).

Not executed: official whole-team grader/path tests, legacy manual fixture scripts as standalone files, SSDT build, concurrency/load/private tests. These are not claimed as passed.
