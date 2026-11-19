-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.TopRiders
(
    @from_date DATE,
    @to_date DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        ROW_NUMBER() OVER (
            ORDER BY COUNT(d.delivery_id) DESC, r.rider_id ASC
        ) AS rider_rank,
        r.rider_id,
        u.first_name + ' ' + u.last_name AS rider_name,
        COUNT(d.delivery_id) AS completed_delivery_count
    FROM dbo.Rider AS r
    INNER JOIN dbo.Users AS u
        ON u.user_id = r.rider_id
    INNER JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
    INNER JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
    WHERE so.status = 'Delivered'
        AND CAST(d.delivered_at AS DATE) BETWEEN @from_date AND @to_date
    GROUP BY
        r.rider_id,
        u.first_name,
        u.last_name
    ORDER BY
        completed_delivery_count DESC,
        r.rider_id ASC
);
GO
