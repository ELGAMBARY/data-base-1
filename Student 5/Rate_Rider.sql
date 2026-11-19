-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER PROCEDURE dbo.Rate_Rider
    @suborder_id INT,
    @rider_rating INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @suborder_id IS NULL
            OR @rider_rating IS NULL
            OR @rider_rating NOT BETWEEN 1 AND 5
        BEGIN
            RETURN -1;
        END;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.SubOrder
            WHERE suborder_id = @suborder_id
                AND status = 'Delivered'
        )
        BEGIN
            RETURN -4;
        END;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Delivery
            WHERE suborder_id = @suborder_id
        )
        BEGIN
            RETURN -9;
        END;

        IF EXISTS (
            SELECT 1
            FROM dbo.Delivery
            WHERE suborder_id = @suborder_id
                AND rider_rating IS NOT NULL
        )
        BEGIN
            RETURN -2;
        END;

        UPDATE dbo.Delivery
        SET rider_rating = @rider_rating
        WHERE suborder_id = @suborder_id
            AND rider_rating IS NULL;

        IF @@ROWCOUNT = 1
        BEGIN
            RETURN 0;
        END;

        -- A concurrent call may have rated the delivery after the checks.
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Delivery
            WHERE suborder_id = @suborder_id
        )
        BEGIN
            RETURN -9;
        END;

        RETURN -2;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH;
END;
GO
