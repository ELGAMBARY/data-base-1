-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

/*
Student 5 public-guide and metadata SQL Server tests. Updated 19 November 2026 after actual SQL Server execution.
Run this WHOLE file in a fresh query session, outside any existing transaction.
The login needs CREATE DATABASE and DROP DATABASE permissions for its own disposable DB.

Creates only LocalDeliveryMarketplace_Team_147_S5_TEST, refusing to reuse an existing DB.
Never targets LocalDeliveryMarketplace_Team_147. Executes the unchanged Student 4
createAllTables batch, verifies 25 tables/constraints, compiles the latest 17 Student 5
snapshots, runs 41 cases and drops only the database created by this run (database-ID guard).
Original student files, official guide, seed archive and grader are not altered by execution.

The 21 PUBLIC_GUIDE cases retain their official input/expected data and the original #Rows
comparison logic (with helper names scoped to the disposable DB). Fail/Begin/End plumbing
is adapted to this runner. This is a Student-5-only run, not a whole-team grader score.
Actual execution disproved the earlier suspected #Rows issue: equal EXCEPT sets yielded NULL.
Three controls test equal/empty sets, a genuine mismatch, and that original predicate.

Fault triggers are confined to this disposable DB. The committable-error trigger explicitly
sets XACT_ABORT OFF; the separate doomed-transaction test retains XACT_ABORT ON semantics.
Full-row snapshots verify rejected operations/rollback; IDENTITY allocation counters are excluded.
Calendar tests use the server date; a midnight crossover is marked SKIP, never silently passed.
See Student5_Testing_Report.md and Testing/ExecutionResults for actual recorded outcomes.

Student 4 source SHA-256: 89b9a7fb5a7179f7f656fca148f6593ae323194757d9a699f4bb837bf3560cbf
Official ZIP SHA-256: 4987f7b5ab0596b5f7b9bbacb3a0f29f32656b3f6e7f76f653f818e702effda2
*/
USE master;
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT OFF;

IF @@TRANCOUNT<>0 THROW 51000,N'Use a fresh session outside any existing transaction.',1;
SET IMPLICIT_TRANSACTIONS OFF;
IF OBJECT_ID(N'tempdb..#S5Definitions') IS NOT NULL
    OR OBJECT_ID(N'tempdb..#S5Cases') IS NOT NULL
    OR OBJECT_ID(N'tempdb..#S5Results') IS NOT NULL
    THROW 51000,N'Test temp tables already exist; use a fresh session.',1;

CREATE TABLE #S5Definitions(
    object_name SYSNAME NOT NULL PRIMARY KEY,
    source_file NVARCHAR(260) NOT NULL,
    file_sha256 VARCHAR(64) NOT NULL,
    definition NVARCHAR(MAX) NOT NULL
);
CREATE TABLE #S5Cases(
    case_id INT IDENTITY(1,1) PRIMARY KEY,
    requirement SYSNAME NOT NULL,
    phase VARCHAR(20) NOT NULL,
    case_name NVARCHAR(250) NOT NULL,
    sql_text NVARCHAR(MAX) NOT NULL
);
CREATE TABLE #S5Results(
    result_id INT IDENTITY(1,1) PRIMARY KEY,
    requirement SYSNAME NOT NULL,
    phase VARCHAR(20) NOT NULL,
    case_name NVARCHAR(250) NOT NULL,
    status VARCHAR(10) NOT NULL,
    error_number INT NULL,
    detail NVARCHAR(MAX) NULL
);

-- Unchanged current implementation snapshots, captured for this review.
INSERT #S5Definitions(object_name,source_file,file_sha256,definition) VALUES
(N'BusinessFeedbackOverview',N'BusinessFeedbackOverview.sql','398751887115e6c66e3714a084aa041500d7fe33bea454e57fc266f1f92df37d',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.BusinessFeedbackOverview
(
    @business_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        AVG(CAST(f.rating AS DECIMAL(10, 2))) AS avg_rating,
        COUNT(f.feedback_id) AS number_of_feedbacks,
        SUM(CASE WHEN f.rating = 5 THEN 1 ELSE 0 END) AS five_star,
        SUM(CASE WHEN f.rating = 4 THEN 1 ELSE 0 END) AS four_star,
        SUM(CASE WHEN f.rating = 3 THEN 1 ELSE 0 END) AS three_star,
        SUM(CASE WHEN f.rating = 2 THEN 1 ELSE 0 END) AS two_star,
        SUM(CASE WHEN f.rating = 1 THEN 1 ELSE 0 END) AS one_star
    FROM dbo.Business AS b
    LEFT JOIN dbo.SubOrder AS so
        ON so.business_id = b.business_id
    LEFT JOIN dbo.Feedback AS f
        ON f.suborder_id = so.suborder_id
    WHERE b.business_id = @business_id
    -- Group by business so NULL or unknown IDs return no rows.
    GROUP BY b.business_id
);'),
(N'BusinessRatingsSummary',N'BusinessRatingsSummary.sql','a589233bb5514adc82696fa1d33678bcd552b461df797f3d04730e3138df6dfc',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.BusinessRatingsSummary
AS
SELECT
    business.business_id,
    business.[name] AS business_name,
    AVG(CAST(feedback.rating AS DECIMAL(10, 2))) AS avg_rating,
    COUNT(feedback.feedback_id) AS ratings_count
FROM dbo.Business AS business
LEFT JOIN dbo.SubOrder AS sub_order
    ON sub_order.business_id = business.business_id
LEFT JOIN dbo.Feedback AS feedback
    ON feedback.suborder_id = sub_order.suborder_id
GROUP BY
    business.business_id,
    business.[name];'),
(N'Mark_Delivered',N'Mark_Delivered.sql','df627f4305f4bc3fb8a9577e7fc6ebcf7ae1ea63afaaac5b19b546209843f3b3',N'-- Student Name: Amir Tarek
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

        IF @suborder_status <> ''Picked Up''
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
        SET status = ''Delivered''
        WHERE suborder_id = @suborder_id
            AND status = ''Picked Up'';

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
                    AND status <> ''Cancelled''
            ) THEN ''Cancelled''
            WHEN NOT EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status NOT IN (''Cancelled'', ''Delivered'')
            ) THEN ''Delivered''
            WHEN EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status IN (''Picked Up'', ''Delivered'')
            ) THEN ''In Progress''
            ELSE ''Placed''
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
END;'),
(N'Mark_Picked_Up',N'Mark_Picked_Up.sql','8ea31bb815afbb54dfc9271361213ed672632cb25a6dc8c36ba25e2f20a4a43c',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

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

    DECLARE @transaction_count INT = @@TRANCOUNT;
    DECLARE @savepoint_created BIT = 0;
    DECLARE @suborder_id INT;
    DECLARE @order_id INT;

    BEGIN TRY
        IF XACT_STATE() = -1
            RETURN -1;

        IF @transaction_count = 0
            BEGIN TRANSACTION;
        ELSE
        BEGIN
            SAVE TRANSACTION MarkPickedUpSave;
            SET @savepoint_created = 1;
        END;

        SELECT
            @suborder_id = d.suborder_id,
            @order_id = so.order_id
        FROM dbo.Delivery AS d
        INNER JOIN dbo.SubOrder AS so
            ON so.suborder_id = d.suborder_id
        WHERE d.delivery_id = @delivery_id;

        IF @suborder_id IS NULL
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkPickedUpSave;
            RETURN -1;
        END;

        UPDATE dbo.SubOrder
        SET status = ''Picked Up''
        WHERE suborder_id = @suborder_id
            AND status = ''Assigned'';

        IF @@ROWCOUNT <> 1
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkPickedUpSave;
            RETURN -4;
        END;

        UPDATE dbo.Delivery
        SET picked_up_at = GETDATE()
        WHERE delivery_id = @delivery_id
            AND suborder_id = @suborder_id;

        IF @@ROWCOUNT <> 1
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkPickedUpSave;
            RETURN -1;
        END;

        -- BR-11: apply the parent order status priorities in order.
        UPDATE dbo.Orders
        SET status = CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status <> ''Cancelled''
            ) THEN ''Cancelled''
            WHEN NOT EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status NOT IN (''Cancelled'', ''Delivered'')
            ) THEN ''Delivered''
            WHEN EXISTS (
                SELECT 1
                FROM dbo.SubOrder
                WHERE order_id = @order_id
                    AND status IN (''Picked Up'', ''Delivered'')
            ) THEN ''In Progress''
            ELSE ''Placed''
        END
        WHERE order_id = @order_id;

        IF @@ROWCOUNT <> 1
        BEGIN
            IF @transaction_count = 0
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION MarkPickedUpSave;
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
            ROLLBACK TRANSACTION MarkPickedUpSave;
        END;

        -- The caller must roll back its transaction if XACT_STATE() is -1.
        RETURN -1;
    END CATCH;
