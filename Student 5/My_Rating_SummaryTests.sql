-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Replace rider IDs 601-611 to match each case.
-- Output order: avg_rating, ratings_count, five_star, four_star, three_star, two_star, one_star.
DECLARE @missing_rider_id INT = 0;

IF EXISTS (SELECT 1 FROM dbo.Rider WHERE rider_id = @missing_rider_id)
    THROW 51000, 'Choose a nonexistent rider ID for case 14.', 1;

-- Case 1: existing rider 601 has no deliveries.
-- Expect one row: NULL, 0, 0, 0, 0, 0, 0.
SELECT * FROM dbo.My_Rating_Summary(601);

-- Case 2: rider 602 has deliveries, all with NULL rider_rating.
-- Expect one row: NULL, 0, 0, 0, 0, 0, 0.
SELECT * FROM dbo.My_Rating_Summary(602);

-- Case 3: rider 603 has exactly one rating, 5.
-- Expect one row: 5.00, 1, 1, 0, 0, 0, 0.
SELECT * FROM dbo.My_Rating_Summary(603);

-- Case 4: rider 604 has exactly one rating, 1.
-- Expect one row: 1.00, 1, 0, 0, 0, 0, 1.
SELECT * FROM dbo.My_Rating_Summary(604);

-- Case 5: rider 605 has ratings 5, 3 and 1.
-- Expect one row: 3.00, 3, 1, 0, 1, 0, 1.
SELECT * FROM dbo.My_Rating_Summary(605);

-- Case 6: rider 606 has three ratings, all 5.
-- Expect one row: 5.00, 3, 3, 0, 0, 0, 0.
SELECT * FROM dbo.My_Rating_Summary(606);

-- Case 7: rider 607 has one rating at each star level: 1, 2, 3, 4 and 5.
-- Expect one row: 3.00, 5, 1, 1, 1, 1, 1.
SELECT * FROM dbo.My_Rating_Summary(607);

-- Case 8: rider 608 has ratings 5, 4, NULL and NULL.
-- Expect one row: 4.50, 2, 1, 1, 0, 0, 0. Unrated deliveries must not count.
SELECT * FROM dbo.My_Rating_Summary(608);

-- Case 9: rider 609 has ratings 3 and 4.
-- Expect one row: 3.50, 2, 0, 1, 1, 0, 0. The average must retain its fraction.
SELECT * FROM dbo.My_Rating_Summary(609);

-- Case 10: rider 610 has is_available = 0 and ratings 2 and 4.
-- Expect one row: 3.00, 2, 0, 1, 0, 1, 0.
SELECT * FROM dbo.My_Rating_Summary(610);

-- Case 11: rider 611 has an inactive Users account and ratings 1 and 3.
-- Expect one row: 2.00, 2, 0, 0, 1, 0, 1.
SELECT * FROM dbo.My_Rating_Summary(611);

-- Case 12: expect matching_summary_rows = 1 for each unrated rider.
SELECT COUNT(*) AS matching_summary_rows
FROM dbo.My_Rating_Summary(601)
WHERE avg_rating IS NULL
    AND ratings_count = 0
    AND five_star = 0
    AND four_star = 0
    AND three_star = 0
    AND two_star = 0
    AND one_star = 0;

SELECT COUNT(*) AS matching_summary_rows
FROM dbo.My_Rating_Summary(602)
WHERE avg_rating IS NULL
    AND ratings_count = 0
    AND five_star = 0
    AND four_star = 0
    AND three_star = 0
    AND two_star = 0
    AND one_star = 0;

-- Case 13: NULL rider_id; expect an empty table.
SELECT * FROM dbo.My_Rating_Summary(NULL);

-- Case 14: nonexistent rider_id; expect an empty table.
SELECT * FROM dbo.My_Rating_Summary(@missing_rider_id);

-- Case 15: both count columns must equal 5, with counts_match = 1.
SELECT
    ratings_count,
    five_star + four_star + three_star + two_star + one_star AS star_count_total,
    CASE
        WHEN ratings_count = five_star + four_star + three_star + two_star + one_star
            THEN 1
        ELSE 0
    END AS counts_match
FROM dbo.My_Rating_Summary(607);

-- Case 16: expect summary_row_count = 1 for both existing riders.
SELECT COUNT(*) AS summary_row_count
FROM dbo.My_Rating_Summary(601);

SELECT COUNT(*) AS summary_row_count
FROM dbo.My_Rating_Summary(605);
GO
