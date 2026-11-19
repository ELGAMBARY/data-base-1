-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.BusinessRatingsSummary
AS
SELECT
    business.business_id,
    business.[name] AS business_name,
    AVG(CAST(feedback.rating AS DECIMAL(10, 2))) AS avg_rating,
    COUNT(feedback.feedback_id) AS ratings_count
FROM dbo.Business AS business
LEFT JOIN dbo.SubOrder AS sub_order
    ON sub_order.business_id = business.business_id
LEFT JOIN dbo.Feedback AS feedback
    ON feedback.suborder_id = sub_order.suborder_id
GROUP BY
    business.business_id,
    business.[name];
GO

SELECT
    business_id,
    business_name,
    avg_rating,
    ratings_count
FROM dbo.BusinessRatingsSummary
ORDER BY business_id;
GO
