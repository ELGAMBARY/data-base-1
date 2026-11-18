/* =====================================================================
   Databases I - Milestone 2
   Student 3: Shopping and Ordering   (SQL Server / T-SQL)

   Written against the team's createAllTables and the official public
   tests (section 4.6). Paste after Student 4's part of Team_XX.sql.

   Return codes used here (Section 2.4):
      0  success
     -1  invalid input / row not found / unknown payment method
     -2  duplicate (card already saved, address already has an Active cart)
     -3  not allowed (Blacklisted customer, someone else's address)
     -4  invalid state (cart not Active or its address not active,
         unavailable product, order can no longer be changed)
     -5  zone mismatch
     -6  more than 10 of one product in a cart
     -7  payment cannot be made (wallet too low, bad/expired/foreign card)
     -8  voucher cannot be used
     -9  empty cart
   ===================================================================== */


/* ---------- 4.6 a) Add_Customer_Address ----------
   The new address becomes the customer's only active address.          */
CREATE OR ALTER PROCEDURE Add_Customer_Address
    @customer_id INT,
    @description VARCHAR(150),
    @zone_id     INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @description IS NULL OR LTRIM(RTRIM(@description)) = ''
        RETURN -1;
    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id)
        RETURN -1;
    IF NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id)
        RETURN -1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Address SET is_active = 0
        WHERE customer_id = @customer_id AND is_active = 1;

        INSERT INTO Address (description, is_active, customer_id, zone_id)
        VALUES (@description, 1, @customer_id, @zone_id);

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- 4.6 b) Update_Delete_Customer_Address ----------
   @action = 'Update' : change description / zone (NULL keeps the old value)
   @action = 'Delete' : delete the address
   -4 when updating an address of a Placed / In Progress order, or deleting
   an address that any cart uses.                                        */
CREATE OR ALTER PROCEDURE Update_Delete_Customer_Address
    @customer_id INT,
    @address_id  INT,
    @description VARCHAR(150),
    @zone_id     INT,
    @action      VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    IF @action IS NULL OR @action NOT IN ('Update', 'Delete')
        RETURN -1;

    DECLARE @owner INT, @was_active BIT;
    SELECT @owner = customer_id, @was_active = is_active
    FROM Address WHERE address_id = @address_id;

    IF @owner IS NULL
        RETURN -1;
    IF @owner <> @customer_id
        RETURN -3;

    IF @action = 'Update'
    BEGIN
        IF @description IS NULL AND @zone_id IS NULL
            RETURN -1;
        IF @description IS NOT NULL AND LTRIM(RTRIM(@description)) = ''
            RETURN -1;
        IF @zone_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id)
            RETURN -1;
        IF EXISTS (SELECT 1 FROM Orders o JOIN Cart c ON c.cart_id = o.cart_id
                   WHERE c.address_id = @address_id
                     AND o.status IN ('Placed', 'In Progress'))
            RETURN -4;

        UPDATE Address
        SET description = ISNULL(@description, description),
            zone_id     = ISNULL(@zone_id, zone_id)
        WHERE address_id = @address_id;

        RETURN 0;
    END

    -- Delete
    IF EXISTS (SELECT 1 FROM Cart WHERE address_id = @address_id)
        RETURN -4;

    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM Address WHERE address_id = @address_id;

        -- keep one active address if the customer still has any
        IF @was_active = 1
            UPDATE Address SET is_active = 1
            WHERE address_id = (SELECT MIN(address_id) FROM Address
                                WHERE customer_id = @customer_id);

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- 4.6 c) Change_Active_Address ----------
   Carts are not touched.                                               */
