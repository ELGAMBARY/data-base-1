-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Change these dates to match your project data.
DECLARE @from_date DATE = '2026-11-01';
DECLARE @to_date DATE = '2026-11-30';

SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(@from_date, @to_date)
ORDER BY rider_rank;

-- Inspect source rows to check delivery counts, statuses and completion dates.
SELECT
    r.rider_id,
    u.first_name + ' ' + u.last_name AS rider_name,
    d.delivery_id,
    so.status AS suborder_status,
    d.assigned_at,
    d.picked_up_at,
    d.delivered_at
FROM dbo.Rider AS r
INNER JOIN dbo.Users AS u
    ON u.user_id = r.rider_id
INNER JOIN dbo.Delivery AS d
    ON d.rider_id = r.rider_id
INNER JOIN dbo.SubOrder AS so
    ON so.suborder_id = d.suborder_id
ORDER BY
    r.rider_id,
    d.delivered_at,
    d.delivery_id;

-- Single-day ranges check inclusion of the first and last dates.
SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(@from_date, @from_date)
ORDER BY rider_rank;

SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(@to_date, @to_date)
ORDER BY rider_rank;

-- NULL or reversed dates must return no rows.
SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(NULL, @to_date)
ORDER BY rider_rank;

SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(@from_date, NULL)
ORDER BY rider_rank;

SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(NULL, NULL)
ORDER BY rider_rank;

SELECT
    rider_rank,
    rider_id,
    rider_name,
    completed_delivery_count
FROM dbo.TopRiders(@to_date, @from_date)
ORDER BY rider_rank;
GO
