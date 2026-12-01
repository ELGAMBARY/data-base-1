CREATE DATABASE LocalDeliveryMarketplace_Team_147;
GO

USE LocalDeliveryMarketplace_Team_147;
GO

-- Team 147 | CSEN501 Database 1 | Milestone 2
-- Student ownership index
-- Student 1 - Nourhan Reda Ahmed (61-16324)
-- 4.2(d), 4.3(a), 4.3(b), 4.3(c), 4.3(d), 4.3(e), 4.3(f), 4.3(g), 4.3(h), 4.4(a), 4.4(b), 4.4(c), 4.4(h), 4.4(i), 4.4(j), 4.4(k)
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
-- 4.2(a), 4.2(e), 4.2(g), 4.5(a), 4.5(b), 4.5(c), 4.5(d), 4.5(e), 4.5(f), 4.6(o), 4.6(p), 4.8(a), 4.8(c)
-- Student 3 - Fatema Khaled (61-16476)
-- 4.6(a), 4.6(b), 4.6(c), 4.6(d), 4.6(e), 4.6(f), 4.6(g), 4.6(h), 4.6(i), 4.6(j), 4.6(k), 4.6(n)
-- Student 4 - Adam El Ezaby (64-1157)
-- 4.1(a), 4.1(b), 4.1(c), 4.1(d), 4.2(b), 4.4(d), 4.4(e), 4.4(f), 4.4(g), 4.4(l), 4.4(n)
-- Student 5 - Amir Tarek (61-5649)
-- 4.2(c), 4.2(f), 4.2(h), 4.4(m), 4.5(g), 4.6(l), 4.6(m), 4.6(q), 4.7(a), 4.7(b), 4.7(c), 4.7(d), 4.7(e), 4.7(f), 4.7(g), 4.8(b), 4.8(d)
-- Database creation (4.1(a)) and the 25 table definitions belong to Student 4 - Adam El Ezaby (64-1157).

-- ==================================================================
-- Section 4.1 - Database setup
-- ==================================================================

