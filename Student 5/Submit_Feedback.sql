-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER PROCEDURE dbo.Submit_Feedback
    @suborder_id INT,
    @headline VARCHAR(100),
    @description VARCHAR(500),
    @rating INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Include tabs, line breaks and nonbreaking spaces in the blank check.
        IF @suborder_id IS NULL
            OR @rating IS NULL
            OR @rating NOT BETWEEN 1 AND 5
            OR @headline IS NULL
            OR LEN(TRIM(NCHAR(9) + NCHAR(10) + NCHAR(11) + NCHAR(12) + NCHAR(13)
                + N' ' + NCHAR(160) FROM CONVERT(NVARCHAR(100), @headline))) = 0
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

        IF EXISTS (
            SELECT 1
            FROM dbo.Feedback
            WHERE suborder_id = @suborder_id
        )
        BEGIN
            RETURN -2;
        END;

        INSERT INTO dbo.Feedback (headline, description, rating, suborder_id)
        VALUES (@headline, @description, @rating, @suborder_id);

        RETURN 0;
    END TRY
    BEGIN CATCH
        -- The UNIQUE constraint also protects against concurrent duplicates.
        IF ERROR_NUMBER() IN (2601, 2627)
        BEGIN
            RETURN -2;
        END;

        RETURN -1;
    END CATCH;
END;
GO
