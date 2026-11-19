-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Replace customer IDs 101-120 to match each case.
DECLARE @customer_id INT;

-- 1. No previous orders: expect no recommendations, even with an unsubmitted cart.
SET @customer_id = 101;
SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 2. No active address: expect no recommendations despite previous orders.
SET @customer_id = 102;
SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 3. One previously ordered category: every result must belong to that category.
SET @customer_id = 103;
SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 4. Multiple previously ordered categories: recommend only those categories.
SET @customer_id = 104;
SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 5. Different frequencies: more frequent categories must receive priority.
-- Prepare quantities that differ from occurrence counts to check COUNT, not SUM.
SET @customer_id = 105;
SELECT
    p.category,
    COUNT(ci.product_id) AS category_frequency
FROM dbo.Orders AS o
INNER JOIN dbo.Cart AS cart
    ON cart.cart_id = o.cart_id
INNER JOIN dbo.CartItem AS ci
    ON ci.cart_id = cart.cart_id
INNER JOIN dbo.Product AS p
    ON p.product_id = ci.product_id
WHERE cart.customer_id = @customer_id
GROUP BY p.category
ORDER BY category_frequency DESC, p.category;

SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 6. Equal frequencies: prepare equally frequent categories and over 10 candidates.
-- The ten smallest eligible product IDs must be selected across those categories.
SET @customer_id = 106;
SELECT * FROM dbo.Recommended_Products(@customer_id)
ORDER BY product_id;

-- 7. Previously ordered products: this query must return no rows.
SET @customer_id = 107;
SELECT r.*
FROM dbo.Recommended_Products(@customer_id) AS r
WHERE EXISTS (
    SELECT 1
    FROM dbo.Cart AS cart
    INNER JOIN dbo.Orders AS o
        ON o.cart_id = cart.cart_id
    INNER JOIN dbo.CartItem AS ci
        ON ci.cart_id = cart.cart_id
    WHERE cart.customer_id = @customer_id
        AND ci.product_id = r.product_id
);

-- 8. Active carts: prepare an eligible, never-ordered product in an unsubmitted cart.
-- It must remain eligible if its category was ordered before. New categories in
-- unsubmitted carts must not become historical categories or increase frequencies.
SET @customer_id = 108;
SELECT * FROM dbo.Recommended_Products(@customer_id);

SELECT r.*
FROM dbo.Recommended_Products(@customer_id) AS r
WHERE EXISTS (
    SELECT 1
    FROM dbo.Cart AS cart
    INNER JOIN dbo.CartItem AS ci
        ON ci.cart_id = cart.cart_id
    WHERE cart.customer_id = @customer_id
        AND cart.status = 'Active'
        AND ci.product_id = r.product_id
        AND NOT EXISTS (
            SELECT 1
            FROM dbo.Orders AS o
            WHERE o.cart_id = cart.cart_id
        )
);

-- 9. Suspended businesses: prepare otherwise eligible products from such businesses.
-- No non-Active business may appear; this query must return no rows.
SET @customer_id = 109;
SELECT r.*
FROM dbo.Recommended_Products(@customer_id) AS r
INNER JOIN dbo.Product AS p
    ON p.product_id = r.product_id
INNER JOIN dbo.Business AS b
    ON b.business_id = p.business_id
WHERE b.status <> 'Active' OR b.status IS NULL;

-- 10. Unavailable products: this query must return no rows.
SET @customer_id = 110;
SELECT r.*
FROM dbo.Recommended_Products(@customer_id) AS r
INNER JOIN dbo.Product AS p
    ON p.product_id = r.product_id
WHERE p.is_available = 0 OR p.is_available IS NULL;

-- 11. Businesses in another zone: this query must return no rows.
SET @customer_id = 111;
SELECT r.*
FROM dbo.Recommended_Products(@customer_id) AS r
INNER JOIN dbo.Product AS p
    ON p.product_id = r.product_id
INNER JOIN dbo.Business AS b
    ON b.business_id = p.business_id
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Address AS a
    WHERE a.customer_id = @customer_id
        AND a.is_active = 1
        AND a.zone_id = b.zone_id
);

-- 12. Changed active address: run this block after the prepared customer changes
-- address zones. Results must use the new zone while retaining all order history.
-- This script does not change any addresses.
SET @customer_id = 112;
SELECT address_id, zone_id
FROM dbo.Address
WHERE customer_id = @customer_id AND is_active = 1;

SELECT r.*, b.zone_id AS recommended_zone_id
FROM dbo.Recommended_Products(@customer_id) AS r
INNER JOIN dbo.Product AS p
    ON p.product_id = r.product_id
INNER JOIN dbo.Business AS b
    ON b.business_id = p.business_id;

-- 13. More than ten eligible products: expect exactly ten recommendations.
SET @customer_id = 113;
SELECT COUNT(*) AS recommendation_count
FROM dbo.Recommended_Products(@customer_id);

SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 14. Fewer than ten eligible products: prepare 1 to 9 and expect all of them.
SET @customer_id = 114;
SELECT COUNT(*) AS recommendation_count
FROM dbo.Recommended_Products(@customer_id);

SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 15. Fixed discount: final_price must equal expected_price, including cents.
SET @customer_id = 115;
SELECT
    r.product_id,
    p.price,
    p.discount_amount,
    r.final_price,
    CAST(p.price - p.discount_amount AS DECIMAL(10, 2)) AS expected_price
FROM dbo.Recommended_Products(@customer_id) AS r
INNER JOIN dbo.Product AS p
    ON p.product_id = r.product_id;

-- 16. Multiple historical orders: all ordered CartItem occurrences must count.
SET @customer_id = 116;
SELECT COUNT(*) AS historical_order_count
FROM dbo.Orders AS o
INNER JOIN dbo.Cart AS cart
    ON cart.cart_id = o.cart_id
WHERE cart.customer_id = @customer_id;

SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 17. NULL customer_id: expect an empty table.
SELECT * FROM dbo.Recommended_Products(NULL);

-- 18. Historical orders from other zones must still supply preferred categories
-- and exclude products ordered in those zones.
SET @customer_id = 118;
SELECT o.order_id, o.zone_id
FROM dbo.Orders AS o
INNER JOIN dbo.Cart AS cart
    ON cart.cart_id = o.cart_id
WHERE cart.customer_id = @customer_id
ORDER BY o.order_id;

SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 19. Cancelled historical orders: prepare history containing only Cancelled orders.
-- Their categories still qualify; products in those orders must remain excluded.
SET @customer_id = 119;
SELECT o.order_id, o.status
FROM dbo.Orders AS o
INNER JOIN dbo.Cart AS cart
    ON cart.cart_id = o.cart_id
WHERE cart.customer_id = @customer_id
ORDER BY o.order_id;

SELECT * FROM dbo.Recommended_Products(@customer_id);

-- 20. No duplicates: prepare repeated historical categories and multiple active
-- addresses in the same zone. This query must return no rows.
SET @customer_id = 120;
SELECT product_id, COUNT(*) AS occurrences
FROM dbo.Recommended_Products(@customer_id)
GROUP BY product_id
HAVING COUNT(*) > 1;
GO
