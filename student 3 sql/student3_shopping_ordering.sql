/* =====================================================================
   Databases I - Milestone 2
   Student 3: Shopping and Ordering   (SQL Server / T-SQL)

   Written against the REAL schema in Student 4's createAllTables.
   Run this file after the database and tables exist.

   Return codes (same convention as Student 4's procedures):
      0  success
     -1  invalid input / not found
     -2  duplicate
     -3  not allowed (blacklisted customer, or the row belongs to someone else)
     -4  invalid state (empty cart, unavailable product, order can't be cancelled ...)

   Business rules assumed here:
     * One Active cart per customer. A cart may mix products from several
       businesses; checkout splits it into one SubOrder per business.
     * Each SubOrder pays the zone's delivery fee (zone of the cart's address).
     * Effective product price = price - discount_amount.
     * A voucher belongs to one customer; it applies to the whole order.
     * Blacklisted = Users.account_status = 'Blacklisted' OR a Blacklist row.
     * Address.is_active marks the customer's current delivery address
       (exactly one per customer).
   ===================================================================== */


/* =====================================================================
   ADDRESSES
   ===================================================================== */

/* ---------- Add_Customer_Address ---------- */
CREATE PROCEDURE Add_Customer_Address
    @customer_id INT,
    @description VARCHAR(150),
    @zone_id     INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id)
        RETURN -1;
    IF @description IS NULL OR LTRIM(RTRIM(@description)) = ''
        RETURN -1;
    IF NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id)
        RETURN -1;

    -- the first address becomes the active one; later ones start inactive
    DECLARE @is_active BIT =
        CASE WHEN EXISTS (SELECT 1 FROM Address WHERE customer_id = @customer_id)
             THEN 0 ELSE 1 END;

    INSERT INTO Address (description, is_active, customer_id, zone_id)
    VALUES (@description, @is_active, @customer_id, @zone_id);

    RETURN 0;
END;
GO

/* ---------- Update_Delete_Customer_Address ----------
   @delete = 1 -> delete the address
   @delete = 0 -> update the fields that are not NULL                    */
CREATE PROCEDURE Update_Delete_Customer_Address
    @customer_id INT,
    @address_id  INT,
    @delete      BIT          = 0,
    @description VARCHAR(150) = NULL,
    @zone_id     INT          = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @owner INT, @was_active BIT;
    SELECT @owner = customer_id, @was_active = is_active
    FROM Address WHERE address_id = @address_id;

    IF @owner IS NULL
        RETURN -1;
    IF @owner <> @customer_id
        RETURN -3;

    IF @delete = 1
    BEGIN
        -- carts (and therefore orders) point at addresses; keep that history
        IF EXISTS (SELECT 1 FROM Cart WHERE address_id = @address_id)
            RETURN -4;

        BEGIN TRY
            BEGIN TRANSACTION;

            DELETE FROM Address WHERE address_id = @address_id;

            -- hand the active flag to another address if one remains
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
    END

    -- update
    IF @description IS NULL AND @zone_id IS NULL
        RETURN -1;
    IF @description IS NOT NULL AND LTRIM(RTRIM(@description)) = ''
        RETURN -1;
    IF @zone_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id)
        RETURN -1;

    UPDATE Address
    SET description = ISNULL(@description, description),
        zone_id     = ISNULL(@zone_id, zone_id)
    WHERE address_id = @address_id;

    RETURN 0;
END;
GO

/* ---------- Change_Active_Address ---------- */
CREATE PROCEDURE Change_Active_Address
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

        UPDATE Address SET is_active = 0 WHERE customer_id = @customer_id;
        UPDATE Address SET is_active = 1 WHERE address_id  = @address_id;

        -- the open cart delivers to the new address
        UPDATE Cart SET address_id = @address_id
        WHERE customer_id = @customer_id AND status = 'Active';

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO


/* =====================================================================
   CARDS
   ===================================================================== */

/* ---------- Add_Card ---------- */
CREATE PROCEDURE Add_Card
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
        RETURN -1;                                   -- already expired
    IF EXISTS (SELECT 1 FROM Card WHERE customer_id = @customer_id AND card_no = @card_no)
        RETURN -2;

    INSERT INTO Card (card_no, card_holder_name, expiration_date, customer_id)
    VALUES (@card_no, @card_holder_name, @expiration_date, @customer_id);

    RETURN 0;
END;
GO


/* =====================================================================
   CART
   ===================================================================== */

/* ---------- Create_Cart ----------
   Returns the customer's Active cart in @cart_id, creating it if needed.
   The cart is tied to the customer's active address.                   */
