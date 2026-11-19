-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Use delivery IDs matching the cases below.
-- Successful calls use outer test transactions and are rolled back after checking.
-- Rejection tests run standalone because the procedure rolls back on rejection.
-- Case 22 is a separate, commented two-session test at the end of this file.
IF @@TRANCOUNT <> 0
    THROW 51000, 'Run these tests outside an existing transaction.', 1;

DECLARE @delivery_id INT;
DECLARE @order_id INT;
DECLARE @return_code INT;
DECLARE @started_at DATETIME;
DECLARE @assigned_at_before DATETIME;
DECLARE @picked_up_at_before DATETIME;
DECLARE @rider_rating_before INT;
DECLARE @rider_id_before INT;
DECLARE @suborder_id_before INT;
DECLARE @missing_delivery_id INT = 0;

IF EXISTS (SELECT 1 FROM dbo.Delivery WHERE delivery_id = @missing_delivery_id)
    THROW 51000, 'Choose a missing delivery ID for case 16.', 1;

-- IDs 401 to 405 and 412 must be Picked Up with valid, non-NULL pickup times.
IF (
    SELECT COUNT(*)
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id IN (401, 402, 403, 404, 405, 412)
        AND so.status = 'Picked Up'
        AND d.picked_up_at <= GETDATE()
) <> 6
    THROW 51000, 'Prepare the six successful delivery cases before running.', 1;

-- Prepare the four rejected statuses and the two invalid pickup timestamps.
IF (
    SELECT COUNT(*)
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE (d.delivery_id = 406 AND so.status = 'Assigned')
        OR (d.delivery_id = 407 AND so.status = 'Placed')
        OR (d.delivery_id = 408 AND so.status = 'Delivered')
        OR (d.delivery_id = 409 AND so.status = 'Cancelled')
        OR (d.delivery_id = 410 AND so.status = 'Picked Up' AND d.picked_up_at IS NULL)
        OR (d.delivery_id = 411 AND so.status = 'Picked Up' AND d.picked_up_at > DATEADD(DAY, 1, GETDATE()))
) <> 6
    THROW 51000, 'Prepare the six rejection cases before running.', 1;

