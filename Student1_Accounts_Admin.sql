

/* ----------------------------------------------------------------------------
   HELPER: validates user data and inserts Users + User_Phone.
   Does NOT open a transaction (the caller does).
   Returns 0 / -1 / -2 and the new user_id as OUTPUT.
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ---------------------------------------------------------------------------- */
GO
CREATE PROCEDURE Helper_Create_User
    @first_name  varchar(30),
    @middle_name varchar(30),
    @last_name   varchar(30),
    @username    varchar(30),
    @password    varchar(30),
    @email       varchar(100),
    @phone       char(11),
    @dob         date,
    @user_id     int OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @user_id = NULL;

    -- required fields
    IF @first_name IS NULL OR LTRIM(RTRIM(@first_name)) = '' RETURN -1;
    IF @last_name  IS NULL OR LTRIM(RTRIM(@last_name))  = '' RETURN -1;
    IF @username   IS NULL OR LTRIM(RTRIM(@username))   = '' RETURN -1;
    IF @password   IS NULL OR LTRIM(RTRIM(@password))   = '' RETURN -1;
    IF @email      IS NULL OR LTRIM(RTRIM(@email))      = '' RETURN -1;
    IF @phone      IS NULL RETURN -1;

    -- formats
    IF @email NOT LIKE '%_@_%._%' OR @email LIKE '% %' RETURN -1;
    IF @phone NOT LIKE REPLICATE('[0-9]', 11) RETURN -1;
    IF @dob IS NOT NULL AND (@dob > CAST(GETDATE() AS date) OR @dob < '1900-01-01') RETURN -1;

    -- duplicates
    IF EXISTS (SELECT 1 FROM Users WHERE username = @username) RETURN -2;
    IF EXISTS (SELECT 1 FROM Users WHERE email = @email)       RETURN -2;

    INSERT INTO Users (first_name, middle_name, last_name, username, [password], email, dob, account_status)
    VALUES (@first_name, @middle_name, @last_name, @username, @password, @email, @dob, 'Active');

    SET @user_id = SCOPE_IDENTITY();

    INSERT INTO User_Phone (user_id, phone) VALUES (@user_id, @phone);

    RETURN 0;
END;
GO