CREATE PROCEDURE Create_Cart
    @customer_id INT,
    @cart_id     INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @cart_id = NULL;

    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id)
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;

    SELECT @cart_id = cart_id FROM Cart
    WHERE customer_id = @customer_id AND status = 'Active';
    IF @cart_id IS NOT NULL
        RETURN 0;                                    -- already has one

    DECLARE @address_id INT = (SELECT TOP 1 address_id FROM Address
                               WHERE customer_id = @customer_id AND is_active = 1);
    IF @address_id IS NULL
        RETURN -4;                                   -- needs an address first

    INSERT INTO Cart (status, created_at, customer_id, address_id)
    VALUES ('Active', GETDATE(), @customer_id, @address_id);
    SET @cart_id = SCOPE_IDENTITY();

    RETURN 0;
END;
GO

/* ---------- Add_To_Cart ---------- */
CREATE PROCEDURE Add_To_Cart
    @customer_id INT,
    @product_id  INT,
    @quantity    INT          = 1,
    @notes       VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @quantity IS NULL OR @quantity < 1 OR @quantity > 10
        RETURN -1;

    DECLARE @unit_price DECIMAL(10,2), @available BIT, @biz_status VARCHAR(20);
    SELECT @unit_price = p.price - p.discount_amount,
           @available  = p.is_available,
           @biz_status = b.status
    FROM Product p JOIN Business b ON b.business_id = p.business_id
    WHERE p.product_id = @product_id;

    IF @unit_price IS NULL
        RETURN -1;
    IF @available = 0 OR @biz_status <> 'Active'
        RETURN -4;

    DECLARE @cart_id INT, @rc INT;
    EXEC @rc = Create_Cart @customer_id, @cart_id OUTPUT;
    IF @rc <> 0
        RETURN @rc;

    DECLARE @current INT = (SELECT quantity FROM CartItem
                            WHERE cart_id = @cart_id AND product_id = @product_id);

    IF @current IS NULL
        INSERT INTO CartItem (cart_id, product_id, quantity, notes, unit_price)
        VALUES (@cart_id, @product_id, @quantity, @notes, @unit_price);
    ELSE
    BEGIN
        IF @current + @quantity > 10
            RETURN -1;                               -- max 10 per product
        UPDATE CartItem
        SET quantity   = quantity + @quantity,
            unit_price = @unit_price,
            notes      = ISNULL(@notes, notes)
        WHERE cart_id = @cart_id AND product_id = @product_id;
    END

    RETURN 0;
END;
GO

/* ---------- Remove_From_Cart ----------
   @quantity NULL -> remove the whole line; otherwise reduce by that much */
CREATE PROCEDURE Remove_From_Cart
    @customer_id INT,
    @product_id  INT,
    @quantity    INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @quantity IS NOT NULL AND @quantity < 1
        RETURN -1;

    DECLARE @cart_id INT = (SELECT cart_id FROM Cart
                            WHERE customer_id = @customer_id AND status = 'Active');
    IF @cart_id IS NULL
        RETURN -4;

    DECLARE @current INT = (SELECT quantity FROM CartItem
                            WHERE cart_id = @cart_id AND product_id = @product_id);
    IF @current IS NULL
        RETURN -1;

    IF @quantity IS NULL OR @quantity >= @current
        DELETE FROM CartItem WHERE cart_id = @cart_id AND product_id = @product_id;
    ELSE
        UPDATE CartItem SET quantity = quantity - @quantity
        WHERE cart_id = @cart_id AND product_id = @product_id;

    RETURN 0;
END;
GO


/* =====================================================================
   VOUCHER DISCOUNT
   ===================================================================== */

/* ---------- Calculate_Voucher_Discount ----------
   Discount the voucher gives on @subtotal; 0 when the code is not usable
   by this customer (wrong owner, used, expired). Never exceeds subtotal.  */