CREATE OR ALTER PROCEDURE Change_Active_Address
    @customer_id INT,
    @address_id  INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @owner INT = (SELECT customer_id FROM Address WHERE address_id = @address_id);
    IF @owner IS NULL
        RETURN -1;
    IF @owner <> @customer_id
        RETURN -3;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Address SET is_active = 0
        WHERE customer_id = @customer_id AND address_id <> @address_id AND is_active = 1;
        UPDATE Address SET is_active = 1 WHERE address_id = @address_id;

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- 4.6 d) Add_Card ---------- */
CREATE OR ALTER PROCEDURE Add_Card
    @customer_id      INT,
    @card_no          VARCHAR(16),
    @card_holder_name VARCHAR(100),
    @expiration_date  DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id)
        RETURN -1;
    IF @card_no IS NULL OR LEN(@card_no) <> 16 OR @card_no LIKE '%[^0-9]%'
        RETURN -1;
    IF @card_holder_name IS NULL OR LTRIM(RTRIM(@card_holder_name)) = ''
        RETURN -1;
    IF @expiration_date IS NULL OR @expiration_date < CAST(GETDATE() AS DATE)
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Card WHERE customer_id = @customer_id AND card_no = @card_no)
        RETURN -2;

    INSERT INTO Card (card_no, card_holder_name, expiration_date, customer_id)
    VALUES (@card_no, @card_holder_name, @expiration_date, @customer_id);

    RETURN 0;
END;
GO

/* ---------- 4.6 e) Create_Cart ----------
   One Active cart per address; the cart uses the customer's active address. */
CREATE OR ALTER PROCEDURE Create_Cart
    @customer_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id)
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;

    DECLARE @address_id INT = (SELECT TOP 1 address_id FROM Address
                               WHERE customer_id = @customer_id AND is_active = 1);
    IF @address_id IS NULL
        RETURN -4;
    IF EXISTS (SELECT 1 FROM Cart WHERE address_id = @address_id AND status = 'Active')
        RETURN -2;

    INSERT INTO Cart (status, created_at, customer_id, address_id)
    VALUES ('Active', GETDATE(), @customer_id, @address_id);

    RETURN 0;
END;
GO

/* ---------- 4.6 f) Add_To_Cart ----------
   New line: unit_price stays NULL (it is frozen at checkout).
   Existing line: quantity increases; a non-NULL note replaces the old one. */
CREATE OR ALTER PROCEDURE Add_To_Cart
    @cart_id    INT,
    @product_id INT,
    @quantity   INT,
    @notes      VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    IF @quantity IS NULL OR @quantity < 1
        RETURN -1;

    DECLARE @customer_id INT, @cart_status VARCHAR(20), @address_active BIT, @cart_zone INT;
    SELECT @customer_id    = c.customer_id,
           @cart_status    = c.status,
           @address_active = a.is_active,
           @cart_zone      = a.zone_id
    FROM Cart c JOIN Address a ON a.address_id = c.address_id
    WHERE c.cart_id = @cart_id;

    IF @customer_id IS NULL
        RETURN -1;

    DECLARE @available BIT, @biz_status VARCHAR(20), @biz_zone INT;
    SELECT @available  = p.is_available,
           @biz_status = b.status,
           @biz_zone   = b.zone_id
    FROM Product p JOIN Business b ON b.business_id = p.business_id
    WHERE p.product_id = @product_id;

    IF @biz_status IS NULL
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;
    IF @cart_status <> 'Active' OR @address_active = 0
        RETURN -4;
    IF @available = 0 OR @biz_status <> 'Active'
        RETURN -4;
    IF @biz_zone <> @cart_zone
        RETURN -5;

    DECLARE @current INT = (SELECT quantity FROM CartItem
                            WHERE cart_id = @cart_id AND product_id = @product_id);

    IF ISNULL(@current, 0) + @quantity > 10
        RETURN -6;

    IF @current IS NULL
        INSERT INTO CartItem (cart_id, product_id, quantity, notes, unit_price)
        VALUES (@cart_id, @product_id, @quantity, @notes, NULL);
    ELSE
        UPDATE CartItem
        SET quantity = quantity + @quantity,
            notes    = ISNULL(@notes, notes)
        WHERE cart_id = @cart_id AND product_id = @product_id;

    RETURN 0;
END;
GO