-- Requirement 4.1(b) - createAllTables
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE createAllTables
AS
BEGIN
-- Table 3.1 - Student 4 - Adam El Ezaby (64-1157)
CREATE TABLE Zone (
zone_id INT IDENTITY(1,1) PRIMARY KEY,
zone_name VARCHAR(50) NOT NULL UNIQUE,
delivery_fee DECIMAL(10,2) NOT NULL CHECK (delivery_fee >= 0)
);
-- Table 3.2 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.3 - Student 4 - Adam El Ezaby (64-1157)
CREATE TABLE User_Phone (
  user_id INT,
  phone char(11),
  PRIMARY KEY (user_id, phone),
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
-- Table 3.4 - Student 4 - Adam El Ezaby (64-1157)
CREATE TABLE Admin (
  admin_id INT PRIMARY KEY,
  role VARCHAR(20) NOT NULL DEFAULT 'Super Admin'
  CHECK (role IN ('Super Admin','Zone Admin')),
  zone_id INT,
  FOREIGN KEY (admin_id) REFERENCES Users(user_id),
  FOREIGN KEY (zone_id) REFERENCES Zone(zone_id)
  );
-- Table 3.5 - Student 4 - Adam El Ezaby (64-1157)
CREATE TABLE Partner (
   partner_id INT PRIMARY KEY,
   FOREIGN KEY (partner_id) REFERENCES Users(user_id)
    );
-- Table 3.6 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.7 - Student 4 - Adam El Ezaby (64-1157)
CREATE TABLE Customer (
 customer_id INT PRIMARY KEY,
 wallet_balance DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (wallet_balance >= 0),
 FOREIGN KEY (customer_id) REFERENCES Users(user_id)
);
-- Table 3.8 - Student 4 - Adam El Ezaby (64-1157)
CREATE TABLE Address (
 address_id INT IDENTITY(1,1) PRIMARY KEY,
 description VARCHAR(150) NOT NULL,
 is_active BIT NOT NULL DEFAULT 1,
 customer_id INT NOT NULL,
 zone_id INT NOT NULL,
 FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
 FOREIGN KEY (zone_id) REFERENCES Zone(zone_id)
 );
 -- Table 3.9 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Card (
   card_id INT IDENTITY(1,1) PRIMARY KEY,
   card_no char(16) NOT NULL,
   card_holder_name VARCHAR(100) NOT NULL,
   expiration_date DATE NOT NULL,
   customer_id INT NOT NULL,
   FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
   UNIQUE (customer_id, card_no)
);
-- Table 3.10 - Student 4 - Adam El Ezaby (64-1157)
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
 -- Table 3.11 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Business_Phone(
  business_id INT,
  phone CHAR(11),
  PRIMARY KEY (business_id, phone),
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
 );
 -- Table 3.12 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Restaurant (
  business_id INT PRIMARY KEY,
  cuisine_type VARCHAR(50) NOT NULL,
  food_category VARCHAR(50) NOT NULL,
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
 );
 -- Table 3.13 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Pharmacy (
  business_id INT PRIMARY KEY,
  pharmacy_type VARCHAR(50) NOT NULL,
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
 );
 -- Table 3.14 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Blacklist (
  customer_id INT PRIMARY KEY,
  admin_id INT NOT NULL,
  reason VARCHAR(255) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
  FOREIGN KEY (admin_id) REFERENCES Admin(admin_id)
 );
 -- Table 3.15 - Student 4 - Adam El Ezaby (64-1157)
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
 -- Table 3.16 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Favorite_Business (
  customer_id INT,
  business_id INT,
  PRIMARY KEY (customer_id, business_id),
  FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
  FOREIGN KEY (business_id) REFERENCES Business(business_id)
);
 -- Table 3.17 - Student 4 - Adam El Ezaby (64-1157)
 CREATE TABLE Favorite_Product (
  customer_id INT,
  product_id INT,
  PRIMARY KEY (customer_id, product_id),
  FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
  FOREIGN KEY (product_id) REFERENCES Product(product_id)
);
-- Table 3.18 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.19 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.20 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.21 - Student 4 - Adam El Ezaby (64-1157)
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
 -- Table 3.22 - Student 4 - Adam El Ezaby (64-1157)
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
  -- Table 3.23 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.24 - Student 4 - Adam El Ezaby (64-1157)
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
-- Table 3.25 - Student 4 - Adam El Ezaby (64-1157)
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

EXEC dbo.createAllTables;
GO

-- Requirement 4.1(c) - dropAllTables
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE dropAllTables
 AS
 BEGIN
   DROP TABLE IF EXISTS Feedback;
   DROP TABLE IF EXISTS Payment;
   DROP TABLE IF EXISTS Delivery;
   DROP TABLE IF EXISTS SubOrder;
   DROP TABLE IF EXISTS Orders;
   DROP TABLE IF EXISTS CartItem;
   DROP TABLE IF EXISTS Cart;
   DROP TABLE IF EXISTS Voucher;
   DROP TABLE IF EXISTS Favorite_Product;
   DROP TABLE IF EXISTS Favorite_Business;
   DROP TABLE IF EXISTS Product;
   DROP TABLE IF EXISTS Blacklist;
   DROP TABLE IF EXISTS Pharmacy;
   DROP TABLE IF EXISTS Restaurant;
   DROP TABLE IF EXISTS Business_Phone;
   DROP TABLE IF EXISTS Business;
   DROP TABLE IF EXISTS Card;
   DROP TABLE IF EXISTS Address;
   DROP TABLE IF EXISTS Customer;
   DROP TABLE IF EXISTS Rider;
   DROP TABLE IF EXISTS Partner;
   DROP TABLE IF EXISTS Admin;
   DROP TABLE IF EXISTS User_Phone;
   DROP TABLE IF EXISTS Users;
   DROP TABLE IF EXISTS Zone;
END;
GO

-- Requirement 4.1(d) - dropAllProceduresFunctionsViews
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE dropAllProceduresFunctionsViews
AS
BEGIN
DROP PROCEDURE IF EXISTS createAllTables;
DROP PROCEDURE IF EXISTS dropAllTables;
DROP PROCEDURE IF EXISTS clearAllTables;
DROP PROCEDURE IF EXISTS dbo.Helper_Create_User;
DROP PROCEDURE IF EXISTS Customer_Register;
DROP PROCEDURE IF EXISTS Partner_Register;
DROP PROCEDURE IF EXISTS Rider_Register;
DROP PROCEDURE IF EXISTS Change_Password;
DROP PROCEDURE IF EXISTS Create_Admin;
DROP PROCEDURE IF EXISTS Approve_Business;
DROP PROCEDURE IF EXISTS Reject_Business;
DROP PROCEDURE IF EXISTS Suspend_Business;
DROP PROCEDURE IF EXISTS Reinstate_Business;
DROP PROCEDURE IF EXISTS Create_Zone;
DROP PROCEDURE IF EXISTS Update_Zone_Fee;
DROP PROCEDURE IF EXISTS Assign_Admin_Zone;
DROP PROCEDURE IF EXISTS Issue_Voucher;
DROP PROCEDURE IF EXISTS Blacklist_Customer;
DROP PROCEDURE IF EXISTS Lift_Customer_Blacklist;
DROP PROCEDURE IF EXISTS Register_Business;
DROP PROCEDURE IF EXISTS Update_Business_Info;
DROP PROCEDURE IF EXISTS Upsert_Product;
DROP PROCEDURE IF EXISTS Toggle_Product_Status;
DROP PROCEDURE IF EXISTS Set_Product_Promotion;
DROP PROCEDURE IF EXISTS Add_Customer_Address;
DROP PROCEDURE IF EXISTS Update_Delete_Customer_Address;
DROP PROCEDURE IF EXISTS Change_Active_Address;
DROP PROCEDURE IF EXISTS Add_Card;
DROP PROCEDURE IF EXISTS Create_Cart;
DROP PROCEDURE IF EXISTS Add_To_Cart;
DROP PROCEDURE IF EXISTS Remove_From_Cart;
DROP PROCEDURE IF EXISTS Checkout_Cart;
DROP PROCEDURE IF EXISTS Cancel_Order;
DROP PROCEDURE IF EXISTS Reorder;
DROP PROCEDURE IF EXISTS Submit_Feedback;
DROP PROCEDURE IF EXISTS Rate_Rider;
DROP PROCEDURE IF EXISTS Toggle_Favorite;
DROP PROCEDURE IF EXISTS Set_Rider_Availability;
DROP PROCEDURE IF EXISTS Mark_Picked_Up;
DROP PROCEDURE IF EXISTS Mark_Delivered;
DROP FUNCTION IF EXISTS CustomerLoginValidation;
DROP FUNCTION IF EXISTS PartnerLoginValidation;
DROP FUNCTION IF EXISTS RiderLoginValidation;
DROP FUNCTION IF EXISTS AdminLoginValidation;
DROP FUNCTION IF EXISTS ZoneOrderReport;
DROP FUNCTION IF EXISTS TopRiders;
DROP FUNCTION IF EXISTS Daily_Revenue_Report;
DROP FUNCTION IF EXISTS BusinessSalesReport;
DROP FUNCTION IF EXISTS BusinessFeedbackOverview;
DROP FUNCTION IF EXISTS Calculate_Voucher_Discount;
DROP FUNCTION IF EXISTS My_Order_History;
DROP FUNCTION IF EXISTS My_Favorites;
DROP FUNCTION IF EXISTS Recommended_Products;
DROP FUNCTION IF EXISTS My_Active_Deliveries;
DROP FUNCTION IF EXISTS My_Earnings;
DROP FUNCTION IF EXISTS My_Rating_Summary;
DROP FUNCTION IF EXISTS My_Delivery_History;
DROP FUNCTION IF EXISTS Search_Platform;
DROP FUNCTION IF EXISTS Reconcile_Order_Totals;
DROP FUNCTION IF EXISTS Nearby_Businesses_By_Category;
DROP FUNCTION IF EXISTS Platform_Health_Snapshot;
DROP VIEW IF EXISTS allBusinessProfiles;
DROP VIEW IF EXISTS BusinessesPerZone;
DROP VIEW IF EXISTS BusinessRatingsSummary;
DROP VIEW IF EXISTS ActiveVouchers;
DROP VIEW IF EXISTS PendingBusinessApprovals;
DROP VIEW IF EXISTS RiderPerformanceSummary;
DROP VIEW IF EXISTS TopSellingProducts;
DROP VIEW IF EXISTS ZoneDeliveryPerformance;
END;
GO

-- Optional table reset supplied by Student 4 - clearAllTables
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE clearAllTables
AS
BEGIN
 EXEC dropAllTables;
 EXEC createAllTables;
END;
GO

-- ==================================================================
-- Section 4.2 - Basic data retrieval
-- ==================================================================

-- Requirement 4.2(a) - allBusinessProfiles
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.2(b) - BusinessesPerZone
-- Student 4 - Adam El Ezaby (64-1157)
CREATE VIEW BusinessesPerZone
AS
SELECT z.zone_id, z.zone_name, COUNT(b.business_id) AS business_count
FROM Zone z
LEFT JOIN Business b ON b.zone_id = z.zone_id AND b.status = 'Active'
GROUP BY z.zone_id, z.zone_name;
GO

-- Requirement 4.2(c) - BusinessRatingsSummary
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.2(d) - ActiveVouchers
-- Student 1 - Nourhan Reda Ahmed (61-16324)
CREATE VIEW ActiveVouchers
AS
SELECT voucher_id, promo_code, customer_id, is_percentage, amount, expiry_date
FROM Voucher
WHERE status = 'Unused'
  AND expiry_date >= CAST(GETDATE() AS date);
GO

-- Requirement 4.2(e) - PendingBusinessApprovals
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
CREATE VIEW dbo.PendingBusinessApprovals
AS
    SELECT business_id, business_name, business_type, zone_name, partner_name
    FROM dbo.allBusinessProfiles
    WHERE status = 'Pending';
GO

-- Requirement 4.2(f) - RiderPerformanceSummary
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.2(g) - TopSellingProducts
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.2(h) - ZoneDeliveryPerformance
-- Student 5 - Amir Tarek (61-5649)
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

-- ==================================================================
-- Section 4.3 - Registration, login and passwords
-- ==================================================================

-- Registration helper - Helper_Create_User
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(a) - Customer_Register
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(b) - Partner_Register
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(c) - Rider_Register
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(d) - CustomerLoginValidation
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(e) - PartnerLoginValidation
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(f) - RiderLoginValidation
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(g) - AdminLoginValidation
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.3(h) - Change_Password
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- ==================================================================
-- Section 4.4 - Admin operations
-- ==================================================================

-- Requirement 4.4(a) - Create_Admin
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(b) - Approve_Business
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(c) - Reject_Business
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(d) - Suspend_Business
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE Suspend_Business
@business_id INT,
@admin_id INT,
@reason VARCHAR(255)
AS
BEGIN
 DECLARE @role VARCHAR(20), @admin_zone INT, @business_zone INT, @status VARCHAR(20);
 DECLARE @sid INT, @oid INT, @price DECIMAL(10,2), @fee DECIMAL(10,2);
 DECLARE @refund DECIMAL(10,2), @amount DECIMAL(10,2), @refunded DECIMAL(10,2);
 DECLARE @method VARCHAR(20), @customer_id INT, @voucher_id INT;
 SELECT @role = role, @admin_zone = zone_id FROM Admin WHERE admin_id = @admin_id;
 SELECT @status = status, @business_zone = zone_id FROM Business WHERE business_id = @business_id;
 IF @role IS NULL
   RETURN -3;
IF @reason IS NULL OR @reason = ''
  RETURN -1;
IF @status <> 'Active'
  RETURN -4;
IF @role = 'Zone Admin' AND (@admin_zone IS NULL OR @admin_zone <> @business_zone)
  RETURN -3;
BEGIN TRY
BEGIN TRANSACTION;
UPDATE Business
SET status = 'Suspended', suspension_reason = @reason
WHERE business_id = @business_id;
UPDATE Product
SET is_available = 0
WHERE business_id = @business_id;
WHILE EXISTS (SELECT * FROM SubOrder WHERE business_id = @business_id
    AND status IN ('Placed', 'Assigned'))
BEGIN
 SELECT TOP 1 @sid = suborder_id, @oid = order_id, @price = total_price, @fee = delivery_fee
 FROM SubOrder
 WHERE business_id = @business_id AND status IN ('Placed', 'Assigned');
 UPDATE SubOrder SET status = 'Cancelled' WHERE suborder_id = @sid;
SELECT @amount = amount, @refunded = refunded_amount, @method = method
FROM Payment WHERE order_id = @oid;
SET @refund = @price + @fee;
IF @refunded + @refund > @amount
SET @refund = @amount - @refunded;
UPDATE Payment
SET refunded_amount = refunded_amount + @refund
WHERE order_id = @oid;
IF @method <> 'Cash'
BEGIN
SELECT @customer_id = c.customer_id
FROM Orders o JOIN Cart c ON o.cart_id = c.cart_id
WHERE o.order_id = @oid;
UPDATE Customer
SET wallet_balance = wallet_balance + @refund
WHERE customer_id = @customer_id;
END
IF NOT EXISTS (SELECT * FROM SubOrder WHERE order_id = @oid AND status <> 'Cancelled')
  UPDATE Orders SET status = 'Cancelled' WHERE order_id = @oid;
ELSE IF NOT EXISTS (SELECT * FROM SubOrder WHERE order_id = @oid
 AND status NOT IN ('Cancelled', 'Delivered'))
  UPDATE Orders SET status = 'Delivered' WHERE order_id = @oid;
ELSE IF EXISTS (SELECT * FROM SubOrder WHERE order_id = @oid
 AND status IN ('Picked Up', 'Delivered'))
  UPDATE Orders SET status = 'In Progress' WHERE order_id = @oid;
ELSE
  UPDATE Orders SET status = 'Placed' WHERE order_id = @oid;
SET @voucher_id = NULL;
SELECT @voucher_id = voucher_id FROM Orders
WHERE order_id = @oid AND status = 'Cancelled';
IF @voucher_id IS NOT NULL
 BEGIN
UPDATE Voucher SET status = 'Unused' WHERE voucher_id = @voucher_id;
UPDATE Orders SET voucher_id = NULL WHERE order_id = @oid;
  END
END
COMMIT TRANSACTION;
RETURN 0;
END TRY
BEGIN CATCH
 ROLLBACK TRANSACTION;
 RETURN -1;
END CATCH
END;
GO

-- Requirement 4.4(e) - Reinstate_Business
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE Reinstate_Business
 @business_id INT,
 @super_admin_id INT
 AS
 BEGIN
 IF NOT EXISTS (SELECT * FROM Admin WHERE admin_id = @super_admin_id AND role = 'Super Admin')
  RETURN -3;
IF NOT EXISTS (SELECT * FROM Business WHERE business_id = @business_id AND status = 'Suspended')
  RETURN -4;
UPDATE Business
SET status = 'Active', suspension_reason = NULL
WHERE business_id = @business_id;
RETURN 0;
END;
GO

-- Requirement 4.4(f) - Create_Zone
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE Create_Zone
 @zone_name VARCHAR(50),
 @delivery_fee DECIMAL(10,2),
 @super_admin_id INT
AS
BEGIN
IF NOT EXISTS (SELECT * FROM Admin WHERE admin_id = @super_admin_id AND role = 'Super Admin')
   RETURN -3;
IF @zone_name IS NULL OR @zone_name = '' OR @delivery_fee IS NULL OR @delivery_fee < 0
  RETURN -1;
IF EXISTS (SELECT * FROM Zone WHERE zone_name = @zone_name)
  RETURN -2;
INSERT INTO Zone (zone_name, delivery_fee)
VALUES (@zone_name, @delivery_fee);
RETURN 0;
END;
GO

-- Requirement 4.4(g) - Update_Zone_Fee
-- Student 4 - Adam El Ezaby (64-1157)
CREATE PROCEDURE Update_Zone_Fee
 @zone_id INT,
 @new_fee DECIMAL(10,2),
 @super_admin_id INT
AS
BEGIN
 IF NOT EXISTS (SELECT * FROM Admin WHERE admin_id = @super_admin_id AND role = 'Super Admin')
     RETURN -3;
IF @new_fee IS NULL OR @new_fee < 0
   RETURN -1;
UPDATE Zone
SET delivery_fee = @new_fee
WHERE zone_id = @zone_id;
RETURN 0;
END;
GO

-- Requirement 4.4(h) - Assign_Admin_Zone
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(i) - Issue_Voucher
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(j) - Blacklist_Customer
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(k) - Lift_Customer_Blacklist
-- Student 1 - Nourhan Reda Ahmed (61-16324)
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

-- Requirement 4.4(l) - ZoneOrderReport
-- Student 4 - Adam El Ezaby (64-1157)
CREATE FUNCTION ZoneOrderReport (@zone_id INT, @from_date DATE, @to_date DATE)
RETURNS TABLE
AS
RETURN
(
  SELECT z.zone_id, z.zone_name,
  COUNT(o.order_id) AS number_of_orders,
  AVG(o.total_amount) AS avg_order_total,
  ISNULL((SELECT SUM(s.total_price) * 0.10
  FROM SubOrder s
  JOIN Orders o2 ON s.order_id = o2.order_id
  WHERE o2.zone_id = z.zone_id
  AND o2.status <> 'Cancelled'
  AND s.status <> 'Cancelled'
  AND CAST(o2.order_date AS DATE) BETWEEN @from_date AND @to_date), 0) AS platform_commission
  FROM Zone z
  LEFT JOIN Orders o ON o.zone_id = z.zone_id
  AND o.status <> 'Cancelled'
  AND CAST(o.order_date AS DATE) BETWEEN @from_date AND @to_date
  WHERE z.zone_id = @zone_id AND @from_date <= @to_date
  GROUP BY z.zone_id, z.zone_name
);
GO

-- Requirement 4.4(m) - TopRiders
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.4(n) - Daily_Revenue_Report
-- Student 4 - Adam El Ezaby (64-1157)
CREATE FUNCTION Daily_Revenue_Report (@report_date DATE)
RETURNS TABLE
AS
RETURN
(
   SELECT z.zone_name,
    CASE WHEN r.business_id IS NOT NULL THEN 'Restaurant' ELSE 'Pharmacy' END AS business_type,
    COUNT(s.suborder_id) AS number_of_suborders,
    SUM(s.total_price) AS gross_sales,
    SUM(s.delivery_fee) AS delivery_fees,
    SUM(s.total_price) * 0.10 AS platform_commission
   FROM SubOrder s
JOIN Orders o ON s.order_id = o.order_id
JOIN Zone z ON o.zone_id = z.zone_id
LEFT JOIN Restaurant r ON s.business_id = r.business_id
WHERE s.status <> 'Cancelled'
AND CAST(o.order_date AS DATE) = @report_date
GROUP BY z.zone_name,
CASE WHEN r.business_id IS NOT NULL THEN 'Restaurant' ELSE 'Pharmacy' END
);
GO

-- ==================================================================
-- Section 4.5 - Partner operations
-- ==================================================================

-- Requirement 4.5(a) - Register_Business
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.5(b) - Update_Business_Info
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.5(c) - Upsert_Product
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.5(d) - Toggle_Product_Status
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.5(e) - Set_Product_Promotion
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.5(f) - BusinessSalesReport
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.5(g) - BusinessFeedbackOverview
-- Student 5 - Amir Tarek (61-5649)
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

-- ==================================================================
-- Section 4.6 - Customer operations
-- ==================================================================

-- Requirement 4.6(a) - Add_Customer_Address
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(b) - Update_Delete_Customer_Address
-- Student 3 - Fatema Khaled (61-16476)
CREATE OR ALTER PROCEDURE Update_Delete_Customer_Address
    @customer_id INT,
    @address_id  INT,
    @description VARCHAR(150),
    @zone_id     INT,
    @action      VARCHAR(20)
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

-- Requirement 4.6(c) - Change_Active_Address
-- Student 3 - Fatema Khaled (61-16476)
CREATE OR ALTER PROCEDURE Change_Active_Address
    @customer_id INT,
    @new_address_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @owner INT = (SELECT customer_id FROM Address WHERE address_id = @new_address_id);
    IF @owner IS NULL
        RETURN -1;
    IF @owner <> @customer_id
        RETURN -3;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Address SET is_active = 0
        WHERE customer_id = @customer_id AND address_id <> @new_address_id AND is_active = 1;
        UPDATE Address SET is_active = 1 WHERE address_id = @new_address_id;

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RETURN -1;
    END CATCH
END;
GO

-- Requirement 4.6(d) - Add_Card
-- Student 3 - Fatema Khaled (61-16476)
CREATE OR ALTER PROCEDURE Add_Card
    @customer_id      INT,
    @card_no          CHAR(16),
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

-- Requirement 4.6(e) - Create_Cart
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(f) - Add_To_Cart
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(g) - Remove_From_Cart
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(h) - Calculate_Voucher_Discount
-- Student 3 - Fatema Khaled (61-16476)
CREATE OR ALTER FUNCTION Calculate_Voucher_Discount
(
    @voucher_id INT,
    @order_subtotal DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    IF @order_subtotal IS NULL OR @order_subtotal < 0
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
                         THEN ROUND(@order_subtotal * @amount / 100.0, 2)
                         ELSE @amount END;

    IF @discount > @order_subtotal
        SET @discount = @order_subtotal;

    RETURN @discount;
END;
GO

-- Requirement 4.6(i) - Checkout_Cart
-- Student 3 - Fatema Khaled (61-16476)
CREATE OR ALTER PROCEDURE Checkout_Cart
    @cart_id        INT,
    @voucher_id     INT,
    @payment_method VARCHAR(20),
    @card_id        INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    DECLARE @owns_transaction BIT = 0, @has_savepoint BIT = 0, @result INT = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @owns_transaction = 1;
        END
        ELSE
        BEGIN
            SAVE TRANSACTION CheckoutCartSave;
            SET @has_savepoint = 1;
        END;

        DECLARE @customer_id INT, @cart_status VARCHAR(20), @address_active BIT,
                @zone_id INT, @fee DECIMAL(10,2), @now DATETIME = GETDATE();
        SELECT @customer_id = c.customer_id, @cart_status = c.status,
               @address_active = a.is_active, @zone_id = a.zone_id, @fee = z.delivery_fee
        FROM Cart c WITH (UPDLOCK)
        JOIN Address a ON a.address_id = c.address_id
        JOIN Zone z ON z.zone_id = a.zone_id
        WHERE c.cart_id = @cart_id;

        DECLARE @time TIME = CAST(@now AS TIME);
        IF @customer_id IS NULL
            SET @result = -1;
        ELSE IF EXISTS (SELECT 1 FROM Users WHERE user_id = @customer_id AND account_status = 'Blacklisted')
             OR EXISTS (SELECT 1 FROM Blacklist WHERE customer_id = @customer_id)
            SET @result = -3;
        ELSE IF @cart_status <> 'Active' OR @address_active = 0
            SET @result = -4;
        ELSE IF NOT EXISTS (SELECT 1 FROM CartItem WHERE cart_id = @cart_id)
            SET @result = -9;
        ELSE IF EXISTS (
            SELECT 1 FROM CartItem ci
            JOIN Product p ON p.product_id = ci.product_id
            JOIN Business b ON b.business_id = p.business_id
            WHERE ci.cart_id = @cart_id AND b.zone_id <> @zone_id
        )
            SET @result = -5;
        ELSE IF EXISTS (
            SELECT 1 FROM CartItem ci
            JOIN Product p ON p.product_id = ci.product_id
            JOIN Business b ON b.business_id = p.business_id
            WHERE ci.cart_id = @cart_id
              AND (p.is_available = 0 OR b.status <> 'Active'
                OR (b.opening_hour < b.closing_hour AND (@time < b.opening_hour OR @time >= b.closing_hour))
                OR (b.opening_hour > b.closing_hour AND @time >= b.closing_hour AND @time < b.opening_hour))
        )
            SET @result = -4;
        ELSE IF @payment_method IS NULL OR @payment_method NOT IN ('Cash', 'Card', 'Wallet')
            SET @result = -1;
        ELSE IF @payment_method = 'Card' AND NOT EXISTS (
            SELECT 1 FROM Card WHERE card_id = @card_id AND customer_id = @customer_id
              AND expiration_date >= CAST(@now AS DATE)
        )
            SET @result = -7;

        DECLARE @subtotal DECIMAL(10,2), @business_count INT, @discount DECIMAL(10,2) = 0,
                @total DECIMAL(10,2);
        IF @result = 0
        BEGIN
            IF @payment_method <> 'Card' SET @card_id = NULL;
            SELECT @subtotal = SUM(ci.quantity * (p.price - p.discount_amount)),
                   @business_count = COUNT(DISTINCT p.business_id)
            FROM CartItem ci JOIN Product p ON p.product_id = ci.product_id
            WHERE ci.cart_id = @cart_id;
            IF @voucher_id IS NOT NULL
            BEGIN
                DECLARE @voucher_owner INT, @voucher_status VARCHAR(20), @expiry DATE;
                SELECT @voucher_owner = customer_id, @voucher_status = status, @expiry = expiry_date
                FROM Voucher WITH (UPDLOCK) WHERE voucher_id = @voucher_id;
                IF @voucher_owner IS NULL SET @result = -1;
                ELSE IF @voucher_owner <> @customer_id SET @result = -3;
                ELSE IF @voucher_status <> 'Unused' SET @result = -4;
                ELSE IF @expiry < CAST(@now AS DATE) SET @result = -1;
                ELSE SET @discount = dbo.Calculate_Voucher_Discount(@voucher_id, @subtotal);
            END;
            SET @total = @subtotal - @discount + @fee * @business_count;
        END;
        IF @result = 0 AND @payment_method = 'Wallet' AND
           (SELECT wallet_balance FROM Customer WITH (UPDLOCK) WHERE customer_id = @customer_id) < @total
            SET @result = -7;

        -- Keep an eligible rider available until every suborder has a delivery.
        IF @result = 0 AND NOT EXISTS (
            SELECT 1 FROM Rider r WITH (UPDLOCK)
            JOIN Users u ON u.user_id = r.rider_id
            WHERE r.zone_id = @zone_id AND r.is_available = 1 AND u.account_status = 'Active'
        )
            SET @result = -8;
        IF @result <> 0
        BEGIN
            IF @owns_transaction = 1 ROLLBACK TRANSACTION;
            ELSE ROLLBACK TRANSACTION CheckoutCartSave;
            RETURN @result;
        END;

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
            JOIN Users u ON u.user_id = r.rider_id
            WHERE r.zone_id = @zone_id AND r.is_available = 1 AND u.account_status = 'Active'
            ORDER BY (SELECT COUNT(*) FROM Delivery d
                      JOIN SubOrder s ON s.suborder_id = d.suborder_id
                      WHERE d.rider_id = r.rider_id
                        AND s.status IN ('Assigned', 'Picked Up')),
                     r.rider_id;

            INSERT INTO Delivery (assigned_at, suborder_id, rider_id)
            VALUES (GETDATE(), @suborder_id, @rider_id);
            UPDATE SubOrder SET status = 'Assigned' WHERE suborder_id = @suborder_id;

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

        IF @owns_transaction = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @owns_transaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @has_savepoint = 1 AND XACT_STATE() = 1 ROLLBACK TRANSACTION CheckoutCartSave;
        RETURN -1;
    END CATCH
END;
GO

-- Requirement 4.6(j) - Cancel_Order
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(k) - Reorder
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(l) - Submit_Feedback
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.6(m) - Rate_Rider
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.6(n) - My_Order_History
-- Student 3 - Fatema Khaled (61-16476)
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

-- Requirement 4.6(o) - Toggle_Favorite
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.6(p) - My_Favorites
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.6(q) - Recommended_Products
-- Student 5 - Amir Tarek (61-5649)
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

-- ==================================================================
-- Section 4.7 - Rider operations
-- ==================================================================

-- Requirement 4.7(a) - Set_Rider_Availability
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.7(b) - My_Active_Deliveries
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.7(c) - Mark_Picked_Up
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.7(d) - Mark_Delivered
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.7(e) - My_Earnings
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.7(f) - My_Rating_Summary
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.7(g) - My_Delivery_History
-- Student 5 - Amir Tarek (61-5649)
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

-- ==================================================================
-- Section 4.8 - System-level requirements
-- ==================================================================

-- Requirement 4.8(a) - Search_Platform
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.8(b) - Reconcile_Order_Totals
-- Student 5 - Amir Tarek (61-5649)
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

-- Requirement 4.8(c) - Nearby_Businesses_By_Category
-- Student 2 - Mahmoud Alaaeldeen (64-10605)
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

-- Requirement 4.8(d) - Platform_Health_Snapshot
-- Student 5 - Amir Tarek (61-5649)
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