CREATE FUNCTION Calculate_Voucher_Discount
(
    @customer_id INT,
    @promo_code  VARCHAR(30),
    @subtotal    DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @is_percentage BIT, @amount DECIMAL(10,2), @discount DECIMAL(10,2);

    SELECT @is_percentage = is_percentage, @amount = amount
    FROM Voucher
    WHERE promo_code  = @promo_code
      AND customer_id = @customer_id
      AND status      = 'Unused'
      AND expiry_date >= CAST(GETDATE() AS DATE);

    IF @amount IS NULL OR @subtotal IS NULL OR @subtotal <= 0
        RETURN 0;

    SET @discount = CASE WHEN @is_percentage = 1
                         THEN ROUND(@subtotal * @amount / 100.0, 2)
                         ELSE @amount END;

    IF @discount > @subtotal
        SET @discount = @subtotal;

    RETURN @discount;
END;
GO


/* =====================================================================
   [Hard] CHECKOUT
   ===================================================================== */

/* ---------- Checkout_Cart ----------
   Turns the Active cart into an Order + one SubOrder per business + a
   Payment. @order_id returns the new order.                           */
CREATE PROCEDURE Checkout_Cart
    @customer_id    INT,
    @payment_method VARCHAR(20) = 'Cash',        -- 'Cash', 'Card' or 'Wallet'
    @card_id        INT         = NULL,
    @promo_code     VARCHAR(30) = NULL,
    @order_id       INT         = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @order_id = NULL;

    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id)
        RETURN -1;
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -3;

    IF @payment_method IS NULL OR @payment_method NOT IN ('Cash', 'Card', 'Wallet')
        RETURN -1;
    IF @payment_method = 'Card'
       AND NOT EXISTS (SELECT 1 FROM Card
                       WHERE card_id = @card_id AND customer_id = @customer_id
                         AND expiration_date >= CAST(GETDATE() AS DATE))
        RETURN -1;
    IF @payment_method <> 'Card'
        SET @card_id = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- lock the cart so it can't be checked out twice
        DECLARE @cart_id INT, @address_id INT;
        SELECT @cart_id = cart_id, @address_id = address_id
        FROM Cart WITH (UPDLOCK, HOLDLOCK)
        WHERE customer_id = @customer_id AND status = 'Active';

        IF @cart_id IS NULL OR NOT EXISTS (SELECT 1 FROM CartItem WHERE cart_id = @cart_id)
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -4;                               -- empty cart
        END

        -- every product and its business must still be available
        IF EXISTS (SELECT 1
                   FROM CartItem ci
                   JOIN Product  p ON p.product_id  = ci.product_id
                   JOIN Business b ON b.business_id = p.business_id
                   WHERE ci.cart_id = @cart_id
                     AND (p.is_available = 0 OR b.status <> 'Active'))
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -4;
        END

        -- delivery zone and fee come from the cart's address
        DECLARE @zone_id INT, @fee DECIMAL(10,2);
        SELECT @zone_id = a.zone_id, @fee = z.delivery_fee
        FROM Address a JOIN Zone z ON z.zone_id = a.zone_id
        WHERE a.address_id = @address_id AND a.customer_id = @customer_id;

        IF @zone_id IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -1;
        END

        -- charge today's prices
        UPDATE ci
        SET unit_price = p.price - p.discount_amount
        FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
        WHERE ci.cart_id = @cart_id;

        DECLARE @subtotal DECIMAL(10,2), @business_count INT;
        SELECT @subtotal       = SUM(ci.quantity * ci.unit_price),
               @business_count = COUNT(DISTINCT p.business_id)
        FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
        WHERE ci.cart_id = @cart_id;

        -- voucher
        DECLARE @voucher_id INT = NULL, @discount DECIMAL(10,2) = 0;
        IF @promo_code IS NOT NULL
        BEGIN
            SELECT @voucher_id = voucher_id
            FROM Voucher WITH (UPDLOCK)
            WHERE promo_code  = @promo_code
              AND customer_id = @customer_id
              AND status      = 'Unused'
              AND expiry_date >= CAST(GETDATE() AS DATE);

            IF @voucher_id IS NULL
            BEGIN
                ROLLBACK TRANSACTION;
                RETURN -1;                           -- invalid / used / expired
            END

            SET @discount = dbo.Calculate_Voucher_Discount(@customer_id, @promo_code, @subtotal);
        END

        DECLARE @total DECIMAL(10,2) = @subtotal - @discount + @fee * @business_count;

        -- wallet must cover the total
        IF @payment_method = 'Wallet'
           AND (SELECT wallet_balance FROM Customer WITH (UPDLOCK)
                WHERE customer_id = @customer_id) < @total
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -4;
        END

        -- order
        INSERT INTO Orders (order_date, status, discount_amount, total_amount,
                            cart_id, zone_id, voucher_id)
        VALUES (GETDATE(), 'Placed', @discount, @total, @cart_id, @zone_id, @voucher_id);
        SET @order_id = SCOPE_IDENTITY();

        -- one SubOrder per business
        INSERT INTO SubOrder (status, total_price, delivery_fee, order_id, business_id)
        SELECT 'Placed', SUM(ci.quantity * ci.unit_price), @fee, @order_id, p.business_id
        FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
        WHERE ci.cart_id = @cart_id
        GROUP BY p.business_id;

        -- payment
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
        SET @order_id = NULL;
        RETURN -1;
    END CATCH
