/*
    Team 147 - website helper objects (h_*)

    The backend (the .js files in backend/) reads these small views and functions.
    Run after Team_147.sql:
        sqlcmd ... -d LocalDeliveryMarketplace_Team_147 -i Team_147_Helpers.sql

    Safe to run more than once: every object uses CREATE OR ALTER.
*/
USE LocalDeliveryMarketplace_Team_147;
GO

-- Login: user id for a username (server.js).
CREATE OR ALTER FUNCTION dbo.h_GetUserId (@username VARCHAR(30))
RETURNS INT
AS
BEGIN
    RETURN (SELECT user_id FROM dbo.Users WHERE username = @username);
END;
GO

-- Zones (server.js, admin.js, student2.js).
CREATE OR ALTER VIEW dbo.h_ZoneList
AS
SELECT zone_id, zone_name, delivery_fee
FROM dbo.Zone;
GO

-- Signed-in admin profile (admin.js, student2.js).
CREATE OR ALTER FUNCTION dbo.h_AdminProfile (@admin_id INT)
RETURNS TABLE
AS
RETURN
SELECT a.admin_id,
       u.first_name + ' ' + u.last_name AS admin_name,
       u.username, u.email, a.role, a.zone_id, z.zone_name
FROM dbo.Admin AS a
JOIN dbo.Users AS u ON u.user_id = a.admin_id
LEFT JOIN dbo.Zone AS z ON z.zone_id = a.zone_id
WHERE a.admin_id = @admin_id;
GO

-- Admin team list for Super Admins (admin.js, admin/Team.jsx).
CREATE OR ALTER VIEW dbo.h_AdminList
AS
SELECT a.admin_id,
       u.first_name + ' ' + u.last_name AS admin_name,
       u.username, u.email, u.account_status, a.role, a.zone_id, z.zone_name
FROM dbo.Admin AS a
JOIN dbo.Users AS u ON u.user_id = a.admin_id
LEFT JOIN dbo.Zone AS z ON z.zone_id = a.zone_id;
GO

-- Same rule as Approve_Business: a Super Admin manages every business,
-- a Zone Admin only businesses in their own zone.
CREATE OR ALTER FUNCTION dbo.h_AdminCanManageBusiness (@admin_id INT, @business_id INT)
RETURNS BIT
AS
BEGIN
    DECLARE @role VARCHAR(20), @admin_zone INT, @business_zone INT;
    SELECT @role = role, @admin_zone = zone_id FROM dbo.Admin WHERE admin_id = @admin_id;
    IF @role IS NULL RETURN 0;
    IF @role = 'Super Admin' RETURN 1;
    SELECT @business_zone = zone_id FROM dbo.Business WHERE business_id = @business_id;
    RETURN CASE WHEN @business_zone = @admin_zone THEN 1 ELSE 0 END;
END;
GO

-- Suspension reasons, joined onto allBusinessProfiles (admin.js).
CREATE OR ALTER VIEW dbo.h_SuspendedBusinesses
AS
SELECT business_id, name AS business_name, suspension_reason
FROM dbo.Business
WHERE status = 'Suspended';
GO

-- Customers with the zone of their active address (student2.js vouchers and blacklist).
CREATE OR ALTER VIEW dbo.h_CustomerList
AS
SELECT c.customer_id,
       u.first_name + ' ' + u.last_name AS customer_name,
       u.username, u.email, u.account_status, c.wallet_balance,
       (SELECT TOP 1 z.zone_name
        FROM dbo.Address AS ad
        JOIN dbo.Zone AS z ON z.zone_id = ad.zone_id
        WHERE ad.customer_id = c.customer_id AND ad.is_active = 1
        ORDER BY ad.address_id DESC) AS active_zone
FROM dbo.Customer AS c
JOIN dbo.Users AS u ON u.user_id = c.customer_id;
GO

-- Blacklisted customers and who blacklisted them (student2.js).
CREATE OR ALTER VIEW dbo.h_BlacklistedCustomers
AS
SELECT bl.customer_id,
       cu.first_name + ' ' + cu.last_name AS customer_name,
       cu.username, bl.reason, bl.admin_id,
       au.first_name + ' ' + au.last_name AS blacklisted_by
FROM dbo.Blacklist AS bl
JOIN dbo.Users AS cu ON cu.user_id = bl.customer_id
LEFT JOIN dbo.Users AS au ON au.user_id = bl.admin_id;
GO

-- The partner's current business (partner.js). Register_Business allows a new
-- application only after a rejection, so prefer the latest non-rejected one.
CREATE OR ALTER FUNCTION dbo.h_MyBusiness (@partner_id INT)
RETURNS TABLE
AS
RETURN
SELECT TOP 1
       b.business_id, b.name AS business_name, b.description, b.link_website,
       b.opening_hour, b.closing_hour, b.expected_delivery_time,
       b.status, b.suspension_reason, b.zone_id, z.zone_name,
       CAST(CASE WHEN r.business_id IS NOT NULL THEN 'Restaurant'
                 WHEN ph.business_id IS NOT NULL THEN 'Pharmacy' END AS VARCHAR(20)) AS business_type,
       r.cuisine_type, r.food_category, ph.pharmacy_type
FROM dbo.Business AS b
JOIN dbo.Zone AS z ON z.zone_id = b.zone_id
LEFT JOIN dbo.Restaurant AS r ON r.business_id = b.business_id
LEFT JOIN dbo.Pharmacy AS ph ON ph.business_id = b.business_id
WHERE b.partner_id = @partner_id
ORDER BY CASE WHEN b.status = 'Rejected' THEN 1 ELSE 0 END, b.business_id DESC;
GO