/* ---------- 4.6 g) Remove_From_Cart ---------- */
CREATE OR ALTER PROCEDURE Remove_From_Cart
    @cart_id    INT,
    @product_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @customer_id INT, @cart_status VARCHAR(20), @address_active BIT;
    SELECT @customer_id    = c.customer_id,
           @cart_status    = c.status,
           @address_active = a.is_active
    FROM Cart c JOIN Address a ON a.address_id = c.address_id
    WHERE c.cart_id = @cart_id;

    IF @customer_id IS NULL
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;
    IF @cart_status <> 'Active' OR @address_active = 0
        RETURN -4;
    IF NOT EXISTS (SELECT 1 FROM CartItem WHERE cart_id = @cart_id AND product_id = @product_id)
        RETURN -1;

    DELETE FROM CartItem WHERE cart_id = @cart_id AND product_id = @product_id;
    RETURN 0;
END;
GO

/* ---------- 4.6 h) Calculate_Voucher_Discount ----------
   Discount of a voucher on @subtotal, capped at the subtotal.
   0 for a NULL / missing / Used / expired voucher; -1 for a negative subtotal. */
CREATE OR ALTER FUNCTION Calculate_Voucher_Discount
(
    @voucher_id INT,
    @subtotal   DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    IF @subtotal IS NULL OR @subtotal < 0
        RETURN -1;

    DECLARE @is_percentage BIT, @amount DECIMAL(10,2), @discount DECIMAL(10,2);

    SELECT @is_percentage = is_percentage, @amount = amount
    FROM Voucher
    WHERE voucher_id  = @voucher_id
      AND status      = 'Unused'
      AND expiry_date >= CAST(GETDATE() AS DATE);

    IF @amount IS NULL
        RETURN 0;

    SET @discount = CASE WHEN @is_percentage = 1
                         THEN ROUND(@subtotal * @amount / 100.0, 2)
                         ELSE @amount END;

    IF @discount > @subtotal
        SET @discount = @subtotal;

    RETURN @discount;
END;
GO

/* ---------- 4.6 i) [Hard] Checkout_Cart ----------
   Creates the Order, one SubOrder per business (zone delivery fee each),
   a Delivery for each SubOrder (available rider of the zone with the
   fewest open deliveries, lowest id on a tie) and the Payment.
   Freezes CartItem.unit_price at price - discount_amount.              */
CREATE OR ALTER PROCEDURE Checkout_Cart
    @cart_id        INT,
    @voucher_id     INT,
    @payment_method VARCHAR(20),
    @card_id        INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @customer_id INT, @cart_status VARCHAR(20), @address_active BIT,
            @zone_id INT, @fee DECIMAL(10,2);
    SELECT @customer_id    = c.customer_id,
           @cart_status    = c.status,
           @address_active = a.is_active,
           @zone_id        = a.zone_id,
           @fee            = z.delivery_fee
    FROM Cart c
    JOIN Address a ON a.address_id = c.address_id
    JOIN Zone    z ON z.zone_id    = a.zone_id
    WHERE c.cart_id = @cart_id;

    IF @customer_id IS NULL
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;
    IF @cart_status <> 'Active' OR @address_active = 0
        RETURN -4;
    IF NOT EXISTS (SELECT 1 FROM CartItem WHERE cart_id = @cart_id)
        RETURN -9;
    IF EXISTS (SELECT 1
               FROM CartItem ci
               JOIN Product  p ON p.product_id  = ci.product_id
               JOIN Business b ON b.business_id = p.business_id
               WHERE ci.cart_id = @cart_id
                 AND (p.is_available = 0 OR b.status <> 'Active' OR b.zone_id <> @zone_id))
        RETURN -4;

    IF @payment_method IS NULL OR @payment_method NOT IN ('Cash', 'Card', 'Wallet')
        RETURN -1;
    IF @payment_method = 'Card'
       AND NOT EXISTS (SELECT 1 FROM Card
                       WHERE card_id = @card_id AND customer_id = @customer_id
                         AND expiration_date >= CAST(GETDATE() AS DATE))
        RETURN -7;
    IF @payment_method <> 'Card'
        SET @card_id = NULL;

    DECLARE @subtotal DECIMAL(10,2), @business_count INT;
    SELECT @subtotal       = SUM(ci.quantity * (p.price - p.discount_amount)),
           @business_count = COUNT(DISTINCT p.business_id)
    FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
    WHERE ci.cart_id = @cart_id;

    DECLARE @discount DECIMAL(10,2) = 0;
    IF @voucher_id IS NOT NULL
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM Voucher
                       WHERE voucher_id = @voucher_id AND customer_id = @customer_id
                         AND status = 'Unused' AND expiry_date >= CAST(GETDATE() AS DATE))
            RETURN -8;
        SET @discount = dbo.Calculate_Voucher_Discount(@voucher_id, @subtotal);
    END

    DECLARE @total DECIMAL(10,2) = @subtotal - @discount + @fee * @business_count;

    IF @payment_method = 'Wallet'
       AND (SELECT wallet_balance FROM Customer WHERE customer_id = @customer_id) < @total
        RETURN -7;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- freeze prices
        UPDATE ci
        SET unit_price = p.price - p.discount_amount
        FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
        WHERE ci.cart_id = @cart_id;

        INSERT INTO Orders (order_date, status, discount_amount, total_amount,
                            cart_id, zone_id, voucher_id)
        VALUES (GETDATE(), 'Placed', @discount, @total, @cart_id, @zone_id, @voucher_id);
        DECLARE @order_id INT = SCOPE_IDENTITY();

        -- one SubOrder (+ Delivery) per business
        DECLARE @business_id INT, @price DECIMAL(10,2), @suborder_id INT, @rider_id INT;
        DECLARE biz_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT p.business_id, SUM(ci.quantity * ci.unit_price)
            FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
            WHERE ci.cart_id = @cart_id
            GROUP BY p.business_id
            ORDER BY p.business_id;

        OPEN biz_cursor;
        FETCH NEXT FROM biz_cursor INTO @business_id, @price;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            INSERT INTO SubOrder (status, total_price, delivery_fee, order_id, business_id)
            VALUES ('Placed', @price, @fee, @order_id, @business_id);
            SET @suborder_id = SCOPE_IDENTITY();

            SET @rider_id = NULL;
            SELECT TOP 1 @rider_id = r.rider_id
            FROM Rider r
            WHERE r.zone_id = @zone_id AND r.is_available = 1
            ORDER BY (SELECT COUNT(*) FROM Delivery d
                      JOIN SubOrder s ON s.suborder_id = d.suborder_id
                      WHERE d.rider_id = r.rider_id
                        AND s.status IN ('Assigned', 'Picked Up')),
                     r.rider_id;

            IF @rider_id IS NOT NULL
            BEGIN
                INSERT INTO Delivery (assigned_at, suborder_id, rider_id)
                VALUES (GETDATE(), @suborder_id, @rider_id);
                UPDATE SubOrder SET status = 'Assigned' WHERE suborder_id = @suborder_id;
            END

            FETCH NEXT FROM biz_cursor INTO @business_id, @price;
        END
        CLOSE biz_cursor;
        DEALLOCATE biz_cursor;

        INSERT INTO Payment (amount, currency, method, transaction_date,
                             refunded_amount, order_id, card_id)
        VALUES (@total, 'EGP', @payment_method, GETDATE(), 0, @order_id, @card_id);

        IF @payment_method = 'Wallet'
            UPDATE Customer SET wallet_balance = wallet_balance - @total
            WHERE customer_id = @customer_id;

        IF @voucher_id IS NOT NULL
            UPDATE Voucher SET status = 'Used' WHERE voucher_id = @voucher_id;

        UPDATE Cart SET status = 'Checked Out' WHERE cart_id = @cart_id;

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- 4.6 j) [Hard] Cancel_Order ----------
   Not allowed (-4) once a SubOrder is Picked Up / Delivered, or when the
   order is already Cancelled / Delivered. Cancels every SubOrder, refunds
   the rest of the payment (to the wallet unless it was cash) and gives the
   voucher back.                                                        */
