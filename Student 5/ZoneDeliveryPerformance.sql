-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.ZoneDeliveryPerformance
AS
SELECT
    z.zone_id,
    z.zone_name,
    COUNT(CASE WHEN so.status = 'Delivered' THEN d.delivery_id END) AS delivery_count,
    AVG(CASE
        WHEN so.status = 'Delivered' THEN CAST(d.tracking_time AS DECIMAL(18, 2))
    END) AS avg_tracking_time
FROM dbo.Zone AS z
LEFT JOIN dbo.Orders AS o
    ON o.zone_id = z.zone_id
LEFT JOIN dbo.SubOrder AS so
    ON so.order_id = o.order_id
LEFT JOIN dbo.Delivery AS d
    ON d.suborder_id = so.suborder_id
GROUP BY
    z.zone_id,
    z.zone_name;
GO
