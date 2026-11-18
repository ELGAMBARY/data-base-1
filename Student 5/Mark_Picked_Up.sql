CREATE OR ALTER PROCEDURE dbo.Mark_Picked_Up
    @delivery_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @delivery_id IS NULL
    BEGIN
        RETURN -1;
    END;

    DECLARE @suborder_id INT;
    DECLARE @order_id INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @suborder_id = d.suborder_id,
            @order_id = so.order_id
        FROM dbo.Delivery AS d
        INNER JOIN dbo.SubOrder AS so
            ON so.suborder_id = d.suborder_id
        WHERE d.delivery_id = @delivery_id;

        IF @suborder_id IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -1;
        END;

        UPDATE dbo.SubOrder
        SET status = 'Picked Up'
        WHERE suborder_id = @suborder_id
            AND status = 'Assigned';

        IF @@ROWCOUNT <> 1
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -4;
        END;

        UPDATE dbo.Delivery
        SET picked_up_at = GETDATE()
        WHERE delivery_id = @delivery_id
            AND suborder_id = @suborder_id;

        IF @@ROWCOUNT <> 1
        BEGIN
            ROLLBACK TRANSACTION;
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
            ROLLBACK TRANSACTION;
            RETURN -1;
        END;

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        RETURN -1;
    END CATCH;
END;
GO
