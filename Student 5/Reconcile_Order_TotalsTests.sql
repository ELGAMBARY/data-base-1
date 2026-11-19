-- Student Name: Amir Tarek
-- Student ID: 61-5649
-- Team: 147
-- Student: 5
-- Course: CSEN501 - Database 1

-- Not run on SQL Server. Replace order IDs 801-820 to match each case.
-- Amounts are in EGP; unspecified discounts are 0.00.
-- Payments belong to the stated order unless marked as missing.

-- Case 1: order 801 has SubOrder charges 100.00 + 10.00, order total 110.00,
-- and Payment.amount 110.00. Expect no rows.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 801;

-- Case 2: order 802 has charges 100.00 + 10.00, order total 120.00, payment 120.00.
-- Expect: 802, 110.00, 120.00, 120.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 802;

-- Case 3: order 803 has charges 100.00 + 10.00, order total 100.00, payment 100.00.
-- Expect: 803, 110.00, 100.00, 100.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 803;

-- Case 4: order 804 has charges 100.00 + 10.00, order total 110.00, payment 120.00.
-- Expect: 804, 110.00, 110.00, 120.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 804;

-- Case 5: order 805 has charges 100.00 + 10.00, order total 110.00, payment 100.00.
-- Expect: 805, 110.00, 110.00, 100.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 805;

-- Case 6: order 806 has charges 100.00 + 10.00, order total 110.00, and no Payment.
-- Expect: 806, 110.00, 110.00, NULL. The missing payment must not become zero.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 806;

-- Case 7: order 807 has Assigned and Picked Up SubOrders with price/fee pairs
-- (100.00, 10.00) and (200.00, 20.00), order total 320.00, payment 320.00.
-- Expect one row: 807, 330.00, 320.00, 320.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 807;

-- Case 8: order 808 has Delivered charges 100.00 + 10.00 and Cancelled charges 50.00 + 5.00.
-- Its order total and payment are both 110.00. Expect: 808, 165.00, 110.00, 110.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 808;

-- Case 9: order 809 and both its SubOrders are Cancelled. Charges are 100.00 + 10.00
-- and 50.00 + 5.00, order total 165.00, payment 165.00. Expect no rows.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 809;

-- Case 10: order 810 has a voucher, charges 200.00 + 20.00, stored discount 20.00,
-- order total 220.00, payment 220.00. Expect: 810, 200.00, 220.00, 220.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 810;

-- Case 11: order 811 has no voucher, discount 0.00, one Placed SubOrder with
-- charges 100.00 + 10.00, order total 100.00, payment 100.00.
-- Expect: 811, 110.00, 100.00, 100.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 811;

-- Case 12: order 812 has price/fee pairs (100.00, 2.35) and (50.00, 1.20),
-- discount 0.10, order total 153.44, payment 153.44.
-- Expect: 812, 153.45, 153.44, 153.44. Preserve this one-cent discrepancy.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 812;

-- Order 820 has the same decimal charges and discount, but order total and payment
-- both equal 153.45. Expect no rows; rounding cents must not create a discrepancy.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 820;

-- Case 13: order 813 has SubOrders from two different businesses, with charges
-- 100.00 + 10.00 and 200.00 + 20.00, order total 300.00, payment 300.00.
-- Expect one row: 813, 330.00, 300.00, 300.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 813;

-- Case 14: order 814 has charges 100.00 + 10.00, order total 110.00,
-- Payment.amount 110.00 and refunded_amount 20.00. Expect no rows.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 814;

-- Case 15: order 815 has charges 100.00 + 10.00, order total 110.00,
-- and a Cash payment of 100.00. Expect: 815, 110.00, 110.00, 100.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 815;

-- Case 16: order 816 has charges 100.00 + 10.00, order total 110.00,
-- and a Card payment of 120.00. Expect: 816, 110.00, 110.00, 120.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 816;

-- Case 17: order 817 has charges 100.00 + 10.00, order total 110.00,
-- and a Wallet payment of 100.00. Expect: 817, 110.00, 110.00, 100.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 817;

-- Case 18: order 818 has no SubOrders, discount 0.00, order total 25.00, payment 25.00.
-- Expect: 818, 0.00, 25.00, 25.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 818;

-- Case 19: order 819 has charges 100.00 + 10.00, order total 120.00, payment 130.00.
-- Expect exactly one row: 819, 110.00, 120.00, 130.00.
SELECT * FROM dbo.Reconcile_Order_Totals() WHERE order_id = 819;

SELECT COUNT(*) AS order_occurrences
FROM dbo.Reconcile_Order_Totals()
WHERE order_id = 819; -- Expect 1.

-- No order should appear more than once; expect no rows.
SELECT order_id, COUNT(*) AS occurrences
FROM dbo.Reconcile_Order_Totals()
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Case 20: expect positions 1 to 4: order_id, expected_total, order_total, payment_amount.
SELECT column_id AS output_position, name AS column_name
FROM sys.columns
WHERE object_id = OBJECT_ID(N'dbo.Reconcile_Order_Totals')
ORDER BY column_id;

-- Case 21: run with no concurrent writes and compare each before/after result set.
-- All rows and every stored value must be identical before and after the function call.
SELECT * FROM dbo.Orders ORDER BY order_id;
SELECT * FROM dbo.SubOrder ORDER BY suborder_id;
SELECT * FROM dbo.Payment ORDER BY payment_id;

SELECT * FROM dbo.Reconcile_Order_Totals() ORDER BY order_id;

SELECT * FROM dbo.Orders ORDER BY order_id;
SELECT * FROM dbo.SubOrder ORDER BY suborder_id;
SELECT * FROM dbo.Payment ORDER BY payment_id;
GO
