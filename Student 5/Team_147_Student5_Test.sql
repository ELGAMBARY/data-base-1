-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

/*
Team 147 / Student 5 isolated database bootstrap. Prepared 19 November 2026.
Current definitions are executed by Student5_Complete_Tests.sql; see the execution report.
Run the WHOLE file in a fresh SQL Server query session; GO batch support is required.
Creates LocalDeliveryMarketplace_Team_147_S5_TEST only if it does not exist.
Never drops/reuses an existing database. On refusal/error, later batches use NOEXEC;
the final batch resets NOEXEC OFF. No existing project data is changed.

The exact createAllTables batch is copied from Student 4, without editing its original file.
Only the database name differs from the original bootstrap. Unrelated Student 4 objects,
destructive reset/drop routines, and trailing smoke SELECTs in two view files are omitted.
Student 5 implementations below belong to Amir Tarek, 61-5649, Team 147.
All 17 definitions match the current files, including the corrected three-column My_Earnings.
This is not the complete team submission and must not be treated as a whole-team grade.
Student5_Complete_Tests.sql runs independently in its own disposable database.
This bootstrap leaves its newly created, empty test database available for manual inspection.
Schema source SHA-256: 89b9a7fb5a7179f7f656fca148f6593ae323194757d9a699f4bb837bf3560cbf
*/
USE master;
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

IF @@TRANCOUNT<>0
BEGIN
    RAISERROR(N'Use a fresh query session outside any transaction.',16,1);
    SET NOEXEC ON;
END;
IF DB_ID(N'LocalDeliveryMarketplace_Team_147_S5_TEST') IS NOT NULL
BEGIN
    RAISERROR(N'The test database already exists. It will not be changed. Use the standalone complete tests instead.',16,1);
    SET NOEXEC ON;
END;
SET IMPLICIT_TRANSACTIONS OFF;
EXEC sys.sp_set_session_context @key=N'CSEN501_Student5_CreatedDatabaseId',@value=NULL;
BEGIN TRY
    CREATE DATABASE LocalDeliveryMarketplace_Team_147_S5_TEST;
    DECLARE @created_database_id INT=DB_ID(N'LocalDeliveryMarketplace_Team_147_S5_TEST');
    EXEC sys.sp_set_session_context @key=N'CSEN501_Student5_CreatedDatabaseId',@value=@created_database_id;
END TRY
BEGIN CATCH
    DECLARE @create_error NVARCHAR(2048)=ERROR_MESSAGE();
    RAISERROR(N'%s',16,1,@create_error);
    SET NOEXEC ON;
END CATCH;
GO
USE [LocalDeliveryMarketplace_Team_147_S5_TEST];
GO
IF DB_NAME()<>N'LocalDeliveryMarketplace_Team_147_S5_TEST'
    OR DB_ID()<>TRY_CONVERT(INT,SESSION_CONTEXT(N'CSEN501_Student5_CreatedDatabaseId'))
    OR SESSION_CONTEXT(N'CSEN501_Student5_CreatedDatabaseId') IS NULL
BEGIN
    RAISERROR(N'Ownership/context check failed; subsequent batches will not execute.',16,1);
    SET NOEXEC ON;
END;
GO

