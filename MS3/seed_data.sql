/* =====================================================================
   seed_data.sql  —  TEST DATA for the Milestone 3 website
   Run AFTER MS3_Database_Solution.sql, on a fresh database.
   This is NOT the official seed file from CMS: use the official one
   when you get it. Accounts below all use password Pass@001.
     Super Admin : mona.hassan        Zone Admins : karim.adel (Maadi), sara.nabil (Zamalek)
     Customers   : mona.ali, yara.ibrahim, ali.hassan, hana.mahmoud, mostafa.gamal
                   rana.fouad (blacklisted, cannot log in)
     Partners    : omar.fathy, laila.samir, youssef.ali, nour.tarek, hany.mostafa, fady.wagdy, dina.emad
     Riders      : ahmed.said, mahmoud.reda, ziad.kamal, khaled.fawzy
   ===================================================================== */
USE LocalDeliveryMarketplace_Team_00;
GO
SET NOCOUNT ON;

SET IDENTITY_INSERT Zone ON;
INSERT INTO Zone (zone_id, zone_name, delivery_fee) VALUES (1, 'Maadi', 20.00);
INSERT INTO Zone (zone_id, zone_name, delivery_fee) VALUES (2, 'Zamalek', 25.00);
INSERT INTO Zone (zone_id, zone_name, delivery_fee) VALUES (3, 'Nasr City', 15.00);
INSERT INTO Zone (zone_id, zone_name, delivery_fee) VALUES (4, 'New Cairo', 30.00);
SET IDENTITY_INSERT Zone OFF;

