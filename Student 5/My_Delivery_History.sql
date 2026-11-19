-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.My_Delivery_History
(
    @rider_id INT,
    @from_date DATE,
    @to_date DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        d.delivery_id,
        so.order_id,
        b.name AS business_name,
        so.status AS status,
        d.assigned_at,
        d.picked_up_at,
        d.delivered_at,
        d.tracking_time
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Business AS b
        ON b.business_id = so.business_id
    WHERE d.rider_id = @rider_id
        AND so.status IN ('Delivered', 'Cancelled')
        AND CAST(d.assigned_at AS DATE) BETWEEN @from_date AND @to_date
);
GO
