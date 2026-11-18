GO

-- 4.2(a)
-- Mahmoud Alaaeldeen 64-10605
CREATE VIEW dbo.allBusinessProfiles
AS
    SELECT b.business_id, b.name AS business_name,
           CAST(CASE WHEN r.business_id IS NOT NULL THEN 'Restaurant'
                     WHEN ph.business_id IS NOT NULL THEN 'Pharmacy'
                END AS varchar(20)) AS business_type,
           z.zone_name, u.first_name + ' ' + u.last_name AS partner_name,
           b.status, b.opening_hour, b.closing_hour
    FROM dbo.Business AS b
    JOIN dbo.Zone AS z ON z.zone_id = b.zone_id
    JOIN dbo.Partner AS pt ON pt.partner_id = b.partner_id
    JOIN dbo.Users AS u ON u.user_id = pt.partner_id
    LEFT JOIN dbo.Restaurant AS r ON r.business_id = b.business_id
    LEFT JOIN dbo.Pharmacy AS ph ON ph.business_id = b.business_id;
GO

-- 4.2(e)
-- Mahmoud Alaaeldeen 64-10605
CREATE VIEW dbo.PendingBusinessApprovals
AS
    SELECT business_id, business_name, business_type, zone_name, partner_name
    FROM dbo.allBusinessProfiles
    WHERE status = 'Pending';
GO

-- 4.2(g)
-- Mahmoud Alaaeldeen 64-10605
CREATE VIEW dbo.TopSellingProducts
AS
    SELECT TOP (10)
           p.product_id, p.name AS product_name, b.business_name, b.business_type,
           SUM(CONVERT(bigint, ci.quantity)) AS units_sold,
           SUM(ci.quantity * ci.unit_price) AS total_revenue
    FROM dbo.Orders AS o
    JOIN dbo.CartItem AS ci ON ci.cart_id = o.cart_id
    JOIN dbo.Product AS p ON p.product_id = ci.product_id
    -- An order can have several suborders. Only join to THIS item's business.
    JOIN dbo.SubOrder AS s ON s.order_id = o.order_id
                         AND s.business_id = p.business_id
    JOIN dbo.allBusinessProfiles AS b ON b.business_id = p.business_id
    WHERE s.status <> 'Cancelled' AND ci.unit_price IS NOT NULL
    GROUP BY p.product_id, p.name, b.business_name, b.business_type
    ORDER BY units_sold DESC, p.product_id ASC;
GO

