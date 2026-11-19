-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.BusinessFeedbackOverview
(
    @business_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        AVG(CAST(f.rating AS DECIMAL(10, 2))) AS avg_rating,
        COUNT(f.feedback_id) AS number_of_feedbacks,
        SUM(CASE WHEN f.rating = 5 THEN 1 ELSE 0 END) AS five_star,
        SUM(CASE WHEN f.rating = 4 THEN 1 ELSE 0 END) AS four_star,
        SUM(CASE WHEN f.rating = 3 THEN 1 ELSE 0 END) AS three_star,
        SUM(CASE WHEN f.rating = 2 THEN 1 ELSE 0 END) AS two_star,
        SUM(CASE WHEN f.rating = 1 THEN 1 ELSE 0 END) AS one_star
    FROM dbo.Business AS b
    LEFT JOIN dbo.SubOrder AS so
        ON so.business_id = b.business_id
    LEFT JOIN dbo.Feedback AS f
        ON f.suborder_id = so.suborder_id
    WHERE b.business_id = @business_id
    -- Group by business so NULL or unknown IDs return no rows.
    GROUP BY b.business_id
);
GO