-- Phone numbers of a business (partner.js).
CREATE OR ALTER FUNCTION dbo.h_BusinessPhones (@business_id INT)
RETURNS TABLE
AS
RETURN
SELECT phone FROM dbo.Business_Phone WHERE business_id = @business_id;
GO

-- Products of the partner's current business (partner.js).
CREATE OR ALTER FUNCTION dbo.h_MyProducts (@partner_id INT)
RETURNS TABLE
AS
RETURN
SELECT p.product_id, p.name AS product_name, p.description, p.category,
       p.price, ISNULL(p.discount_amount, 0) AS discount_amount,
       p.price - ISNULL(p.discount_amount, 0) AS final_price,
       p.is_available, p.business_id
FROM dbo.Product AS p
JOIN dbo.h_MyBusiness(@partner_id) AS b ON b.business_id = p.business_id;
GO

-- Signed-in rider profile (rider.js).
CREATE OR ALTER FUNCTION dbo.h_RiderProfile (@rider_id INT)
RETURNS TABLE
AS
RETURN
SELECT r.rider_id,
       u.first_name + ' ' + u.last_name AS rider_name,
       u.username, u.email, u.account_status,
       r.vehicle_type, r.plate_no, r.license_no, r.is_available,
       r.zone_id, z.zone_name
FROM dbo.Rider AS r
JOIN dbo.Users AS u ON u.user_id = r.rider_id
LEFT JOIN dbo.Zone AS z ON z.zone_id = r.zone_id
WHERE r.rider_id = @rider_id;
GO

-- ==================================================================
-- Student 5 customer pages: cart, checkout, orders (backend/student5.js)
-- ==================================================================

-- The customer's open cart: the Active cart at their active address
-- (Create_Cart allows one per address), else their newest Active cart.
CREATE OR ALTER FUNCTION dbo.h_MyActiveCart (@customer_id INT)
RETURNS INT
AS
BEGIN
    RETURN (
        SELECT TOP 1 c.cart_id
        FROM dbo.Cart AS c
        LEFT JOIN dbo.Address AS a ON a.address_id = c.address_id
        WHERE c.customer_id = @customer_id AND c.status = 'Active'
        ORDER BY CASE WHEN a.is_active = 1 THEN 0 ELSE 1 END, c.cart_id DESC
    );
END;
GO

-- Items of a cart with their business and line totals.
CREATE OR ALTER FUNCTION dbo.h_CartItems (@cart_id INT)
RETURNS TABLE
AS
RETURN
SELECT ci.cart_id, ci.product_id, p.name AS product_name,
       ci.quantity, ci.unit_price, ci.notes,
       CAST(ci.quantity * ci.unit_price AS DECIMAL(10,2)) AS line_total,
       b.business_id, b.name AS business_name,
       CAST(CASE WHEN p.is_available = 1 AND b.status = 'Active' THEN 1 ELSE 0 END AS BIT) AS is_available
FROM dbo.CartItem AS ci
JOIN dbo.Product AS p ON p.product_id = ci.product_id
JOIN dbo.Business AS b ON b.business_id = p.business_id
WHERE ci.cart_id = @cart_id;
GO

-- The customer's usable vouchers.
CREATE OR ALTER FUNCTION dbo.h_MyVouchers (@customer_id INT)
RETURNS TABLE
AS
RETURN
SELECT voucher_id, promo_code, is_percentage, amount, expiry_date, status
FROM dbo.Voucher
WHERE customer_id = @customer_id
  AND status = 'Unused'
  AND expiry_date >= CAST(GETDATE() AS DATE);
GO

-- The customer's cards, showing only the last four digits.
CREATE OR ALTER FUNCTION dbo.h_MyCards (@customer_id INT)
RETURNS TABLE
AS
RETURN
SELECT card_id, card_holder_name, RIGHT(RTRIM(card_no), 4) AS last_four_digits, expiration_date
FROM dbo.Card
WHERE customer_id = @customer_id;
GO

-- The customer's addresses with zone and delivery fee.
CREATE OR ALTER FUNCTION dbo.h_MyAddresses (@customer_id INT)
RETURNS TABLE
AS
RETURN
SELECT a.address_id, a.description, a.is_active, a.zone_id, z.zone_name, z.delivery_fee
FROM dbo.Address AS a
JOIN dbo.Zone AS z ON z.zone_id = a.zone_id
WHERE a.customer_id = @customer_id;
GO

-- The per-business parts of an order with delivery progress and rider.
CREATE OR ALTER FUNCTION dbo.h_OrderSubOrders (@order_id INT)
RETURNS TABLE
AS
RETURN
SELECT s.suborder_id, s.order_id, s.status, s.total_price, s.delivery_fee,
       b.business_id, b.name AS business_name, b.expected_delivery_time,
       d.delivery_id, d.assigned_at, d.picked_up_at, d.delivered_at, d.rider_rating,
       ru.first_name + ' ' + ru.last_name AS rider_name
FROM dbo.SubOrder AS s
JOIN dbo.Business AS b ON b.business_id = s.business_id
LEFT JOIN dbo.Delivery AS d ON d.suborder_id = s.suborder_id
LEFT JOIN dbo.Users AS ru ON ru.user_id = d.rider_id
WHERE s.order_id = @order_id;
GO