-- 4.5(a)
-- Mahmoud Alaaeldeen 64-10605
CREATE PROCEDURE dbo.Register_Business
    @partner_id int, @name varchar(100), @description varchar(255),
    @link_website varchar(255), @zone_id int, @opening_hour time,
    @closing_hour time, @expected_delivery_time int, @phone char(11),
    @business_type varchar(20), @cuisine_type varchar(50),
    @food_category varchar(50), @pharmacy_type varchar(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF @partner_id IS NULL OR @zone_id IS NULL
       OR NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
       OR @opening_hour IS NULL OR @closing_hour IS NULL
       OR @expected_delivery_time IS NULL OR @expected_delivery_time <= 0
       OR @phone IS NULL OR LEN(@phone) <> 11
       OR @phone COLLATE Latin1_General_100_BIN2 LIKE '%[^0-9]%'
       OR @business_type IS NULL OR @business_type NOT IN ('Restaurant', 'Pharmacy')
        RETURN -1;

    IF (@business_type = 'Restaurant' AND
        (NULLIF(LTRIM(RTRIM(@cuisine_type)), '') IS NULL OR
         NULLIF(LTRIM(RTRIM(@food_category)), '') IS NULL OR @pharmacy_type IS NOT NULL))
       OR (@business_type = 'Pharmacy' AND
        (NULLIF(LTRIM(RTRIM(@pharmacy_type)), '') IS NULL OR
         @cuisine_type IS NOT NULL OR @food_category IS NOT NULL))
        RETURN -1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Partner WHERE partner_id = @partner_id)
        RETURN -3;
    IF NOT EXISTS (SELECT 1 FROM dbo.Zone WHERE zone_id = @zone_id)
        RETURN -1;

    DECLARE @business_id int, @status varchar(20);
    DECLARE @started_transaction bit = 0, @saved_transaction bit = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @started_transaction = 1;
        END
        ELSE
        BEGIN
            SAVE TRANSACTION S2Register;
            SET @saved_transaction = 1;
        END;

    
        SELECT @business_id = business_id, @status = status
        FROM dbo.Business WITH (UPDLOCK, HOLDLOCK)
        WHERE partner_id = @partner_id;

        IF @business_id IS NOT NULL AND @status <> 'Rejected'
        BEGIN
            IF @started_transaction = 1 COMMIT TRANSACTION; -- No writes were made.
            RETURN -2;
        END;

        IF @business_id IS NULL
        BEGIN
            INSERT dbo.Business
                (name, description, link_website, opening_hour, closing_hour,
                 expected_delivery_time, status, partner_id, zone_id)
            VALUES (@name, @description, @link_website, @opening_hour, @closing_hour,
                    @expected_delivery_time, 'Pending', @partner_id, @zone_id);

            SET @business_id = CONVERT(int, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            
            UPDATE dbo.Business
            SET name = @name, description = @description, link_website = @link_website,
                opening_hour = @opening_hour, closing_hour = @closing_hour,
                expected_delivery_time = @expected_delivery_time, status = 'Pending',
                zone_id = @zone_id, suspension_reason = NULL
            WHERE business_id = @business_id;

            DELETE dbo.Business_Phone WHERE business_id = @business_id;
            DELETE dbo.Restaurant WHERE business_id = @business_id;
            DELETE dbo.Pharmacy WHERE business_id = @business_id;
        END;

        INSERT dbo.Business_Phone (business_id, phone) VALUES (@business_id, @phone);

        IF @business_type = 'Restaurant'
            INSERT dbo.Restaurant (business_id, cuisine_type, food_category)
            VALUES (@business_id, @cuisine_type, @food_category);
        ELSE
            INSERT dbo.Pharmacy (business_id, pharmacy_type)
            VALUES (@business_id, @pharmacy_type);

        IF @started_transaction = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @started_transaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @saved_transaction = 1 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION S2Register;
        IF ERROR_NUMBER() IN (2601, 2627) RETURN -2;
        RETURN -1;
    END CATCH;
END;
GO

-- 4.5(b)
-- Mahmoud Alaaeldeen 64-10605
CREATE PROCEDURE dbo.Update_Business_Info
    @business_id int, @opening_hour time, @closing_hour time,
    @phone char(11), @link_website varchar(255)
AS
BEGIN
    SET NOCOUNT ON;

    IF @business_id IS NULL OR @opening_hour IS NULL OR @closing_hour IS NULL
       OR @phone IS NULL OR LEN(@phone) <> 11
       OR @phone COLLATE Latin1_General_100_BIN2 LIKE '%[^0-9]%'
        RETURN -1;

    DECLARE @started_transaction bit = 0, @saved_transaction bit = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @started_transaction = 1;
        END
        ELSE
        BEGIN
            SAVE TRANSACTION S2UpdateBusiness;
            SET @saved_transaction = 1;
        END;
        IF NOT EXISTS (SELECT 1 FROM dbo.Business WITH (UPDLOCK, HOLDLOCK)
                       WHERE business_id = @business_id)
        BEGIN
            IF @started_transaction = 1 COMMIT TRANSACTION;
            RETURN -1;
        END;

        IF EXISTS (SELECT 1 FROM dbo.Business_Phone
                   WHERE business_id = @business_id AND phone = @phone)
        BEGIN
            IF @started_transaction = 1 COMMIT TRANSACTION;
            RETURN -2;
        END;

        UPDATE dbo.Business
        SET opening_hour = @opening_hour, closing_hour = @closing_hour,
            link_website = @link_website
        WHERE business_id = @business_id;

        INSERT dbo.Business_Phone (business_id, phone) VALUES (@business_id, @phone);

        IF @started_transaction = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @started_transaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @saved_transaction = 1 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION S2UpdateBusiness;
        IF ERROR_NUMBER() IN (2601, 2627) RETURN -2;
        RETURN -1;
    END CATCH;
END;
GO

-- 4.5(c)
-- Mahmoud Alaaeldeen 64-10605
CREATE PROCEDURE dbo.Upsert_Product
    @business_id int, @product_id int, @name varchar(100), @description varchar(255),
    @category varchar(50), @price decimal(10,2), @is_available bit
AS
BEGIN
    SET NOCOUNT ON;

    IF @business_id IS NULL OR NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@category)), '') IS NULL
       OR @price IS NULL OR @price <= 0 OR @is_available IS NULL
        RETURN -1;

    DECLARE @status varchar(20), @owner_business_id int, @current_discount decimal(10,2);
    DECLARE @started_transaction bit = 0, @saved_transaction bit = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @started_transaction = 1;
        END
        ELSE
        BEGIN
            SAVE TRANSACTION S2Upsert;
            SET @saved_transaction = 1;
        END;

        SELECT @status = status FROM dbo.Business WITH (UPDLOCK, HOLDLOCK)
        WHERE business_id = @business_id;

        IF @status IS NULL OR @status = 'Suspended'
        BEGIN
            IF @started_transaction = 1 COMMIT TRANSACTION;
            IF @status IS NULL RETURN -1;
            RETURN -4;
        END;

        IF @product_id IS NULL
        BEGIN
            INSERT dbo.Product (name, description, category, price, discount_amount, is_available, business_id)
            VALUES (@name, @description, @category, @price, 0, @is_available, @business_id);
        END
        ELSE
        BEGIN
            SELECT @owner_business_id = business_id, @current_discount = discount_amount
            FROM dbo.Product WITH (UPDLOCK, HOLDLOCK) WHERE product_id = @product_id;

            IF @owner_business_id IS NULL OR @owner_business_id <> @business_id
               OR @current_discount > @price * 0.5
            BEGIN
                IF @started_transaction = 1 COMMIT TRANSACTION;
                IF @owner_business_id IS NOT NULL AND @owner_business_id <> @business_id RETURN -3;
                RETURN -1;
            END;

            
            UPDATE dbo.Product
            SET name = @name, description = @description, category = @category,
                price = @price, is_available = @is_available
            WHERE product_id = @product_id;
        END;

        IF @started_transaction = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @started_transaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @saved_transaction = 1 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION S2Upsert;
        RETURN -1;
    END CATCH;
