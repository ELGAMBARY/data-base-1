-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Replace rider IDs 201-213 to match each case.
DECLARE @rider_id INT;

-- 1. No deliveries: expect an empty table.
SET @rider_id = 201;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 2. Only Assigned deliveries: expect every active row with status Assigned.
SET @rider_id = 202;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 3. Only Picked Up deliveries: expect every active row with status Picked Up.
SET @rider_id = 203;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 4. Both active statuses: expect all Assigned and Picked Up deliveries.
SET @rider_id = 204;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 5. Prepare a mix of Delivered and active SubOrders. No Delivered row may appear.
SET @rider_id = 205;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
WHERE status = 'Delivered';

-- 6. Prepare a mix of Cancelled and active SubOrders. No Cancelled row may appear.
SET @rider_id = 206;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
WHERE status = 'Cancelled';

-- 7. Prepare a mix of Placed and active SubOrders. No Placed row may appear.
SET @rider_id = 207;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
WHERE status = 'Placed';

-- 8. An unavailable rider must still see active deliveries, regardless of account status.
SET @rider_id = 208;
SELECT r.rider_id, r.is_available, u.account_status
FROM dbo.Rider AS r
INNER JOIN dbo.Users AS u
    ON u.user_id = r.rider_id
WHERE r.rider_id = @rider_id;

SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 9. Prepare active deliveries from different businesses; expect all of them.
SET @rider_id = 209;
SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 10. Run after the customer's active address changes in the prepared test data.
-- The function must still return the original Cart address, even when it is inactive.
-- This script does not change any addresses.
SET @rider_id = 210;
SELECT
    d.delivery_id,
    cart.address_id,
    a.description AS original_address_description,
    a.is_active AS original_address_is_active
FROM dbo.Delivery AS d
INNER JOIN dbo.SubOrder AS so
    ON so.suborder_id = d.suborder_id
INNER JOIN dbo.Orders AS o
    ON o.order_id = so.order_id
INNER JOIN dbo.Cart AS cart
    ON cart.cart_id = o.cart_id
INNER JOIN dbo.Address AS a
    ON a.address_id = cart.address_id
WHERE d.rider_id = @rider_id
    AND so.status IN ('Assigned', 'Picked Up')
ORDER BY d.assigned_at, d.delivery_id;

SELECT * FROM dbo.My_Active_Deliveries(@rider_id)
ORDER BY assigned_at, delivery_id;

-- 11. NULL rider_id: expect an empty table.
SELECT * FROM dbo.My_Active_Deliveries(NULL)
ORDER BY assigned_at, delivery_id;

-- 12. Compare names, the order's zone and assigned_at with their source records.
-- Use different rider/customer names and different rider/business/order zones.
-- This mismatch query must return no rows.
SET @rider_id = 212;
SELECT result.*
FROM dbo.My_Active_Deliveries(@rider_id) AS result
INNER JOIN dbo.Delivery AS d
    ON d.delivery_id = result.delivery_id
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
INNER JOIN dbo.Business AS b
    ON b.business_id = so.business_id
INNER JOIN dbo.Zone AS z
    ON z.zone_id = o.zone_id
WHERE result.customer_name <> u.first_name + ' ' + u.last_name
    OR result.business_name <> b.name
    OR result.zone_name <> z.zone_name
    OR result.assigned_at <> d.assigned_at;

-- 13. No duplicate deliveries: prepare multiple active orders and businesses.
-- This query must return no rows.
SET @rider_id = 213;
SELECT delivery_id, COUNT(*) AS occurrences
FROM dbo.My_Active_Deliveries(@rider_id)
GROUP BY delivery_id
HAVING COUNT(*) > 1;
GO
