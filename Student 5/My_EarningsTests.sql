-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Replace rider IDs 501-512 to match each case.
DECLARE @from_date DATE = '20261101';
DECLARE @to_date DATE = '20261130';
DECLARE @missing_rider_id INT = 0;

IF EXISTS (SELECT 1 FROM dbo.Rider WHERE rider_id = @missing_rider_id)
    THROW 51000, 'Choose a nonexistent rider ID for case 19.', 1;

-- Case 1: existing rider 501 has no deliveries.
-- Expect one row: 0, 0.00, 0.00.
SELECT * FROM dbo.My_Earnings(501, @from_date, @to_date);

-- Case 2: rider 502 has only Assigned deliveries.
-- Expect one row: 0, 0.00, 0.00.
SELECT * FROM dbo.My_Earnings(502, @from_date, @to_date);

-- Case 3: rider 503 has only Picked Up deliveries.
-- Expect one row: 0, 0.00, 0.00.
SELECT * FROM dbo.My_Earnings(503, @from_date, @to_date);

-- Cases 4 and 10: rider 504 has one Delivered delivery in range, fee 50.00 EGP.
-- Expect one row: 1, 50.00, 40.00.
SELECT * FROM dbo.My_Earnings(504, @from_date, @to_date);

-- Cases 5 and 11: rider 505 has two Delivered deliveries in range, fees 50.00 and 75.00.
-- Expect one row: 2, 125.00, 100.00.
SELECT * FROM dbo.My_Earnings(505, @from_date, @to_date);

-- Case 6: rider 506 has one Delivered delivery with fee 50.00 and other Cancelled deliveries.
-- Also include Placed, Assigned and Picked Up deliveries to check every excluded status.
-- Give excluded deliveries delivered_at values in range to exercise the status filter.
-- Expect one row: 1, 50.00, 40.00; excluded delivery fees must not contribute.
SELECT * FROM dbo.My_Earnings(506, @from_date, @to_date);

-- Case 7: rider 507 has Delivered deliveries only outside the range:
-- 2026-10-31 23:59:59.997 and 2026-12-01 00:00:00.000.
-- For the December delivery, use assigned_at and picked_up_at in November to check the date source.
-- A further Delivered record with NULL delivered_at must also be excluded.
-- Expect one row: 0, 0.00, 0.00.
SELECT * FROM dbo.My_Earnings(507, @from_date, @to_date);

-- Case 8: rider 508 has one Delivered delivery at 2026-11-01 00:00:00.000, fee 10.00.
-- Its assigned_at and picked_up_at may be in October; it must still count.
-- Expect one row: 1, 10.00, 8.00.
SELECT * FROM dbo.My_Earnings(508, @from_date, @to_date);

-- Case 9: rider 509 has one Delivered delivery at 2026-11-30 23:59:59.997, fee 20.00.
-- Expect one row: 1, 20.00, 16.00.
SELECT * FROM dbo.My_Earnings(509, @from_date, @to_date);

-- A single-day range must include that same late-night delivery.
SELECT * FROM dbo.My_Earnings(509, '20261130', '20261130');

-- Case 12: rider 510 has two Delivered deliveries in range, fees 10.10 and 20.45.
-- Expect one row: 2, 30.55, 24.44.
SELECT * FROM dbo.My_Earnings(510, @from_date, @to_date);

-- Case 13: rider 511 has is_available = 0 and one Delivered delivery in range, fee 50.00.
-- Expect one row: 1, 50.00, 40.00.
SELECT * FROM dbo.My_Earnings(511, @from_date, @to_date);

-- Case 14: rider 512 has a Blacklisted Users account and one Delivered delivery in range, fee 50.00.
-- Expect one row: 1, 50.00, 40.00.
SELECT * FROM dbo.My_Earnings(512, @from_date, @to_date);

-- Case 15: NULL rider_id; expect an empty table.
SELECT * FROM dbo.My_Earnings(NULL, @from_date, @to_date);

-- Case 16: NULL from_date; expect an empty table.
SELECT * FROM dbo.My_Earnings(504, NULL, @to_date);

-- Case 17: NULL to_date; expect an empty table.
SELECT * FROM dbo.My_Earnings(504, @from_date, NULL);

-- Case 18: reversed date range; expect an empty table.
SELECT * FROM dbo.My_Earnings(504, @to_date, @from_date);

-- Case 19: nonexistent rider_id; expect an empty table.
SELECT * FROM dbo.My_Earnings(@missing_rider_id, @from_date, @to_date);

-- Case 20: both existing riders must return exactly one summary row.
SELECT COUNT(*) AS summary_row_count
FROM dbo.My_Earnings(501, @from_date, @to_date);

SELECT COUNT(*) AS summary_row_count
FROM dbo.My_Earnings(505, @from_date, @to_date);

-- Confirm output column order and DECIMAL(10,2) for both monetary columns.
SELECT
    column_id,
    name,
    TYPE_NAME(system_type_id) AS data_type,
    precision,
    scale
FROM sys.columns
WHERE object_id = OBJECT_ID(N'dbo.My_Earnings')
ORDER BY column_id;
GO
