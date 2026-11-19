-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Replace rider IDs 701-713 to match each case.
DECLARE @from_date DATE = '20261101';
DECLARE @to_date DATE = '20261130';
DECLARE @missing_rider_id INT = 0;

IF EXISTS (SELECT 1 FROM dbo.Rider WHERE rider_id = @missing_rider_id)
    THROW 51000, 'Choose a nonexistent rider ID for case 23.', 1;

-- Case 1: rider 701 has no deliveries; expect an empty table.
SELECT * FROM dbo.My_Delivery_History(701, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 2: rider 702 has one Delivered delivery assigned in November.
-- Expect that one delivery with its stored values and the correct order and business.
SELECT * FROM dbo.My_Delivery_History(702, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 3: rider 703 has one Cancelled delivery assigned in November.
-- Its picked_up_at, delivered_at and tracking_time are NULL; expect that one delivery.
SELECT * FROM dbo.My_Delivery_History(703, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 4: rider 704 has three Delivered deliveries assigned in November.
-- Expect all three, each exactly once.
SELECT * FROM dbo.My_Delivery_History(704, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 5: rider 705 has one Delivered and one Cancelled delivery assigned in November.
-- Expect both deliveries, and no deliveries belonging to other riders.
SELECT * FROM dbo.My_Delivery_History(705, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 6: rider 706 has only Assigned deliveries assigned in November; expect no rows.
SELECT * FROM dbo.My_Delivery_History(706, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 7: rider 707 has only Picked Up deliveries assigned in November; expect no rows.
SELECT * FROM dbo.My_Delivery_History(707, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 8: rider 708 has deliveries linked only to Placed SubOrders; expect no rows.
SELECT * FROM dbo.My_Delivery_History(708, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Cases 9 and 10: rider 709 has two Delivered deliveries assigned exactly at:
-- 2026-11-01 00:00:00.000 and 2026-11-30 23:59:59.997.
-- Expect both deliveries in the full range and one in each single-day range.
SELECT * FROM dbo.My_Delivery_History(709, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

SELECT * FROM dbo.My_Delivery_History(709, '20261101', '20261101')
ORDER BY assigned_at, delivery_id;

SELECT * FROM dbo.My_Delivery_History(709, '20261130', '20261130')
ORDER BY assigned_at, delivery_id;

-- Cases 11, 12 and 14: rider 710 has two Delivered deliveries assigned at:
-- 2026-10-31 23:59:59.997 and 2026-12-01 00:00:00.000.
-- The October delivery was delivered in November; both must still be excluded.
-- Expect an empty table.
SELECT * FROM dbo.My_Delivery_History(710, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 13: rider 711 has one Delivered delivery assigned on November 30,
-- picked up and delivered on December 1. Expect that delivery to be included.
SELECT * FROM dbo.My_Delivery_History(711, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 15: the Cancelled delivery for rider 703 must retain NULL delivered_at.
-- Expect one row with NULL picked_up_at and delivered_at.
SELECT delivery_id, status, picked_up_at, delivered_at
FROM dbo.My_Delivery_History(703, @from_date, @to_date);

-- Case 16: the same delivery must retain NULL tracking_time, with no recalculation.
SELECT delivery_id, tracking_time
FROM dbo.My_Delivery_History(703, @from_date, @to_date);

-- Case 17: rider 712 has is_available = 0 and one Delivered delivery assigned in November.
-- Expect that delivery to be included.
SELECT * FROM dbo.My_Delivery_History(712, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 18: rider 713 has two qualifying deliveries from different businesses.
-- Use an inactive rider account and non-Active businesses to check those are not filtered.
-- Expect both deliveries with their respective Business.name and SubOrder.order_id.
SELECT * FROM dbo.My_Delivery_History(713, @from_date, @to_date)
ORDER BY assigned_at, delivery_id;

-- Case 19: NULL rider_id; expect an empty table.
SELECT * FROM dbo.My_Delivery_History(NULL, @from_date, @to_date);

-- Case 20: NULL from_date; expect an empty table.
SELECT * FROM dbo.My_Delivery_History(702, NULL, @to_date);

-- Case 21: NULL to_date; expect an empty table.
SELECT * FROM dbo.My_Delivery_History(702, @from_date, NULL);

-- Case 22: reversed date range; expect an empty table.
SELECT * FROM dbo.My_Delivery_History(702, @to_date, @from_date);

-- Case 23: nonexistent rider_id; expect an empty table.
SELECT * FROM dbo.My_Delivery_History(@missing_rider_id, @from_date, @to_date);

-- Case 24: expect no rows because no delivery should appear more than once.
SELECT delivery_id, COUNT(*) AS occurrences
FROM dbo.My_Delivery_History(713, @from_date, @to_date)
GROUP BY delivery_id
HAVING COUNT(*) > 1;

-- Rider isolation check: expect no rows belonging to another rider.
SELECT h.delivery_id, d.rider_id
FROM dbo.My_Delivery_History(705, @from_date, @to_date) AS h
INNER JOIN dbo.Delivery AS d ON d.delivery_id = h.delivery_id
WHERE d.rider_id <> 705;

-- Case 25: expect exactly these names at positions 1 to 8:
-- delivery_id, order_id, business_name, status, assigned_at, picked_up_at, delivered_at, tracking_time.
SELECT column_id AS output_position, name AS column_name
FROM sys.columns
WHERE object_id = OBJECT_ID(N'dbo.My_Delivery_History')
ORDER BY column_id;
GO