/* ============================================================================
   4.3.a  Customer_Register
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Customer_Register
    @first_name  varchar(30),
    @middle_name varchar(30),
    @last_name   varchar(30),
    @username    varchar(30),
    @password    varchar(30),
    @email       varchar(100),
    @phone       char(11),
    @dob         date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @rc int, @uid int;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = Helper_Create_User @first_name, @middle_name, @last_name, @username,
                                      @password, @email, @phone, @dob, @uid OUTPUT;
        IF @rc <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN @rc;
        END

        INSERT INTO Customer (customer_id, wallet_balance) VALUES (@uid, 0);

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() IN (2627, 2601) RETURN -2;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.3.b  Partner_Register
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Partner_Register
    @first_name  varchar(30),
    @middle_name varchar(30),
    @last_name   varchar(30),
    @username    varchar(30),
    @password    varchar(30),
    @email       varchar(100),
    @phone       char(11),
    @dob         date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @rc int, @uid int;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = Helper_Create_User @first_name, @middle_name, @last_name, @username,
                                      @password, @email, @phone, @dob, @uid OUTPUT;
        IF @rc <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN @rc;
        END

        INSERT INTO Partner (partner_id) VALUES (@uid);

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() IN (2627, 2601) RETURN -2;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.3.c  Rider_Register
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Rider_Register
    @first_name   varchar(30),
    @middle_name  varchar(30),
    @last_name    varchar(30),
    @username     varchar(30),
    @password     varchar(30),
    @email        varchar(100),
    @phone        char(11),
    @dob          date,
    @vehicle_type varchar(30),
    @plate_no     varchar(15),
    @license_no   varchar(20),
    @zone_id      int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @rc int, @uid int;

    IF @vehicle_type IS NULL OR LTRIM(RTRIM(@vehicle_type)) = '' RETURN -1;
    IF @plate_no     IS NULL OR LTRIM(RTRIM(@plate_no))     = '' RETURN -1;
    IF @license_no   IS NULL OR LTRIM(RTRIM(@license_no))   = '' RETURN -1;
    IF @zone_id IS NULL OR NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id) RETURN -1;

    IF EXISTS (SELECT 1 FROM Rider WHERE plate_no   = @plate_no)   RETURN -2;
    IF EXISTS (SELECT 1 FROM Rider WHERE license_no = @license_no) RETURN -2;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = Helper_Create_User @first_name, @middle_name, @last_name, @username,
                                      @password, @email, @phone, @dob, @uid OUTPUT;
        IF @rc <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN @rc;
        END

        INSERT INTO Rider (rider_id, vehicle_type, plate_no, license_no, is_available, zone_id)
        VALUES (@uid, @vehicle_type, @plate_no, @license_no, 1, @zone_id);

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() IN (2627, 2601) RETURN -2;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.3.d  CustomerLoginValidation
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE FUNCTION CustomerLoginValidation
(
    @username varchar(30),
    @password varchar(30)
)
RETURNS bit
AS
BEGIN
    IF @username IS NULL OR @password IS NULL RETURN 0;

    IF EXISTS (SELECT 1
               FROM Users u
               INNER JOIN Customer c ON c.customer_id = u.user_id
               WHERE u.username = @username
                 AND u.[password] COLLATE Latin1_General_CS_AS = @password COLLATE Latin1_General_CS_AS
                 AND u.account_status = 'Active')
        RETURN 1;

    RETURN 0;
END;
GO


/* ============================================================================
   4.3.e  PartnerLoginValidation
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE FUNCTION PartnerLoginValidation
(
    @username varchar(30),
    @password varchar(30)
)
RETURNS bit
AS
BEGIN
    IF @username IS NULL OR @password IS NULL RETURN 0;

    IF EXISTS (SELECT 1
               FROM Users u
               INNER JOIN Partner p ON p.partner_id = u.user_id
               WHERE u.username = @username
                 AND u.[password] COLLATE Latin1_General_CS_AS = @password COLLATE Latin1_General_CS_AS
                 AND u.account_status = 'Active')
        RETURN 1;

    RETURN 0;
END;
GO


/* ============================================================================
   4.3.f  RiderLoginValidation
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE FUNCTION RiderLoginValidation
(
    @username varchar(30),
    @password varchar(30)
)
RETURNS bit
AS
BEGIN
    IF @username IS NULL OR @password IS NULL RETURN 0;

    IF EXISTS (SELECT 1
               FROM Users u
               INNER JOIN Rider r ON r.rider_id = u.user_id
               WHERE u.username = @username
                 AND u.[password] COLLATE Latin1_General_CS_AS = @password COLLATE Latin1_General_CS_AS
                 AND u.account_status = 'Active')
        RETURN 1;

    RETURN 0;
END;
GO


/* ============================================================================
   4.3.g  AdminLoginValidation
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE FUNCTION AdminLoginValidation
(
    @username varchar(30),
    @password varchar(30)
)
RETURNS bit
AS
BEGIN
    IF @username IS NULL OR @password IS NULL RETURN 0;

    IF EXISTS (SELECT 1
               FROM Users u
               INNER JOIN Admin a ON a.admin_id = u.user_id
               WHERE u.username = @username
                 AND u.[password] COLLATE Latin1_General_CS_AS = @password COLLATE Latin1_General_CS_AS
                 AND u.account_status = 'Active')
        RETURN 1;

    RETURN 0;
END;
GO


/* ============================================================================
   4.3.h  Change_Password
   success = 1 only if the password was changed, otherwise 0 and nothing changes.
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Change_Password
    @user_id             int,
    @old_password        varchar(30),
    @new_password        varchar(30),
    @new_password_repeat varchar(30),
    @success             bit OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @success = 0;

    IF @user_id IS NULL OR @old_password IS NULL
       OR @new_password IS NULL OR @new_password_repeat IS NULL
        RETURN -1;

    IF LTRIM(RTRIM(@new_password)) = '' RETURN -1;

    -- new password must match its repetition (case-sensitive)
    IF @new_password COLLATE Latin1_General_CS_AS <> @new_password_repeat COLLATE Latin1_General_CS_AS
        RETURN -1;

    -- user must exist and old password must match (case-sensitive)
    IF NOT EXISTS (SELECT 1 FROM Users
                   WHERE user_id = @user_id
                     AND [password] COLLATE Latin1_General_CS_AS = @old_password COLLATE Latin1_General_CS_AS)
        RETURN -1;

    BEGIN TRY
        UPDATE Users SET [password] = @new_password WHERE user_id = @user_id;
        SET @success = 1;
        RETURN 0;
    END TRY
    BEGIN CATCH
        SET @success = 0;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.a  Create_Admin  (Super Admin only)
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Create_Admin
    @first_name     varchar(30),
    @middle_name    varchar(30),
    @last_name      varchar(30),
    @username       varchar(30),
    @password       varchar(30),
    @email          varchar(100),
    @phone          char(11),
    @dob            date,
    @role           varchar(20),
    @zone_id        int,
    @super_admin_id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @rc int, @uid int;

    -- authorization: caller must be a Super Admin
    IF @super_admin_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM Admin WHERE admin_id = @super_admin_id AND role = 'Super Admin')
        RETURN -3;

    -- NULL role = Super Admin
    IF @role IS NULL SET @role = 'Super Admin';

    IF @role NOT IN ('Super Admin', 'Zone Admin') RETURN -1;

    IF @role = 'Super Admin' AND @zone_id IS NOT NULL RETURN -1;

    IF @role = 'Zone Admin'
       AND (@zone_id IS NULL OR NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id))
        RETURN -1;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = Helper_Create_User @first_name, @middle_name, @last_name, @username,
                                      @password, @email, @phone, @dob, @uid OUTPUT;
        IF @rc <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN @rc;
        END

        INSERT INTO Admin (admin_id, role, zone_id) VALUES (@uid, @role, @zone_id);

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() IN (2627, 2601) RETURN -2;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.b  Approve_Business
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Approve_Business
    @business_id int,
    @admin_id    int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @role varchar(20), @admin_zone int, @bzone int, @bstatus varchar(20);

    SELECT @role = role, @admin_zone = zone_id FROM Admin WHERE admin_id = @admin_id;
    IF @role IS NULL RETURN -3;

    SELECT @bzone = zone_id, @bstatus = status FROM Business WHERE business_id = @business_id;
    IF @bstatus IS NULL RETURN -1;

    -- Zone Admin only for businesses of their own zone (BR-3)
    IF @role = 'Zone Admin' AND (@admin_zone IS NULL OR @admin_zone <> @bzone) RETURN -3;

    IF @bstatus <> 'Pending' RETURN -4;

    BEGIN TRY
        UPDATE Business SET status = 'Active' WHERE business_id = @business_id AND status = 'Pending';
        RETURN 0;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.c  Reject_Business
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Reject_Business
    @business_id int,
    @admin_id    int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @role varchar(20), @admin_zone int, @bzone int, @bstatus varchar(20);

    SELECT @role = role, @admin_zone = zone_id FROM Admin WHERE admin_id = @admin_id;
    IF @role IS NULL RETURN -3;

    SELECT @bzone = zone_id, @bstatus = status FROM Business WHERE business_id = @business_id;
    IF @bstatus IS NULL RETURN -1;

    IF @role = 'Zone Admin' AND (@admin_zone IS NULL OR @admin_zone <> @bzone) RETURN -3;

    IF @bstatus <> 'Pending' RETURN -4;

    BEGIN TRY
        UPDATE Business SET status = 'Rejected' WHERE business_id = @business_id AND status = 'Pending';
        RETURN 0;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.h  Assign_Admin_Zone  (Super Admin only)
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Assign_Admin_Zone
    @admin_id       int,
    @zone_id        int,
    @super_admin_id int
AS
BEGIN
    SET NOCOUNT ON;

    IF @super_admin_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM Admin WHERE admin_id = @super_admin_id AND role = 'Super Admin')
        RETURN -3;

    -- target must be an existing Zone Admin (Super Admins keep zone NULL, BR-2)
    IF @admin_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM Admin WHERE admin_id = @admin_id AND role = 'Zone Admin')
        RETURN -1;

    IF @zone_id IS NULL OR NOT EXISTS (SELECT 1 FROM Zone WHERE zone_id = @zone_id) RETURN -1;

    BEGIN TRY
        UPDATE Admin SET zone_id = @zone_id WHERE admin_id = @admin_id;
        RETURN 0;
    END TRY
    BEGIN CATCH
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.i  Issue_Voucher
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Issue_Voucher
    @customer_id   int,
    @promo_code    varchar(30),
    @is_percentage bit,
    @amount        decimal(10,2),
    @expiry_date   date,
    @admin_id      int
AS
BEGIN
    SET NOCOUNT ON;

    -- caller must be an admin (Super or Zone)
    IF @admin_id IS NULL OR NOT EXISTS (SELECT 1 FROM Admin WHERE admin_id = @admin_id) RETURN -3;

    -- input validation
    IF @customer_id IS NULL OR NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id) RETURN -1;
    IF @promo_code IS NULL OR LTRIM(RTRIM(@promo_code)) = '' RETURN -1;
    IF @is_percentage IS NULL RETURN -1;
    IF @amount IS NULL OR @amount <= 0 RETURN -1;
    IF @is_percentage = 1 AND (@amount < 1 OR @amount > 100) RETURN -1;
    IF @expiry_date IS NULL OR @expiry_date < CAST(GETDATE() AS date) RETURN -1;

    -- blacklisted customers cannot receive vouchers (BR-1)
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted') RETURN -3;

    -- duplicate promo code
    IF EXISTS (SELECT 1 FROM Voucher WHERE promo_code = @promo_code) RETURN -2;

    BEGIN TRY
        INSERT INTO Voucher (promo_code, is_percentage, amount, expiry_date, status, customer_id)
        VALUES (@promo_code, @is_percentage, @amount, @expiry_date, 'Unused', @customer_id);
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() IN (2627, 2601) RETURN -2;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.j  Blacklist_Customer   [Hard]
   The cancellation of the customer's orders follows exactly the rules of
   Cancel_Order (order not Cancelled and no SubOrder Picked Up / Delivered):
   SubOrders -> Cancelled, order -> Cancelled, remaining amount refunded on the
   payment (+ wallet credit unless Cash), voucher restored then (being Unused)
   deleted together with all other Unused vouchers of the customer.
   It is done inline (set-based) so that it works atomically in ONE transaction
   without depending on the transaction handling inside Cancel_Order.
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Blacklist_Customer
    @customer_id int,
    @admin_id    int,
    @reason      varchar(255)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @role varchar(20), @admin_zone int;

    -- authorization
    SELECT @role = role, @admin_zone = zone_id FROM Admin WHERE admin_id = @admin_id;
    IF @role IS NULL RETURN -3;

    -- input validation
    IF @customer_id IS NULL OR NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id) RETURN -1;
    IF @reason IS NULL OR LTRIM(RTRIM(@reason)) = '' RETURN -1;

    -- Zone Admin: only customers with at least one address in their zone (BR-3)
    IF @role = 'Zone Admin'
       AND (@admin_zone IS NULL
            OR NOT EXISTS (SELECT 1 FROM Address
                           WHERE customer_id = @customer_id AND zone_id = @admin_zone))
        RETURN -3;

    -- already blacklisted
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
       OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
        RETURN -4;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1) blacklist the customer
        UPDATE Users SET account_status = 'Blacklisted' WHERE user_id = @customer_id;
        INSERT INTO Blacklist (customer_id, admin_id, reason) VALUES (@customer_id, @admin_id, @reason);

        -- 2) orders that Cancel_Order would accept
        DECLARE @ord TABLE (order_id int PRIMARY KEY);

        INSERT INTO @ord (order_id)
        SELECT o.order_id
        FROM Orders o
        INNER JOIN Cart c ON c.cart_id = o.cart_id
        WHERE c.customer_id = @customer_id
          AND o.status <> 'Cancelled'
          AND NOT EXISTS (SELECT 1 FROM SubOrder s
                          WHERE s.order_id = o.order_id
                            AND s.status IN ('Picked Up', 'Delivered'));

        -- cancel all remaining SubOrders (their Deliveries follow the SubOrder status)
        UPDATE SubOrder
        SET status = 'Cancelled'
        WHERE order_id IN (SELECT order_id FROM @ord)
          AND status <> 'Cancelled';

        -- wallet credit of the remaining amount (all methods except Cash)
        UPDATE Customer
        SET wallet_balance = wallet_balance +
            ISNULL((SELECT SUM(p.amount - p.refunded_amount)
                    FROM Payment p
                    INNER JOIN @ord x ON x.order_id = p.order_id
                    WHERE p.method <> 'Cash'), 0)
        WHERE customer_id = @customer_id;

        -- refund remaining amount on the payments
        UPDATE Payment
        SET refunded_amount = amount
        WHERE order_id IN (SELECT order_id FROM @ord);

        -- restore used vouchers and detach them from the orders
        UPDATE Voucher
        SET status = 'Unused'
        WHERE voucher_id IN (SELECT o.voucher_id FROM Orders o
                             INNER JOIN @ord x ON x.order_id = o.order_id
                             WHERE o.voucher_id IS NOT NULL);

        UPDATE Orders
        SET status = 'Cancelled', voucher_id = NULL
        WHERE order_id IN (SELECT order_id FROM @ord);

        -- 3) delete all Unused vouchers of the customer (including restored ones)
        DELETE FROM Voucher WHERE customer_id = @customer_id AND status = 'Unused';

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.4.k  Lift_Customer_Blacklist
   Only the admin stored in Blacklist.admin_id can lift it (BR-4).
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE PROCEDURE Lift_Customer_Blacklist
    @customer_id int,
    @admin_id    int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @blacklister int;

    IF @admin_id IS NULL OR NOT EXISTS (SELECT 1 FROM Admin WHERE admin_id = @admin_id) RETURN -3;

    IF @customer_id IS NULL OR NOT EXISTS (SELECT 1 FROM Customer WHERE customer_id = @customer_id) RETURN -1;

    SELECT @blacklister = admin_id FROM Blacklist WHERE customer_id = @customer_id;

    -- customer is not blacklisted
    IF @blacklister IS NULL RETURN -4;

    -- only the admin who blacklisted the customer (not even a Super Admin)
    IF @blacklister <> @admin_id RETURN -3;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Users SET account_status = 'Active' WHERE user_id = @customer_id;
        DELETE FROM Blacklist WHERE customer_id = @customer_id;

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO


/* ============================================================================
   4.2.d  ActiveVouchers (view): not expired (today counts as valid, BR-13)
          and not used yet.
   Implemented by: Student 1 - [YOUR NAME] - [YOUR ID]
   ============================================================================ */
CREATE VIEW ActiveVouchers
AS
SELECT voucher_id, promo_code, customer_id, is_percentage, amount, expiry_date
FROM Voucher
WHERE status = 'Unused'
  AND expiry_date >= CAST(GETDATE() AS date);
GO