END;'),
(N'My_Active_Deliveries',N'My_Active_Deliveries.sql','1093373fc94e854c995aa27409a002c3c060d75e204ecc48cecd526530364787',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.My_Active_Deliveries
(
    @rider_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        d.delivery_id,
        o.order_id,
        so.suborder_id,
        b.name AS business_name,
        u.first_name + '' '' + u.last_name AS customer_name,
        a.description AS address_description,
        z.zone_name,
        so.status AS status,
        d.assigned_at
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Orders AS o
        ON o.order_id = so.order_id
    INNER JOIN dbo.Cart AS cart
        ON cart.cart_id = o.cart_id
    INNER JOIN dbo.Customer AS c
        ON c.customer_id = cart.customer_id
    INNER JOIN dbo.Users AS u
        ON u.user_id = c.customer_id
    INNER JOIN dbo.Address AS a
        ON a.address_id = cart.address_id
    INNER JOIN dbo.Business AS b
        ON b.business_id = so.business_id
    INNER JOIN dbo.Zone AS z
        ON z.zone_id = o.zone_id
    WHERE d.rider_id = @rider_id
        AND so.status IN (''Assigned'', ''Picked Up'')
);'),
(N'My_Delivery_History',N'My_Delivery_History.sql','c531bb0dc31239b82971e401cf1984402de2df568f741d6453a67ea8353a95f4',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.My_Delivery_History
(
    @rider_id INT,
    @from_date DATE,
    @to_date DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        d.delivery_id,
        so.order_id,
        b.name AS business_name,
        so.status AS status,
        d.assigned_at,
        d.picked_up_at,
        d.delivered_at,
        d.tracking_time
    FROM dbo.Delivery AS d
    INNER JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
    INNER JOIN dbo.Business AS b
        ON b.business_id = so.business_id
    WHERE d.rider_id = @rider_id
        AND so.status IN (''Delivered'', ''Cancelled'')
        AND CAST(d.assigned_at AS DATE) BETWEEN @from_date AND @to_date
);'),
(N'My_Earnings',N'My_Earnings.sql','97b5d6943d8f9e5a53677dcbb6c022e302e1726720b2d340699264000afff26f',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.My_Earnings
(
    @rider_id INT,
    @from_date DATE,
    @to_date DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        COUNT(so.suborder_id) AS completed_deliveries,
        TRY_CAST(COALESCE(SUM(so.delivery_fee), 0) AS DECIMAL(10, 2)) AS total_delivery_fees,
        TRY_CAST(COALESCE(SUM(so.delivery_fee), 0) * 0.80 AS DECIMAL(10, 2)) AS total_earnings
    FROM dbo.Rider AS r
    LEFT JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
        AND CAST(d.delivered_at AS DATE) BETWEEN @from_date AND @to_date
    LEFT JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
        AND so.status = ''Delivered''
    WHERE r.rider_id = @rider_id
        -- NULL or reversed date ranges must return no rows.
        AND @from_date <= @to_date
    GROUP BY r.rider_id
    -- Totals outside the required money range return an empty table.
    HAVING TRY_CAST(COALESCE(SUM(so.delivery_fee), 0) AS DECIMAL(10, 2)) IS NOT NULL
);'),
(N'My_Rating_Summary',N'My_Rating_Summary.sql','a190e12caccb9ad15dd1ddacbe298dc51936cc7a8f1c71e32f9dfbb942281a58',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.My_Rating_Summary
(
    @rider_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        AVG(CAST(d.rider_rating AS DECIMAL(10, 2))) AS avg_rating,
        COUNT(d.rider_rating) AS ratings_count,
        SUM(CASE WHEN d.rider_rating = 5 THEN 1 ELSE 0 END) AS five_star,
        SUM(CASE WHEN d.rider_rating = 4 THEN 1 ELSE 0 END) AS four_star,
        SUM(CASE WHEN d.rider_rating = 3 THEN 1 ELSE 0 END) AS three_star,
        SUM(CASE WHEN d.rider_rating = 2 THEN 1 ELSE 0 END) AS two_star,
        SUM(CASE WHEN d.rider_rating = 1 THEN 1 ELSE 0 END) AS one_star
    FROM dbo.Rider AS r
    LEFT JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
    WHERE r.rider_id = @rider_id
    -- Group by rider so NULL or unknown IDs return no rows.
    GROUP BY r.rider_id
);'),
(N'Platform_Health_Snapshot',N'Platform_Health_Snapshot.sql','90728b95b722bc9347bf7c82261dd62eaf58da0f0eb25ddc596839f0e5abd64a',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.Platform_Health_Snapshot()
RETURNS TABLE
AS
RETURN
(
    SELECT
        (
            SELECT COUNT(*)
            FROM dbo.Business AS b
            WHERE b.status = ''Active''
        ) AS active_businesses,
        (
            SELECT COUNT(*)
            FROM dbo.Rider AS r
            INNER JOIN dbo.Users AS u
                ON u.user_id = r.rider_id
            WHERE r.is_available = 1
                AND u.account_status = ''Active''
        ) AS available_riders,
        (
            SELECT COUNT(*)
            FROM dbo.Orders AS o
            WHERE CAST(o.order_date AS DATE) = CAST(GETDATE() AS DATE)
        ) AS orders_today,
        (
            SELECT AVG(CAST(d.tracking_time AS DECIMAL(12, 2)))
            FROM dbo.Delivery AS d
            INNER JOIN dbo.SubOrder AS so
                ON so.suborder_id = d.suborder_id
            WHERE so.status = ''Delivered''
                AND CAST(d.delivered_at AS DATE) = CAST(GETDATE() AS DATE)
        ) AS avg_delivery_time_today,
        (
            SELECT COUNT(*)
            FROM dbo.Feedback AS f
            WHERE f.rating <= 2
                AND CAST(f.feedback_date AS DATE) = CAST(GETDATE() AS DATE)
        ) AS low_ratings_today
);'),
(N'Rate_Rider',N'Rate_Rider.sql','00883d2e3688d11418117caa69cbf907db6ab646b7a5dc69d0f759031454aded',N'-- Student Name: Amir Tarek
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
                AND status = ''Delivered''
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
END;'),
(N'Recommended_Products',N'Recommended_Products.sql','8ff9c8f11207c5a828b4c47a68c22635a43bf4bafc6c2501a79d084bf0613937',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.Recommended_Products
(
    @customer_id INT
)
RETURNS TABLE
AS
RETURN
(
    WITH CategoryFrequency AS (
        SELECT
            p.category,
            COUNT(ci.product_id) AS category_frequency
        FROM dbo.Customer AS c
        INNER JOIN dbo.Cart AS cart
            ON cart.customer_id = c.customer_id
        INNER JOIN dbo.Orders AS o
            ON o.cart_id = cart.cart_id
        INNER JOIN dbo.CartItem AS ci
            ON ci.cart_id = cart.cart_id
        INNER JOIN dbo.Product AS p
            ON p.product_id = ci.product_id
        WHERE c.customer_id = @customer_id
        GROUP BY p.category
    )
    SELECT TOP (10)
        p.product_id,
        p.name AS product_name,
        b.name AS business_name,
        p.category,
        CAST(p.price - p.discount_amount AS DECIMAL(10, 2)) AS final_price
    FROM dbo.Product AS p
    INNER JOIN dbo.Business AS b
        ON b.business_id = p.business_id
    INNER JOIN CategoryFrequency AS cf
        ON cf.category = p.category
    WHERE b.status = ''Active''
        AND p.is_available = 1
        AND EXISTS (
            SELECT 1
            FROM dbo.Address AS a
            WHERE a.customer_id = @customer_id
                AND a.is_active = 1
                AND a.zone_id = b.zone_id
        )
        AND NOT EXISTS (
            SELECT 1
            FROM dbo.Cart AS cart
            INNER JOIN dbo.Orders AS o
                ON o.cart_id = cart.cart_id
            INNER JOIN dbo.CartItem AS ci
                ON ci.cart_id = cart.cart_id
            WHERE cart.customer_id = @customer_id
                AND ci.product_id = p.product_id
        )
    ORDER BY
        cf.category_frequency DESC,
        p.product_id ASC
);'),
(N'Reconcile_Order_Totals',N'Reconcile_Order_Totals.sql','de74b1ac2d8623f1e1782c0bd7045a518acaaa048624baa889f4a30f291f6667',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.Reconcile_Order_Totals()
RETURNS TABLE
AS
RETURN
(
    WITH SubOrderTotals AS
    (
        SELECT
            so.order_id,
            -- Leave room for discount subtraction without rounding cents.
            CAST(SUM(so.total_price + so.delivery_fee) AS DECIMAL(37, 2)) AS suborder_total
        FROM dbo.SubOrder AS so
        GROUP BY so.order_id
    )
    SELECT
        o.order_id,
        COALESCE(st.suborder_total, 0) - o.discount_amount AS expected_total,
        o.total_amount AS order_total,
        p.amount AS payment_amount
    FROM dbo.Orders AS o
    LEFT JOIN SubOrderTotals AS st
        ON st.order_id = o.order_id
    LEFT JOIN dbo.Payment AS p
        ON p.order_id = o.order_id
    WHERE o.total_amount <> COALESCE(st.suborder_total, 0) - o.discount_amount
        OR p.amount <> o.total_amount
        OR p.payment_id IS NULL
);'),
(N'RiderPerformanceSummary',N'RiderPerformanceSummary.sql','b41f323117837ec91579ed901c23a2ce03d1073e36b3fbfeddfaa79747a41070',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.RiderPerformanceSummary
AS
SELECT
    r.rider_id,
    u.first_name + '' '' + u.last_name AS rider_name,
    z.zone_name,
    COUNT(CASE WHEN so.status = ''Delivered'' THEN d.delivery_id END) AS completed_deliveries,
    AVG(CASE
        WHEN so.status = ''Delivered'' THEN CAST(d.rider_rating AS DECIMAL(10, 2))
    END) AS avg_rating
FROM dbo.Rider AS r
INNER JOIN dbo.Users AS u
    ON u.user_id = r.rider_id
LEFT JOIN dbo.Zone AS z
    ON z.zone_id = r.zone_id
LEFT JOIN dbo.Delivery AS d
    ON d.rider_id = r.rider_id
LEFT JOIN dbo.SubOrder AS so
    ON so.suborder_id = d.suborder_id
GROUP BY
    r.rider_id,
    u.first_name,
    u.last_name,
    z.zone_name;'),
(N'Set_Rider_Availability',N'Set_Rider_Availability.sql','416e4fa7c23524cd00eab38d921ea21fc9a769ccfcc7bb74cec41c523c500395',N'-- Student Name: Amir Tarek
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
END;'),
(N'Submit_Feedback',N'Submit_Feedback.sql','aaa52c43bf42786b0c5bb2edf3574ab4980b64c459d57c2f576c05bcacb8c4b6',N'-- Student Name: Amir Tarek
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
                + N'' '' + NCHAR(160) FROM CONVERT(NVARCHAR(100), @headline))) = 0
        BEGIN
            RETURN -1;
        END;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.SubOrder
            WHERE suborder_id = @suborder_id
                AND status = ''Delivered''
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
END;'),
(N'TopRiders',N'TopRiders.sql','70576d3965d17f7224971cb370619e1978a61513cefac837ef30159e281bd6e7',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER FUNCTION dbo.TopRiders
(
    @from_date DATE,
    @to_date DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        ROW_NUMBER() OVER (
            ORDER BY COUNT(d.delivery_id) DESC, r.rider_id ASC
        ) AS rider_rank,
        r.rider_id,
        u.first_name + '' '' + u.last_name AS rider_name,
        COUNT(d.delivery_id) AS completed_delivery_count
    FROM dbo.Rider AS r
    INNER JOIN dbo.Users AS u
        ON u.user_id = r.rider_id
    INNER JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
    INNER JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
    WHERE so.status = ''Delivered''
        AND CAST(d.delivered_at AS DATE) BETWEEN @from_date AND @to_date
    GROUP BY
        r.rider_id,
        u.first_name,
        u.last_name
    ORDER BY
        completed_delivery_count DESC,
        r.rider_id ASC
);'),
(N'ZoneDeliveryPerformance',N'ZoneDeliveryPerformance.sql','d8dc9c38e40b11873605556d6eb262acfcd21a7d4c283bd2fd442e65930bcf09',N'-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.ZoneDeliveryPerformance
AS
SELECT
    z.zone_id,
    z.zone_name,
    COUNT(CASE WHEN so.status = ''Delivered'' THEN d.delivery_id END) AS delivery_count,
    AVG(CASE
        WHEN so.status = ''Delivered'' THEN CAST(d.tracking_time AS DECIMAL(18, 2))
    END) AS avg_tracking_time
FROM dbo.Zone AS z
LEFT JOIN dbo.Orders AS o
    ON o.zone_id = z.zone_id
LEFT JOIN dbo.SubOrder AS so
    ON so.order_id = o.order_id
LEFT JOIN dbo.Delivery AS d
    ON d.suborder_id = so.suborder_id
GROUP BY
    z.zone_id,
    z.zone_name;');

-- Expected rows, return codes and unchanged-data assertions for later execution.
INSERT #S5Cases(requirement,phase,case_name,sql_text) VALUES
(N'BusinessRatingsSummary','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.BusinessRatingsSummary'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''V'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 4) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''business_id'', N''int'', NULL, NULL, NULL),
(2, N''business_name'', N''varchar'', 100, NULL, NULL),
(3, N''avg_rating'', N''decimal'', NULL, 38, 6),
(4, N''ratings_count'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''business_id'', N''int'', NULL, NULL, NULL),
(2, N''business_name'', N''varchar'', 100, NULL, NULL),
(3, N''avg_rating'', N''decimal'', NULL, 38, 6),
(4, N''ratings_count'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'RiderPerformanceSummary','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.RiderPerformanceSummary'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''V'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 5) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''rider_id'', N''int'', NULL, NULL, NULL),
(2, N''rider_name'', N''varchar'', 61, NULL, NULL),
(3, N''zone_name'', N''varchar'', 50, NULL, NULL),
(4, N''completed_deliveries'', N''int'', NULL, NULL, NULL),
(5, N''avg_rating'', N''decimal'', NULL, 38, 6)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''rider_id'', N''int'', NULL, NULL, NULL),
(2, N''rider_name'', N''varchar'', 61, NULL, NULL),
(3, N''zone_name'', N''varchar'', 50, NULL, NULL),
(4, N''completed_deliveries'', N''int'', NULL, NULL, NULL),
(5, N''avg_rating'', N''decimal'', NULL, 38, 6)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'ZoneDeliveryPerformance','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.ZoneDeliveryPerformance'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''V'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 4) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''zone_id'', N''int'', NULL, NULL, NULL),
(2, N''zone_name'', N''varchar'', 50, NULL, NULL),
(3, N''delivery_count'', N''int'', NULL, NULL, NULL),
(4, N''avg_tracking_time'', N''decimal'', NULL, 38, 6)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''zone_id'', N''int'', NULL, NULL, NULL),
(2, N''zone_name'', N''varchar'', 50, NULL, NULL),
(3, N''delivery_count'', N''int'', NULL, NULL, NULL),
(4, N''avg_tracking_time'', N''decimal'', NULL, 38, 6)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'TopRiders','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.TopRiders'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 4) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''rider_rank'', N''bigint'', NULL, NULL, NULL),
(2, N''rider_id'', N''int'', NULL, NULL, NULL),
(3, N''rider_name'', N''varchar'', 61, NULL, NULL),
(4, N''completed_delivery_count'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''rider_rank'', N''bigint'', NULL, NULL, NULL),
(2, N''rider_id'', N''int'', NULL, NULL, NULL),
(3, N''rider_name'', N''varchar'', 61, NULL, NULL),
(4, N''completed_delivery_count'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 2) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@from_date'', N''date'', NULL, 0),
(2, N''@to_date'', N''date'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@from_date'', N''date'', NULL, 0),
(2, N''@to_date'', N''date'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'BusinessFeedbackOverview','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.BusinessFeedbackOverview'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 7) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''avg_rating'', N''decimal'', NULL, 38, 6),
(2, N''number_of_feedbacks'', N''int'', NULL, NULL, NULL),
(3, N''five_star'', N''int'', NULL, NULL, NULL),
(4, N''four_star'', N''int'', NULL, NULL, NULL),
(5, N''three_star'', N''int'', NULL, NULL, NULL),
(6, N''two_star'', N''int'', NULL, NULL, NULL),
(7, N''one_star'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''avg_rating'', N''decimal'', NULL, 38, 6),
(2, N''number_of_feedbacks'', N''int'', NULL, NULL, NULL),
(3, N''five_star'', N''int'', NULL, NULL, NULL),
(4, N''four_star'', N''int'', NULL, NULL, NULL),
(5, N''three_star'', N''int'', NULL, NULL, NULL),
(6, N''two_star'', N''int'', NULL, NULL, NULL),
(7, N''one_star'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 1) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@business_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@business_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Submit_Feedback','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Submit_Feedback'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''P'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set_for_object(@oid,0) WHERE is_hidden=0 OR error_number IS NOT NULL) THROW 51000, N''Procedure unexpectedly produces a result set or has a metadata error.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 4) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@suborder_id'', N''int'', NULL, 0),
(2, N''@headline'', N''varchar'', 100, 0),
(3, N''@description'', N''varchar'', 500, 0),
(4, N''@rating'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@suborder_id'', N''int'', NULL, 0),
(2, N''@headline'', N''varchar'', 100, 0),
(3, N''@description'', N''varchar'', 500, 0),
(4, N''@rating'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Rate_Rider','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Rate_Rider'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''P'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set_for_object(@oid,0) WHERE is_hidden=0 OR error_number IS NOT NULL) THROW 51000, N''Procedure unexpectedly produces a result set or has a metadata error.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 2) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@suborder_id'', N''int'', NULL, 0),
(2, N''@rider_rating'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@suborder_id'', N''int'', NULL, 0),
(2, N''@rider_rating'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Recommended_Products','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Recommended_Products'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 5) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''product_id'', N''int'', NULL, NULL, NULL),
(2, N''product_name'', N''varchar'', 100, NULL, NULL),
(3, N''business_name'', N''varchar'', 100, NULL, NULL),
(4, N''category'', N''varchar'', 50, NULL, NULL),
(5, N''final_price'', N''decimal'', NULL, 10, 2)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''product_id'', N''int'', NULL, NULL, NULL),
(2, N''product_name'', N''varchar'', 100, NULL, NULL),
(3, N''business_name'', N''varchar'', 100, NULL, NULL),
(4, N''category'', N''varchar'', 50, NULL, NULL),
(5, N''final_price'', N''decimal'', NULL, 10, 2)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 1) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@customer_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@customer_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Set_Rider_Availability','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Set_Rider_Availability'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''P'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set_for_object(@oid,0) WHERE is_hidden=0 OR error_number IS NOT NULL) THROW 51000, N''Procedure unexpectedly produces a result set or has a metadata error.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 2) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0),
(2, N''@is_available'', N''bit'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0),
(2, N''@is_available'', N''bit'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'My_Active_Deliveries','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.My_Active_Deliveries'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 9) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''delivery_id'', N''int'', NULL, NULL, NULL),
(2, N''order_id'', N''int'', NULL, NULL, NULL),
(3, N''suborder_id'', N''int'', NULL, NULL, NULL),
(4, N''business_name'', N''varchar'', 100, NULL, NULL),
(5, N''customer_name'', N''varchar'', 61, NULL, NULL),
(6, N''address_description'', N''varchar'', 150, NULL, NULL),
(7, N''zone_name'', N''varchar'', 50, NULL, NULL),
(8, N''status'', N''varchar'', 20, NULL, NULL),
(9, N''assigned_at'', N''datetime'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''delivery_id'', N''int'', NULL, NULL, NULL),
(2, N''order_id'', N''int'', NULL, NULL, NULL),
(3, N''suborder_id'', N''int'', NULL, NULL, NULL),
(4, N''business_name'', N''varchar'', 100, NULL, NULL),
(5, N''customer_name'', N''varchar'', 61, NULL, NULL),
(6, N''address_description'', N''varchar'', 150, NULL, NULL),
(7, N''zone_name'', N''varchar'', 50, NULL, NULL),
(8, N''status'', N''varchar'', 20, NULL, NULL),
(9, N''assigned_at'', N''datetime'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 1) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Mark_Picked_Up','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Mark_Picked_Up'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''P'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set_for_object(@oid,0) WHERE is_hidden=0 OR error_number IS NOT NULL) THROW 51000, N''Procedure unexpectedly produces a result set or has a metadata error.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 1) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@delivery_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@delivery_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Mark_Delivered','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Mark_Delivered'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''P'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set_for_object(@oid,0) WHERE is_hidden=0 OR error_number IS NOT NULL) THROW 51000, N''Procedure unexpectedly produces a result set or has a metadata error.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 1) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@delivery_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@delivery_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'My_Earnings','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.My_Earnings'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 3) THROW 51000, N''Official guide page 41 requires exactly THREE My_Earnings columns, without rider_id. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''completed_deliveries'', N''int'', NULL, NULL, NULL),
(2, N''total_delivery_fees'', N''decimal'', NULL, 10, 2),
(3, N''total_earnings'', N''decimal'', NULL, 10, 2)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''completed_deliveries'', N''int'', NULL, NULL, NULL),
(2, N''total_delivery_fees'', N''decimal'', NULL, 10, 2),
(3, N''total_earnings'', N''decimal'', NULL, 10, 2)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Official guide page 41 requires exactly THREE My_Earnings columns, without rider_id.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 3) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0),
(2, N''@from_date'', N''date'', NULL, 0),
(3, N''@to_date'', N''date'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0),
(2, N''@from_date'', N''date'', NULL, 0),
(3, N''@to_date'', N''date'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'My_Rating_Summary','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.My_Rating_Summary'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 7) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''avg_rating'', N''decimal'', NULL, 38, 6),
(2, N''ratings_count'', N''int'', NULL, NULL, NULL),
(3, N''five_star'', N''int'', NULL, NULL, NULL),
(4, N''four_star'', N''int'', NULL, NULL, NULL),
(5, N''three_star'', N''int'', NULL, NULL, NULL),
(6, N''two_star'', N''int'', NULL, NULL, NULL),
(7, N''one_star'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''avg_rating'', N''decimal'', NULL, 38, 6),
(2, N''ratings_count'', N''int'', NULL, NULL, NULL),
(3, N''five_star'', N''int'', NULL, NULL, NULL),
(4, N''four_star'', N''int'', NULL, NULL, NULL),
(5, N''three_star'', N''int'', NULL, NULL, NULL),
(6, N''two_star'', N''int'', NULL, NULL, NULL),
(7, N''one_star'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 1) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'My_Delivery_History','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.My_Delivery_History'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 8) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''delivery_id'', N''int'', NULL, NULL, NULL),
(2, N''order_id'', N''int'', NULL, NULL, NULL),
(3, N''business_name'', N''varchar'', 100, NULL, NULL),
(4, N''status'', N''varchar'', 20, NULL, NULL),
(5, N''assigned_at'', N''datetime'', NULL, NULL, NULL),
(6, N''picked_up_at'', N''datetime'', NULL, NULL, NULL),
(7, N''delivered_at'', N''datetime'', NULL, NULL, NULL),
(8, N''tracking_time'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''delivery_id'', N''int'', NULL, NULL, NULL),
(2, N''order_id'', N''int'', NULL, NULL, NULL),
(3, N''business_name'', N''varchar'', 100, NULL, NULL),
(4, N''status'', N''varchar'', 20, NULL, NULL),
(5, N''assigned_at'', N''datetime'', NULL, NULL, NULL),
(6, N''picked_up_at'', N''datetime'', NULL, NULL, NULL),
(7, N''delivered_at'', N''datetime'', NULL, NULL, NULL),
(8, N''tracking_time'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) AS actual) = 3) THROW 51000, N''Input parameters or their order/types differ. Row count.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0 EXCEPT SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0),
(2, N''@from_date'', N''date'', NULL, 0),
(3, N''@to_date'', N''date'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter])) OR EXISTS (SELECT e.[parameter_id], e.[parameter_name], e.[data_type], e.[byte_length], e.[output_parameter] FROM (VALUES (1, N''@rider_id'', N''int'', NULL, 0),
(2, N''@from_date'', N''date'', NULL, 0),
(3, N''@to_date'', N''date'', NULL, 0)) AS e([parameter_id], [parameter_name], [data_type], [byte_length], [output_parameter]) EXCEPT SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Reconcile_Order_Totals','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Reconcile_Order_Totals'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 4) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''order_id'', N''int'', NULL, NULL, NULL),
(2, N''expected_total'', N''decimal'', NULL, 38, 2),
(3, N''order_total'', N''decimal'', NULL, 10, 2),
(4, N''payment_amount'', N''decimal'', NULL, 10, 2)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''order_id'', N''int'', NULL, NULL, NULL),
(2, N''expected_total'', N''decimal'', NULL, 38, 2),
(3, N''order_total'', N''decimal'', NULL, 10, 2),
(4, N''payment_amount'', N''decimal'', NULL, 10, 2)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'Platform_Health_Snapshot','CONTRACT',N'Object type, parameters and exact output metadata',N'DECLARE @oid INT=OBJECT_ID(N''dbo.Platform_Health_Snapshot'');
IF NOT (EXISTS(SELECT 1 FROM sys.objects WHERE object_id=@oid AND type=''IF'')) THROW 51000, N''Wrong SQL object type.'', 1;
IF NOT ((SELECT COUNT(*) FROM (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) AS actual) = 5) THROW 51000, N''Output column order, names or types differ. Row count.'', 1;
IF EXISTS (SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid EXCEPT SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''active_businesses'', N''int'', NULL, NULL, NULL),
(2, N''available_riders'', N''int'', NULL, NULL, NULL),
(3, N''orders_today'', N''int'', NULL, NULL, NULL),
(4, N''avg_delivery_time_today'', N''decimal'', NULL, 38, 6),
(5, N''low_ratings_today'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale])) OR EXISTS (SELECT e.[column_id], e.[column_name], e.[data_type], e.[byte_length], e.[numeric_precision], e.[numeric_scale] FROM (VALUES (1, N''active_businesses'', N''int'', NULL, NULL, NULL),
(2, N''available_riders'', N''int'', NULL, NULL, NULL),
(3, N''orders_today'', N''int'', NULL, NULL, NULL),
(4, N''avg_delivery_time_today'', N''decimal'', NULL, 38, 6),
(5, N''low_ratings_today'', N''int'', NULL, NULL, NULL)) AS e([column_id], [column_name], [data_type], [byte_length], [numeric_precision], [numeric_scale]) EXCEPT SELECT column_id,name COLLATE Latin1_General_100_BIN2 AS column_name,TYPE_NAME(system_type_id) AS data_type,CASE WHEN TYPE_NAME(system_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN precision END AS numeric_precision,CASE WHEN TYPE_NAME(system_type_id)=''decimal'' THEN scale END AS numeric_scale FROM sys.columns WHERE object_id=@oid) THROW 51000, N''Output column order, names or types differ.'', 1;
IF EXISTS (SELECT parameter_id,name COLLATE Latin1_General_100_BIN2 AS parameter_name,TYPE_NAME(user_type_id) AS data_type,CASE WHEN TYPE_NAME(user_type_id) IN (''varchar'',''nvarchar'',''char'',''nchar'') THEN max_length END AS byte_length,CONVERT(INT,is_output) AS output_parameter FROM sys.parameters WHERE object_id=@oid AND parameter_id>0) THROW 51000, N''Input parameters or their order/types differ.'', 1;
'),
(N'BusinessRatingsSummary','PUBLIC_GUIDE',N'PU-4.2.c: BusinessRatingsSummary averages feedback per business',N'EXEC audit_public.[Begin] ''PU-4.2.c'', ''Unit'', ''BusinessRatingsSummary averages feedback per business'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.BusinessRatingsSummary'', ''business_id,business_name,avg_rating,ratings_count'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (business_id INT, business_name VARCHAR(100), avg_rating DECIMAL(10,2), ratings_count INT);
INSERT INTO #S5PublicExpected VALUES
    (1, ''Koshary El Tahrir'', 3.50, 2), (2, ''Pizza Roma'', NULL, 0), (3, ''Seif Pharmacy'', 4.00, 1),
    (4, ''Sushi Zen'', 5.00, 1), (5, ''Zamalek Pharmacy'', NULL, 0), (6, ''Sweet Corner'', NULL, 0),
    (7, ''Cairo Grill'', 4.00, 1), (8, ''Nile Sweets'', NULL, 0);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.BusinessRatingsSummary'';
EXEC audit_public.[End];'),
(N'RiderPerformanceSummary','PUBLIC_GUIDE',N'PU-4.2.f: RiderPerformanceSummary lists every rider with completed deliveries and rating',N'EXEC audit_public.[Begin] ''PU-4.2.f'', ''Unit'', ''RiderPerformanceSummary lists every rider with completed deliveries and rating'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.RiderPerformanceSummary'', ''rider_id,rider_name,zone_name,completed_deliveries,avg_rating'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (rider_id INT, rider_name VARCHAR(101), zone_name VARCHAR(50), completed_deliveries INT, avg_rating DECIMAL(10,2));
INSERT INTO #S5PublicExpected VALUES
    (12, ''Ali Ibrahim'', ''Maadi'', 2, 4.50), (13, ''Mostafa Kamal'', ''Maadi'', 2, 4.00), (14, ''Yehia Saad'', ''Maadi'', 0, NULL),
    (15, ''Ziad Nabil'', ''Zamalek'', 1, 5.00), (16, ''Fady Ramzy'', ''New Cairo'', 1, 3.00);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.RiderPerformanceSummary'';
EXEC audit_public.[End];'),
(N'ZoneDeliveryPerformance','PUBLIC_GUIDE',N'PU-4.2.h: ZoneDeliveryPerformance counts Delivered deliveries per zone',N'EXEC audit_public.[Begin] ''PU-4.2.h'', ''Unit'', ''ZoneDeliveryPerformance counts Delivered deliveries per zone'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.ZoneDeliveryPerformance'', ''zone_id,zone_name,delivery_count,avg_tracking_time'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (zone_id INT, zone_name VARCHAR(50), delivery_count INT, avg_tracking_time DECIMAL(10,2));
INSERT INTO #S5PublicExpected VALUES (1, ''Maadi'', 4, 22.50), (2, ''Zamalek'', 1, 35.00), (3, ''New Cairo'', 1, 40.00), (4, ''Heliopolis'', 0, NULL);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.ZoneDeliveryPerformance'';
EXEC audit_public.[End];'),
(N'TopRiders','PUBLIC_GUIDE',N'PU-4.4.m: TopRiders ranks riders by deliveries delivered in the period',N'EXEC audit_public.[Begin] ''PU-4.4.m'', ''Unit'', ''TopRiders ranks riders by deliveries delivered in the period'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.TopRiders(''''2026-09-01'''', ''''2026-09-30'''')'', ''rider_rank,rider_id,rider_name,completed_delivery_count'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (rider_rank INT, rider_id INT, rider_name VARCHAR(101), completed_delivery_count INT);
INSERT INTO #S5PublicExpected VALUES (1, 12, ''Ali Ibrahim'', 2), (2, 13, ''Mostafa Kamal'', 2), (3, 15, ''Ziad Nabil'', 1), (4, 16, ''Fady Ramzy'', 1);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.TopRiders(''''2026-09-01'''', ''''2026-09-30'''')'';
EXEC audit_public.[End];'),
(N'BusinessFeedbackOverview','PUBLIC_GUIDE',N'PU-4.5.g: BusinessFeedbackOverview with star breakdown',N'EXEC audit_public.[Begin] ''PU-4.5.g'', ''Unit'', ''BusinessFeedbackOverview with star breakdown'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.BusinessFeedbackOverview(1)'', ''avg_rating,number_of_feedbacks,five_star,four_star,three_star,two_star,one_star'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (avg_rating DECIMAL(10,2), number_of_feedbacks INT, five_star INT, four_star INT, three_star INT, two_star INT, one_star INT);
INSERT INTO #S5PublicExpected VALUES (3.50, 2, 1, 0, 0, 1, 0);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.BusinessFeedbackOverview(1)'';
EXEC audit_public.[End];'),
(N'Submit_Feedback','PUBLIC_GUIDE',N'PU-4.6.l-1: Submit_Feedback stores feedback for a Delivered SubOrder',N'EXEC audit_public.[Begin] ''PU-4.6.l-1'', ''Unit'', ''Submit_Feedback stores feedback for a Delivered SubOrder'';
EXEC audit_public.[Rc] ''feedback'', N''dbo.Submit_Feedback 2, ''''Nice pizza'''', ''''Arrived hot'''', 4'', 0;
EXEC audit_public.[Eq] ''stored'', N''SELECT CONCAT(headline, ''''/'''', rating) FROM dbo.Feedback WHERE suborder_id = 2'', ''Nice pizza/4'';
EXEC audit_public.[End];'),
(N'Submit_Feedback','PUBLIC_GUIDE',N'PU-4.6.l-2: Submit_Feedback returns -2 for a second feedback, -4 for a SubOrder not delivered and -1 for a rating of 6',N'EXEC audit_public.[Begin] ''PU-4.6.l-2'', ''Unit'', ''Submit_Feedback returns -2 for a second feedback, -4 for a SubOrder not delivered and -1 for a rating of 6'';
EXEC audit_public.[Rc] ''second feedback'', N''dbo.Submit_Feedback 1, ''''Again'''', NULL, 5'', -2;
EXEC audit_public.[Rc] ''not delivered'', N''dbo.Submit_Feedback 9, ''''Early'''', NULL, 5'', -4;
EXEC audit_public.[Rc] ''rating 6'', N''dbo.Submit_Feedback 2, ''''Wow'''', NULL, 6'', -1;
EXEC audit_public.[End];'),
(N'Rate_Rider','PUBLIC_GUIDE',N'PU-4.6.m-1: Rate_Rider stores the rider rating',N'EXEC audit_public.[Begin] ''PU-4.6.m-1'', ''Unit'', ''Rate_Rider stores the rider rating'';
EXEC audit_public.[Rc] ''rate'', N''dbo.Rate_Rider 4, 5'', 0;
EXEC audit_public.[Eq] ''stored'', N''SELECT rider_rating FROM dbo.Delivery WHERE suborder_id = 4'', ''5'', ''INT'';
EXEC audit_public.[End];'),
(N'Rate_Rider','PUBLIC_GUIDE',N'PU-4.6.m-2: Rate_Rider returns -2 for a second rating, -4 for a SubOrder not delivered and -1 for a rating of 0',N'EXEC audit_public.[Begin] ''PU-4.6.m-2'', ''Unit'', ''Rate_Rider returns -2 for a second rating, -4 for a SubOrder not delivered and -1 for a rating of 0'';
EXEC audit_public.[Rc] ''second rating'', N''dbo.Rate_Rider 1, 3'', -2;
EXEC audit_public.[Rc] ''not delivered'', N''dbo.Rate_Rider 9, 3'', -4;
EXEC audit_public.[Rc] ''rating 0'', N''dbo.Rate_Rider 4, 0'', -1;
EXEC audit_public.[End];'),
(N'Recommended_Products','PUBLIC_GUIDE',N'PU-4.6.q: Recommended_Products: unseen products of ordered categories in the active address zone, most ordered category first',N'EXEC audit_public.[Begin] ''PU-4.6.q'', ''Unit'', ''Recommended_Products: unseen products of ordered categories in the active address zone, most ordered category first'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.Recommended_Products(17)'', ''product_id,product_name,business_name,category,final_price'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (product_id INT, product_name VARCHAR(100), business_name VARCHAR(100), category VARCHAR(50), final_price DECIMAL(10,2));
INSERT INTO #S5PublicExpected VALUES (18, ''Hawawshi'', ''Koshary El Tahrir'', ''Main Dishes'', 50.00), (6, ''Pepperoni Pizza'', ''Pizza Roma'', ''Pizza'', 150.00), (19, ''Face Mask'', ''Seif Pharmacy'', ''Hygiene'', 15.00);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.Recommended_Products(17)'';
EXEC audit_public.[End];'),
(N'Set_Rider_Availability','PUBLIC_GUIDE',N'PU-4.7.a: Set_Rider_Availability makes a rider available; -3 for a user who is not a rider',N'EXEC audit_public.[Begin] ''PU-4.7.a'', ''Unit'', ''Set_Rider_Availability makes a rider available; -3 for a user who is not a rider'';
EXEC audit_public.[Rc] ''set'', N''dbo.Set_Rider_Availability 14, 1'', 0;
EXEC audit_public.[Eq] ''flag'', N''SELECT is_available FROM dbo.Rider WHERE rider_id = 14'', ''1'', ''BIT'';
EXEC audit_public.[Rc] ''not a rider'', N''dbo.Set_Rider_Availability 17, 1'', -3;
EXEC audit_public.[End];'),
(N'My_Active_Deliveries','PUBLIC_GUIDE',N'PU-4.7.b: My_Active_Deliveries lists Assigned and Picked Up deliveries',N'EXEC audit_public.[Begin] ''PU-4.7.b'', ''Unit'', ''My_Active_Deliveries lists Assigned and Picked Up deliveries'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.My_Active_Deliveries(12)'', ''delivery_id,order_id,suborder_id,business_name,customer_name,address_description,zone_name,status,assigned_at'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (delivery_id INT, order_id INT, suborder_id INT, business_name VARCHAR(100), customer_name VARCHAR(101), address_description VARCHAR(150), zone_name VARCHAR(50), status VARCHAR(20), assigned_at DATETIME);
INSERT INTO #S5PublicExpected VALUES
    (9, 6, 9, ''Koshary El Tahrir'', ''Ahmed Salem'', ''Street 9 Building 12'', ''Maadi'', ''Picked Up'', ''2026-09-20 18:00''),
    (11, 7, 11, ''Seif Pharmacy'', ''Sara Mostafa'', ''Road 233 Villa 7'', ''Maadi'', ''Assigned'', ''2026-09-21 10:00'');
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.My_Active_Deliveries(12)'';
EXEC audit_public.[End];'),
(N'Mark_Picked_Up','PUBLIC_GUIDE',N'PU-4.7.c-1: Mark_Picked_Up updates the delivery, the SubOrder and the order',N'EXEC audit_public.[Begin] ''PU-4.7.c-1'', ''Unit'', ''Mark_Picked_Up updates the delivery, the SubOrder and the order'';
EXEC audit_public.[Rc] ''pick up'', N''dbo.Mark_Picked_Up 11'', 0;
EXEC audit_public.[Eq] ''suborder'', N''SELECT status FROM dbo.SubOrder WHERE suborder_id = 11'', ''Picked Up'';
EXEC audit_public.[Eq] ''picked_up_at stamped'', N''SELECT CASE WHEN ABS(DATEDIFF(MINUTE, picked_up_at, GETDATE())) <= 5 THEN 1 ELSE 0 END FROM dbo.Delivery WHERE delivery_id = 11'', ''1'', ''INT'';
EXEC audit_public.[Eq] ''order'', N''SELECT status FROM dbo.Orders WHERE order_id = 7'', ''In Progress'';
EXEC audit_public.[End];'),
(N'Mark_Picked_Up','PUBLIC_GUIDE',N'PU-4.7.c-2: Mark_Picked_Up returns -4 for Delivered, Cancelled and already Picked Up deliveries',N'EXEC audit_public.[Begin] ''PU-4.7.c-2'', ''Unit'', ''Mark_Picked_Up returns -4 for Delivered, Cancelled and already Picked Up deliveries'';
EXEC audit_public.[Rc] ''delivered'', N''dbo.Mark_Picked_Up 1'', -4;
EXEC audit_public.[Rc] ''cancelled'', N''dbo.Mark_Picked_Up 6'', -4;
EXEC audit_public.[Rc] ''already picked up'', N''dbo.Mark_Picked_Up 9'', -4;
EXEC audit_public.[End];'),
(N'Mark_Delivered','PUBLIC_GUIDE',N'PU-4.7.d-1: Mark_Delivered stamps delivered_at, computes tracking_time and recomputes the order',N'EXEC audit_public.[Begin] ''PU-4.7.d-1'', ''Unit'', ''Mark_Delivered stamps delivered_at, computes tracking_time and recomputes the order'';
EXEC audit_public.[Rc] ''deliver'', N''dbo.Mark_Delivered 9'', 0;
EXEC audit_public.[Eq] ''suborder'', N''SELECT status FROM dbo.SubOrder WHERE suborder_id = 9'', ''Delivered'';
EXEC audit_public.[Eq] ''delivered_at stamped'', N''SELECT CASE WHEN ABS(DATEDIFF(MINUTE, delivered_at, GETDATE())) <= 5 THEN 1 ELSE 0 END FROM dbo.Delivery WHERE delivery_id = 9'', ''1'', ''INT'';
EXEC audit_public.[Eq] ''tracking_time in minutes since pickup'', N''SELECT CASE WHEN tracking_time = DATEDIFF(MINUTE, picked_up_at, delivered_at) THEN 1 ELSE 0 END FROM dbo.Delivery WHERE delivery_id = 9'', ''1'', ''INT'';
EXEC audit_public.[Eq] ''order still In Progress (SubOrder 10 not delivered)'', N''SELECT status FROM dbo.Orders WHERE order_id = 6'', ''In Progress'';
EXEC audit_public.[End];'),
(N'Mark_Delivered','PUBLIC_GUIDE',N'PU-4.7.d-2: Mark_Delivered returns -4 for a delivery that was not picked up',N'EXEC audit_public.[Begin] ''PU-4.7.d-2'', ''Unit'', ''Mark_Delivered returns -4 for a delivery that was not picked up'';
EXEC audit_public.[Rc] ''assigned only'', N''dbo.Mark_Delivered 11'', -4;
EXEC audit_public.[Rc] ''already delivered'', N''dbo.Mark_Delivered 1'', -4;
EXEC audit_public.[End];'),
(N'My_Earnings','PUBLIC_GUIDE',N'PU-4.7.e: My_Earnings for September (80% of the fees of delivered deliveries)',N'EXEC audit_public.[Begin] ''PU-4.7.e'', ''Unit'', ''My_Earnings for September (80% of the fees of delivered deliveries)'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.My_Earnings(12, ''''2026-09-01'''', ''''2026-09-30'''')'', ''completed_deliveries,total_delivery_fees,total_earnings'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (completed_deliveries INT, total_delivery_fees DECIMAL(10,2), total_earnings DECIMAL(10,2));
INSERT INTO #S5PublicExpected VALUES (2, 40.00, 32.00);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.My_Earnings(12, ''''2026-09-01'''', ''''2026-09-30'''')'';
EXEC audit_public.[End];'),
(N'My_Rating_Summary','PUBLIC_GUIDE',N'PU-4.7.f: My_Rating_Summary with star breakdown',N'EXEC audit_public.[Begin] ''PU-4.7.f'', ''Unit'', ''My_Rating_Summary with star breakdown'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.My_Rating_Summary(12)'', ''avg_rating,ratings_count,five_star,four_star,three_star,two_star,one_star'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (avg_rating DECIMAL(10,2), ratings_count INT, five_star INT, four_star INT, three_star INT, two_star INT, one_star INT);
INSERT INTO #S5PublicExpected VALUES (4.50, 2, 1, 1, 0, 0, 0);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.My_Rating_Summary(12)'';
EXEC audit_public.[End];'),
(N'My_Delivery_History','PUBLIC_GUIDE',N'PU-4.7.g: My_Delivery_History lists Delivered and Cancelled deliveries assigned in the range',N'EXEC audit_public.[Begin] ''PU-4.7.g'', ''Unit'', ''My_Delivery_History lists Delivered and Cancelled deliveries assigned in the range'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.My_Delivery_History(12, ''''2026-09-01'''', ''''2026-09-30'''')'', ''delivery_id,order_id,business_name,status,assigned_at,picked_up_at,delivered_at,tracking_time'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (delivery_id INT, order_id INT, business_name VARCHAR(100), status VARCHAR(20), assigned_at DATETIME, picked_up_at DATETIME, delivered_at DATETIME, tracking_time INT);
INSERT INTO #S5PublicExpected VALUES
    (1, 1, ''Koshary El Tahrir'', ''Delivered'', ''2026-09-01 12:00'', ''2026-09-01 12:10'', ''2026-09-01 12:40'', 30),
    (3, 2, ''Seif Pharmacy'', ''Delivered'', ''2026-09-02 19:00'', ''2026-09-02 19:05'', ''2026-09-02 19:30'', 25),
    (6, 4, ''Pizza Roma'', ''Cancelled'', ''2026-09-10 20:00'', NULL, NULL, NULL);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.My_Delivery_History(12, ''''2026-09-01'''', ''''2026-09-30'''')'';
EXEC audit_public.[End];'),
(N'Reconcile_Order_Totals','PUBLIC_GUIDE',N'PU-4.8.b: Reconcile_Order_Totals is empty on consistent data and reports tampered orders',N'EXEC audit_public.[Begin] ''PU-4.8.b'', ''Unit'', ''Reconcile_Order_Totals is empty on consistent data and reports tampered orders'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.Reconcile_Order_Totals()'', ''order_id,expected_total,order_total,payment_amount'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (order_id INT, expected_total DECIMAL(10,2), order_total DECIMAL(10,2), payment_amount DECIMAL(10,2));
EXEC audit_public.[Rows] ''consistent seed'', N''SELECT * FROM dbo.Reconcile_Order_Totals()'';
EXEC audit_public.[Exec] N''UPDATE dbo.Payment SET amount = 250.00 WHERE order_id = 1; DELETE FROM dbo.Payment WHERE order_id = 7; UPDATE dbo.Orders SET total_amount = 150.00 WHERE order_id = 2;'';
INSERT INTO #S5PublicExpected VALUES (1, 260.00, 260.00, 250.00), (7, 100.00, 100.00, NULL), (2, 140.00, 150.00, 140.00);
EXEC audit_public.[Rows] ''tampered'', N''SELECT * FROM dbo.Reconcile_Order_Totals()'';
EXEC audit_public.[End];'),
(N'Platform_Health_Snapshot','PUBLIC_GUIDE',N'PU-4.8.d: Platform_Health_Snapshot on the seed data',N'EXEC audit_public.[Begin] ''PU-4.8.d'', ''Unit'', ''Platform_Health_Snapshot on the seed data'';
EXEC audit_public.[Cols] ''columns'', N''SELECT * FROM dbo.Platform_Health_Snapshot()'', ''active_businesses,available_riders,orders_today,avg_delivery_time_today,low_ratings_today'';
DROP TABLE IF EXISTS #S5PublicExpected;
CREATE TABLE #S5PublicExpected (active_businesses INT, available_riders INT, orders_today INT, avg_delivery_time_today DECIMAL(10,2), low_ratings_today INT);
INSERT INTO #S5PublicExpected VALUES (5, 4, 0, NULL, 0);
EXEC audit_public.[Rows] ''rows'', N''SELECT * FROM dbo.Platform_Health_Snapshot()'';
EXEC audit_public.[End];'),
(N'Test harness','HARNESS_CONTROL',N'Official public comparison helper accepts equal and empty row sets',N'CREATE TABLE #S5PublicExpected(v INT);
INSERT #S5PublicExpected VALUES(1);
EXEC audit_public.[Rows] N''equal rows'',N''SELECT CONVERT(INT,1) AS v'';
DELETE FROM #S5PublicExpected;
EXEC audit_public.[Rows] N''empty rows'',N''SELECT CONVERT(INT,1) AS v WHERE 1=0'';
'),
(N'Test harness','HARNESS_CONTROL',N'Official public comparison helper still rejects genuinely different rows',N'CREATE TABLE #S5PublicExpected(v INT);
INSERT #S5PublicExpected VALUES(1);
DECLARE @mismatch_seen BIT=0;
BEGIN TRY
    EXEC audit_public.[Rows] N''known mismatch'',N''SELECT CONVERT(INT,2) AS v'';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>51000 THROW;
    SET @mismatch_seen=1;
END CATCH;
IF @mismatch_seen<>1 THROW 51000,N''The public helper accepted different rows.'',1;
'),
(N'Test harness','HARNESS_CONTROL',N'Original public #Rows predicate has NULL for equal EXCEPT sets',N'CREATE TABLE #RowsProbeExpected(v INT);
CREATE TABLE #RowsProbeActual(v INT);
INSERT #RowsProbeExpected VALUES(1);
INSERT #RowsProbeActual VALUES(1);
DECLARE @missing NVARCHAR(MAX),@extra NVARCHAR(MAX);
SET @missing=(SELECT * FROM(SELECT * FROM #RowsProbeExpected EXCEPT SELECT * FROM #RowsProbeActual)x FOR JSON PATH,INCLUDE_NULL_VALUES);
SET @extra=(SELECT * FROM(SELECT * FROM #RowsProbeActual EXCEPT SELECT * FROM #RowsProbeExpected)x FOR JSON PATH,INCLUDE_NULL_VALUES);
DECLARE @diagnostic NVARCHAR(2048)=CONCAT(N''Original helper missing='',COALESCE(@missing,N''<NULL>''),N''; extra='',COALESCE(@extra,N''<NULL>''));
SET @observation=@diagnostic;
IF @missing IS NOT NULL OR @extra IS NOT NULL THROW 51000,@diagnostic,1;
');

DECLARE @test_database SYSNAME=N'LocalDeliveryMarketplace_Team_147_S5_TEST';
DECLARE @owned_database_id INT=NULL;
DECLARE @runner NVARCHAR(MAX)=N'
IF DB_NAME()<>@expected_database OR DB_ID()<>@expected_database_id
    THROW 51000,N''Wrong database context; no test data operations are allowed.'',1;

SET NOCOUNT ON;
SET XACT_ABORT OFF;
EXEC(N''CREATE PROCEDURE createAllTables
AS
BEGIN
CREATE TABLE Zone (
zone_id INT IDENTITY(1,1) PRIMARY KEY,
zone_name VARCHAR(50) NOT NULL UNIQUE,
delivery_fee DECIMAL(10,2) NOT NULL CHECK (delivery_fee >= 0)
);
CREATE TABLE Users (
user_id  INT IDENTITY(1,1) PRIMARY KEY,
first_name VARCHAR(30) NOT NULL,
middle_name VARCHAR(30),
last_name VARCHAR(30) NOT NULL,
username VARCHAR(30) NOT NULL UNIQUE,
password VARCHAR(30) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE,
dob DATE,
account_status VARCHAR(20) NOT NULL DEFAULT ''''Active''''
CHECK (account_status IN (''''Active'''', ''''Blacklisted''''))
);
CREATE TABLE User_Phone (
  user_id INT,
  phone char(11),
  PRIMARY KEY (user_id, phone),
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
CREATE TABLE Admin (
  admin_id INT PRIMARY KEY,
  role VARCHAR(20) NOT NULL DEFAULT ''''Super Admin''''
  CHECK (role IN (''''Super Admin'''',''''Zone Admin'''')),
  zone_id INT,
  FOREIGN KEY (admin_id) REFERENCES Users(user_id),
  FOREIGN KEY (zone_id) REFERENCES Zone(zone_id)
  );
CREATE TABLE Partner (
   partner_id INT PRIMARY KEY,
   FOREIGN KEY (partner_id) REFERENCES Users(user_id)
    );
CREATE TABLE Rider (
rider_id INT PRIMARY KEY,
vehicle_type VARCHAR(30) NOT NULL,
plate_no VARCHAR(15) NOT NULL UNIQUE,
license_no VARCHAR(20) NOT NULL UNIQUE,
is_available BIT NOT NULL DEFAULT 1,
zone_id INT NOT NULL,
FOREIGN KEY (rider_id) REFERENCES Users(user_id),
FOREIGN KEY (zone_id) REFERENCES Zone(zone_id)
);
CREATE TABLE Customer (
 customer_id INT PRIMARY KEY,
 wallet_balance DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (wallet_balance >= 0),
 FOREIGN KEY (customer_id) REFERENCES Users(user_id)
);
CREATE TABLE Address (
 address_id INT IDENTITY(1,1) PRIMARY KEY,
 description VARCHAR(150) NOT NULL,
 is_active BIT NOT NULL DEFAULT 1,
 customer_id INT NOT NULL,
 zone_id INT NOT NULL,
 FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
 FOREIGN KEY (zone_id) REFERENCES Zone(zone_id)
 );
 CREATE TABLE Card (
   card_id INT IDENTITY(1,1) PRIMARY KEY,
   card_no char(16) NOT NULL,
   card_holder_name VARCHAR(100) NOT NULL,
   expiration_date DATE NOT NULL,
   customer_id INT NOT NULL,
   FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
   UNIQUE (customer_id, card_no)
);
CREATE TABLE Business (
 business_id INT IDENTITY(1,1) PRIMARY KEY,
 name VARCHAR(100) NOT NULL,
 description VARCHAR(255),
 link_website VARCHAR(255),
 opening_hour TIME NOT NULL,
 closing_hour TIME NOT NULL,
 expected_delivery_time INT NOT NULL CHECK (expected_delivery_time > 0),
 status VARCHAR(20) NOT NULL DEFAULT ''''Pending''''
 CHECK (status IN (''''Pending'''', ''''Active'''', ''''Suspended'''', ''''Rejected'''')),
 suspension_reason VARCHAR(255),
 partner_id INT NOT NULL UNIQUE,
 zone_id INT NOT NULL,
 FOREIGN KEY (partner_id) REFERENCES Partner(partner_id),
 FOREIGN KEY (zone_id) REFERENCES Zone(zone_id)
 );
 CREATE TABLE Business_Phone(
  business_id INT,
  phone CHAR(11),
  PRIMARY KEY (business_id, phone),
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
 );
 CREATE TABLE Restaurant (
  business_id INT PRIMARY KEY,
  cuisine_type VARCHAR(50) NOT NULL,
  food_category VARCHAR(50) NOT NULL,
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
 );
 CREATE TABLE Pharmacy (
  business_id INT PRIMARY KEY,
  pharmacy_type VARCHAR(50) NOT NULL,
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
 );
 CREATE TABLE Blacklist (
  customer_id INT PRIMARY KEY,
  admin_id INT NOT NULL,
  reason VARCHAR(255) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
  FOREIGN KEY (admin_id) REFERENCES Admin(admin_id)
 );
 CREATE TABLE Product (
  product_id INT IDENTITY(1,1) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(255),
  category VARCHAR(50) NOT NULL,
  price DECIMAL(10,2) NOT NULL CHECK (price > 0),
  discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  is_available BIT NOT NULL DEFAULT 1,
  business_id INT NOT NULL,
  FOREIGN KEY (business_id) REFERENCES Business(business_id),
  CHECK (discount_amount >= 0 AND discount_amount <= 0.5 * price)
 );
 CREATE TABLE Favorite_Business (
  customer_id INT,
  business_id INT,
  PRIMARY KEY (customer_id, business_id),
  FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
);
 CREATE TABLE Favorite_Product (
  customer_id INT,
  product_id INT,
  PRIMARY KEY (customer_id, product_id),
  FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
  FOREIGN KEY (product_id) REFERENCES Product(product_id)
);
CREATE TABLE Voucher (
 voucher_id INT IDENTITY(1,1) PRIMARY KEY,
 promo_code VARCHAR(30) NOT NULL UNIQUE,
 is_percentage BIT NOT NULL,
 amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
 expiry_date DATE NOT NULL,
 status VARCHAR(20) NOT NULL DEFAULT ''''Unused''''
 CHECK (status IN (''''Unused'''', ''''Used'''')),
 customer_id INT NOT NULL,
 FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
CREATE TABLE Cart (
 cart_id INT IDENTITY(1,1) PRIMARY KEY,
 status VARCHAR(20) NOT NULL DEFAULT ''''Active''''
 CHECK (status IN (''''Active'''', ''''Checked Out'''')),
 created_at DATETIME NOT NULL DEFAULT GETDATE(),
 customer_id INT NOT NULL,
 address_id INT NOT NULL,
 FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
 FOREIGN KEY (address_id) REFERENCES Address(address_id)
);
CREATE TABLE CartItem (
 cart_id INT,
 product_id INT,
 quantity INT NOT NULL CHECK (quantity BETWEEN 1 AND 10),
 notes VARCHAR(255),
 unit_price DECIMAL(10,2),
 PRIMARY KEY (cart_id, product_id),
 FOREIGN KEY (cart_id) REFERENCES Cart(cart_id),
 FOREIGN KEY (product_id) REFERENCES Product(product_id)
);
CREATE TABLE Orders (
 order_id INT IDENTITY(1,1) PRIMARY KEY,
 order_date DATETIME NOT NULL,
 status VARCHAR(20) NOT NULL DEFAULT ''''Placed''''
 CHECK (status IN (''''Placed'''', ''''In Progress'''', ''''Delivered'''', ''''Cancelled'''')),
 discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
 total_amount DECIMAL(10,2) NOT NULL,
 cart_id INT NOT NULL UNIQUE,
 zone_id INT NOT NULL,
 voucher_id INT,
 FOREIGN KEY (cart_id) REFERENCES Cart(cart_id),
 FOREIGN KEY (zone_id) REFERENCES Zone(zone_id),
 FOREIGN KEY (voucher_id) REFERENCES Voucher(voucher_id)
 );
 CREATE TABLE SubOrder (
  suborder_id INT IDENTITY(1,1) PRIMARY KEY,
  status VARCHAR(20) NOT NULL DEFAULT ''''Placed''''
   CHECK (status IN (''''Placed'''',''''Assigned'''',''''Picked Up'''',''''Delivered'''',''''Cancelled'''')),
  total_price DECIMAL(10,2) NOT NULL,
  delivery_fee DECIMAL(10,2) NOT NULL,
  order_id INT NOT NULL,
  business_id INT NOT NULL,
  FOREIGN KEY (order_id) REFERENCES Orders(order_id),
  FOREIGN KEY (business_id) REFERENCES Business(business_id),
  UNIQUE (order_id, business_id)
  );
  CREATE TABLE Delivery (
  delivery_id INT IDENTITY(1,1) PRIMARY KEY,
  assigned_at DATETIME NOT NULL,
  picked_up_at DATETIME,
  delivered_at DATETIME,
  tracking_time INT,
  rider_rating INT CHECK (rider_rating BETWEEN 1 AND 5),
  suborder_id INT NOT NULL UNIQUE,
  rider_id INT NOT NULL,
  FOREIGN KEY (suborder_id) REFERENCES SubOrder(suborder_id),
  FOREIGN KEY (rider_id) REFERENCES Rider(rider_id)
);
CREATE TABLE Payment (
 payment_id INT IDENTITY(1,1) PRIMARY KEY,
 amount DECIMAL(10,2) NOT NULL,
 currency VARCHAR(3) NOT NULL DEFAULT ''''EGP'''',
 method VARCHAR(20) NOT NULL CHECK (method IN (''''Cash'''', ''''Card'''', ''''Wallet'''')),
 transaction_date DATETIME NOT NULL,
 refunded_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
 order_id INT NOT NULL UNIQUE,
 card_id INT,
 FOREIGN KEY (order_id) REFERENCES Orders(order_id),
 FOREIGN KEY (card_id) REFERENCES Card(card_id),
 CHECK (refunded_amount <= amount)
 );
CREATE TABLE Feedback (
 feedback_id INT IDENTITY(1,1) PRIMARY KEY,
 headline VARCHAR(100) NOT NULL,
 description VARCHAR(500),
 rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
 feedback_date DATETIME NOT NULL DEFAULT GETDATE(),
 suborder_id INT NOT NULL UNIQUE,
 FOREIGN KEY (suborder_id) REFERENCES SubOrder(suborder_id)
 );
 END;'');
EXEC dbo.createAllTables;
IF NOT ((SELECT COUNT(*) FROM (SELECT name AS table_name FROM sys.tables WHERE is_ms_shipped=0 AND schema_id=SCHEMA_ID(N''dbo'')) AS actual) = 25) THROW 51000, N''createAllTables must create exactly the supplied 25 dbo tables. Row count.'', 1;
IF EXISTS (SELECT name AS table_name FROM sys.tables WHERE is_ms_shipped=0 AND schema_id=SCHEMA_ID(N''dbo'') EXCEPT SELECT e.[table_name] FROM (VALUES (N''Zone''),
(N''Users''),
(N''User_Phone''),
(N''Admin''),
(N''Partner''),
(N''Rider''),
(N''Customer''),
(N''Address''),
(N''Card''),
(N''Business''),
(N''Business_Phone''),
(N''Restaurant''),
(N''Pharmacy''),
(N''Blacklist''),
(N''Product''),
(N''Favorite_Business''),
(N''Favorite_Product''),
(N''Voucher''),
(N''Cart''),
(N''CartItem''),
(N''Orders''),
(N''SubOrder''),
(N''Delivery''),
(N''Payment''),
(N''Feedback'')) AS e([table_name])) OR EXISTS (SELECT e.[table_name] FROM (VALUES (N''Zone''),
(N''Users''),
(N''User_Phone''),
(N''Admin''),
(N''Partner''),
(N''Rider''),
(N''Customer''),
(N''Address''),
(N''Card''),
(N''Business''),
(N''Business_Phone''),
(N''Restaurant''),
(N''Pharmacy''),
(N''Blacklist''),
(N''Product''),
(N''Favorite_Business''),
(N''Favorite_Product''),
(N''Voucher''),
(N''Cart''),
(N''CartItem''),
(N''Orders''),
(N''SubOrder''),
(N''Delivery''),
(N''Payment''),
(N''Feedback'')) AS e([table_name]) EXCEPT SELECT name AS table_name FROM sys.tables WHERE is_ms_shipped=0 AND schema_id=SCHEMA_ID(N''dbo'')) THROW 51000, N''createAllTables must create exactly the supplied 25 dbo tables.'', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1) THROW 51000, N''A foreign key is disabled or untrusted.'', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE is_disabled=1 OR is_not_trusted=1) THROW 51000, N''A CHECK constraint is disabled or untrusted.'', 1;

INSERT #S5Results(requirement,phase,case_name,status,detail)
VALUES(N''createAllTables'',''SCHEMA'',N''25 table names; FK and CHECK constraints enabled'',''PASS'',N''Created exactly the 25 original tables.'');
INSERT #S5Results(requirement,phase,case_name,status,detail) VALUES(N''Test harness'',''ENVIRONMENT'',N''Database collation and CHAR(160)'',''INFO'',CONCAT(N''Collation='',CONVERT(NVARCHAR(128),DATABASEPROPERTYEX(DB_NAME(),''Collation'')),N''; CHAR(160) is NULL='',CASE WHEN CHAR(160) IS NULL THEN 1 ELSE 0 END));
EXEC(N''CREATE SCHEMA audit AUTHORIZATION dbo;'');
EXEC(N''CREATE PROCEDURE audit.ResetData
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT<>0 THROW 51000,N''''Reset requires no ambient transaction.'''',1;
    DELETE dbo.Feedback; DELETE dbo.Payment; DELETE dbo.Delivery; DELETE dbo.SubOrder;
    DELETE dbo.Orders; DELETE dbo.CartItem; DELETE dbo.Cart; DELETE dbo.Voucher;
    DELETE dbo.Favorite_Product; DELETE dbo.Favorite_Business; DELETE dbo.Product;
    DELETE dbo.Blacklist; DELETE dbo.Pharmacy; DELETE dbo.Restaurant; DELETE dbo.Business_Phone;
    DELETE dbo.Business; DELETE dbo.Card; DELETE dbo.Address; DELETE dbo.Customer;
    DELETE dbo.Rider; DELETE dbo.Partner; DELETE dbo.Admin; DELETE dbo.User_Phone;
    DELETE dbo.Users; DELETE dbo.Zone;
    SET IDENTITY_INSERT dbo.Zone ON;
    INSERT dbo.Zone(zone_id,zone_name,delivery_fee) VALUES
    (1,''''North'''',10.00),(2,''''South'''',20.00),(3,''''Empty zone'''',30.00),(4,''''Orders only'''',5.00);
    SET IDENTITY_INSERT dbo.Zone OFF;
    SET IDENTITY_INSERT dbo.Users ON;
    INSERT dbo.Users(user_id,first_name,last_name,username,password,email,account_status) VALUES
    (1,''''Amir'''',''''Rider'''',''''r1'''',''''TestOnly'''',''''r1@test.invalid'''',''''Active''''),
    (2,''''Bassem'''',''''Rider'''',''''r2'''',''''TestOnly'''',''''r2@test.invalid'''',''''Active''''),
    (3,''''Carmen'''',''''Rider'''',''''r3'''',''''TestOnly'''',''''r3@test.invalid'''',''''Active''''),
    (4,''''Dalia'''',''''Rider'''',''''r4'''',''''TestOnly'''',''''r4@test.invalid'''',''''Active''''),
    (5,''''Ehab'''',''''Rider'''',''''r5'''',''''TestOnly'''',''''r5@test.invalid'''',''''Active''''),
    (6,''''Farah'''',''''Rider'''',''''r6'''',''''TestOnly'''',''''r6@test.invalid'''',''''Active''''),
    (7,''''Gamal'''',''''Rider'''',''''r7'''',''''TestOnly'''',''''r7@test.invalid'''',''''Active''''),
    (8,''''Hana'''',''''Rider'''',''''r8'''',''''TestOnly'''',''''r8@test.invalid'''',''''Blacklisted''''),
    (101,''''Owner'''',''''One'''',''''o1'''',''''TestOnly'''',''''o1@test.invalid'''',''''Active''''),
    (102,''''Owner'''',''''Two'''',''''o2'''',''''TestOnly'''',''''o2@test.invalid'''',''''Active''''),
    (103,''''Owner'''',''''Three'''',''''o3'''',''''TestOnly'''',''''o3@test.invalid'''',''''Active''''),
    (104,''''Owner'''',''''Four'''',''''o4'''',''''TestOnly'''',''''o4@test.invalid'''',''''Active''''),
    (105,''''Owner'''',''''Five'''',''''o5'''',''''TestOnly'''',''''o5@test.invalid'''',''''Active''''),
    (106,''''Owner'''',''''Six'''',''''o6'''',''''TestOnly'''',''''o6@test.invalid'''',''''Active''''),
    (201,''''Alice'''',''''Saleh'''',''''c1'''',''''TestOnly'''',''''c1@test.invalid'''',''''Active''''),
    (202,''''Omar'''',''''Nabil'''',''''c2'''',''''TestOnly'''',''''c2@test.invalid'''',''''Active''''),
    (203,''''No'''',''''History'''',''''c3'''',''''TestOnly'''',''''c3@test.invalid'''',''''Active''''),
    (204,''''No'''',''''Address'''',''''c4'''',''''TestOnly'''',''''c4@test.invalid'''',''''Active'''');
    SET IDENTITY_INSERT dbo.Users OFF;
    INSERT dbo.Rider(rider_id,vehicle_type,plate_no,license_no,is_available,zone_id) VALUES
    (1,''''Bike'''',''''P1'''',''''L1'''',1,2),(2,''''Bike'''',''''P2'''',''''L2'''',1,1),(3,''''Bike'''',''''P3'''',''''L3'''',1,1),
    (4,''''Bike'''',''''P4'''',''''L4'''',1,1),(5,''''Bike'''',''''P5'''',''''L5'''',1,1),(6,''''Bike'''',''''P6'''',''''L6'''',1,1),
    (7,''''Bike'''',''''P7'''',''''L7'''',1,3),(8,''''Bike'''',''''P8'''',''''L8'''',0,2);
    INSERT dbo.Partner(partner_id) VALUES(101),(102),(103),(104),(105),(106);
    INSERT dbo.Customer(customer_id,wallet_balance) VALUES(201,1000),(202,1000),(203,0),(204,0);
    SET IDENTITY_INSERT dbo.Address ON;
    INSERT dbo.Address(address_id,description,is_active,customer_id,zone_id) VALUES
    (1,''''Original North address'''',0,201,1),(2,''''Current South address'''',1,201,2),
    (3,''''Omar North address'''',1,202,1),(4,''''Omar old South address'''',0,202,2),
    (5,''''No-history North address'''',1,203,1),(6,''''Inactive address'''',0,204,1),
    (7,''''Old empty-zone address'''',0,201,3),(8,''''Orders-only zone address'''',0,201,4);
    SET IDENTITY_INSERT dbo.Address OFF;
    SET IDENTITY_INSERT dbo.Card ON;
    INSERT dbo.Card(card_id,card_no,card_holder_name,expiration_date,customer_id) VALUES
    (1,''''1111222233334444'''',''''Alice Saleh'''',''''20991231'''',201),
    (2,''''4444333322221111'''',''''Omar Nabil'''',''''20991231'''',202);
    SET IDENTITY_INSERT dbo.Card OFF;
    SET IDENTITY_INSERT dbo.Business ON;
    INSERT dbo.Business(business_id,name,opening_hour,closing_hour,expected_delivery_time,status,partner_id,zone_id) VALUES
    (1,''''North Kitchen'''',''''08:00'''',''''23:00'''',30,''''Active'''',101,1),
    (2,''''Suspended Shop'''',''''08:00'''',''''23:00'''',30,''''Suspended'''',102,1),
    (3,''''South Kitchen'''',''''08:00'''',''''23:00'''',30,''''Active'''',103,2),
    (4,''''Pending Shop'''',''''08:00'''',''''23:00'''',30,''''Pending'''',104,1),
    (5,''''Rejected Shop'''',''''08:00'''',''''23:00'''',30,''''Rejected'''',105,1),
    (6,''''North Market'''',''''08:00'''',''''23:00'''',30,''''Active'''',106,1);
    SET IDENTITY_INSERT dbo.Business OFF;
    INSERT dbo.Restaurant(business_id,cuisine_type,food_category) VALUES
    (1,''''Egyptian'''',''''Meals''''),(3,''''Egyptian'''',''''Meals''''),(6,''''Egyptian'''',''''Meals'''');
    INSERT dbo.Pharmacy(business_id,pharmacy_type) VALUES(2,''''Retail''''),(4,''''Retail''''),(5,''''Retail'''');
    SET IDENTITY_INSERT dbo.Product ON;
    INSERT dbo.Product(product_id,name,category,price,discount_amount,is_available,business_id) VALUES
    (1,''''History A'''',''''A'''',100,0,1,1),(2,''''History B'''',''''B'''',100,0,1,1),
    (3,''''History C'''',''''C'''',100,0,1,3),(4,''''History A South'''',''''A'''',100,0,1,3),
    (5,''''Shop two item'''',''''Test'''',100,0,1,2),(6,''''Shop four item'''',''''Test'''',100,0,1,4),
    (7,''''Shop five item'''',''''Test'''',100,0,1,5),(8,''''Market item'''',''''Test'''',100,0,1,6),
    (10,''''Candidate 10'''',''''A'''',100,20,1,1),(11,''''Candidate 11'''',''''B'''',50,5,1,1),
    (12,''''Candidate 12'''',''''A'''',50.55,0.10,1,1),(13,''''Suspended candidate'''',''''A'''',100,0,1,2),
    (14,''''South candidate'''',''''A'''',100,0,1,3),(15,''''Unavailable candidate'''',''''A'''',100,0,0,1),
    (16,''''New category candidate'''',''''C'''',100,0,1,1),(17,''''Candidate 17'''',''''A'''',100,0,1,6),
    (18,''''Candidate 18'''',''''B'''',100,0,1,6),(19,''''Pending candidate'''',''''A'''',100,0,1,4),
    (20,''''Rejected candidate'''',''''A'''',100,0,1,5),
    (21,''''Candidate 21'''',''''A'''',100,0,1,1),(22,''''Candidate 22'''',''''A'''',100,0,1,1),
    (23,''''Candidate 23'''',''''A'''',100,0,1,1),(24,''''Candidate 24'''',''''A'''',100,0,1,1),
    (25,''''Candidate 25'''',''''A'''',100,0,1,1),(26,''''Candidate 26'''',''''A'''',100,0,1,1),
    (27,''''Candidate 27'''',''''A'''',100,0,1,1),(28,''''Candidate 28'''',''''A'''',100,0,1,1),
    (29,''''Candidate 29'''',''''A'''',100,0,1,1),(30,''''Candidate 30'''',''''A'''',100,0,1,1),
    (31,''''Candidate 31'''',''''A'''',100,0,1,1),(32,''''Candidate 32'''',''''A'''',100,0,1,1),
    (33,''''Candidate 33'''',''''A'''',100,0,1,1),(34,''''Candidate 34'''',''''A'''',100,0,1,1),
    (35,''''Candidate 35'''',''''A'''',100,0,1,1);
    SET IDENTITY_INSERT dbo.Product OFF;
    SET IDENTITY_INSERT dbo.Voucher ON;
    INSERT dbo.Voucher(voucher_id,promo_code,is_percentage,amount,expiry_date,status,customer_id)
    VALUES(1,''''FIXED10'''',0,10,''''20991231'''',''''Used'''',201);
    SET IDENTITY_INSERT dbo.Voucher OFF;
END;'');
EXEC(N''CREATE PROCEDURE audit.CaptureState
    @state NVARCHAR(MAX) OUTPUT,
    @ignore1 SYSNAME=NULL, @ignore2 SYSNAME=NULL, @ignore3 SYSNAME=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @state=(
        SELECT
            JSON_QUERY(CASE WHEN @ignore1=N''''Zone'''' OR @ignore2=N''''Zone'''' OR @ignore3=N''''Zone'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Zone] ORDER BY zone_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Zone],
            JSON_QUERY(CASE WHEN @ignore1=N''''Users'''' OR @ignore2=N''''Users'''' OR @ignore3=N''''Users'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Users] ORDER BY user_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Users],
            JSON_QUERY(CASE WHEN @ignore1=N''''User_Phone'''' OR @ignore2=N''''User_Phone'''' OR @ignore3=N''''User_Phone'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[User_Phone] ORDER BY user_id,phone FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [User_Phone],
            JSON_QUERY(CASE WHEN @ignore1=N''''Admin'''' OR @ignore2=N''''Admin'''' OR @ignore3=N''''Admin'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Admin] ORDER BY admin_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Admin],
            JSON_QUERY(CASE WHEN @ignore1=N''''Partner'''' OR @ignore2=N''''Partner'''' OR @ignore3=N''''Partner'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Partner] ORDER BY partner_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Partner],
            JSON_QUERY(CASE WHEN @ignore1=N''''Rider'''' OR @ignore2=N''''Rider'''' OR @ignore3=N''''Rider'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Rider] ORDER BY rider_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Rider],
            JSON_QUERY(CASE WHEN @ignore1=N''''Customer'''' OR @ignore2=N''''Customer'''' OR @ignore3=N''''Customer'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Customer] ORDER BY customer_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Customer],
            JSON_QUERY(CASE WHEN @ignore1=N''''Address'''' OR @ignore2=N''''Address'''' OR @ignore3=N''''Address'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Address] ORDER BY address_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Address],
            JSON_QUERY(CASE WHEN @ignore1=N''''Card'''' OR @ignore2=N''''Card'''' OR @ignore3=N''''Card'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Card] ORDER BY card_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Card],
            JSON_QUERY(CASE WHEN @ignore1=N''''Business'''' OR @ignore2=N''''Business'''' OR @ignore3=N''''Business'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Business] ORDER BY business_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Business],
            JSON_QUERY(CASE WHEN @ignore1=N''''Business_Phone'''' OR @ignore2=N''''Business_Phone'''' OR @ignore3=N''''Business_Phone'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Business_Phone] ORDER BY business_id,phone FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Business_Phone],
            JSON_QUERY(CASE WHEN @ignore1=N''''Restaurant'''' OR @ignore2=N''''Restaurant'''' OR @ignore3=N''''Restaurant'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Restaurant] ORDER BY business_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Restaurant],
            JSON_QUERY(CASE WHEN @ignore1=N''''Pharmacy'''' OR @ignore2=N''''Pharmacy'''' OR @ignore3=N''''Pharmacy'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Pharmacy] ORDER BY business_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Pharmacy],
            JSON_QUERY(CASE WHEN @ignore1=N''''Blacklist'''' OR @ignore2=N''''Blacklist'''' OR @ignore3=N''''Blacklist'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Blacklist] ORDER BY customer_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Blacklist],
            JSON_QUERY(CASE WHEN @ignore1=N''''Product'''' OR @ignore2=N''''Product'''' OR @ignore3=N''''Product'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Product] ORDER BY product_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Product],
            JSON_QUERY(CASE WHEN @ignore1=N''''Favorite_Business'''' OR @ignore2=N''''Favorite_Business'''' OR @ignore3=N''''Favorite_Business'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Favorite_Business] ORDER BY customer_id,business_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Favorite_Business],
            JSON_QUERY(CASE WHEN @ignore1=N''''Favorite_Product'''' OR @ignore2=N''''Favorite_Product'''' OR @ignore3=N''''Favorite_Product'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Favorite_Product] ORDER BY customer_id,product_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Favorite_Product],
            JSON_QUERY(CASE WHEN @ignore1=N''''Voucher'''' OR @ignore2=N''''Voucher'''' OR @ignore3=N''''Voucher'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Voucher] ORDER BY voucher_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Voucher],
            JSON_QUERY(CASE WHEN @ignore1=N''''Cart'''' OR @ignore2=N''''Cart'''' OR @ignore3=N''''Cart'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Cart] ORDER BY cart_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Cart],
            JSON_QUERY(CASE WHEN @ignore1=N''''CartItem'''' OR @ignore2=N''''CartItem'''' OR @ignore3=N''''CartItem'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[CartItem] ORDER BY cart_id,product_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [CartItem],
            JSON_QUERY(CASE WHEN @ignore1=N''''Orders'''' OR @ignore2=N''''Orders'''' OR @ignore3=N''''Orders'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Orders] ORDER BY order_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Orders],
            JSON_QUERY(CASE WHEN @ignore1=N''''SubOrder'''' OR @ignore2=N''''SubOrder'''' OR @ignore3=N''''SubOrder'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[SubOrder] ORDER BY suborder_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [SubOrder],
            JSON_QUERY(CASE WHEN @ignore1=N''''Delivery'''' OR @ignore2=N''''Delivery'''' OR @ignore3=N''''Delivery'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Delivery] ORDER BY delivery_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Delivery],
            JSON_QUERY(CASE WHEN @ignore1=N''''Payment'''' OR @ignore2=N''''Payment'''' OR @ignore3=N''''Payment'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Payment] ORDER BY payment_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Payment],
            JSON_QUERY(CASE WHEN @ignore1=N''''Feedback'''' OR @ignore2=N''''Feedback'''' OR @ignore3=N''''Feedback'''' THEN N''''[]'''' ELSE (SELECT * FROM dbo.[Feedback] ORDER BY feedback_id FOR JSON PATH, INCLUDE_NULL_VALUES) END) AS [Feedback]
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    );
END;'');

DECLARE @object SYSNAME,@definition NVARCHAR(MAX),@qualified NVARCHAR(776),@refresh INT;
DECLARE modules CURSOR LOCAL FAST_FORWARD FOR
    SELECT object_name,definition FROM #S5Definitions ORDER BY object_name;
OPEN modules;
FETCH NEXT FROM modules INTO @object,@definition;
WHILE @@FETCH_STATUS=0
BEGIN
    BEGIN TRY
        EXEC sys.sp_executesql @definition;
        SET @qualified=N''dbo.''+QUOTENAME(@object);
        EXEC @refresh=sys.sp_refreshsqlmodule @name=@qualified;
        IF @refresh<>0 THROW 51000,N''Module metadata refresh failed.'',1;
        INSERT #S5Results(requirement,phase,case_name,status,detail)
        VALUES(@object,''COMPILATION'',N''CREATE OR ALTER and sp_refreshsqlmodule'',''PASS'',N''Object created and metadata refreshed in the isolated database.'');
    END TRY
    BEGIN CATCH
        INSERT #S5Results(requirement,phase,case_name,status,error_number,detail)
        VALUES(@object,''COMPILATION'',N''CREATE OR ALTER and sp_refreshsqlmodule'',''FAIL'',ERROR_NUMBER(),ERROR_MESSAGE());
    END CATCH;
    FETCH NEXT FROM modules INTO @object,@definition;
END;
CLOSE modules;
DEALLOCATE modules;


-- Supplied public assertions, adapted only for isolated routing and reliable harness helpers.
EXEC(N''CREATE SCHEMA audit_public AUTHORIZATION dbo;'');
CREATE TABLE #S5PublicLast(rc INT,ok BIT);
EXEC(N''CREATE PROCEDURE audit_public.[Fail] @msg NVARCHAR(MAX) AS BEGIN SET NOCOUNT ON; DECLARE @message NVARCHAR(2048)=LEFT(@msg,2048); THROW 51000,@message,1; END;'');
EXEC(N''CREATE PROCEDURE audit_public.[DbState] @state NVARCHAR(MAX) OUTPUT AS BEGIN SET NOCOUNT ON; EXEC audit.CaptureState @state=@state OUTPUT; END;'');
EXEC(N''/* Runs a statement that must succeed. */
CREATE PROCEDURE audit_public.[Exec] @sql NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC sp_executesql @sql;
    END TRY
    BEGIN CATCH
        DECLARE @m NVARCHAR(MAX) = N''''Unexpected error in ['''' + LEFT(@sql, 200) + N'''']: '''' + ERROR_MESSAGE();
        IF @@TRANCOUNT > 0 ROLLBACK;
        EXEC audit_public.[Fail] @m;
        RETURN;
    END CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK;
        DECLARE @m2 NVARCHAR(MAX) = N''''The call left a transaction open: '''' + LEFT(@sql, 200);
        EXEC audit_public.[Fail] @m2;
    END
END'');
EXEC(N''/* Calls a stored procedure and checks the integer it returns (0 = success, negative = error code of Section 2.4).
   @call is the call without "EXEC": procedure name followed by its arguments. An OUTPUT bit may be passed as @ok.
   A call with a negative expected code must also leave every table unchanged. The returned code and @ok are kept in #S5PublicLast. */
CREATE PROCEDURE audit_public.[Rc] @label NVARCHAR(200), @call NVARCHAR(MAX), @expected INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @before NVARCHAR(MAX), @after NVARCHAR(MAX), @rc INT = NULL, @ok BIT = NULL, @q NVARCHAR(MAX),
            @m NVARCHAR(MAX), @errno INT = NULL, @errmsg NVARCHAR(4000);
    EXEC audit_public.[DbState] @before OUTPUT;
    SET @q = N''''EXEC @rc = '''' + @call;
    BEGIN TRY
        EXEC sp_executesql @q, N''''@rc INT OUTPUT, @ok BIT OUTPUT'''', @rc OUTPUT, @ok OUTPUT;
    END TRY
    BEGIN CATCH
        SELECT @errno = ERROR_NUMBER(), @errmsg = ERROR_MESSAGE();
    END CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK;
        SET @m = @label + N'''': the call left a transaction open: '''' + LEFT(@call, 200);
        EXEC audit_public.[Fail] @m;
    END
    DELETE FROM #S5PublicLast;
    INSERT INTO #S5PublicLast VALUES (@rc, @ok);
    IF @errno IS NOT NULL
    BEGIN
        SET @m = @label + N'''': the call raised an error instead of returning '''' + CAST(@expected AS NVARCHAR(10))
               + N'''' ['''' + LEFT(@call, 200) + N'''']: '''' + @errmsg;
        EXEC audit_public.[Fail] @m;
        RETURN;
    END
    IF ISNULL(@rc, 999) <> @expected
    BEGIN
        SET @m = @label + N'''': expected return code '''' + CAST(@expected AS NVARCHAR(10)) + N'''' but got ''''
               + ISNULL(CAST(@rc AS NVARCHAR(10)), N''''NULL'''') + N'''' ['''' + LEFT(@call, 200) + N'''']'''';
        EXEC audit_public.[Fail] @m;
    END
    IF @expected <> 0
    BEGIN
        EXEC audit_public.[DbState] @after OUTPUT;
        IF @before <> @after
        BEGIN
            SET @m = @label + N'''': the rejected call changed the database ['''' + LEFT(@call, 200) + N'''']'''';
            EXEC audit_public.[Fail] @m;
        END
    END
END'');
EXEC(N''/* Compares one scalar value (the query must return a single value) with the expected value, after converting both to @type. */
CREATE PROCEDURE audit_public.[Eq] @label NVARCHAR(200), @query NVARCHAR(MAX), @expected NVARCHAR(4000), @type NVARCHAR(50) = N''''NVARCHAR(4000)''''
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @got NVARCHAR(4000), @exp NVARCHAR(4000), @m NVARCHAR(MAX), @q NVARCHAR(MAX);
    BEGIN TRY
        SET @q = N''''SELECT @v = CONVERT(NVARCHAR(4000), CONVERT('''' + @type + N'''', ('''' + @query + N'''')))'''';
        EXEC sp_executesql @q, N''''@v NVARCHAR(4000) OUTPUT'''', @got OUTPUT;
        SET @q = N''''SELECT @v = CONVERT(NVARCHAR(4000), CONVERT('''' + @type + N'''', @x))'''';
        EXEC sp_executesql @q, N''''@x NVARCHAR(4000), @v NVARCHAR(4000) OUTPUT'''', @expected, @exp OUTPUT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        SET @m = @label + N'''': error while evaluating ['''' + LEFT(@query, 200) + N'''']: '''' + ERROR_MESSAGE();
        EXEC audit_public.[Fail] @m;
        RETURN;
    END CATCH
    IF ISNULL(@got, N''''<NULL>'''') <> ISNULL(@exp, N''''<NULL>'''')
    BEGIN
        SET @m = @label + N'''': expected '''' + ISNULL(@exp, N''''NULL'''') + N'''' but got '''' + ISNULL(@got, N''''NULL'''');
        EXEC audit_public.[Fail] @m;
    END
END'');
EXEC(N''/* Compares the rows returned by @query with the rows of #S5PublicExpected (same column order and types; order of rows is ignored). */
CREATE PROCEDURE audit_public.[Rows] @label NVARCHAR(200), @query NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @m NVARCHAR(MAX), @ne INT, @na INT, @missing NVARCHAR(MAX), @extra NVARCHAR(MAX);
    IF OBJECT_ID(''''tempdb..#S5PublicExpected'''') IS NULL
    BEGIN
        EXEC audit_public.[Fail] N''''Harness error: #S5PublicExpected is missing.'''';
        RETURN;
    END
    SELECT TOP 0 * INTO #S5PublicActual FROM #S5PublicExpected;
    BEGIN TRY
        INSERT INTO #S5PublicActual EXEC sp_executesql @query;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        SET @m = @label + N'''': error while running ['''' + LEFT(@query, 200) + N'''']: '''' + ERROR_MESSAGE();
        EXEC audit_public.[Fail] @m;
        RETURN;
    END CATCH
    SELECT @ne = COUNT(*) FROM #S5PublicExpected;
    SELECT @na = COUNT(*) FROM #S5PublicActual;
    SET @missing = (SELECT * FROM (SELECT * FROM #S5PublicExpected EXCEPT SELECT * FROM #S5PublicActual) x FOR JSON PATH, INCLUDE_NULL_VALUES);
    SET @extra   = (SELECT * FROM (SELECT * FROM #S5PublicActual EXCEPT SELECT * FROM #S5PublicExpected) x FOR JSON PATH, INCLUDE_NULL_VALUES);
    IF @ne <> @na OR @missing IS NOT NULL OR @extra IS NOT NULL
    BEGIN
        SET @m = @label + N'''': expected '''' + CAST(@ne AS NVARCHAR(10)) + N'''' row(s), got '''' + CAST(@na AS NVARCHAR(10))
               + N''''. Missing rows: '''' + ISNULL(@missing, N''''none'''') + N''''. Unexpected rows: '''' + ISNULL(@extra, N''''none'''');
        EXEC audit_public.[Fail] @m;
    END
END'');
EXEC(N''/* Checks the names and order of the columns returned by @query. */
CREATE PROCEDURE audit_public.[Cols] @label NVARCHAR(200), @query NVARCHAR(MAX), @expected NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @got NVARCHAR(MAX), @err NVARCHAR(4000), @m NVARCHAR(MAX);
    SELECT TOP 1 @err = error_message
    FROM sys.dm_exec_describe_first_result_set(@query, NULL, 0)
    WHERE error_number IS NOT NULL;
    IF @err IS NOT NULL
    BEGIN
        SET @m = @label + N'''': cannot describe ['''' + LEFT(@query, 200) + N'''']: '''' + @err;
        EXEC audit_public.[Fail] @m;
        RETURN;
    END
    SELECT @got = STRING_AGG(CAST(name AS NVARCHAR(MAX)), N'''','''') WITHIN GROUP (ORDER BY column_ordinal)
    FROM sys.dm_exec_describe_first_result_set(@query, NULL, 0)
    WHERE is_hidden = 0;
    IF ISNULL(@got, N'''''''') <> REPLACE(@expected, N'''' '''', N'''''''')
    BEGIN
        SET @m = @label + N'''': expected columns ('''' + @expected + N'''') but got ('''' + ISNULL(@got, N''''none'''') + N'''')'''';
        EXEC audit_public.[Fail] @m;
    END
END'');
EXEC(N''CREATE PROCEDURE audit_public.[Begin] @id VARCHAR(30),@kind VARCHAR(10),@description NVARCHAR(300) AS BEGIN SET NOCOUNT ON; IF @@TRANCOUNT<>0 THROW 51000,N''''Public case needs no ambient transaction.'''',1; EXEC audit_public.[ResetData]; END;'');
EXEC(N''CREATE PROCEDURE audit_public.[End] AS BEGIN SET NOCOUNT ON; END;'');
EXEC(N''/* Deletes every row, resets identities and reloads the seed data. */
CREATE PROCEDURE audit_public.[ResetData]
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Feedback;
    DELETE FROM dbo.Payment;
    DELETE FROM dbo.Delivery;
    DELETE FROM dbo.SubOrder;
    DELETE FROM dbo.Orders;
    DELETE FROM dbo.CartItem;
    DELETE FROM dbo.Cart;
    DELETE FROM dbo.Voucher;
    DELETE FROM dbo.Favorite_Product;
    DELETE FROM dbo.Favorite_Business;
    DELETE FROM dbo.Product;
    DELETE FROM dbo.Blacklist;
    DELETE FROM dbo.Pharmacy;
    DELETE FROM dbo.Restaurant;
    DELETE FROM dbo.Business_Phone;
    DELETE FROM dbo.Business;
    DELETE FROM dbo.Card;
    DELETE FROM dbo.Address;
    DELETE FROM dbo.Customer;
    DELETE FROM dbo.Rider;
    DELETE FROM dbo.Partner;
    DELETE FROM dbo.Admin;
    DELETE FROM dbo.User_Phone;
    DELETE FROM dbo.Users;
    DELETE FROM dbo.Zone;
    DECLARE @sql NVARCHAR(MAX) = N'''''''';
    SELECT @sql = @sql + N''''DBCC CHECKIDENT (''''''''dbo.'''' + OBJECT_NAME(ic.object_id) + N'''''''''''', RESEED, 0) WITH NO_INFOMSGS; ''''
    FROM sys.identity_columns ic
    JOIN sys.tables t ON t.object_id = ic.object_id
    WHERE ic.last_value IS NOT NULL AND t.schema_id = SCHEMA_ID(''''dbo'''');
    EXEC sp_executesql @sql;
    EXEC audit_public.[SeedData];
END'');
EXEC(N''CREATE PROCEDURE audit_public.[SeedData]
AS
BEGIN
    SET NOCOUNT ON;
    /* ---------------- Zones ---------------- */
    SET IDENTITY_INSERT dbo.Zone ON;
    INSERT INTO dbo.Zone (zone_id, zone_name, delivery_fee) VALUES
        (1, ''''Maadi'''', 20.00),
        (2, ''''Zamalek'''', 25.00),
        (3, ''''New Cairo'''', 30.00),
        (4, ''''Heliopolis'''', 15.00);
    SET IDENTITY_INSERT dbo.Zone OFF;

    /* ---------------- Users: 1-3 admins, 4-11 and 24 partners, 12-16 riders, 17-23 customers ---------------- */
    SET IDENTITY_INSERT dbo.Users ON;
    INSERT INTO dbo.Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES
        (1,  ''''Mona'''',    ''''Adel'''',   ''''Hassan'''',  ''''mona.hassan'''',   ''''Pass@001'''', ''''mona.hassan@mail.com'''',   ''''1985-03-12'''', ''''Active''''),
        (2,  ''''Karim'''',   NULL,     ''''Adel'''',    ''''karim.adel'''',    ''''Pass@002'''', ''''karim.adel@mail.com'''',    ''''1990-07-01'''', ''''Active''''),
        (3,  ''''Hana'''',    NULL,     ''''Samir'''',   ''''hana.samir'''',    ''''Pass@003'''', ''''hana.samir@mail.com'''',    ''''1992-11-23'''', ''''Active''''),
        (4,  ''''Tarek'''',   ''''Ali'''',    ''''Fouad'''',   ''''tarek.fouad'''',   ''''Pass@004'''', ''''tarek.fouad@mail.com'''',   ''''1980-01-15'''', ''''Active''''),
        (5,  ''''Laura'''',   NULL,     ''''Bianchi'''', ''''laura.bianchi'''', ''''Pass@005'''', ''''laura.bianchi@mail.com'''', ''''1983-04-30'''', ''''Active''''),
        (6,  ''''Seif'''',    NULL,     ''''Mahmoud'''', ''''seif.mahmoud'''',  ''''Pass@006'''', ''''seif.mahmoud@mail.com'''',  ''''1979-09-09'''', ''''Active''''),
        (7,  ''''Kenji'''',   NULL,     ''''Sato'''',    ''''kenji.sato'''',    ''''Pass@007'''', ''''kenji.sato@mail.com'''',    ''''1987-02-14'''', ''''Active''''),
        (8,  ''''Dina'''',    NULL,     ''''Fathy'''',   ''''dina.fathy'''',    ''''Pass@008'''', ''''dina.fathy@mail.com'''',    ''''1991-06-18'''', ''''Active''''),
        (9,  ''''Rania'''',   NULL,     ''''Ezz'''',     ''''rania.ezz'''',     ''''Pass@009'''', ''''rania.ezz@mail.com'''',     ''''1984-12-02'''', ''''Active''''),
        (10, ''''Hassan'''',  NULL,     ''''Gaber'''',   ''''hassan.gaber'''',  ''''Pass@010'''', ''''hassan.gaber@mail.com'''',  ''''1978-08-25'''', ''''Active''''),
        (11, ''''Mai'''',     NULL,     ''''Lotfy'''',   ''''mai.lotfy'''',     ''''Pass@011'''', ''''mai.lotfy@mail.com'''',     ''''1995-03-03'''', ''''Active''''),
        (12, ''''Ali'''',     NULL,     ''''Ibrahim'''', ''''ali.ibrahim'''',   ''''Pass@012'''', ''''ali.ibrahim@mail.com'''',   ''''1998-05-05'''', ''''Active''''),
        (13, ''''Mostafa'''', NULL,     ''''Kamal'''',   ''''mostafa.kamal'''', ''''Pass@013'''', ''''mostafa.kamal@mail.com'''', ''''1997-10-10'''', ''''Active''''),
        (14, ''''Yehia'''',   NULL,     ''''Saad'''',    ''''yehia.saad'''',    ''''Pass@014'''', ''''yehia.saad@mail.com'''',    ''''1999-01-20'''', ''''Active''''),
        (15, ''''Ziad'''',    NULL,     ''''Nabil'''',   ''''ziad.nabil'''',    ''''Pass@015'''', ''''ziad.nabil@mail.com'''',    ''''1996-04-04'''', ''''Active''''),
        (16, ''''Fady'''',    NULL,     ''''Ramzy'''',   ''''fady.ramzy'''',    ''''Pass@016'''', ''''fady.ramzy@mail.com'''',    ''''1994-07-07'''', ''''Active''''),
        (17, ''''Ahmed'''',   ''''Samy'''',   ''''Salem'''',   ''''ahmed.salem'''',   ''''Pass@017'''', ''''ahmed.salem@mail.com'''',   ''''2000-02-02'''', ''''Active''''),
        (18, ''''Sara'''',    NULL,     ''''Mostafa'''', ''''sara.mostafa'''',  ''''Pass@018'''', ''''sara.mostafa@mail.com'''',  ''''2001-08-08'''', ''''Active''''),
        (19, ''''Omar'''',    NULL,     ''''Khaled'''',  ''''omar.khaled'''',   ''''Pass@019'''', ''''omar.khaled@mail.com'''',   ''''1999-09-19'''', ''''Active''''),
        (20, ''''Laila'''',   NULL,     ''''Hany'''',    ''''laila.hany'''',    ''''Pass@020'''', ''''laila.hany@mail.com'''',    ''''2002-12-12'''', ''''Active''''),
        (21, ''''Youssef'''', NULL,     ''''Amin'''',    ''''youssef.amin'''',  ''''Pass@021'''', ''''youssef.amin@mail.com'''',  ''''1993-03-21'''', ''''Blacklisted''''),
        (22, ''''Nour'''',    NULL,     ''''Tamer'''',   ''''nour.tamer'''',    ''''Pass@022'''', ''''nour.tamer@mail.com'''',    ''''2003-06-22'''', ''''Active''''),
        (23, ''''Farida'''',  NULL,     ''''Naguib'''',  ''''farida.naguib'''', ''''Pass@023'''', ''''farida.naguib@mail.com'''', ''''2000-10-10'''', ''''Active''''),
        (24, ''''Nabil'''',   NULL,     ''''Fares'''',   ''''nabil.fares'''',   ''''Pass@024'''', ''''nabil.fares@mail.com'''',   ''''1986-05-17'''', ''''Active'''');
    SET IDENTITY_INSERT dbo.Users OFF;

    INSERT INTO dbo.User_Phone (user_id, phone) VALUES
        (1, ''''01000000001''''), (2, ''''01000000002''''), (3, ''''01000000003''''), (4, ''''01000000004''''),
        (5, ''''01000000005''''), (6, ''''01000000006''''), (7, ''''01000000007''''), (8, ''''01000000008''''),
        (9, ''''01000000009''''), (10, ''''01000000010''''), (11, ''''01000000011''''), (12, ''''01000000012''''),
        (13, ''''01000000013''''), (14, ''''01000000014''''), (15, ''''01000000015''''), (16, ''''01000000016''''),
        (17, ''''01000000017''''), (17, ''''01100000017''''), (18, ''''01000000018''''), (19, ''''01000000019''''),
        (20, ''''01000000020''''), (21, ''''01000000021''''), (22, ''''01000000022''''), (23, ''''01000000023''''),
        (24, ''''01000000024'''');

    INSERT INTO dbo.Admin (admin_id, role, zone_id) VALUES
        (1, ''''Super Admin'''', NULL),
        (2, ''''Zone Admin'''', 1),
        (3, ''''Zone Admin'''', 2);

    INSERT INTO dbo.Partner (partner_id) VALUES (4), (5), (6), (7), (8), (9), (10), (11), (24);

    INSERT INTO dbo.Rider (rider_id, vehicle_type, plate_no, license_no, is_available, zone_id) VALUES
        (12, ''''Motorcycle'''', ''''MAA-1201'''', ''''LIC-1201'''', 1, 1),
        (13, ''''Motorcycle'''', ''''MAA-1302'''', ''''LIC-1302'''', 1, 1),
        (14, ''''Bicycle'''',    ''''MAA-1403'''', ''''LIC-1403'''', 0, 1),
        (15, ''''Motorcycle'''', ''''ZAM-1504'''', ''''LIC-1504'''', 1, 2),
        (16, ''''Car'''',        ''''NCA-1605'''', ''''LIC-1605'''', 1, 3);

    INSERT INTO dbo.Customer (customer_id, wallet_balance) VALUES
        (17, 500.00),
        (18, 50.00),
        (19, 0.00),
        (20, 100.00),
        (21, 0.00),
        (22, 25.00),
        (23, 0.00);

    /* ---------------- Addresses (exactly one active address per customer) and cards ---------------- */
    SET IDENTITY_INSERT dbo.Address ON;
    INSERT INTO dbo.Address (address_id, description, is_active, customer_id, zone_id) VALUES
        (1,  ''''Street 9 Building 12'''',   1, 17, 1),
        (2,  ''''Zamalek Tower Apt 3'''',    0, 17, 2),
        (3,  ''''Dokki Old Flat'''',         0, 17, 2),
        (4,  ''''Road 233 Villa 7'''',       1, 18, 1),
        (5,  ''''Zamalek Tower Apt 3'''',    1, 19, 2),
        (6,  ''''Fifth Settlement B5'''',    1, 20, 3),
        (7,  ''''Degla Street 4'''',         1, 21, 1),
        (8,  ''''Road 233 Villa 7'''',       1, 22, 1),
        (9,  ''''Old Heliopolis Flat'''',    0, 20, 4),
        (10, ''''Maadi Corniche 5'''',       0, 17, 1),
        (11, ''''Sarayat Street 8'''',       1, 23, 1),
        (12, ''''Fifth Settlement B9'''',    0, 20, 3);
    SET IDENTITY_INSERT dbo.Address OFF;

    SET IDENTITY_INSERT dbo.Card ON;
    INSERT INTO dbo.Card (card_id, card_no, card_holder_name, expiration_date, customer_id) VALUES
        (1, ''''4111111111111111'''', ''''Ahmed Salem'''',  ''''2030-12-31'''', 17),
        (2, ''''5500000000000004'''', ''''Ahmed Salem'''',  ''''2025-06-30'''', 17),
        (3, ''''4000000000000002'''', ''''Omar Khaled'''',  ''''2029-01-31'''', 19),
        (4, ''''4012888888881881'''', ''''Laila Hany'''',   ''''2028-05-31'''', 20),
        (5, ''''4222222222222222'''', ''''Sara Mostafa'''', ''''2031-01-31'''', 18);
    SET IDENTITY_INSERT dbo.Card OFF;

    /* ---------------- Businesses ---------------- */
    SET IDENTITY_INSERT dbo.Business ON;
    INSERT INTO dbo.Business (business_id, name, description, link_website, opening_hour, closing_hour,
                              expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES
        (1, ''''Koshary El Tahrir'''', ''''Traditional Egyptian koshary'''', ''''www.koshary.example'''', ''''00:00'''', ''''00:00'''', 30, ''''Active'''',    NULL,                4,  1),
        (2, ''''Pizza Roma'''',        ''''Wood-fired Italian pizza'''',     NULL,                  ''''00:00'''', ''''00:00'''', 40, ''''Active'''',    NULL,                5,  1),
        (3, ''''Seif Pharmacy'''',     ''''Medicines and personal care'''',  ''''www.seif.example'''',    ''''00:00'''', ''''00:00'''', 25, ''''Active'''',    NULL,                6,  1),
        (4, ''''Sushi Zen'''',         ''''Japanese sushi bar'''',           NULL,                  ''''00:00'''', ''''00:00'''', 45, ''''Active'''',    NULL,                7,  2),
        (5, ''''Zamalek Pharmacy'''',  ''''Neighborhood pharmacy'''',        NULL,                  ''''09:00'''', ''''21:00'''', 20, ''''Pending'''',   NULL,                8,  2),
        (6, ''''Sweet Corner'''',      ''''Oriental desserts'''',            NULL,                  ''''10:00'''', ''''02:00'''', 35, ''''Suspended'''', ''''Hygiene violation'''', 9,  3),
        (7, ''''Cairo Grill'''',       ''''Charcoal grilled meats'''',       NULL,                  ''''00:00'''', ''''00:00'''', 50, ''''Active'''',    NULL,                10, 3),
        (8, ''''Nile Sweets'''',       ''''Konafa and oriental sweets'''',   NULL,                  ''''10:00'''', ''''23:00'''', 30, ''''Rejected'''',  NULL,                24, 3);
    SET IDENTITY_INSERT dbo.Business OFF;

    INSERT INTO dbo.Business_Phone (business_id, phone) VALUES
        (1, ''''02200000001''''), (1, ''''02200000011''''), (2, ''''02200000002''''), (3, ''''02200000003''''),
        (4, ''''02200000004''''), (5, ''''02200000005''''), (6, ''''02200000006''''), (7, ''''02200000007''''),
        (8, ''''02200000008'''');

    INSERT INTO dbo.Restaurant (business_id, cuisine_type, food_category) VALUES
        (1, ''''Egyptian'''',  ''''Fast Food''''),
        (2, ''''Italian'''',   ''''Pizza''''),
        (4, ''''Japanese'''',  ''''Seafood''''),
        (6, ''''Egyptian'''',  ''''Desserts''''),
        (7, ''''Egyptian'''',  ''''Grills''''),
        (8, ''''Egyptian'''',  ''''Desserts'''');

    INSERT INTO dbo.Pharmacy (business_id, pharmacy_type) VALUES
        (3, ''''Retail''''),
        (5, ''''Retail'''');

    /* ---------------- Blacklist: customer 21 was blacklisted by Zone Admin 2 ---------------- */
    INSERT INTO dbo.Blacklist (customer_id, admin_id, reason) VALUES
        (21, 2, ''''Repeated payment disputes'''');

    /* ---------------- Products ---------------- */
    SET IDENTITY_INSERT dbo.Product ON;
    INSERT INTO dbo.Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES
        (1,  ''''Koshary Large'''',       ''''Large koshary box'''',        ''''Main Dishes'''', 60.00,  0.00,  1, 1),
        (2,  ''''Koshary Small'''',       ''''Small koshary box'''',        ''''Main Dishes'''', 40.00,  0.00,  1, 1),
        (3,  ''''Rice Pudding'''',        ''''Creamy rice pudding'''',      ''''Desserts'''',    25.00,  5.00,  1, 1),
        (4,  ''''Feteer'''',              ''''Egyptian pastry'''',          ''''Main Dishes'''', 80.00,  0.00,  0, 1),
        (5,  ''''Margherita Pizza'''',    ''''Tomato and mozzarella'''',    ''''Pizza'''',       120.00, 20.00, 1, 2),
        (6,  ''''Pepperoni Pizza'''',     ''''Spicy pepperoni'''',          ''''Pizza'''',       150.00, 0.00,  1, 2),
        (7,  ''''Tiramisu'''',            ''''Italian dessert'''',          ''''Desserts'''',    70.00,  0.00,  1, 2),
        (8,  ''''Panadol Extra'''',       ''''Pain relief, 24 tablets'''',  ''''Painkillers'''', 45.00,  0.00,  1, 3),
        (9,  ''''Vitamin C'''',           ''''1000 mg, 30 tablets'''',      ''''Vitamins'''',    90.00,  10.00, 1, 3),
        (10, ''''Hand Sanitizer'''',      ''''250 ml'''',                   ''''Hygiene'''',     30.00,  0.00,  1, 3),
        (11, ''''Salmon Roll'''',         ''''8 pieces'''',                 ''''Sushi'''',       180.00, 0.00,  1, 4),
        (12, ''''Miso Soup'''',           ''''Hot soup'''',                 ''''Soups'''',       50.00,  0.00,  1, 4),
        (13, ''''Green Tea Ice Cream'''', ''''2 scoops'''',                 ''''Desserts'''',    60.00,  0.00,  1, 4),
        (14, ''''Aspirin'''',             ''''100 mg, 20 tablets'''',       ''''Painkillers'''', 20.00,  0.00,  1, 5),
        (15, ''''Basbousa'''',            ''''Semolina cake'''',            ''''Desserts'''',    35.00,  0.00,  0, 6),
        (16, ''''Mixed Grill'''',         ''''Kofta, kebab and chicken'''', ''''Grill'''',       220.00, 0.00,  1, 7),
        (17, ''''Kofta Sandwich'''',      ''''Grilled kofta'''',            ''''Sandwiches'''',  55.00,  0.00,  1, 7),
        (18, ''''Hawawshi'''',            ''''Spiced meat bread'''',        ''''Main Dishes'''', 50.00,  0.00,  1, 1),
        (19, ''''Face Mask'''',           ''''Box of 10'''',                ''''Hygiene'''',     15.00,  0.00,  1, 3),
        (20, ''''Konafa'''',              ''''Cheese konafa'''',            ''''Desserts'''',    40.00,  0.00,  1, 8);
    SET IDENTITY_INSERT dbo.Product OFF;

    INSERT INTO dbo.Favorite_Business (customer_id, business_id) VALUES (17, 1), (18, 6);
    INSERT INTO dbo.Favorite_Product (customer_id, product_id) VALUES (17, 5), (19, 15);

    /* ---------------- Vouchers (Unused or Used; vouchers of a blacklisted customer are deleted) ---------------- */
    SET IDENTITY_INSERT dbo.Voucher ON;
    INSERT INTO dbo.Voucher (voucher_id, promo_code, is_percentage, amount, expiry_date, status, customer_id) VALUES
        (1, ''''SARA30'''',    0, 30.00, ''''2027-06-30'''', ''''Used'''',    18),
        (2, ''''OMAR10'''',    1, 10.00, ''''2027-06-30'''', ''''Used'''',    19),
        (3, ''''WELCOME50'''', 0, 50.00, ''''2030-12-31'''', ''''Unused'''',  17),
        (4, ''''SAVE10'''',    1, 10.00, ''''2030-12-31'''', ''''Unused'''',  17),
        (5, ''''NOUR15'''',    0, 15.00, ''''2030-12-31'''', ''''Used'''',    22),
        (6, ''''OLD20'''',     0, 20.00, ''''2025-01-01'''', ''''Unused'''',  20),
        (7, ''''SARA25'''',    1, 25.00, ''''2030-12-31'''', ''''Unused'''',  18);
    SET IDENTITY_INSERT dbo.Voucher OFF;

    /* ---------------- Carts: 1-8 checked out (orders 1-8), 9-15 active (at most one per address) ---------------- */
    SET IDENTITY_INSERT dbo.Cart ON;
    INSERT INTO dbo.Cart (cart_id, status, created_at, customer_id, address_id) VALUES
        (1,  ''''Checked Out'''', ''''2026-09-01 11:50'''', 17, 1),
        (2,  ''''Checked Out'''', ''''2026-09-02 18:50'''', 18, 4),
        (3,  ''''Checked Out'''', ''''2026-09-05 12:50'''', 19, 5),
        (4,  ''''Checked Out'''', ''''2026-09-10 19:50'''', 21, 7),
        (5,  ''''Checked Out'''', ''''2026-09-15 13:50'''', 20, 6),
        (6,  ''''Checked Out'''', ''''2026-09-20 17:50'''', 17, 1),
        (7,  ''''Checked Out'''', ''''2026-09-21 09:50'''', 18, 4),
        (8,  ''''Checked Out'''', ''''2026-09-21 10:50'''', 22, 8),
        (9,  ''''Active'''',      ''''2026-09-25 10:00'''', 17, 1),
        (10, ''''Active'''',      ''''2026-09-25 10:00'''', 18, 4),
        (11, ''''Active'''',      ''''2026-09-25 10:00'''', 19, 5),
        (12, ''''Active'''',      ''''2026-09-25 10:00'''', 21, 7),
        (13, ''''Active'''',      ''''2026-09-25 10:00'''', 20, 6),
        (14, ''''Active'''',      ''''2026-09-25 10:00'''', 22, 8),
        (15, ''''Active'''',      ''''2026-09-25 10:00'''', 17, 3);
    SET IDENTITY_INSERT dbo.Cart OFF;

    INSERT INTO dbo.CartItem (cart_id, product_id, quantity, notes, unit_price) VALUES
        (1, 1, 2, ''''Extra sauce'''', 60.00),
        (1, 5, 1, NULL,          100.00),
        (2, 8, 2, NULL,          45.00),
        (2, 3, 2, NULL,          20.00),
        (3, 11, 1, NULL,         180.00),
        (3, 12, 2, ''''No onions'''',  50.00),
        (4, 7, 1, NULL,          70.00),
        (5, 16, 1, NULL,         220.00),
        (5, 15, 2, NULL,         35.00),
        (6, 2, 3, NULL,          40.00),
        (6, 10, 1, NULL,         30.00),
        (7, 9, 1, NULL,          80.00),
        (8, 6, 1, NULL,          150.00),
        (9, 1, 1, ''''Extra sauce'''', NULL),
        (9, 8, 2, NULL,          NULL),
        (11, 12, 1, NULL,        NULL),
        (12, 1, 1, NULL,         NULL),
        (13, 17, 2, NULL,        NULL),
        (14, 4, 1, NULL,         NULL),
        (15, 11, 1, NULL,        NULL);

    /* ---------------- Orders, suborders, deliveries, payments, feedback ---------------- */
    SET IDENTITY_INSERT dbo.Orders ON;
    INSERT INTO dbo.Orders (order_id, order_date, status, discount_amount, total_amount, cart_id, zone_id, voucher_id) VALUES
        (1, ''''2026-09-01 12:00'''', ''''Delivered'''',   0.00,  260.00, 1, 1, NULL),
        (2, ''''2026-09-02 19:00'''', ''''Delivered'''',   30.00, 140.00, 2, 1, 1),
        (3, ''''2026-09-05 13:00'''', ''''Delivered'''',   28.00, 277.00, 3, 2, 2),
        (4, ''''2026-09-10 20:00'''', ''''Cancelled'''',   0.00,  90.00,  4, 1, NULL),
        (5, ''''2026-09-15 14:00'''', ''''Delivered'''',   0.00,  350.00, 5, 3, NULL),
        (6, ''''2026-09-20 18:00'''', ''''In Progress'''', 0.00,  190.00, 6, 1, NULL),
        (7, ''''2026-09-21 10:00'''', ''''Placed'''',      0.00,  100.00, 7, 1, NULL),
        (8, ''''2026-09-21 11:00'''', ''''Placed'''',      15.00, 155.00, 8, 1, 5);
    SET IDENTITY_INSERT dbo.Orders OFF;

    SET IDENTITY_INSERT dbo.SubOrder ON;
    INSERT INTO dbo.SubOrder (suborder_id, status, total_price, delivery_fee, order_id, business_id) VALUES
        (1,  ''''Delivered'''', 120.00, 20.00, 1, 1),
        (2,  ''''Delivered'''', 100.00, 20.00, 1, 2),
        (3,  ''''Delivered'''', 90.00,  20.00, 2, 3),
        (4,  ''''Delivered'''', 40.00,  20.00, 2, 1),
        (5,  ''''Delivered'''', 280.00, 25.00, 3, 4),
        (6,  ''''Cancelled'''', 70.00,  20.00, 4, 2),
        (7,  ''''Delivered'''', 220.00, 30.00, 5, 7),
        (8,  ''''Cancelled'''', 70.00,  30.00, 5, 6),
        (9,  ''''Picked Up'''', 120.00, 20.00, 6, 1),
        (10, ''''Assigned'''',  30.00,  20.00, 6, 3),
        (11, ''''Assigned'''',  80.00,  20.00, 7, 3),
        (12, ''''Assigned'''',  150.00, 20.00, 8, 2);
    SET IDENTITY_INSERT dbo.SubOrder OFF;

    SET IDENTITY_INSERT dbo.Delivery ON;
    INSERT INTO dbo.Delivery (delivery_id, assigned_at, picked_up_at, delivered_at, tracking_time, rider_rating, suborder_id, rider_id) VALUES
        (1,  ''''2026-09-01 12:00'''', ''''2026-09-01 12:10'''', ''''2026-09-01 12:40'''', 30,   5,    1,  12),
        (2,  ''''2026-09-01 12:00'''', ''''2026-09-01 12:15'''', ''''2026-09-01 12:35'''', 20,   4,    2,  13),
        (3,  ''''2026-09-02 19:00'''', ''''2026-09-02 19:05'''', ''''2026-09-02 19:30'''', 25,   4,    3,  12),
        (4,  ''''2026-09-02 19:00'''', ''''2026-09-02 19:10'''', ''''2026-09-02 19:25'''', 15,   NULL, 4,  13),
        (5,  ''''2026-09-05 13:00'''', ''''2026-09-05 13:10'''', ''''2026-09-05 13:45'''', 35,   5,    5,  15),
        (6,  ''''2026-09-10 20:00'''', NULL,               NULL,               NULL, NULL, 6,  12),
        (7,  ''''2026-09-15 14:00'''', ''''2026-09-15 14:20'''', ''''2026-09-15 15:00'''', 40,   3,    7,  16),
        (8,  ''''2026-09-15 14:00'''', NULL,               NULL,               NULL, NULL, 8,  16),
        (9,  ''''2026-09-20 18:00'''', ''''2026-09-20 18:20'''', NULL,               NULL, NULL, 9,  12),
        (10, ''''2026-09-20 18:00'''', NULL,               NULL,               NULL, NULL, 10, 13),
        (11, ''''2026-09-21 10:00'''', NULL,               NULL,               NULL, NULL, 11, 12),
        (12, ''''2026-09-21 11:00'''', NULL,               NULL,               NULL, NULL, 12, 13);
    SET IDENTITY_INSERT dbo.Delivery OFF;

    SET IDENTITY_INSERT dbo.Payment ON;
    INSERT INTO dbo.Payment (payment_id, amount, currency, method, transaction_date, refunded_amount, order_id, card_id) VALUES
        (1, 260.00, ''''EGP'''', ''''Card'''',   ''''2026-09-01 12:00'''', 0.00,   1, 1),
        (2, 140.00, ''''EGP'''', ''''Wallet'''', ''''2026-09-02 19:00'''', 0.00,   2, NULL),
        (3, 277.00, ''''EGP'''', ''''Card'''',   ''''2026-09-05 13:00'''', 0.00,   3, 3),
        (4, 90.00,  ''''EGP'''', ''''Cash'''',   ''''2026-09-10 20:00'''', 90.00,  4, NULL),
        (5, 350.00, ''''EGP'''', ''''Card'''',   ''''2026-09-15 14:00'''', 100.00, 5, 4),
        (6, 190.00, ''''EGP'''', ''''Card'''',   ''''2026-09-20 18:00'''', 0.00,   6, 1),
        (7, 100.00, ''''EGP'''', ''''Cash'''',   ''''2026-09-21 10:00'''', 0.00,   7, NULL),
        (8, 155.00, ''''EGP'''', ''''Wallet'''', ''''2026-09-21 11:00'''', 0.00,   8, NULL);
    SET IDENTITY_INSERT dbo.Payment OFF;

    SET IDENTITY_INSERT dbo.Feedback ON;
    INSERT INTO dbo.Feedback (feedback_id, headline, description, rating, feedback_date, suborder_id) VALUES
        (1, ''''Great koshary'''',   ''''Hot and tasty'''',              5, ''''2026-09-01 13:00'''', 1),
        (2, ''''Fast delivery'''',   ''''Medicine arrived quickly'''',   4, ''''2026-09-02 20:00'''', 3),
        (3, ''''Too sweet'''',       ''''Rice pudding was too sweet'''', 2, ''''2026-09-02 20:05'''', 4),
        (4, ''''Excellent sushi'''', ''''Fresh fish'''',                 5, ''''2026-09-05 14:30'''', 5),
        (5, ''''Good grill'''',      ''''Generous portions'''',          4, ''''2026-09-15 16:00'''', 7);
    SET IDENTITY_INSERT dbo.Feedback OFF;
END'');
-- Reproduce the supplied #Rows NULL-versus-empty-array predicate independently.
DECLARE @empty_json NVARCHAR(MAX)=(SELECT CONVERT(INT,1) AS v WHERE 1=0 FOR JSON PATH,INCLUDE_NULL_VALUES);
INSERT #S5Results(requirement,phase,case_name,status,detail)
VALUES(N''Public harness'',''HARNESS_DIAGNOSTIC'',N''Raw #Rows empty-difference JSON predicate'',''INFO'',CONCAT(N''Empty difference JSON='',COALESCE(@empty_json,N''<NULL>''),N''; original IS NOT NULL predicate='',CASE WHEN @empty_json IS NOT NULL THEN 1 ELSE 0 END,N''. Official Rows logic is used; the previous bug suspicion is withdrawn.''));

DECLARE @case_name NVARCHAR(250),@phase VARCHAR(20),@case_sql NVARCHAR(MAX),@case_day DATE,@observed NVARCHAR(MAX);
DECLARE cases CURSOR LOCAL FAST_FORWARD FOR
    SELECT requirement,case_name,phase,sql_text FROM #S5Cases ORDER BY case_id;
OPEN cases;
FETCH NEXT FROM cases INTO @object,@case_name,@phase,@case_sql;
WHILE @@FETCH_STATUS=0
BEGIN
    SET @observed=N'''';
    IF @phase<>''HARNESS_CONTROL'' AND NOT EXISTS(SELECT 1 FROM #S5Results WHERE requirement=@object AND phase=''COMPILATION'' AND status=''PASS'')
        INSERT #S5Results(requirement,phase,case_name,status,detail)
        VALUES(@object,@phase,@case_name,''SKIP'',N''Object failed compilation; behavior was not tested.'');
    ELSE
    BEGIN
        SET @case_day=CONVERT(DATE,GETDATE());
        BEGIN TRY
            DROP TRIGGER IF EXISTS dbo.AuditFailFeedback;
            DROP TRIGGER IF EXISTS dbo.AuditFailRider;
            DROP TRIGGER IF EXISTS dbo.AuditFailDelivery;
            DROP TRIGGER IF EXISTS dbo.AuditFailSubOrder;
            DROP TRIGGER IF EXISTS dbo.AuditFailOrders;
            EXEC audit.ResetData;
            EXEC sys.sp_executesql @case_sql,N''@observation NVARCHAR(MAX) OUTPUT'',@observation=@observed OUTPUT;
            IF @@TRANCOUNT<>0
            BEGIN
                ROLLBACK TRANSACTION;
                THROW 51000,N''Test ended with an open transaction.'',1;
            END;
            IF @object=N''Platform_Health_Snapshot'' AND @case_day<>CONVERT(DATE,GETDATE())
                INSERT #S5Results(requirement,phase,case_name,status,detail)
                VALUES(@object,@phase,@case_name,''SKIP'',N''SQL Server date changed during this case; rerun away from midnight.'');
            ELSE
                INSERT #S5Results(requirement,phase,case_name,status,detail)
                VALUES(@object,@phase,@case_name,''PASS'',CONCAT(N''Assertions completed. '',@observed));
        END TRY
        BEGIN CATCH
            DECLARE @number INT=ERROR_NUMBER(),@message NVARCHAR(4000)=ERROR_MESSAGE();
            IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
            IF @object=N''Platform_Health_Snapshot'' AND @case_day<>CONVERT(DATE,GETDATE())
                INSERT #S5Results(requirement,phase,case_name,status,detail)
                VALUES(@object,@phase,@case_name,''SKIP'',N''SQL Server date changed during this case; rerun away from midnight.'');
            ELSE
                INSERT #S5Results(requirement,phase,case_name,status,error_number,detail)
                VALUES(@object,@phase,@case_name,''FAIL'',@number,CONCAT(@message,N'' '',@observed));
        END CATCH;
        SET XACT_ABORT OFF;
    END;
    FETCH NEXT FROM cases INTO @object,@case_name,@phase,@case_sql;
END;
CLOSE cases;
DEALLOCATE cases;
';
DECLARE @cleanup_sql NVARCHAR(MAX);
DECLARE @create_sql NVARCHAR(MAX);

BEGIN TRY
    IF DB_ID(@test_database) IS NOT NULL THROW 51000,N'Name collision: existing database will not be touched.',1;
    SET @create_sql=N'CREATE DATABASE '+QUOTENAME(@test_database)+N';';
    EXEC sys.sp_executesql @create_sql;
    SET @owned_database_id=DB_ID(@test_database);
    SET @runner=N'USE '+QUOTENAME(@test_database)+N';'+@runner;
    EXEC sys.sp_executesql @runner,N'@expected_database SYSNAME,@expected_database_id INT',@expected_database=@test_database,@expected_database_id=@owned_database_id;
END TRY
BEGIN CATCH
    DECLARE @fatal_number INT=ERROR_NUMBER(),@fatal_message NVARCHAR(4000)=ERROR_MESSAGE();
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #S5Results(requirement,phase,case_name,status,error_number,detail)
    VALUES(N'Test harness','SETUP',N'Isolated database/schema/test runner','FAIL',@fatal_number,@fatal_message);
END CATCH;

-- Context returns to master when the dynamic runner ends.
BEGIN TRY
    IF @owned_database_id IS NOT NULL AND DB_ID(@test_database)=@owned_database_id
    BEGIN
        SET @cleanup_sql=N'DROP DATABASE '+QUOTENAME(@test_database)+N';';
        EXEC sys.sp_executesql @cleanup_sql;
        INSERT #S5Results(requirement,phase,case_name,status,detail)
        VALUES(N'Test harness','CLEANUP',N'Drop only the database created by this run','PASS',@test_database);
    END;
    ELSE IF @owned_database_id IS NOT NULL
        THROW 51000,N'Database ownership guard failed; no database was dropped.',1;
END TRY
BEGIN CATCH
    INSERT #S5Results(requirement,phase,case_name,status,error_number,detail)
    VALUES(N'Test harness','CLEANUP',N'Drop only the database created by this run','FAIL',ERROR_NUMBER(),CONCAT(ERROR_MESSAGE(),N' Test database: ',@test_database));
END CATCH;

SELECT @test_database AS isolated_test_database,
    SERVERPROPERTY('ProductVersion') AS sql_server_version,
    @owned_database_id AS created_database_id,
    CASE WHEN DB_ID(@test_database) IS NULL THEN 1 ELSE 0 END AS test_database_removed;

SELECT d.object_name AS requirement,
    COALESCE(MAX(CASE WHEN r.phase='COMPILATION' THEN r.status END),'NOT RUN') AS compilation,
    SUM(CASE WHEN r.phase IN ('CONTRACT','BEHAVIOR') AND r.status='PASS' THEN 1 ELSE 0 END) AS passed_cases,
    SUM(CASE WHEN r.phase IN ('CONTRACT','BEHAVIOR') AND r.status='FAIL' THEN 1 ELSE 0 END) AS failed_cases,
    SUM(CASE WHEN r.phase='PUBLIC_GUIDE' AND r.status='PASS' THEN 1 ELSE 0 END) AS public_guide_passed,
    SUM(CASE WHEN r.phase='PUBLIC_GUIDE' AND r.status='FAIL' THEN 1 ELSE 0 END) AS public_guide_failed,
    SUM(CASE WHEN r.status='SKIP' THEN 1 ELSE 0 END) AS skipped_cases
FROM #S5Definitions AS d
LEFT JOIN #S5Results AS r ON r.requirement=d.object_name
GROUP BY d.object_name
ORDER BY d.object_name;

SELECT result_id,requirement,phase,case_name,status,error_number,detail
FROM #S5Results
ORDER BY result_id;

DECLARE @failure_count INT=(SELECT COUNT(*) FROM #S5Results WHERE status='FAIL');
DROP TABLE #S5Cases;
DROP TABLE #S5Definitions;
DROP TABLE #S5Results;
IF @failure_count>0 THROW 51000,N'Test run reported failures or diagnostic findings; inspect the result sets above.',1;
GO
