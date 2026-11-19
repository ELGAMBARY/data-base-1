-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER PROCEDURE dbo.Mark_Delivered
    @delivery_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @delivery_id IS NULL
    BEGIN
        RETURN -1;
    END;

    DECLARE @transaction_count INT = @@TRANCOUNT;
    DECLARE @savepoint_created BIT = 0;
    DECLARE @suborder_id INT;
    DECLARE @order_id INT;
    DECLARE @suborder_status VARCHAR(20);
    DECLARE @picked_up_at DATETIME;
    DECLARE @delivered_at DATETIME;

    BEGIN TRY
        IF XACT_STATE() = -1
            RETURN -1;

        IF @transaction_count = 0
            BEGIN TRANSACTION;
        ELSE
        BEGIN
            SAVE TRANSACTION MarkDeliveredSave;
            SET @savepoint_created = 1;
        END;

        SELECT
            @suborder_id = d.suborder_id,
            @order_id = so.order_id,
            @suborder_status = so.status,
            @picked_up_at = d.picked_up_at
        FROM dbo.Delivery AS d
        INNER JOIN dbo.SubOrder AS so
            ON so.suborder_id = d.suborder_id
        WHERE d.delivery_id = @delivery_id;

        IF @suborder_id IS NULL
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkDeliveredSave;
            RETURN -1;
        END;

        IF @suborder_status <> 'Picked Up'
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkDeliveredSave;
            RETURN -4;
        END;

        SET @delivered_at = GETDATE();

        IF @picked_up_at IS NULL OR @picked_up_at > @delivered_at
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkDeliveredSave;
            RETURN -1;
        END;

        UPDATE dbo.SubOrder
        SET status = 'Delivered'
        WHERE suborder_id = @suborder_id
            AND status = 'Picked Up';

        IF @@ROWCOUNT <> 1
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkDeliveredSave;
            RETURN -4;
        END;

        UPDATE dbo.Delivery
        SET delivered_at = @delivered_at,
            tracking_time = DATEDIFF(MINUTE, @picked_up_at, @delivered_at)
        WHERE delivery_id = @delivery_id
            AND suborder_id = @suborder_id;

        IF @@ROWCOUNT <> 1
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkDeliveredSave;
            RETURN -1;
        END;

        -- BR-11: apply the parent order status priorities in order.
        UPDATE dbo.Orders
        SET status = CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status <> 'Cancelled'
            ) THEN 'Cancelled'
            WHEN NOT EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status NOT IN ('Cancelled', 'Delivered')
            ) THEN 'Delivered'
            WHEN EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status IN ('Picked Up', 'Delivered')
            ) THEN 'In Progress'
            ELSE 'Placed'
        END
        WHERE order_id = @order_id;

        IF @@ROWCOUNT <> 1
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkDeliveredSave;
            RETURN -1;
        END;

        IF @transaction_count = 0
            COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @transaction_count = 0
        BEGIN
            IF XACT_STATE() <> 0
                ROLLBACK TRANSACTION;
        END
        ELSE IF @savepoint_created = 1 AND XACT_STATE() = 1
        BEGIN
            ROLLBACK TRANSACTION MarkDeliveredSave;
        END;

        -- The caller must roll back its transaction if XACT_STATE() is -1.
        RETURN -1;
    END CATCH;
END;
GO