END;
GO


/* =====================================================================
   [Hard] CANCEL ORDER
   ===================================================================== */

/* ---------- Cancel_Order ----------
   Only while the order is 'Placed' (nothing picked up yet). Cancels every
   SubOrder, refunds what is left of the payment (to the wallet unless it
   was cash) and gives the voucher back. Same refund/voucher handling as
   Suspend_Business.                                                      */
CREATE PROCEDURE Cancel_Order
    @customer_id INT,
    @order_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @owner INT, @status VARCHAR(20), @voucher_id INT;
        SELECT @owner = c.customer_id, @status = o.status, @voucher_id = o.voucher_id
        FROM Orders o WITH (UPDLOCK)
        JOIN Cart c ON c.cart_id = o.cart_id
        WHERE o.order_id = @order_id;

        IF @owner IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -1;
        END
        IF @owner <> @customer_id
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -3;
        END
        IF @status <> 'Placed'
           OR EXISTS (SELECT 1 FROM SubOrder
                      WHERE order_id = @order_id AND status IN ('Picked Up', 'Delivered'))
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -4;                               -- too late to cancel
        END

        UPDATE SubOrder SET status = 'Cancelled'
        WHERE order_id = @order_id AND status <> 'Cancelled';

        UPDATE Orders SET status = 'Cancelled', voucher_id = NULL
        WHERE order_id = @order_id;

        IF @voucher_id IS NOT NULL
            UPDATE Voucher SET status = 'Unused' WHERE voucher_id = @voucher_id;

        -- refund whatever has not been refunded yet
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


/* =====================================================================
   REORDER & HISTORY
   ===================================================================== */

/* ---------- Reorder ----------
   Fills the customer's Active cart with the items of a past order at
   today's prices. Anything already in the Active cart is replaced.
   Products or businesses that are no longer available are skipped.     */
CREATE PROCEDURE Reorder
    @customer_id INT,
    @order_id    INT,
    @cart_id     INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @cart_id = NULL;

    DECLARE @owner INT, @old_cart INT;
    SELECT @owner = c.customer_id, @old_cart = o.cart_id
    FROM Orders o JOIN Cart c ON c.cart_id = o.cart_id
    WHERE o.order_id = @order_id;

    IF @owner IS NULL
        RETURN -1;
    IF @owner <> @customer_id
        RETURN -3;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @rc INT;
        EXEC @rc = Create_Cart @customer_id, @cart_id OUTPUT;   -- checks blacklist + address
        IF @rc <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            SET @cart_id = NULL;
            RETURN @rc;
        END

        DELETE FROM CartItem WHERE cart_id = @cart_id;

        INSERT INTO CartItem (cart_id, product_id, quantity, notes, unit_price)
        SELECT @cart_id, ci.product_id, ci.quantity, ci.notes, p.price - p.discount_amount
        FROM CartItem ci
        JOIN Product  p ON p.product_id  = ci.product_id
        JOIN Business b ON b.business_id = p.business_id
        WHERE ci.cart_id = @old_cart
          AND p.is_available = 1
          AND b.status = 'Active';

        IF @@ROWCOUNT = 0
        BEGIN
            ROLLBACK TRANSACTION;
            SET @cart_id = NULL;
            RETURN -4;                               -- nothing is available any more
        END

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @cart_id = NULL;
        RETURN -1;
    END CATCH
END;
GO

/* ---------- My_Order_History ----------
   Usage: SELECT * FROM My_Order_History(1) ORDER BY order_date DESC;   */
CREATE FUNCTION My_Order_History
(
    @customer_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT o.order_id,
           o.order_date,
           o.status,
           z.zone_name,
           o.discount_amount,
           o.total_amount,
           p.method          AS payment_method,
           p.refunded_amount,
           (SELECT COUNT(*) FROM SubOrder s WHERE s.order_id = o.order_id)   AS business_count,
           (SELECT SUM(ci.quantity) FROM CartItem ci WHERE ci.cart_id = o.cart_id) AS item_count
    FROM Orders o
    JOIN Cart c      ON c.cart_id  = o.cart_id
    JOIN Zone z      ON z.zone_id  = o.zone_id
    LEFT JOIN Payment p ON p.order_id = o.order_id
    WHERE c.customer_id = @customer_id
);
GO
