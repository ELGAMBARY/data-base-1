-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.My_Rating_Summary
(
    @rider_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        AVG(CAST(d.rider_rating AS DECIMAL(10, 2))) AS avg_rating,
        COUNT(d.rider_rating) AS ratings_count,
        SUM(CASE WHEN d.rider_rating = 5 THEN 1 ELSE 0 END) AS five_star,
        SUM(CASE WHEN d.rider_rating = 4 THEN 1 ELSE 0 END) AS four_star,
        SUM(CASE WHEN d.rider_rating = 3 THEN 1 ELSE 0 END) AS three_star,
        SUM(CASE WHEN d.rider_rating = 2 THEN 1 ELSE 0 END) AS two_star,
        SUM(CASE WHEN d.rider_rating = 1 THEN 1 ELSE 0 END) AS one_star
    FROM dbo.Rider AS r
    LEFT JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
    WHERE r.rider_id = @rider_id
    -- Group by rider so NULL or unknown IDs return no rows.
    GROUP BY r.rider_id
);
GO
