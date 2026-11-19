-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Requires two unrated Delivered deliveries, all four other SubOrder statuses,
-- and a Delivered SubOrder without a Delivery. Test updates are rolled back.
IF @@TRANCOUNT <> 0
    THROW 51000, 'Run these tests outside an existing transaction.', 1;

DECLARE @rating_five_id INT;
DECLARE @rating_one_id INT;
DECLARE @placed_id INT;
DECLARE @assigned_id INT;
DECLARE @picked_up_id INT;
DECLARE @cancelled_id INT;
DECLARE @without_delivery_id INT;
DECLARE @return_code INT;
DECLARE @delivery_count INT;

SELECT TOP (1) @rating_five_id = so.suborder_id
FROM dbo.SubOrder AS so
INNER JOIN dbo.Delivery AS d
    ON d.suborder_id = so.suborder_id
WHERE so.status = 'Delivered'
    AND d.rider_rating IS NULL
ORDER BY so.suborder_id;

SELECT TOP (1) @rating_one_id = so.suborder_id
FROM dbo.SubOrder AS so
INNER JOIN dbo.Delivery AS d
    ON d.suborder_id = so.suborder_id
WHERE so.status = 'Delivered'
    AND d.rider_rating IS NULL
    AND so.suborder_id <> @rating_five_id
ORDER BY so.suborder_id;

SELECT TOP (1) @placed_id = suborder_id
FROM dbo.SubOrder
WHERE status = 'Placed'
ORDER BY suborder_id;

SELECT TOP (1) @assigned_id = suborder_id
FROM dbo.SubOrder
WHERE status = 'Assigned'
ORDER BY suborder_id;

SELECT TOP (1) @picked_up_id = suborder_id
FROM dbo.SubOrder
WHERE status = 'Picked Up'
ORDER BY suborder_id;

SELECT TOP (1) @cancelled_id = suborder_id
FROM dbo.SubOrder
WHERE status = 'Cancelled'
ORDER BY suborder_id;

SELECT TOP (1) @without_delivery_id = so.suborder_id
FROM dbo.SubOrder AS so
WHERE so.status = 'Delivered'
    AND NOT EXISTS (
        SELECT 1
        FROM dbo.Delivery AS d
        WHERE d.suborder_id = so.suborder_id
    )
ORDER BY so.suborder_id;

IF @rating_five_id IS NULL OR @rating_one_id IS NULL OR @placed_id IS NULL
    OR @assigned_id IS NULL OR @picked_up_id IS NULL OR @cancelled_id IS NULL
    OR @without_delivery_id IS NULL
    THROW 51000, 'Required test cases are missing. No records were changed.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT @delivery_count = COUNT(*) FROM dbo.Delivery;

    -- Before successful calls: only the two selected rider_rating values may change.
    SELECT * FROM dbo.Delivery ORDER BY delivery_id;
    SELECT * FROM dbo.SubOrder ORDER BY suborder_id;

    -- Cases 1 and 2: both ends of the valid rating range are accepted.
    EXEC @return_code = dbo.Rate_Rider @rating_five_id, 5;
    IF @return_code <> 0
        THROW 51000, 'A valid rating of 5 should return 0.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Delivery
        WHERE suborder_id = @rating_five_id AND rider_rating = 5
    )
        THROW 51000, 'Rating 5 was not stored.', 1;

    EXEC @return_code = dbo.Rate_Rider @rating_one_id, 1;
    IF @return_code <> 0
        THROW 51000, 'A valid rating of 1 should return 0.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Delivery
        WHERE suborder_id = @rating_one_id AND rider_rating = 1
    )
        THROW 51000, 'Rating 1 was not stored.', 1;

    -- Case 14: compare these records with the snapshots after all rejected calls.
    SELECT * FROM dbo.Delivery ORDER BY delivery_id;
    SELECT * FROM dbo.SubOrder ORDER BY suborder_id;

    -- Cases 3 and 13: repeat ratings must not overwrite either stored value.
    EXEC @return_code = dbo.Rate_Rider @rating_five_id, 1;
    IF @return_code <> -2
        THROW 51000, 'A repeated rating should return -2.', 1;

    EXEC @return_code = dbo.Rate_Rider @rating_one_id, 5;
    IF @return_code <> -2
        THROW 51000, 'A repeated rating should return -2.', 1;

    -- Cases 4 to 7: only Delivered SubOrders may be rated.
    EXEC @return_code = dbo.Rate_Rider @placed_id, 3;
    IF @return_code <> -4
        THROW 51000, 'Placed SubOrder should return -4.', 1;

    EXEC @return_code = dbo.Rate_Rider @assigned_id, 3;
    IF @return_code <> -4
        THROW 51000, 'Assigned SubOrder should return -4.', 1;

    EXEC @return_code = dbo.Rate_Rider @picked_up_id, 3;
    IF @return_code <> -4
        THROW 51000, 'Picked Up SubOrder should return -4.', 1;

    EXEC @return_code = dbo.Rate_Rider @cancelled_id, 3;
    IF @return_code <> -4
        THROW 51000, 'Cancelled SubOrder should return -4.', 1;

    -- Cases 8 to 11: reject invalid or NULL inputs.
    EXEC @return_code = dbo.Rate_Rider @rating_five_id, 0;
    IF @return_code <> -1
        THROW 51000, 'Rating 0 should return -1.', 1;

    EXEC @return_code = dbo.Rate_Rider @rating_five_id, 6;
    IF @return_code <> -1
        THROW 51000, 'Rating 6 should return -1.', 1;

    EXEC @return_code = dbo.Rate_Rider @rating_five_id, NULL;
    IF @return_code <> -1
        THROW 51000, 'NULL rating should return -1.', 1;

    EXEC @return_code = dbo.Rate_Rider NULL, 3;
    IF @return_code <> -1
        THROW 51000, 'NULL suborder_id should return -1.', 1;

    -- Case 12: a Delivered SubOrder still needs an existing Delivery record.
    EXEC @return_code = dbo.Rate_Rider @without_delivery_id, 3;
    IF @return_code <> -9
        THROW 51000, 'A missing Delivery should return -9.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Delivery
        WHERE suborder_id = @rating_five_id AND rider_rating = 5
    ) OR NOT EXISTS (
        SELECT 1 FROM dbo.Delivery
        WHERE suborder_id = @rating_one_id AND rider_rating = 1
    )
        THROW 51000, 'An existing rating was changed.', 1;

    IF (SELECT COUNT(*) FROM dbo.Delivery) <> @delivery_count
        THROW 51000, 'The number of Delivery records changed.', 1;

    -- These snapshots must match those immediately before the rejected calls.
    SELECT * FROM dbo.Delivery ORDER BY delivery_id;
    SELECT * FROM dbo.SubOrder ORDER BY suborder_id;

    ROLLBACK TRANSACTION;

    SELECT 'Return-code and rating checks passed. Compare the snapshots for unchanged records and timestamps. Test updates were rolled back.' AS test_result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