CREATE OR ALTER PROCEDURE Cancel_Order
    @order_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @status VARCHAR(20), @voucher_id INT, @customer_id INT;
    SELECT @status = o.status, @voucher_id = o.voucher_id, @customer_id = c.customer_id
    FROM Orders o JOIN Cart c ON c.cart_id = o.cart_id
    WHERE o.order_id = @order_id;

    IF @status IS NULL
        RETURN -1;
    IF @status IN ('Cancelled', 'Delivered')
       OR EXISTS (SELECT 1 FROM SubOrder
                  WHERE order_id = @order_id AND status IN ('Picked Up', 'Delivered'))
        RETURN -4;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE SubOrder SET status = 'Cancelled'
        WHERE order_id = @order_id AND status <> 'Cancelled';

        UPDATE Orders SET status = 'Cancelled', voucher_id = NULL
        WHERE order_id = @order_id;

        IF @voucher_id IS NOT NULL
            UPDATE Voucher SET status = 'Unused' WHERE voucher_id = @voucher_id;

        DECLARE @amount DECIMAL(10,2), @refunded DECIMAL(10,2),
                @method VARCHAR(20), @refund DECIMAL(10,2);
        SELECT @amount = amount, @refunded = refunded_amount, @method = method
        FROM Payment WHERE order_id = @order_id;

        IF @amount IS NOT NULL
        BEGIN
            SET @refund = @amount - @refunded;
            IF @refund > 0
            BEGIN
                UPDATE Payment SET refunded_amount = amount WHERE order_id = @order_id;

                IF @method <> 'Cash'
                    UPDATE Customer SET wallet_balance = wallet_balance + @refund
                    WHERE customer_id = @customer_id;
            END
        END

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- 4.6 k) Reorder ----------
   New Active cart for @address_id with the items of the old order
   (same quantity and notes, unit_price NULL); that address becomes the
   active one. Products that are no longer available are skipped.       */
