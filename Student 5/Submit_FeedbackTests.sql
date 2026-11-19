-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Requires an unrated Delivered SubOrder and one SubOrder in each other status.
-- Test inserts are rolled back. SQL Server may still consume an IDENTITY value.
IF @@TRANCOUNT <> 0
    THROW 51000, 'Run these tests outside an existing transaction.', 1;

DECLARE @delivered_id INT;
DECLARE @placed_id INT;
DECLARE @assigned_id INT;
DECLARE @picked_up_id INT;
DECLARE @cancelled_id INT;
DECLARE @return_code INT;
DECLARE @feedback_count INT;
DECLARE @started_at DATETIME;
DECLARE @valid_headline VARCHAR(100) = '  Good delivery  ';
DECLARE @blank_headline VARCHAR(100) = CHAR(9) + CHAR(10) + CHAR(11)
    + CHAR(12) + CHAR(13) + ' ' + CHAR(160);

SELECT TOP (1) @delivered_id = so.suborder_id
FROM dbo.SubOrder AS so
WHERE so.status = 'Delivered'
    AND NOT EXISTS (
        SELECT 1
        FROM dbo.Feedback AS f
        WHERE f.suborder_id = so.suborder_id
    )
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

IF @delivered_id IS NULL OR @placed_id IS NULL OR @assigned_id IS NULL
    OR @picked_up_id IS NULL OR @cancelled_id IS NULL
    THROW 51000, 'Required SubOrder test cases are missing. No records were changed.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT @feedback_count = COUNT(*) FROM dbo.Feedback;
    SET @started_at = GETDATE();

    -- Cases 1 and 11: valid feedback, including a NULL description.
    EXEC @return_code = dbo.Submit_Feedback
        @suborder_id = @delivered_id,
        @headline = @valid_headline,
        @description = NULL,
        @rating = 5;

    IF @return_code <> 0
        THROW 51000, 'Valid feedback should return 0.', 1;

    IF (SELECT COUNT(*) FROM dbo.Feedback) <> @feedback_count + 1
        THROW 51000, 'Exactly one feedback should be inserted.', 1;

    -- Case 13: SQL Server must supply the feedback date.
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Feedback
        WHERE suborder_id = @delivered_id
            AND headline = @valid_headline
            AND DATALENGTH(headline) = DATALENGTH(@valid_headline)
            AND description IS NULL
            AND rating = 5
            AND feedback_date BETWEEN @started_at AND GETDATE()
    )
        THROW 51000, 'Stored feedback values or the default feedback date are incorrect.', 1;

    -- Cases 2 to 5: reject every non-Delivered status.
    EXEC @return_code = dbo.Submit_Feedback @placed_id, 'Test', NULL, 3;
    IF @return_code <> -4
        THROW 51000, 'Placed SubOrder should return -4.', 1;

    EXEC @return_code = dbo.Submit_Feedback @assigned_id, 'Test', NULL, 3;
    IF @return_code <> -4
        THROW 51000, 'Assigned SubOrder should return -4.', 1;

    EXEC @return_code = dbo.Submit_Feedback @picked_up_id, 'Test', NULL, 3;
    IF @return_code <> -4
        THROW 51000, 'Picked Up SubOrder should return -4.', 1;

    EXEC @return_code = dbo.Submit_Feedback @cancelled_id, 'Test', NULL, 3;
    IF @return_code <> -4
        THROW 51000, 'Cancelled SubOrder should return -4.', 1;

    -- Case 6: a second feedback for the same SubOrder is rejected.
    EXEC @return_code = dbo.Submit_Feedback @delivered_id, 'Duplicate', 'Test', 1;
    IF @return_code <> -2
        THROW 51000, 'Duplicate feedback should return -2.', 1;

    -- Cases 7 to 9: invalid ratings are rejected before duplicate checks.
    EXEC @return_code = dbo.Submit_Feedback @delivered_id, 'Test', NULL, 0;
    IF @return_code <> -1
        THROW 51000, 'Rating below 1 should return -1.', 1;

    EXEC @return_code = dbo.Submit_Feedback @delivered_id, 'Test', NULL, 6;
    IF @return_code <> -1
        THROW 51000, 'Rating above 5 should return -1.', 1;

    EXEC @return_code = dbo.Submit_Feedback @delivered_id, 'Test', NULL, NULL;
    IF @return_code <> -1
        THROW 51000, 'NULL rating should return -1.', 1;

    -- Case 10: NULL, empty and whitespace-only headlines are rejected.
    EXEC @return_code = dbo.Submit_Feedback @delivered_id, NULL, NULL, 3;
    IF @return_code <> -1
        THROW 51000, 'NULL headline should return -1.', 1;

    EXEC @return_code = dbo.Submit_Feedback @delivered_id, '', NULL, 3;
    IF @return_code <> -1
        THROW 51000, 'Empty headline should return -1.', 1;

    EXEC @return_code = dbo.Submit_Feedback @delivered_id, '   ', NULL, 3;
    IF @return_code <> -1
        THROW 51000, 'Spaces-only headline should return -1.', 1;

    EXEC @return_code = dbo.Submit_Feedback @delivered_id, @blank_headline, NULL, 3;
    IF @return_code <> -1
        THROW 51000, 'Whitespace-only headline should return -1.', 1;

    -- Case 12: all rejected calls must leave the feedback records unchanged.
    IF (SELECT COUNT(*) FROM dbo.Feedback) <> @feedback_count + 1
        THROW 51000, 'Rejected feedback changed the number of feedback records.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Feedback
        WHERE suborder_id = @delivered_id
            AND headline = @valid_headline
            AND DATALENGTH(headline) = DATALENGTH(@valid_headline)
            AND description IS NULL
            AND rating = 5
            AND feedback_date BETWEEN @started_at AND GETDATE()
    )
        THROW 51000, 'A rejected call changed the accepted feedback.', 1;

    ROLLBACK TRANSACTION;

    SELECT 'All Submit_Feedback tests passed; test inserts were rolled back.' AS test_result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