-- Student 4 schema: Adam elezaby 64-1157; createAllTables copied unchanged.
CREATE PROCEDURE createAllTables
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
account_status VARCHAR(20) NOT NULL DEFAULT 'Active'
CHECK (account_status IN ('Active', 'Blacklisted'))
);
CREATE TABLE User_Phone (
  user_id INT,
  phone char(11),
  PRIMARY KEY (user_id, phone),
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
CREATE TABLE Admin (
  admin_id INT PRIMARY KEY,
  role VARCHAR(20) NOT NULL DEFAULT 'Super Admin'
  CHECK (role IN ('Super Admin','Zone Admin')),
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
 status VARCHAR(20) NOT NULL DEFAULT 'Pending'
 CHECK (status IN ('Pending', 'Active', 'Suspended', 'Rejected')),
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
 status VARCHAR(20) NOT NULL DEFAULT 'Unused'
 CHECK (status IN ('Unused', 'Used')),
 customer_id INT NOT NULL,
 FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
CREATE TABLE Cart (
 cart_id INT IDENTITY(1,1) PRIMARY KEY,
 status VARCHAR(20) NOT NULL DEFAULT 'Active'
 CHECK (status IN ('Active', 'Checked Out')),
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
 status VARCHAR(20) NOT NULL DEFAULT 'Placed'
 CHECK (status IN ('Placed', 'In Progress', 'Delivered', 'Cancelled')),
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
  status VARCHAR(20) NOT NULL DEFAULT 'Placed'
   CHECK (status IN ('Placed','Assigned','Picked Up','Delivered','Cancelled')),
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
 currency VARCHAR(3) NOT NULL DEFAULT 'EGP',
 method VARCHAR(20) NOT NULL CHECK (method IN ('Cash', 'Card', 'Wallet')),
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
 END;
GO

BEGIN TRY
    EXEC dbo.createAllTables;
    IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)<>25
        THROW 51000,N'createAllTables did not create exactly 25 tables.',1;
    IF EXISTS(SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1)
        OR EXISTS(SELECT 1 FROM sys.check_constraints WHERE is_disabled=1 OR is_not_trusted=1)
        THROW 51000,N'A foreign key or CHECK constraint is disabled/untrusted.',1;
END TRY
BEGIN CATCH
    DECLARE @schema_error NVARCHAR(2048)=ERROR_MESSAGE();
    RAISERROR(N'%s',16,1,@schema_error);
    SET NOEXEC ON;
END CATCH;
GO

-- BusinessRatingsSummary.sql | SHA-256 a589233bb5514adc82696fa1d33678bcd552b461df797f3d04730e3138df6dfc
-- Student Name: Amir Tarek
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
    business.[name];
GO

-- RiderPerformanceSummary.sql | SHA-256 b41f323117837ec91579ed901c23a2ce03d1073e36b3fbfeddfaa79747a41070
-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1
-- Amir Tarek — 61-5649

CREATE OR ALTER VIEW dbo.RiderPerformanceSummary
AS
SELECT
    r.rider_id,
    u.first_name + ' ' + u.last_name AS rider_name,
    z.zone_name,
    COUNT(CASE WHEN so.status = 'Delivered' THEN d.delivery_id END) AS completed_deliveries,
    AVG(CASE
        WHEN so.status = 'Delivered' THEN CAST(d.rider_rating AS DECIMAL(10, 2))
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
    z.zone_name;
GO

-- ZoneDeliveryPerformance.sql | SHA-256 d8dc9c38e40b11873605556d6eb262acfcd21a7d4c283bd2fd442e65930bcf09
-- Student Name: Amir Tarek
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
    COUNT(CASE WHEN so.status = 'Delivered' THEN d.delivery_id END) AS delivery_count,
    AVG(CASE
        WHEN so.status = 'Delivered' THEN CAST(d.tracking_time AS DECIMAL(18, 2))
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
    z.zone_name;
GO

-- TopRiders.sql | SHA-256 70576d3965d17f7224971cb370619e1978a61513cefac837ef30159e281bd6e7
-- Student Name: Amir Tarek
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
        u.first_name + ' ' + u.last_name AS rider_name,
        COUNT(d.delivery_id) AS completed_delivery_count
    FROM dbo.Rider AS r
    INNER JOIN dbo.Users AS u
        ON u.user_id = r.rider_id
    INNER JOIN dbo.Delivery AS d
        ON d.rider_id = r.rider_id
    INNER JOIN dbo.SubOrder AS so
        ON so.suborder_id = d.suborder_id
    WHERE so.status = 'Delivered'
        AND CAST(d.delivered_at AS DATE) BETWEEN @from_date AND @to_date
    GROUP BY
        r.rider_id,
        u.first_name,
        u.last_name
    ORDER BY
        completed_delivery_count DESC,
        r.rider_id ASC
);
GO

-- BusinessFeedbackOverview.sql | SHA-256 398751887115e6c66e3714a084aa041500d7fe33bea454e57fc266f1f92df37d
-- Student Name: Amir Tarek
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
);
GO

-- Submit_Feedback.sql | SHA-256 aaa52c43bf42786b0c5bb2edf3574ab4980b64c459d57c2f576c05bcacb8c4b6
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

-- Rate_Rider.sql | SHA-256 00883d2e3688d11418117caa69cbf907db6ab646b7a5dc69d0f759031454aded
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

-- Recommended_Products.sql | SHA-256 8ff9c8f11207c5a828b4c47a68c22635a43bf4bafc6c2501a79d084bf0613937
-- Student Name: Amir Tarek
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
    WHERE b.status = 'Active'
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
);
GO

-- Set_Rider_Availability.sql | SHA-256 416e4fa7c23524cd00eab38d921ea21fc9a769ccfcc7bb74cec41c523c500395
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

-- My_Active_Deliveries.sql | SHA-256 1093373fc94e854c995aa27409a002c3c060d75e204ecc48cecd526530364787
-- Student Name: Amir Tarek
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
        u.first_name + ' ' + u.last_name AS customer_name,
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
        AND so.status IN ('Assigned', 'Picked Up')
);
GO