END;
GO

-- 4.5(d)
-- Mahmoud Alaaeldeen 64-10605
CREATE PROCEDURE dbo.Toggle_Product_Status
    @product_id int, @is_available bit
AS
BEGIN
    SET NOCOUNT ON;

    IF @product_id IS NULL OR @is_available IS NULL RETURN -1;

    DECLARE @business_id int, @status varchar(20);
    DECLARE @started_transaction bit = 0, @saved_transaction bit = 0;
    BEGIN TRY
        SELECT @business_id = business_id FROM dbo.Product WHERE product_id = @product_id;
        IF @business_id IS NULL RETURN -1;

        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @started_transaction = 1;
        END
        ELSE
        BEGIN
            SAVE TRANSACTION S2ToggleProduct;
            SET @saved_transaction = 1;
        END;
        SELECT @status = status FROM dbo.Business WITH (UPDLOCK, HOLDLOCK)
        WHERE business_id = @business_id;

        IF @status IS NULL OR (@status = 'Suspended' AND @is_available = 1)
        BEGIN
            IF @started_transaction = 1 COMMIT TRANSACTION;
            IF @status IS NULL RETURN -1;
            RETURN -4;
        END;

        UPDATE dbo.Product SET is_available = @is_available
        WHERE product_id = @product_id;
        IF @@ROWCOUNT = 0
        BEGIN
            IF @started_transaction = 1 COMMIT TRANSACTION;
            RETURN -1;
        END;

        IF @started_transaction = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @started_transaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @saved_transaction = 1 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION S2ToggleProduct;
        RETURN -1;
    END CATCH;
END;
GO

-- 4.5(e)
-- Mahmoud Alaaeldeen 64-10605
CREATE PROCEDURE dbo.Set_Product_Promotion
    @product_id int, @discount_amount decimal(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF @product_id IS NULL OR @discount_amount IS NULL OR @discount_amount < 0
        RETURN -1;

    BEGIN TRY
        
        UPDATE dbo.Product
        SET discount_amount = @discount_amount
        WHERE product_id = @product_id AND @discount_amount <= 0.5 * price;

        IF @@ROWCOUNT = 0 RETURN -1;
        RETURN 0;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH;
END;
GO

-- 4.5(f)
-- Mahmoud Alaaeldeen 64-10605
CREATE FUNCTION dbo.BusinessSalesReport
    (@business_id int, @from_date date, @to_date date)
RETURNS TABLE
AS
RETURN
(
    SELECT p.product_id, p.name AS product_name,
           SUM(CONVERT(bigint, ci.quantity)) AS units_sold,
           SUM(ci.quantity * ci.unit_price) AS revenue_per_product
    FROM dbo.Orders AS o
    JOIN dbo.CartItem AS ci ON ci.cart_id = o.cart_id
    JOIN dbo.Product AS p ON p.product_id = ci.product_id
    JOIN dbo.SubOrder AS s ON s.order_id = o.order_id
                         AND s.business_id = p.business_id
    WHERE p.business_id = @business_id
      AND @from_date <= @to_date
      AND CONVERT(date, o.order_date) BETWEEN @from_date AND @to_date
      AND s.status <> 'Cancelled' AND ci.unit_price IS NOT NULL
    GROUP BY p.product_id, p.name
);
GO

-- 4.6(o)
-- Mahmoud Alaaeldeen 64-10605
CREATE PROCEDURE dbo.Toggle_Favorite
    @customer_id int, @item_id int, @item_type varchar(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF @customer_id IS NULL OR @item_id IS NULL OR @item_type IS NULL
       OR @item_type NOT IN ('Business', 'Product') RETURN -1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Customer WHERE customer_id = @customer_id)
        RETURN -3;

    IF @item_type = 'Business' AND
       NOT EXISTS (SELECT 1 FROM dbo.Business WHERE business_id = @item_id)
        RETURN -1;
    IF @item_type = 'Product' AND
       NOT EXISTS (SELECT 1 FROM dbo.Product WHERE product_id = @item_id)
        RETURN -1;

    DECLARE @started_transaction bit = 0, @saved_transaction bit = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @started_transaction = 1;
        END
        ELSE
        BEGIN
            SAVE TRANSACTION S2Favorite;
            SET @saved_transaction = 1;
        END;

        IF @item_type = 'Business'
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Favorite_Business WITH (UPDLOCK, HOLDLOCK)
                       WHERE customer_id = @customer_id AND business_id = @item_id)
                DELETE dbo.Favorite_Business WHERE customer_id = @customer_id AND business_id = @item_id;
            ELSE
                INSERT dbo.Favorite_Business (customer_id, business_id) VALUES (@customer_id, @item_id);
        END
        ELSE
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Favorite_Product WITH (UPDLOCK, HOLDLOCK)
                       WHERE customer_id = @customer_id AND product_id = @item_id)
                DELETE dbo.Favorite_Product WHERE customer_id = @customer_id AND product_id = @item_id;
            ELSE
                INSERT dbo.Favorite_Product (customer_id, product_id) VALUES (@customer_id, @item_id);
        END;

        IF @started_transaction = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @started_transaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @saved_transaction = 1 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION S2Favorite;
        IF ERROR_NUMBER() IN (2601, 2627) RETURN -2;
        RETURN -1;
    END CATCH;
