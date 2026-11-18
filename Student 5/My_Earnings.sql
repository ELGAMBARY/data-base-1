CREATE OR ALTER FUNCTION dbo.My_Earnings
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
        r.rider_id,
        COUNT(so.suborder_id) AS completed_deliveries,
        CAST(COALESCE(SUM(so.delivery_fee), 0) AS DECIMAL(10, 2)) AS total_delivery_fees,
        CAST(COALESCE(SUM(so.delivery_fee), 0) * 0.80 AS DECIMAL(10, 2)) AS total_earnings
    FROM dbo.Rider AS r
    LEFT JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
        AND CAST(d.delivered_at AS DATE) BETWEEN @from_date AND @to_date
    LEFT JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
        AND so.status = 'Delivered'
    WHERE r.rider_id = @rider_id
        -- NULL or reversed date ranges must return no rows.
        AND @from_date <= @to_date
    GROUP BY r.rider_id
);
GO