-- Users (password Pass@001 for everyone)
SET IDENTITY_INSERT Users ON;
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (1, 'Mona', NULL, 'Hassan', 'mona.hassan', 'Pass@001', 'mona.hassan@example.com', '1991-02-11', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (2, 'Karim', NULL, 'Adel', 'karim.adel', 'Pass@001', 'karim.adel@example.com', '1992-03-12', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (3, 'Sara', NULL, 'Nabil', 'sara.nabil', 'Pass@001', 'sara.nabil@example.com', '1993-04-13', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (4, 'Omar', NULL, 'Fathy', 'omar.fathy', 'Pass@001', 'omar.fathy@example.com', '1994-05-14', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (5, 'Laila', NULL, 'Samir', 'laila.samir', 'Pass@001', 'laila.samir@example.com', '1995-06-15', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (6, 'Youssef', NULL, 'Ali', 'youssef.ali', 'Pass@001', 'youssef.ali@example.com', '1996-07-16', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (7, 'Nour', NULL, 'Tarek', 'nour.tarek', 'Pass@001', 'nour.tarek@example.com', '1997-08-17', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (8, 'Hany', NULL, 'Mostafa', 'hany.mostafa', 'Pass@001', 'hany.mostafa@example.com', '1998-09-18', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (9, 'Ahmed', NULL, 'Said', 'ahmed.said', 'Pass@001', 'ahmed.said@example.com', '1999-01-10', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (10, 'Mahmoud', NULL, 'Reda', 'mahmoud.reda', 'Pass@001', 'mahmoud.reda@example.com', '2000-02-11', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (11, 'Ziad', NULL, 'Kamal', 'ziad.kamal', 'Pass@001', 'ziad.kamal@example.com', '2001-03-12', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (12, 'Khaled', NULL, 'Fawzy', 'khaled.fawzy', 'Pass@001', 'khaled.fawzy@example.com', '1990-04-13', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (13, 'Mona', NULL, 'Ali', 'mona.ali', 'Pass@001', 'mona.ali@example.com', '1991-05-14', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (14, 'Yara', NULL, 'Ibrahim', 'yara.ibrahim', 'Pass@001', 'yara.ibrahim@example.com', '1992-06-15', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (15, 'Ali', NULL, 'Hassan', 'ali.hassan', 'Pass@001', 'ali.hassan@example.com', '1993-07-16', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (16, 'Hana', NULL, 'Mahmoud', 'hana.mahmoud', 'Pass@001', 'hana.mahmoud@example.com', '1994-08-17', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (17, 'Mostafa', NULL, 'Gamal', 'mostafa.gamal', 'Pass@001', 'mostafa.gamal@example.com', '1995-09-18', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (18, 'Rana', NULL, 'Fouad', 'rana.fouad', 'Pass@001', 'rana.fouad@example.com', '1996-01-10', 'Blacklisted');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (19, 'Fady', NULL, 'Wagdy', 'fady.wagdy', 'Pass@001', 'fady.wagdy@example.com', '1997-02-11', 'Active');
INSERT INTO Users (user_id, first_name, middle_name, last_name, username, password, email, dob, account_status) VALUES (20, 'Dina', NULL, 'Emad', 'dina.emad', 'Pass@001', 'dina.emad@example.com', '1998-03-12', 'Active');
SET IDENTITY_INSERT Users OFF;
INSERT INTO User_Phone (user_id, phone) VALUES (1, '01000000001');
INSERT INTO User_Phone (user_id, phone) VALUES (4, '01000000004');
INSERT INTO User_Phone (user_id, phone) VALUES (9, '01000000009');
INSERT INTO User_Phone (user_id, phone) VALUES (13, '01000000013');
INSERT INTO User_Phone (user_id, phone) VALUES (14, '01000000014');
INSERT INTO User_Phone (user_id, phone) VALUES (15, '01000000015');

-- Admins
INSERT INTO Admin (admin_id, role, zone_id) VALUES (1, 'Super Admin', NULL), (2, 'Zone Admin', 1), (3, 'Zone Admin', 2);
INSERT INTO Partner (partner_id) VALUES (4), (5), (6), (7), (8), (19), (20);
INSERT INTO Rider (rider_id, vehicle_type, plate_no, license_no, is_available, zone_id) VALUES
  (9, 'Motorcycle', 'MDI-1001', 'LIC-9001', 1, 1),
  (10, 'Motorcycle', 'MDI-1002', 'LIC-9002', 1, 1),
  (11, 'Bicycle', 'ZMK-2001', 'LIC-9003', 1, 2),
  (12, 'Car', 'NSR-3001', 'LIC-9004', 0, 3);
INSERT INTO Customer (customer_id, wallet_balance) VALUES (13, 450.00), (14, 120.00), (15, 0.00), (16, 95.00), (17, 60.00), (18, 0.00);
SET IDENTITY_INSERT Address ON;
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (1, '12 Road 9, Maadi', 1, 13, 1);
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (2, '5 Road 233, Degla', 1, 14, 1);
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (3, '18 Brazil St, Zamalek', 1, 15, 2);
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (4, '40 Road 82, Maadi', 0, 15, 1);
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (5, '7 Hassan Sabry St, Zamalek', 1, 16, 2);
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (6, '22 Abbas El Akkad, Nasr City', 1, 17, 3);
INSERT INTO Address (address_id, description, is_active, customer_id, zone_id) VALUES (7, '9 Road 18, Maadi', 1, 18, 1);
SET IDENTITY_INSERT Address OFF;
SET IDENTITY_INSERT Card ON;
INSERT INTO Card (card_id, card_no, card_holder_name, expiration_date, customer_id) VALUES (1, '4111111111111111', 'Mona Ali', '2028-06-30', 13), (2, '5500000000000004', 'Yara Ibrahim', '2027-12-31', 14);
SET IDENTITY_INSERT Card OFF;

-- Businesses (00:00-00:00 = open all day, so checkout can be tested any time)
SET IDENTITY_INSERT Business ON;
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (1, 'Koshary El Tahrir', 'Classic Egyptian koshary', 'https://example.com/koshary-el-tahrir', '00:00', '00:00', 30, 'Active', NULL, 4, 1);
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (2, 'Pizza Roma', 'Wood-fired pizza', 'https://example.com/pizza-roma', '00:00', '00:00', 40, 'Active', NULL, 5, 1);
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (3, 'Seif Pharmacy', '24-hour pharmacy', 'https://example.com/seif-pharmacy', '00:00', '00:00', 25, 'Active', NULL, 6, 1);
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (4, 'Zamalek Grill', 'Grills and sandwiches', 'https://example.com/zamalek-grill', '00:00', '00:00', 45, 'Active', NULL, 7, 2);
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (5, 'Nile Pharmacy', 'Neighbourhood pharmacy', 'https://example.com/nile-pharmacy', '09:00', '23:00', 30, 'Pending', NULL, 8, 2);
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (6, 'Green Bowl', 'Healthy bowls and salads', 'https://example.com/green-bowl', '10:00', '22:00', 35, 'Suspended', 'Repeated food safety complaints', 19, 3);
INSERT INTO Business (business_id, name, description, link_website, opening_hour, closing_hour, expected_delivery_time, status, suspension_reason, partner_id, zone_id) VALUES (7, 'Cairo Burgers', 'Smash burgers', 'https://example.com/cairo-burgers', '00:00', '00:00', 30, 'Active', NULL, 20, 3);
SET IDENTITY_INSERT Business OFF;
INSERT INTO Business_Phone (business_id, phone) VALUES (1, '02250000001');
INSERT INTO Restaurant (business_id, cuisine_type, food_category) VALUES (1, 'Egyptian', 'Koshary');
INSERT INTO Business_Phone (business_id, phone) VALUES (2, '02250000002');
INSERT INTO Restaurant (business_id, cuisine_type, food_category) VALUES (2, 'Italian', 'Pizza');
INSERT INTO Business_Phone (business_id, phone) VALUES (3, '02250000003');
INSERT INTO Pharmacy (business_id, pharmacy_type) VALUES (3, 'Retail');
INSERT INTO Business_Phone (business_id, phone) VALUES (4, '02250000004');
INSERT INTO Restaurant (business_id, cuisine_type, food_category) VALUES (4, 'Egyptian', 'Grill');
INSERT INTO Business_Phone (business_id, phone) VALUES (5, '02250000005');
INSERT INTO Pharmacy (business_id, pharmacy_type) VALUES (5, 'Retail');
INSERT INTO Business_Phone (business_id, phone) VALUES (6, '02250000006');
INSERT INTO Restaurant (business_id, cuisine_type, food_category) VALUES (6, 'Healthy', 'Salads');
INSERT INTO Business_Phone (business_id, phone) VALUES (7, '02250000007');
INSERT INTO Restaurant (business_id, cuisine_type, food_category) VALUES (7, 'American', 'Burgers');

-- Products
SET IDENTITY_INSERT Product ON;
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (1, 'Koshary Large', NULL, 'Koshary', 60.00, 0.00, 1, 1);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (2, 'Koshary Small', NULL, 'Koshary', 40.00, 0.00, 1, 1);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (3, 'Rice Pudding', NULL, 'Desserts', 25.00, 0.00, 1, 1);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (4, 'Margherita Pizza', NULL, 'Pizza', 120.00, 20.00, 1, 2);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (5, 'Pepperoni Pizza', NULL, 'Pizza', 150.00, 0.00, 1, 2);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (6, 'Garlic Bread', NULL, 'Sides', 45.00, 0.00, 1, 2);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (7, 'Panadol Extra', NULL, 'Medicine', 30.00, 0.00, 1, 3);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (8, 'Vitamin C 1000', NULL, 'Vitamins', 85.00, 0.00, 1, 3);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (9, 'Hand Sanitizer', NULL, 'Personal Care', 40.00, 0.00, 1, 3);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (10, 'Mixed Grill', NULL, 'Grill', 220.00, 0.00, 1, 4);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (11, 'Kofta Sandwich', NULL, 'Sandwiches', 70.00, 0.00, 1, 4);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (12, 'Quinoa Salad', NULL, 'Salads', 90.00, 0.00, 0, 6);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (13, 'Classic Burger', NULL, 'Burgers', 110.00, 0.00, 1, 7);
INSERT INTO Product (product_id, name, description, category, price, discount_amount, is_available, business_id) VALUES (14, 'Fries', NULL, 'Sides', 35.00, 0.00, 1, 7);
SET IDENTITY_INSERT Product OFF;

-- Vouchers
SET IDENTITY_INSERT Voucher ON;
INSERT INTO Voucher (voucher_id, promo_code, is_percentage, amount, expiry_date, status, customer_id) VALUES
  (1, 'WELCOME10', 1, 10.00, DATEADD(DAY, 60, CAST(GETDATE() AS DATE)), 'Unused', 14),
  (2, 'SAVE50', 0, 50.00, DATEADD(DAY, 30, CAST(GETDATE() AS DATE)), 'Used', 13),
  (3, 'EID20', 1, 20.00, DATEADD(DAY, 30, CAST(GETDATE() AS DATE)), 'Unused', 15),
  (4, 'OLD15', 1, 15.00, DATEADD(DAY, -5, CAST(GETDATE() AS DATE)), 'Unused', 16);
SET IDENTITY_INSERT Voucher OFF;

-- Carts, orders, parts, deliveries, payments, feedback
SET IDENTITY_INSERT Cart ON;
INSERT INTO Cart (cart_id, status, created_at, customer_id, address_id) VALUES
  (1, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 13, 1),
  (2, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 14, 2),
  (3, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 15, 3),
  (4, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 16, 5),
  (5, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 13, 1),
  (6, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 17, 6),
  (7, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, -3, GETDATE())), 14, 2),
  (8, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, -3, GETDATE())), 13, 1),
  (9, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, -3, GETDATE())), 15, 3),
  (10, 'Checked Out', DATEADD(MINUTE, -20, DATEADD(HOUR, 13, DATEADD(DAY, -4, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 16, 5);
SET IDENTITY_INSERT Cart OFF;
INSERT INTO CartItem (cart_id, product_id, quantity, notes, unit_price) VALUES
  (1, 1, 2, NULL, 60.00),
  (1, 4, 1, NULL, 100.00),
  (2, 7, 2, NULL, 30.00),
  (2, 8, 1, NULL, 85.00),
  (3, 10, 1, NULL, 220.00),
  (3, 11, 2, NULL, 70.00),
  (4, 11, 3, NULL, 70.00),
  (5, 5, 2, NULL, 150.00),
  (5, 6, 1, NULL, 45.00),
  (6, 13, 2, NULL, 110.00),
  (6, 14, 2, NULL, 35.00),
  (7, 2, 3, NULL, 40.00),
  (8, 1, 1, NULL, 60.00),
  (8, 9, 2, NULL, 40.00),
  (9, 10, 1, NULL, 220.00),
  (10, 11, 1, NULL, 70.00);
SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (order_id, order_date, status, discount_amount, total_amount, cart_id, zone_id, voucher_id) VALUES
  (1, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Delivered', 0.00, 260.00, 1, 1, NULL),
  (2, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Delivered', 0.00, 165.00, 2, 1, NULL),
  (3, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Delivered', 0.00, 385.00, 3, 2, NULL),
  (4, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Delivered', 0.00, 235.00, 4, 2, NULL),
  (5, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Delivered', 50.00, 315.00, 5, 1, 2),
  (6, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Delivered', 0.00, 305.00, 6, 3, NULL),
  (7, DATEADD(MINUTE, 0, DATEADD(HOUR, -3, GETDATE())), 'Placed', 0.00, 140.00, 7, 1, NULL),
  (8, DATEADD(MINUTE, 0, DATEADD(HOUR, -3, GETDATE())), 'In Progress', 0.00, 180.00, 8, 1, NULL),
  (9, DATEADD(MINUTE, 0, DATEADD(HOUR, -3, GETDATE())), 'Delivered', 0.00, 230.00, 9, 2, NULL),
  (10, DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -4, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 'Cancelled', 0.00, 95.00, 10, 2, NULL);
SET IDENTITY_INSERT Orders OFF;
SET IDENTITY_INSERT SubOrder ON;
INSERT INTO SubOrder (suborder_id, status, total_price, delivery_fee, order_id, business_id) VALUES
  (1, 'Delivered', 120.00, 20.00, 1, 1),
  (2, 'Delivered', 100.00, 20.00, 1, 2),
  (3, 'Delivered', 145.00, 20.00, 2, 3),
  (4, 'Delivered', 360.00, 25.00, 3, 4),
  (5, 'Delivered', 210.00, 25.00, 4, 4),
  (6, 'Delivered', 345.00, 20.00, 5, 2),
  (7, 'Delivered', 290.00, 15.00, 6, 7),
  (8, 'Assigned', 120.00, 20.00, 7, 1),
  (9, 'Picked Up', 60.00, 20.00, 8, 1),
  (10, 'Assigned', 80.00, 20.00, 8, 3),
  (11, 'Delivered', 220.00, 25.00, 9, 4),
  (12, 'Cancelled', 70.00, 25.00, 10, 4);
SET IDENTITY_INSERT SubOrder OFF;
SET IDENTITY_INSERT Delivery ON;
INSERT INTO Delivery (delivery_id, assigned_at, picked_up_at, delivered_at, tracking_time, rider_rating, suborder_id, rider_id) VALUES
  (1, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 35, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 25, 5, 1, 9),
  (2, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 42, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 32, 4, 2, 10),
  (3, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 28, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 18, 5, 3, 9),
  (4, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 50, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 40, 2, 4, 11),
  (5, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 45, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 35, 3, 5, 11),
  (6, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 38, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 28, 5, 6, 10),
  (7, DATEADD(MINUTE, 2, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 10, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), DATEADD(MINUTE, 32, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 22, 4, 7, 12),
  (8, DATEADD(MINUTE, 2, DATEADD(HOUR, -3, GETDATE())), NULL, NULL, NULL, NULL, 8, 9),
  (9, DATEADD(MINUTE, 2, DATEADD(HOUR, -3, GETDATE())), DATEADD(MINUTE, 10, DATEADD(HOUR, -3, GETDATE())), NULL, NULL, NULL, 9, 10),
  (10, DATEADD(MINUTE, 2, DATEADD(HOUR, -3, GETDATE())), NULL, NULL, NULL, NULL, 10, 9),
  (11, DATEADD(MINUTE, 2, DATEADD(HOUR, -3, GETDATE())), DATEADD(MINUTE, 10, DATEADD(HOUR, -3, GETDATE())), DATEADD(MINUTE, 60, DATEADD(HOUR, -3, GETDATE())), 50, 2, 11, 11);
SET IDENTITY_INSERT Delivery OFF;
SET IDENTITY_INSERT Payment ON;
INSERT INTO Payment (payment_id, amount, currency, method, transaction_date, refunded_amount, order_id, card_id) VALUES
  (1, 260.00, 'EGP', 'Card', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 0.00, 1, 1),
  (2, 165.00, 'EGP', 'Wallet', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 0.00, 2, NULL),
  (3, 385.00, 'EGP', 'Cash', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 0.00, 3, NULL),
  (4, 235.00, 'EGP', 'Cash', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 0.00, 4, NULL),
  (5, 315.00, 'EGP', 'Card', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 0.00, 5, 1),
  (6, 305.00, 'EGP', 'Cash', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 0.00, 6, NULL),
  (7, 140.00, 'EGP', 'Card', DATEADD(MINUTE, 0, DATEADD(HOUR, -3, GETDATE())), 0.00, 7, 2),
  (8, 180.00, 'EGP', 'Wallet', DATEADD(MINUTE, 0, DATEADD(HOUR, -3, GETDATE())), 0.00, 8, NULL),
  (9, 230.00, 'EGP', 'Cash', DATEADD(MINUTE, 0, DATEADD(HOUR, -3, GETDATE())), 0.00, 9, NULL),
  (10, 95.00, 'EGP', 'Cash', DATEADD(MINUTE, 0, DATEADD(HOUR, 13, DATEADD(DAY, -4, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 95.00, 10, NULL);
SET IDENTITY_INSERT Payment OFF;
SET IDENTITY_INSERT Feedback ON;
INSERT INTO Feedback (feedback_id, headline, description, rating, feedback_date, suborder_id) VALUES
  (1, 'Best koshary in Maadi', NULL, 5, DATEADD(MINUTE, 45, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 1),
  (2, 'Good pizza', NULL, 4, DATEADD(MINUTE, 52, DATEADD(HOUR, 13, DATEADD(DAY, -10, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 2),
  (3, 'Fast and easy', NULL, 5, DATEADD(MINUTE, 38, DATEADD(HOUR, 13, DATEADD(DAY, -7, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 3),
  (4, 'Food arrived cold', NULL, 2, DATEADD(MINUTE, 60, DATEADD(HOUR, 13, DATEADD(DAY, -5, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 4),
  (5, 'Wrong order', NULL, 1, DATEADD(MINUTE, 55, DATEADD(HOUR, 13, DATEADD(DAY, -3, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 5),
  (6, 'Great as always', NULL, 5, DATEADD(MINUTE, 48, DATEADD(HOUR, 13, DATEADD(DAY, -2, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 6),
  (7, 'Tasty burgers', NULL, 4, DATEADD(MINUTE, 42, DATEADD(HOUR, 13, DATEADD(DAY, -1, CAST(CAST(GETDATE() AS DATE) AS DATETIME)))), 7),
  (8, 'Late delivery', NULL, 2, DATEADD(MINUTE, 70, DATEADD(HOUR, -3, GETDATE())), 11);
SET IDENTITY_INSERT Feedback OFF;

-- An open cart for Yara, so the customer cart pages have something to show
SET IDENTITY_INSERT Cart ON;
INSERT INTO Cart (cart_id, status, created_at, customer_id, address_id) VALUES (11, 'Active', GETDATE(), 14, 2);
SET IDENTITY_INSERT Cart OFF;
INSERT INTO CartItem (cart_id, product_id, quantity, notes, unit_price) VALUES (11, 5, 1, 'Extra cheese', NULL), (11, 3, 2, NULL, NULL);

-- Blacklist: Rana was blacklisted by Karim (Zone Admin of Maadi)
INSERT INTO Blacklist (customer_id, admin_id, reason) VALUES (18, 2, 'Refused to pay for three cash orders');

-- Favorites
INSERT INTO Favorite_Business (customer_id, business_id) VALUES (13, 1), (13, 2), (15, 4);
INSERT INTO Favorite_Product (customer_id, product_id) VALUES (13, 4), (13, 1), (14, 8);

/* What this data shows on the admin pages:
   - Dashboard: 1 order whose totals do not match (order 9) and 1 low rating today.
   - Zones: Maadi strongest; New Cairo has no businesses (needs help).
   - Market: Zamalek Grill averages under 3 stars (avoid); Koshary El Tahrir / Pizza Roma are loved.
   - Riders: Ziad Kamal has low ratings; Khaled Fawzy is unavailable.
   - Approvals: Nile Pharmacy is Pending. Suspended: Green Bowl.
   - Vouchers: WELCOME10 and EID20 are active. Blacklist: Rana Fouad, lifted only by karim.adel. */
PRINT 'Seed data loaded.';
GO
