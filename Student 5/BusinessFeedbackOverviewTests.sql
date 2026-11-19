-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Choose an existing business for each data scenario.
DECLARE @business_id INT = 1;

SELECT
    avg_rating,
    number_of_feedbacks,
    five_star,
    four_star,
    three_star,
    two_star,
    one_star
FROM dbo.BusinessFeedbackOverview(@business_id);

-- Inspect the source data, including business and suborder statuses.
SELECT
    b.business_id,
    b.name AS business_name,
    b.status AS business_status,
    so.suborder_id,
    so.status AS suborder_status,
    f.feedback_id,
    f.rating
FROM dbo.Business AS b
LEFT JOIN dbo.SubOrder AS so
    ON so.business_id = b.business_id
LEFT JOIN dbo.Feedback AS f
    ON f.suborder_id = so.suborder_id
WHERE b.business_id = @business_id
ORDER BY
    so.suborder_id,
    f.feedback_id;

-- These two counts must be equal.
SELECT
    number_of_feedbacks,
    five_star + four_star + three_star + two_star + one_star AS star_total
FROM dbo.BusinessFeedbackOverview(@business_id);

-- NULL input must return no rows.
SELECT
    avg_rating,
    number_of_feedbacks,
    five_star,
    four_star,
    three_star,
    two_star,
    one_star
FROM dbo.BusinessFeedbackOverview(NULL);
GO