-- Mark_Picked_Up.sql | SHA-256 8ea31bb815afbb54dfc9271361213ed672632cb25a6dc8c36ba25e2f20a4a43c
-- Student Name: Amir Tarek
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
        SET status = 'Picked Up'
        WHERE suborder_id = @suborder_id
            AND status = 'Assigned';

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
END;
GO

-- Mark_Delivered.sql | SHA-256 df627f4305f4bc3fb8a9577e7fc6ebcf7ae1ea63afaaac5b19b546209843f3b3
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

-- My_Earnings.sql | SHA-256 97b5d6943d8f9e5a53677dcbb6c022e302e1726720b2d340699264000afff26f
-- Student Name: Amir Tarek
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
        AND so.status = 'Delivered'
    WHERE r.rider_id = @rider_id
        -- NULL or reversed date ranges must return no rows.
        AND @from_date <= @to_date
    GROUP BY r.rider_id
    -- Totals outside the required money range return an empty table.
    HAVING TRY_CAST(COALESCE(SUM(so.delivery_fee), 0) AS DECIMAL(10, 2)) IS NOT NULL
);
GO

-- My_Rating_Summary.sql | SHA-256 a190e12caccb9ad15dd1ddacbe298dc51936cc7a8f1c71e32f9dfbb942281a58
-- Student Name: Amir Tarek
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
);
GO

-- My_Delivery_History.sql | SHA-256 c531bb0dc31239b82971e401cf1984402de2df568f741d6453a67ea8353a95f4
-- Student Name: Amir Tarek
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
        AND so.status IN ('Delivered', 'Cancelled')
        AND CAST(d.assigned_at AS DATE) BETWEEN @from_date AND @to_date
);
GO

-- Reconcile_Order_Totals.sql | SHA-256 de74b1ac2d8623f1e1782c0bd7045a518acaaa048624baa889f4a30f291f6667
-- Student Name: Amir Tarek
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
);
GO

-- Platform_Health_Snapshot.sql | SHA-256 90728b95b722bc9347bf7c82261dd62eaf58da0f0eb25ddc596839f0e5abd64a
-- Student Name: Amir Tarek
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
            WHERE b.status = 'Active'
        ) AS active_businesses,
        (
            SELECT COUNT(*)
            FROM dbo.Rider AS r
            INNER JOIN dbo.Users AS u
                ON u.user_id = r.rider_id
            WHERE r.is_available = 1
                AND u.account_status = 'Active'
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
            WHERE so.status = 'Delivered'
                AND CAST(d.delivered_at AS DATE) = CAST(GETDATE() AS DATE)
        ) AS avg_delivery_time_today,
        (
            SELECT COUNT(*)
            FROM dbo.Feedback AS f
            WHERE f.rating <= 2
                AND CAST(f.feedback_date AS DATE) = CAST(GETDATE() AS DATE)
        ) AS low_ratings_today
);
GO

