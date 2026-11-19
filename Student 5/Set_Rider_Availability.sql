-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER PROCEDURE dbo.Set_Rider_Availability
    @rider_id INT,
    @is_available BIT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @rider_id IS NULL OR @is_available IS NULL
        BEGIN
            RETURN -1;
        END;

        UPDATE dbo.Rider
        SET is_available = @is_available
        WHERE rider_id = @rider_id;

        IF @@ROWCOUNT = 1
        BEGIN
            RETURN 0;
        END;

        IF EXISTS (
            SELECT 1
            FROM dbo.Users
            WHERE user_id = @rider_id
        )
        BEGIN
            RETURN -3;
        END;

        RETURN -1;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH;
END;
GO
