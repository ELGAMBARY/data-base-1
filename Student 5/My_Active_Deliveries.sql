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