BEGIN TRY
    -- Cases 1 to 6: delivery 401 belongs to an order with only one SubOrder.
    SET @delivery_id = 401;
    BEGIN TRANSACTION;

    SELECT
        @assigned_at_before = assigned_at,
        @picked_up_at_before = picked_up_at,
        @rider_rating_before = rider_rating,
        @rider_id_before = rider_id,
        @suborder_id_before = suborder_id
    FROM dbo.Delivery
    WHERE delivery_id = @delivery_id;

    SET @started_at = GETDATE();
    EXEC @return_code = dbo.Mark_Delivered @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'A valid Picked Up delivery should return 0.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Delivery AS d
        INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
        INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
        WHERE d.delivery_id = @delivery_id
            AND so.status = 'Delivered'
            AND d.delivered_at BETWEEN @started_at AND GETDATE()
            AND d.tracking_time = DATEDIFF(MINUTE, d.picked_up_at, d.delivered_at)
            AND o.status = 'Delivered'
    )
        THROW 51000, 'Delivery status, timestamp, tracking time or order status is incorrect.', 1;

    -- Case 5: expect int as the tracking_time column type.
    SELECT DATA_TYPE AS tracking_time_type
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'dbo'
        AND TABLE_NAME = 'Delivery'
        AND COLUMN_NAME = 'tracking_time';

    -- Cases 18 to 20: EXCEPT compares nullable values correctly as well.
    IF EXISTS (
        SELECT assigned_at, picked_up_at, rider_rating, rider_id, suborder_id
        FROM dbo.Delivery
        WHERE delivery_id = @delivery_id
        EXCEPT
        SELECT @assigned_at_before, @picked_up_at_before, @rider_rating_before,
            @rider_id_before, @suborder_id_before
    )
        THROW 51000, 'Mark_Delivered changed an unrelated Delivery field.', 1;

    SELECT d.*, so.status AS suborder_status, o.status AS order_status
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
    WHERE d.delivery_id = @delivery_id;

    ROLLBACK TRANSACTION;

    -- Case 7: delivery 402 has other SubOrders, all already Delivered.
    SET @delivery_id = 402;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Delivered @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Delivery with Delivered siblings should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'Delivered')
        THROW 51000, 'An order with all SubOrders Delivered should be Delivered.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    ROLLBACK TRANSACTION;

    -- Case 8: delivery 403 has another Assigned SubOrder.
    SET @delivery_id = 403;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Delivered @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Delivery with an Assigned sibling should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'In Progress')
        THROW 51000, 'An Assigned sibling should keep the order In Progress.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    ROLLBACK TRANSACTION;

    -- Case 9: delivery 404 has another Picked Up SubOrder.
    SET @delivery_id = 404;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Delivered @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Delivery with a Picked Up sibling should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'In Progress')
        THROW 51000, 'A Picked Up sibling should keep the order In Progress.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    ROLLBACK TRANSACTION;

    -- Case 10: delivery 405 has a Cancelled sibling; all other siblings are Delivered.
    SET @delivery_id = 405;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Delivered @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Delivery with a Cancelled sibling should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'Delivered')
        THROW 51000, 'Cancelled siblings must not prevent the order becoming Delivered.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    ROLLBACK TRANSACTION;

    -- Additional BR-11 example: delivery 412 has another Placed SubOrder.
    SET @delivery_id = 412;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Delivered @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Delivery with a Placed sibling should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'In Progress')
        THROW 51000, 'A Placed sibling should keep the order In Progress.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    ROLLBACK TRANSACTION;

    -- Case 21: compare this snapshot with the one after all rejected calls.
    SELECT d.*, so.status AS suborder_status, o.status AS order_status
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
    WHERE d.delivery_id IN (406, 407, 408, 409, 410, 411)
    ORDER BY d.delivery_id;

    -- Cases 11 to 14: each wrong status must return -4, even if pickup is NULL.
    EXEC @return_code = dbo.Mark_Delivered 406;
    IF @return_code <> -4
        THROW 51000, 'Assigned should return -4.', 1;

    EXEC @return_code = dbo.Mark_Delivered 407;
    IF @return_code <> -4
        THROW 51000, 'Placed should return -4.', 1;

    EXEC @return_code = dbo.Mark_Delivered 408;
    IF @return_code <> -4
        THROW 51000, 'Already Delivered should return -4.', 1;

    EXEC @return_code = dbo.Mark_Delivered 409;
    IF @return_code <> -4
        THROW 51000, 'Cancelled should return -4.', 1;

    -- Cases 15 and 16: NULL and missing delivery IDs.
    EXEC @return_code = dbo.Mark_Delivered NULL;
    IF @return_code <> -1
        THROW 51000, 'NULL delivery_id should return -1.', 1;

    EXEC @return_code = dbo.Mark_Delivered @missing_delivery_id;
    IF @return_code <> -1
        THROW 51000, 'Missing delivery_id should return -1.', 1;

    -- Case 17: Picked Up status but NULL picked_up_at.
    EXEC @return_code = dbo.Mark_Delivered 410;
    IF @return_code <> -1
        THROW 51000, 'NULL picked_up_at should return -1.', 1;

    -- Additional timestamp check: pickup is more than one day in the future.
    EXEC @return_code = dbo.Mark_Delivered 411;
    IF @return_code <> -1
        THROW 51000, 'Future picked_up_at should return -1.', 1;

    -- Case 21: all these rows must be identical to the earlier snapshot.
    SELECT d.*, so.status AS suborder_status, o.status AS order_status
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
    WHERE d.delivery_id IN (406, 407, 408, 409, 410, 411)
    ORDER BY d.delivery_id;

    SELECT 'Checks completed; compare rejection snapshots and confirm tracking_time_type is int. Successful test changes were rolled back. Run case 22 separately.' AS test_result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/*
Case 22: manual two-session rollback test, without creating schema objects.
Use a Picked Up delivery with a valid pickup timestamp and the same ID in both sessions.
Run each session block separately in fresh query sessions, not this whole comment.

Session A: hold the parent order lock until Session B finishes.

DECLARE @delivery_id INT = 401;
BEGIN TRANSACTION;
SELECT o.order_id
FROM dbo.Orders AS o WITH (UPDLOCK, HOLDLOCK)
INNER JOIN dbo.SubOrder AS so ON so.order_id = o.order_id
INNER JOIN dbo.Delivery AS d ON d.suborder_id = so.suborder_id
WHERE d.delivery_id = @delivery_id;

-- Leave this transaction open. After Session B finishes, run:
-- ROLLBACK TRANSACTION;

Session B: force the parent update to time out after the SubOrder and Delivery updates.

DECLARE @delivery_id INT = 401;
DECLARE @return_code INT;

SELECT d.*, so.status AS suborder_status, o.status AS order_status
FROM dbo.Delivery AS d
INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
WHERE d.delivery_id = @delivery_id;

SET LOCK_TIMEOUT 1000;
EXEC @return_code = dbo.Mark_Delivered @delivery_id;
SET LOCK_TIMEOUT -1;

SELECT @return_code AS return_code, -1 AS expected_return_code;
SELECT @@TRANCOUNT AS transaction_count; -- Expect 0.

SELECT d.*, so.status AS suborder_status, o.status AS order_status
FROM dbo.Delivery AS d
INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
WHERE d.delivery_id = @delivery_id;

The before/after rows must match: SubOrder remains Picked Up, delivered_at and
tracking_time retain their original values, and Orders.status stays unchanged.
Release Session A's lock with ROLLBACK TRANSACTION after inspecting Session B.
*/
