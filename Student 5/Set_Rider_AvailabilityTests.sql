-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Run later in the project database; this script has not been executed.
-- Requires an available rider with an assigned delivery, an unavailable rider,
-- an unrelated rider, and an existing user who is not a rider.
-- Test availability changes are rolled back.
IF @@TRANCOUNT <> 0
    THROW 51000, 'Run these tests outside an existing transaction.', 1;

DECLARE @available_rider_id INT;
DECLARE @unavailable_rider_id INT;
DECLARE @non_rider_user_id INT;
DECLARE @return_code INT;

SELECT TOP (1) @available_rider_id = r.rider_id
FROM dbo.Rider AS r
WHERE r.is_available = 1
    AND EXISTS (
        SELECT 1
        FROM dbo.Delivery AS d
        WHERE d.rider_id = r.rider_id
            AND d.delivered_at IS NULL
    )
ORDER BY r.rider_id;

SELECT TOP (1) @unavailable_rider_id = rider_id
FROM dbo.Rider
WHERE is_available = 0
ORDER BY rider_id;

SELECT TOP (1) @non_rider_user_id = u.user_id
FROM dbo.Users AS u
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Rider AS r
    WHERE r.rider_id = u.user_id
)
ORDER BY u.user_id;

IF @available_rider_id IS NULL OR @unavailable_rider_id IS NULL
    OR @non_rider_user_id IS NULL
    THROW 51000, 'Required test cases are missing. No records were changed.', 1;

IF NOT EXISTS (
    SELECT 1
    FROM dbo.Rider
    WHERE rider_id NOT IN (@available_rider_id, @unavailable_rider_id)
)
    THROW 51000, 'An unrelated rider is needed for test case 10.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Cases 8 to 10: compare these snapshots with those after all calls.
    SELECT * FROM dbo.Delivery ORDER BY delivery_id;
    SELECT suborder_id, status FROM dbo.SubOrder ORDER BY suborder_id;
    SELECT *
    FROM dbo.Rider
    WHERE rider_id NOT IN (@available_rider_id, @unavailable_rider_id)
    ORDER BY rider_id;

    -- Case 1: available to unavailable, while keeping assigned deliveries.
    EXEC @return_code = dbo.Set_Rider_Availability @available_rider_id, 0;
    IF @return_code <> 0
        THROW 51000, 'Changing an available rider to unavailable should return 0.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Rider
        WHERE rider_id = @available_rider_id AND is_available = 0
    )
        THROW 51000, 'The rider was not set to unavailable.', 1;

    -- Case 4: already unavailable requests unavailable again.
    EXEC @return_code = dbo.Set_Rider_Availability @available_rider_id, 0;
    IF @return_code <> 0
        THROW 51000, 'An already unavailable rider requesting 0 should return 0.', 1;

    -- Case 2: unavailable to available.
    EXEC @return_code = dbo.Set_Rider_Availability @unavailable_rider_id, 1;
    IF @return_code <> 0
        THROW 51000, 'Changing an unavailable rider to available should return 0.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Rider
        WHERE rider_id = @unavailable_rider_id AND is_available = 1
    )
        THROW 51000, 'The rider was not set to available.', 1;

    -- Case 3: already available requests available again.
    EXEC @return_code = dbo.Set_Rider_Availability @unavailable_rider_id, 1;
    IF @return_code <> 0
        THROW 51000, 'An already available rider requesting 1 should return 0.', 1;

    -- Cases 5 and 6: NULL inputs.
    EXEC @return_code = dbo.Set_Rider_Availability NULL, 1;
    IF @return_code <> -1
        THROW 51000, 'NULL rider_id should return -1.', 1;

    EXEC @return_code = dbo.Set_Rider_Availability @available_rider_id, NULL;
    IF @return_code <> -1
        THROW 51000, 'NULL is_available should return -1.', 1;

    -- Case 7: an existing user who is not a rider.
    EXEC @return_code = dbo.Set_Rider_Availability @non_rider_user_id, 1;
    IF @return_code <> -3
        THROW 51000, 'An existing non-rider user should return -3.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Rider
        WHERE rider_id = @available_rider_id AND is_available = 0
    ) OR NOT EXISTS (
        SELECT 1 FROM dbo.Rider
        WHERE rider_id = @unavailable_rider_id AND is_available = 1
    )
        THROW 51000, 'A repeated or rejected call changed the expected availability.', 1;

    -- Cases 8 to 10: all three result sets must match their earlier snapshots.
    SELECT * FROM dbo.Delivery ORDER BY delivery_id;
    SELECT suborder_id, status FROM dbo.SubOrder ORDER BY suborder_id;
    SELECT *
    FROM dbo.Rider
    WHERE rider_id NOT IN (@available_rider_id, @unavailable_rider_id)
    ORDER BY rider_id;

    ROLLBACK TRANSACTION;

    SELECT 'Return-code and availability checks passed. Compare snapshots for unchanged deliveries, suborder statuses and unrelated riders. Test changes were rolled back.' AS test_result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
