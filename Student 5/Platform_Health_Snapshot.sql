-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.Platform_Health_Snapshot()
RETURNS TABLE
AS
RETURN
(
    SELECT
        (
            SELECT COUNT(*)
            FROM dbo.Business AS b
            WHERE b.status = 'Active'
        ) AS active_businesses,
        (
            SELECT COUNT(*)
            FROM dbo.Rider AS r
            INNER JOIN dbo.Users AS u
                ON u.user_id = r.rider_id
            WHERE r.is_available = 1
                AND u.account_status = 'Active'
        ) AS available_riders,
        (
            SELECT COUNT(*)
            FROM dbo.Orders AS o
            WHERE CAST(o.order_date AS DATE) = CAST(GETDATE() AS DATE)
        ) AS orders_today,
        (
            SELECT AVG(CAST(d.tracking_time AS DECIMAL(12, 2)))
            FROM dbo.Delivery AS d
            INNER JOIN dbo.SubOrder AS so
                ON so.suborder_id = d.suborder_id
            WHERE so.status = 'Delivered'
                AND CAST(d.delivered_at AS DATE) = CAST(GETDATE() AS DATE)
        ) AS avg_delivery_time_today,
        (
            SELECT COUNT(*)
            FROM dbo.Feedback AS f
            WHERE f.rating <= 2
                AND CAST(f.feedback_date AS DATE) = CAST(GETDATE() AS DATE)
        ) AS low_ratings_today
);
GO
