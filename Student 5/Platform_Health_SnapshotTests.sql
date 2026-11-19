-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Each scenario needs separate test data.
-- Counts include all matching rows in the database.
SELECT CAST(GETDATE() AS DATE) AS sql_server_today;

-- Case 1: all seven source tables are empty.
-- Expect exactly one row: 0, 0, 0, NULL, 0.
SELECT * FROM dbo.Platform_Health_Snapshot();

-- Case 2: Business contains no Active rows, only Pending, Suspended or Rejected rows.
-- Expect active_businesses = 0.
SELECT active_businesses FROM dbo.Platform_Health_Snapshot();

-- Cases 3 and 4: three Active businesses across different zones, plus one each
-- Pending, Suspended and Rejected. Expect active_businesses = 3.
SELECT active_businesses FROM dbo.Platform_Health_Snapshot();

-- Cases 5 and 6: four riders: available/Active, unavailable/Active,
-- available/inactive and available/Blacklisted. Expect available_riders = 1.
SELECT available_riders FROM dbo.Platform_Health_Snapshot();

-- Cases 7 to 9: four Orders today, with statuses Placed, In Progress, Delivered and Cancelled,
-- plus two Orders yesterday. Expect orders_today = 4, including the Cancelled Order.
-- Include today's Orders at midnight, noon and 23:59:59.997 to test full-day coverage.
SELECT orders_today FROM dbo.Platform_Health_Snapshot();

-- Cases 10 to 14: prepare these deliveries:
-- Delivered today at midnight, tracking_time 10; Delivered today at 23:59:59.997, tracking_time 11;
-- Delivered today with NULL tracking_time; Delivered yesterday with tracking_time 90;
-- Assigned and Picked Up records with today's delivered_at and tracking_time 300 and 400.
-- The last two deliberately test status exclusion even when a delivery timestamp exists.
-- Give the deliveries with tracking times 10 and 11 assigned_at and picked_up_at dates yesterday
-- to verify that only delivered_at determines the day.
-- Expect avg_delivery_time_today = 10.50, ignoring NULL and every excluded record.
SELECT avg_delivery_time_today FROM dbo.Platform_Health_Snapshot();

-- Case 13, additional scenario: all Delivered deliveries completed today have NULL tracking_time.
-- Expect avg_delivery_time_today = NULL.
SELECT avg_delivery_time_today FROM dbo.Platform_Health_Snapshot();

-- Case 15: no Delivered deliveries completed today; older deliveries may exist.
-- Expect avg_delivery_time_today = NULL.
SELECT avg_delivery_time_today FROM dbo.Platform_Health_Snapshot();

-- Cases 16 to 19: Feedback contains ratings 1 and 2 today, ratings 3, 4 and 5 today,
-- and ratings 1 and 2 yesterday. Expect low_ratings_today = 2.
-- Use midnight for today's rating 1 and 23:59:59.997 for today's rating 2.
SELECT low_ratings_today FROM dbo.Platform_Health_Snapshot();

-- Case 20: Feedback is empty, but deliveries completed today have rider_rating values 1 and 2.
-- Expect low_ratings_today = 0; rider ratings must not count as business feedback.
SELECT low_ratings_today FROM dbo.Platform_Health_Snapshot();

-- Case 21: works with any prepared scenario, including empty source tables. Expect 1.
SELECT COUNT(*) AS summary_row_count
FROM dbo.Platform_Health_Snapshot();

-- Case 22: expect exactly these names at positions 1 to 5:
-- active_businesses, available_riders, orders_today, avg_delivery_time_today, low_ratings_today.
SELECT column_id AS output_position, name AS column_name
FROM sys.columns
WHERE object_id = OBJECT_ID(N'dbo.Platform_Health_Snapshot')
ORDER BY column_id;

-- Case 23: run with no concurrent writes and compare the before/after result sets.
-- Every row and stored value must remain identical after the function call.
SELECT * FROM dbo.Business ORDER BY business_id;
SELECT * FROM dbo.Rider ORDER BY rider_id;
SELECT * FROM dbo.Users ORDER BY user_id;
SELECT * FROM dbo.Orders ORDER BY order_id;
SELECT * FROM dbo.SubOrder ORDER BY suborder_id;
SELECT * FROM dbo.Delivery ORDER BY delivery_id;
SELECT * FROM dbo.Feedback ORDER BY feedback_id;

SELECT * FROM dbo.Platform_Health_Snapshot();

SELECT * FROM dbo.Business ORDER BY business_id;
SELECT * FROM dbo.Rider ORDER BY rider_id;
SELECT * FROM dbo.Users ORDER BY user_id;
SELECT * FROM dbo.Orders ORDER BY order_id;
SELECT * FROM dbo.SubOrder ORDER BY suborder_id;
SELECT * FROM dbo.Delivery ORDER BY delivery_id;
SELECT * FROM dbo.Feedback ORDER BY feedback_id;
GO
