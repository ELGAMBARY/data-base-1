-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Use delivery IDs matching the cases below.
-- Successful calls use outer test transactions so their changes can be rolled back.
-- Rejection tests run standalone: the procedure rolls back its own transaction.
-- Case 18 is a separate, commented two-session test at the end of this file.
IF @@TRANCOUNT <> 0
    THROW 51000, 'Run these tests outside an existing transaction.', 1;

DECLARE @delivery_id INT;
DECLARE @order_id INT;
DECLARE @return_code INT;
DECLARE @started_at DATETIME;
DECLARE @assigned_at_before DATETIME;
DECLARE @delivered_at_before DATETIME;
DECLARE @tracking_time_before INT;
DECLARE @rider_rating_before INT;
DECLARE @rider_id_before INT;
DECLARE @missing_delivery_id INT = 0;

IF EXISTS (SELECT 1 FROM dbo.Delivery WHERE delivery_id = @missing_delivery_id)
    THROW 51000, 'Choose a missing delivery ID for test case 13.', 1;

BEGIN TRY
    -- Cases 1 to 4: delivery 301 must have an Assigned SubOrder.
    SET @delivery_id = 301;
    BEGIN TRANSACTION;

    SELECT
        @assigned_at_before = assigned_at,
        @delivered_at_before = delivered_at,
        @tracking_time_before = tracking_time,
        @rider_rating_before = rider_rating,
        @rider_id_before = rider_id
    FROM dbo.Delivery
    WHERE delivery_id = @delivery_id;

    SET @started_at = GETDATE();
    EXEC @return_code = dbo.Mark_Picked_Up @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'An Assigned delivery should return 0.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Delivery AS d
        INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
        INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
        WHERE d.delivery_id = @delivery_id
            AND so.status = 'Picked Up'
            AND d.picked_up_at BETWEEN @started_at AND GETDATE()
            AND o.status = 'In Progress'
    )
        THROW 51000, 'Pickup status, timestamp or parent order status is incorrect.', 1;

    -- Cases 14 to 16: EXCEPT also compares nullable values correctly.
    IF EXISTS (
        SELECT assigned_at, delivered_at, tracking_time, rider_rating, rider_id
        FROM dbo.Delivery
        WHERE delivery_id = @delivery_id
        EXCEPT
        SELECT @assigned_at_before, @delivered_at_before, @tracking_time_before,
            @rider_rating_before, @rider_id_before
    )
        THROW 51000, 'Pickup changed an unrelated Delivery field.', 1;

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    -- Case 5: delivery 302 belongs to an order with multiple SubOrders.
    SET @delivery_id = 302;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Picked_Up @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Pickup on a multi-SubOrder order should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'In Progress')
        THROW 51000, 'The multi-SubOrder order should be In Progress.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    -- Case 6: delivery 303 has other Placed SubOrders under the same order.
    SET @delivery_id = 303;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Picked_Up @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Pickup with Placed siblings should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'In Progress')
        THROW 51000, 'Placed siblings must not prevent In Progress.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    -- Case 7: delivery 304 has Cancelled siblings under the same order.
    SET @delivery_id = 304;
    BEGIN TRANSACTION;
    EXEC @return_code = dbo.Mark_Picked_Up @delivery_id;
    IF @return_code <> 0
        THROW 51000, 'Pickup with Cancelled siblings should return 0.', 1;

    SELECT @order_id = so.order_id
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    WHERE d.delivery_id = @delivery_id;

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE order_id = @order_id AND status = 'In Progress')
        THROW 51000, 'Cancelled siblings must not prevent In Progress.', 1;

    SELECT suborder_id, status FROM dbo.SubOrder WHERE order_id = @order_id ORDER BY suborder_id;
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    -- Case 17: compare this snapshot with the one after the rejected calls.
    -- IDs 305, 306, 307 and 308 must have the four statuses tested below.
    SELECT d.*, so.status AS suborder_status, o.status AS order_status
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
    WHERE d.delivery_id IN (305, 306, 307, 308)
    ORDER BY d.delivery_id;

    -- Case 8: Placed.
    EXEC @return_code = dbo.Mark_Picked_Up 305;
    IF @return_code <> -4
        THROW 51000, 'Placed should return -4.', 1;

    -- Case 9: already Picked Up.
    EXEC @return_code = dbo.Mark_Picked_Up 306;
    IF @return_code <> -4
        THROW 51000, 'Already Picked Up should return -4.', 1;

    -- Case 10: Delivered.
    EXEC @return_code = dbo.Mark_Picked_Up 307;
    IF @return_code <> -4
        THROW 51000, 'Delivered should return -4.', 1;

    -- Case 11: Cancelled.
    EXEC @return_code = dbo.Mark_Picked_Up 308;
    IF @return_code <> -4
        THROW 51000, 'Cancelled should return -4.', 1;

    -- Cases 12 and 13: NULL and missing delivery IDs.
    EXEC @return_code = dbo.Mark_Picked_Up NULL;
    IF @return_code <> -1
        THROW 51000, 'NULL delivery_id should return -1.', 1;

    EXEC @return_code = dbo.Mark_Picked_Up @missing_delivery_id;
    IF @return_code <> -1
        THROW 51000, 'Missing delivery_id should return -1.', 1;

    -- Case 17: these rows and all their fields must match the earlier snapshot.
    SELECT d.*, so.status AS suborder_status, o.status AS order_status
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
    WHERE d.delivery_id IN (305, 306, 307, 308)
    ORDER BY d.delivery_id;

    SELECT 'Ordinary return-code and pickup checks completed; compare the snapshots. Test changes were rolled back. Case 18 must be run separately.' AS test_result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/*
Case 18: manual two-session rollback test, without creating schema objects.
Use an Assigned delivery and the same delivery ID in both sessions.
Run each session block separately in fresh query sessions, not this whole comment.

Session A: hold the parent order lock until Session B finishes.

DECLARE @delivery_id INT = 301;
BEGIN TRANSACTION;
SELECT o.order_id
FROM dbo.Orders AS o WITH (UPDLOCK, HOLDLOCK)
INNER JOIN dbo.SubOrder AS so ON so.order_id = o.order_id
INNER JOIN dbo.Delivery AS d ON d.suborder_id = so.suborder_id
WHERE d.delivery_id = @delivery_id;

-- Leave this transaction open. After Session B finishes, run:
-- ROLLBACK TRANSACTION;

Session B: force the parent update to time out after the earlier updates.

DECLARE @delivery_id INT = 301;
DECLARE @return_code INT;

SELECT d.*, so.status AS suborder_status, o.status AS order_status
FROM dbo.Delivery AS d
INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
WHERE d.delivery_id = @delivery_id;

SET LOCK_TIMEOUT 1000;
EXEC @return_code = dbo.Mark_Picked_Up @delivery_id;
SET LOCK_TIMEOUT -1;

SELECT @return_code AS return_code, -1 AS expected_return_code;
SELECT @@TRANCOUNT AS transaction_count; -- Expect 0.

SELECT d.*, so.status AS suborder_status, o.status AS order_status
FROM dbo.Delivery AS d
INNER JOIN dbo.SubOrder AS so ON so.suborder_id = d.suborder_id
INNER JOIN dbo.Orders AS o ON o.order_id = so.order_id
WHERE d.delivery_id = @delivery_id;

The before/after rows must be identical: SubOrder must remain Assigned,
picked_up_at must retain its original value, and Orders.status must be unchanged.
Release Session A's lock with ROLLBACK TRANSACTION after inspecting Session B.
*/
