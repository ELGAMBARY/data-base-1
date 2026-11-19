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
