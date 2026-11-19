-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

SELECT
    zone_id,
    zone_name,
    delivery_count,
    avg_tracking_time
FROM dbo.ZoneDeliveryPerformance
ORDER BY zone_id;
GO

-- Compare the summary with source data, including riders assigned to other zones.
SELECT
    z.zone_id,
    z.zone_name,
    o.order_id,
    so.suborder_id,
    so.status AS suborder_status,
    d.delivery_id,
    d.tracking_time,
    r.zone_id AS rider_zone_id
FROM dbo.Zone AS z
LEFT JOIN dbo.Orders AS o
    ON o.zone_id = z.zone_id
LEFT JOIN dbo.SubOrder AS so
    ON so.order_id = o.order_id
LEFT JOIN dbo.Delivery AS d
    ON d.suborder_id = so.suborder_id
LEFT JOIN dbo.Rider AS r
    ON r.rider_id = d.rider_id
ORDER BY
    z.zone_id,
    o.order_id,
    so.suborder_id;
GO
