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