END;
GO

-- 4.6(p)
-- Mahmoud Alaaeldeen 64-10605
CREATE FUNCTION dbo.My_Favorites (@customer_id int)
RETURNS TABLE
AS
RETURN
(
    SELECT p.product_id, p.name AS product_name, b.name AS business_name,
           CAST(CASE WHEN b.status = 'Active' AND p.is_available = 1
                     THEN 1 ELSE 0 END AS bit) AS is_orderable
    FROM dbo.Favorite_Product AS f
    JOIN dbo.Product AS p ON p.product_id = f.product_id
    JOIN dbo.Business AS b ON b.business_id = p.business_id
    WHERE f.customer_id = @customer_id
);
GO

-- 4.8(a)
-- Mahmoud Alaaeldeen 64-10605
CREATE FUNCTION dbo.Search_Platform (@customer_id int, @keyword varchar(100))
RETURNS TABLE
AS
RETURN
(
    SELECT b.business_id, b.name AS business_name,
           CASE WHEN b.name = k.term THEN 1
                WHEN hit.match_pos = 1 THEN 2 ELSE 3 END AS priority
    FROM dbo.Address AS a
    JOIN dbo.Business AS b ON b.zone_id = a.zone_id
    CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(@keyword)), ''))) AS k(term)
    CROSS APPLY (VALUES (CHARINDEX(k.term, b.name))) AS hit(match_pos)
    WHERE a.customer_id = @customer_id AND a.is_active = 1
      AND b.status = 'Active' AND hit.match_pos > 0
);

GO

-- 4.8(c)
-- Mahmoud Alaaeldeen 64-10605
CREATE FUNCTION dbo.Nearby_Businesses_By_Category (@address_id int, @product_category varchar(50))
RETURNS TABLE
AS
RETURN
(
    WITH ZoneTimes AS
    (
        SELECT o.zone_id, AVG(CAST(d.tracking_time AS decimal(19,4))) AS zone_avg_delivery_time
        FROM dbo.Delivery AS d
        JOIN dbo.SubOrder AS s ON s.suborder_id = d.suborder_id
        JOIN dbo.Orders AS o ON o.order_id = s.order_id
        WHERE s.status = 'Delivered'
        GROUP BY o.zone_id
    )
    SELECT b.business_id, b.name AS business_name, z.zone_name,
           CAST(CASE WHEN b.zone_id = a.zone_id THEN 1 ELSE 0 END AS bit) AS same_zone,
           t.zone_avg_delivery_time
    FROM dbo.Address AS a
    CROSS JOIN dbo.Business AS b
    JOIN dbo.Zone AS z ON z.zone_id = b.zone_id
    LEFT JOIN ZoneTimes AS t ON t.zone_id = b.zone_id
    WHERE a.address_id = @address_id AND b.status = 'Active'
      AND NULLIF(LTRIM(RTRIM(@product_category)), '') IS NOT NULL
      AND EXISTS
          (SELECT 1 FROM dbo.Product AS p
           WHERE p.business_id = b.business_id
             AND p.category = @product_category AND p.is_available = 1)
);
GO
