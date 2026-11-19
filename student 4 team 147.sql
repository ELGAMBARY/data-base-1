-- Adam elezaby  64-1157
CREATE DATABASE LocalDeliveryMarketplace_Team_147;
GO
USE LocalDeliveryMarketplace_Team_147;
GO
-- Adam elezaby  64-1157
GO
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
 -- Adam elezaby  64-1157
 GO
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
-- Adam elezaby  64-1157
GO 
CREATE PROCEDURE dropAllProceduresFunctionsViews 
AS
BEGIN
DROP PROCEDURE IF EXISTS createAllTables;
DROP PROCEDURE IF EXISTS dropAllTables;
DROP PROCEDURE IF EXISTS clearAllTables;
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
-- Adam elezaby  64-1157
GO
CREATE PROCEDURE clearAllTables
AS
BEGIN
 EXEC dropAllTables;
 EXEC createAllTables;
END;
GO
-- Adam elezaby  64-1157
GO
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
-- Adam elezaby  64-1157
GO 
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
-- Adam elezaby  64-1157
GO
CREATE VIEW BusinessesPerZone
AS
SELECT z.zone_id, z.zone_name, COUNT(b.business_id) AS business_count
FROM Zone z
LEFT JOIN Business b ON b.zone_id = z.zone_id AND b.status = 'Active'
GROUP BY z.zone_id, z.zone_name;
GO
-- Adam elezaby  64-1157
GO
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
-- Adam elezaby  64-1157
GO 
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
-- Adam elezaby  64-1157
GO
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
-- Adam elezaby  64-1157
GO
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