CREATE OR ALTER PROCEDURE Reorder
    @order_id   INT,
    @address_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @customer_id INT, @old_cart INT, @order_zone INT;
    SELECT @customer_id = c.customer_id, @old_cart = o.cart_id, @order_zone = o.zone_id
    FROM Orders o JOIN Cart c ON c.cart_id = o.cart_id
    WHERE o.order_id = @order_id;

    IF @customer_id IS NULL
        RETURN -1;

    DECLARE @owner INT, @address_zone INT;
    SELECT @owner = customer_id, @address_zone = zone_id
    FROM Address WHERE address_id = @address_id;

    IF @owner IS NULL
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;
    IF @owner <> @customer_id
        RETURN -3;
    IF @address_zone <> @order_zone
        RETURN -5;
    IF EXISTS (SELECT 1 FROM Cart WHERE address_id = @address_id AND status = 'Active')
        RETURN -2;
    IF NOT EXISTS (SELECT 1
                   FROM CartItem ci
                   JOIN Product  p ON p.product_id  = ci.product_id
                   JOIN Business b ON b.business_id = p.business_id
                   WHERE ci.cart_id = @old_cart AND p.is_available = 1 AND b.status = 'Active')
        RETURN -4;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Address SET is_active = 0
        WHERE customer_id = @customer_id AND address_id <> @address_id AND is_active = 1;
        UPDATE Address SET is_active = 1 WHERE address_id = @address_id;

        INSERT INTO Cart (status, created_at, customer_id, address_id)
        VALUES ('Active', GETDATE(), @customer_id, @address_id);
        DECLARE @cart_id INT = SCOPE_IDENTITY();

        INSERT INTO CartItem (cart_id, product_id, quantity, notes, unit_price)
        SELECT @cart_id, ci.product_id, ci.quantity, ci.notes, NULL
        FROM CartItem ci
        JOIN Product  p ON p.product_id  = ci.product_id
        JOIN Business b ON b.business_id = p.business_id
        WHERE ci.cart_id = @old_cart AND p.is_available = 1 AND b.status = 'Active';

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- 4.6 n) My_Order_History ---------- */
CREATE OR ALTER FUNCTION My_Order_History
(
    @customer_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT o.order_id,
           o.order_date,
           z.zone_name,
           o.status,
           (SELECT COUNT(*) FROM SubOrder s WHERE s.order_id = o.order_id) AS number_of_suborders,
           o.discount_amount,
           o.total_amount,
           p.method AS payment_method,
           p.refunded_amount
    FROM Orders o
    JOIN Cart c         ON c.cart_id  = o.cart_id
    JOIN Zone z         ON z.zone_id  = o.zone_id
    LEFT JOIN Payment p ON p.order_id = o.order_id
    WHERE c.customer_id = @customer_id
);
GO
