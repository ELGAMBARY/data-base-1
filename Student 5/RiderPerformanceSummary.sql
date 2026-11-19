-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.RiderPerformanceSummary
AS
SELECT
    r.rider_id,
    u.first_name + ' ' + u.last_name AS rider_name,
    z.zone_name,
    COUNT(CASE WHEN so.status = 'Delivered' THEN d.delivery_id END) AS completed_deliveries,
    AVG(CASE
        WHEN so.status = 'Delivered' THEN CAST(d.rider_rating AS DECIMAL(10, 2))
    END) AS avg_rating
FROM dbo.Rider AS r
INNER JOIN dbo.Users AS u
    ON u.user_id = r.rider_id
LEFT JOIN dbo.Zone AS z
    ON z.zone_id = r.zone_id
LEFT JOIN dbo.Delivery AS d
    ON d.rider_id = r.rider_id
LEFT JOIN dbo.SubOrder AS so
    ON so.suborder_id = d.suborder_id
GROUP BY
    r.rider_id,
    u.first_name,
    u.last_name,
    z.zone_name;
GO

SELECT
    rider_id,
    rider_name,
    zone_name,
    completed_deliveries,
    avg_rating
FROM dbo.RiderPerformanceSummary
ORDER BY rider_id;
GO