IF DB_NAME()<>N'LocalDeliveryMarketplace_Team_147_S5_TEST'
    OR DB_ID()<>TRY_CONVERT(INT,SESSION_CONTEXT(N'CSEN501_Student5_CreatedDatabaseId'))
    OR SESSION_CONTEXT(N'CSEN501_Student5_CreatedDatabaseId') IS NULL
BEGIN
    RAISERROR(N'Ownership/context check failed; subsequent batches will not execute.',16,1);
    SET NOEXEC ON;
END;
BEGIN TRY
    DECLARE @module SYSNAME;
    DECLARE modules CURSOR LOCAL FAST_FORWARD FOR
        SELECT N'dbo.'+object_name
        FROM (VALUES
            (N'BusinessRatingsSummary','V'),
            (N'RiderPerformanceSummary','V'),
            (N'ZoneDeliveryPerformance','V'),
            (N'TopRiders','IF'),
            (N'BusinessFeedbackOverview','IF'),
            (N'Submit_Feedback','P'),
            (N'Rate_Rider','P'),
            (N'Recommended_Products','IF'),
            (N'Set_Rider_Availability','P'),
            (N'My_Active_Deliveries','IF'),
            (N'Mark_Picked_Up','P'),
            (N'Mark_Delivered','P'),
            (N'My_Earnings','IF'),
            (N'My_Rating_Summary','IF'),
            (N'My_Delivery_History','IF'),
            (N'Reconcile_Order_Totals','IF'),
            (N'Platform_Health_Snapshot','IF')
        ) AS expected(object_name,object_type)
        ORDER BY object_name;
    OPEN modules;
    FETCH NEXT FROM modules INTO @module;
    WHILE @@FETCH_STATUS=0
    BEGIN
        EXEC sys.sp_refreshsqlmodule @name=@module;
        FETCH NEXT FROM modules INTO @module;
    END;
    CLOSE modules;
    DEALLOCATE modules;
    IF (SELECT COUNT(*) FROM sys.objects WHERE schema_id=SCHEMA_ID(N'dbo')
        AND name IN (N'BusinessRatingsSummary',N'RiderPerformanceSummary',N'ZoneDeliveryPerformance',N'TopRiders',N'BusinessFeedbackOverview',N'Submit_Feedback',N'Rate_Rider',N'Recommended_Products',N'Set_Rider_Availability',N'My_Active_Deliveries',N'Mark_Picked_Up',N'Mark_Delivered',N'My_Earnings',N'My_Rating_Summary',N'My_Delivery_History',N'Reconcile_Order_Totals',N'Platform_Health_Snapshot'))<>17
        THROW 51000,N'Not all 17 Student 5 objects were created.',1;
    SELECT DB_NAME() AS isolated_test_database,
        (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0) AS table_count,
        N'Bootstrap completed; no behavior tests have run in this database.' AS execution_note;
    SELECT name AS object_name,type_desc
    FROM sys.objects
    WHERE schema_id=SCHEMA_ID(N'dbo') AND name IN (N'BusinessRatingsSummary',N'RiderPerformanceSummary',N'ZoneDeliveryPerformance',N'TopRiders',N'BusinessFeedbackOverview',N'Submit_Feedback',N'Rate_Rider',N'Recommended_Products',N'Set_Rider_Availability',N'My_Active_Deliveries',N'Mark_Picked_Up',N'Mark_Delivered',N'My_Earnings',N'My_Rating_Summary',N'My_Delivery_History',N'Reconcile_Order_Totals',N'Platform_Health_Snapshot')
    ORDER BY name;
END TRY
BEGIN CATCH
    DECLARE @module_error NVARCHAR(2048)=ERROR_MESSAGE();
    RAISERROR(N'%s',16,1,@module_error);
END CATCH;
EXEC sys.sp_set_session_context @key=N'CSEN501_Student5_CreatedDatabaseId',@value=NULL;
GO
SET NOEXEC OFF;
GO
