/* =====================================================================
   Student 3 tests. Run after createAllTables + student3_shopping_ordering.sql
   on an EMPTY database. Each check prints PASS or FAIL.
   ===================================================================== */
SET NOCOUNT ON;
GO
CREATE PROCEDURE #check @name VARCHAR(100), @ok BIT
AS PRINT CASE WHEN @ok = 1 THEN 'PASS  ' ELSE 'FAIL  ' END + @name;
GO

/* ---------- seed ---------- */
INSERT INTO Zone (zone_name, delivery_fee) VALUES ('Maadi', 20), ('Zamalek', 30);

INSERT INTO Users (first_name, last_name, username, password, email) VALUES
 ('Cust', 'One',   'cust1',  'pw', 'c1@test.local'),    -- 1 customer
 ('Cust', 'Two',   'cust2',  'pw', 'c2@test.local'),    -- 2 customer
 ('Part', 'One',   'part1',  'pw', 'p1@test.local'),    -- 3 partner
 ('Part', 'Two',   'part2',  'pw', 'p2@test.local'),    -- 4 partner
 ('Bad',  'Guy',   'cust3',  'pw', 'c3@test.local');    -- 5 blacklisted customer
UPDATE Users SET account_status = 'Blacklisted' WHERE user_id = 5;

INSERT INTO Customer (customer_id, wallet_balance) VALUES (1, 0), (2, 1000), (5, 0);
INSERT INTO Partner (partner_id) VALUES (3), (4);
INSERT INTO Business (name, opening_hour, closing_hour, expected_delivery_time, status, partner_id, zone_id) VALUES
 ('Pizza Place', '00:00', '23:59', 30, 'Active', 3, 1),
 ('Pharma Plus', '00:00', '23:59', 20, 'Active', 4, 1);
INSERT INTO Product (name, category, price, discount_amount, business_id) VALUES
 ('Pizza',   'Food',  100, 10, 1),     -- 1: costs 90
 ('Soda',    'Drink',  20,  0, 1),     -- 2
 ('Aspirin', 'Meds',   50,  0, 2);     -- 3
INSERT INTO Voucher (promo_code, is_percentage, amount, expiry_date, customer_id) VALUES
 ('TEN',     1, 10, '2099-01-01', 1),
 ('OLD',     0, 50, '2000-01-01', 1),
 ('NOTMINE', 0, 50, '2099-01-01', 2);
GO

DECLARE @rc INT, @n INT, @cart INT, @order INT, @d DECIMAL(10,2);

/* ---------- addresses ---------- */
EXEC @rc = Add_Customer_Address 1, 'Home, 12 Nile St', 1;
SET @rc = CASE WHEN @rc = 0 THEN 1 ELSE 0 END;
EXEC #check 'add first address returns 0', @rc;
EXEC @rc = Add_Customer_Address 1, 'Work', 2;
SELECT @n = COUNT(*) FROM Address WHERE customer_id = 1 AND is_active = 1;
SET @rc = CASE WHEN @rc = 0 AND @n = 1 THEN 1 ELSE 0 END;
EXEC #check 'second address is not active (only 1 active)', @rc;
EXEC @rc = Add_Customer_Address 1, '   ', 1;           SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'blank description -> -1', @rc;
EXEC @rc = Add_Customer_Address 1, 'X', 99;            SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'bad zone -> -1', @rc;
EXEC @rc = Change_Active_Address 2, 1;                 SET @rc = CASE WHEN @rc = -3 THEN 1 ELSE 0 END; EXEC #check 'change other customer''s address -> -3', @rc;
EXEC @rc = Update_Delete_Customer_Address 1, 2, 0, 'Office', NULL;
SET @rc = CASE WHEN @rc = 0 AND (SELECT description FROM Address WHERE address_id = 2) = 'Office' THEN 1 ELSE 0 END;
EXEC #check 'update address description', @rc;
EXEC Add_Customer_Address 2, 'Cust2 home', 1;
EXEC Add_Customer_Address 2, 'Cust2 temp', 1;
EXEC @rc = Update_Delete_Customer_Address 2, 3, 1;    -- delete active address 3
SET @rc = CASE WHEN @rc = 0 AND (SELECT is_active FROM Address WHERE address_id = 4) = 1 THEN 1 ELSE 0 END;
EXEC #check 'delete active address hands active flag on', @rc;

/* ---------- cards ---------- */
EXEC @rc = Add_Card 1, '4111111111111111', 'Cust One', '2099-12-31'; SET @rc = CASE WHEN @rc = 0  THEN 1 ELSE 0 END; EXEC #check 'add card', @rc;
EXEC @rc = Add_Card 1, '4111111111111111', 'Cust One', '2099-12-31'; SET @rc = CASE WHEN @rc = -2 THEN 1 ELSE 0 END; EXEC #check 'duplicate card -> -2', @rc;
EXEC @rc = Add_Card 1, '41111111111111AB', 'Cust One', '2099-12-31'; SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'non-digit card -> -1', @rc;
EXEC @rc = Add_Card 1, '4222222222222222', 'Cust One', '2001-01-01'; SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'expired card -> -1', @rc;

/* ---------- cart ---------- */
EXEC @rc = Create_Cart 5, @cart OUTPUT;                SET @rc = CASE WHEN @rc = -3 THEN 1 ELSE 0 END; EXEC #check 'blacklisted cannot create cart -> -3', @rc;
EXEC @rc = Add_To_Cart 1, 1, 2, 'extra cheese';        SET @rc = CASE WHEN @rc = 0 THEN 1 ELSE 0 END; EXEC #check 'add pizza x2', @rc;
EXEC @rc = Add_To_Cart 1, 2, 1;                        SET @rc = CASE WHEN @rc = 0 THEN 1 ELSE 0 END; EXEC #check 'add soda x1', @rc;
EXEC @rc = Add_To_Cart 1, 3, 1;                        SET @rc = CASE WHEN @rc = 0 THEN 1 ELSE 0 END; EXEC #check 'add aspirin from 2nd business', @rc;
EXEC @rc = Add_To_Cart 1, 1, 9;                        SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'over 10 of one product -> -1', @rc;
EXEC @rc = Add_To_Cart 1, 99, 1;                       SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'unknown product -> -1', @rc;
EXEC @rc = Add_To_Cart 1, 2, 2;
EXEC @rc = Remove_From_Cart 1, 2, 2;
SET @rc = CASE WHEN @rc = 0 AND (SELECT quantity FROM CartItem ci JOIN Cart c ON c.cart_id = ci.cart_id
                                 WHERE c.customer_id = 1 AND c.status = 'Active' AND ci.product_id = 2) = 1 THEN 1 ELSE 0 END;
EXEC #check 'remove reduces quantity', @rc;
SELECT @n = COUNT(*) FROM Cart WHERE customer_id = 1 AND status = 'Active';
SET @rc = CASE WHEN @n = 1 THEN 1 ELSE 0 END; EXEC #check 'only one active cart', @rc;

/* ---------- voucher function ---------- */
SET @d = dbo.Calculate_Voucher_Discount(1, 'TEN', 200);     SET @rc = CASE WHEN @d = 20 THEN 1 ELSE 0 END; EXEC #check '10% of 200 = 20', @rc;
SET @d = dbo.Calculate_Voucher_Discount(1, 'OLD', 200);     SET @rc = CASE WHEN @d = 0  THEN 1 ELSE 0 END; EXEC #check 'expired voucher = 0', @rc;
SET @d = dbo.Calculate_Voucher_Discount(1, 'NOTMINE', 200); SET @rc = CASE WHEN @d = 0  THEN 1 ELSE 0 END; EXEC #check 'other customer''s voucher = 0', @rc;

/* ---------- checkout ---------- */
EXEC @rc = Checkout_Cart 1, 'Card', 999, NULL, @order OUTPUT;  SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'bad card -> -1', @rc;
EXEC @rc = Checkout_Cart 1, 'Cash', NULL, 'OLD', @order OUTPUT; SET @rc = CASE WHEN @rc = -1 THEN 1 ELSE 0 END; EXEC #check 'expired voucher -> -1', @rc;
EXEC @rc = Checkout_Cart 1, 'Wallet', NULL, NULL, @order OUTPUT; SET @rc = CASE WHEN @rc = -4 THEN 1 ELSE 0 END; EXEC #check 'wallet too low -> -4', @rc;

-- cart: 2 pizza @90 + 1 soda @20 (biz 1) + 1 aspirin @50 (biz 2) = 250; 10% = 25; fees 2 x 20 = 40 -> 265
EXEC @rc = Checkout_Cart 1, 'Card', 1, 'TEN', @order OUTPUT;
SET @rc = CASE WHEN @rc = 0 AND @order IS NOT NULL THEN 1 ELSE 0 END; EXEC #check 'checkout ok', @rc;
SET @rc = CASE WHEN (SELECT total_amount FROM Orders WHERE order_id = @order) = 265
                AND (SELECT discount_amount FROM Orders WHERE order_id = @order) = 25 THEN 1 ELSE 0 END;
EXEC #check 'order total 265, discount 25', @rc;
SELECT @n = COUNT(*) FROM SubOrder WHERE order_id = @order;
SET @rc = CASE WHEN @n = 2 AND (SELECT total_price FROM SubOrder WHERE order_id = @order AND business_id = 1) = 200 THEN 1 ELSE 0 END;
EXEC #check 'two suborders, pizza place = 200', @rc;
SET @rc = CASE WHEN (SELECT amount FROM Payment WHERE order_id = @order) = 265 THEN 1 ELSE 0 END; EXEC #check 'payment 265', @rc;
SET @rc = CASE WHEN (SELECT status FROM Voucher WHERE promo_code = 'TEN') = 'Used' THEN 1 ELSE 0 END; EXEC #check 'voucher used', @rc;
SET @rc = CASE WHEN NOT EXISTS (SELECT 1 FROM Cart WHERE customer_id = 1 AND status = 'Active') THEN 1 ELSE 0 END; EXEC #check 'cart checked out', @rc;
EXEC @rc = Checkout_Cart 1, 'Cash', NULL, NULL, @order OUTPUT; SET @rc = CASE WHEN @rc = -4 THEN 1 ELSE 0 END; EXEC #check 'empty cart -> -4', @rc;

/* ---------- history ---------- */
SELECT @n = COUNT(*) FROM My_Order_History(1);
SET @rc = CASE WHEN @n = 1 AND (SELECT item_count FROM My_Order_History(1)) = 4 THEN 1 ELSE 0 END;
EXEC #check 'history shows 1 order, 4 items', @rc;

/* ---------- cancel ---------- */
SET @order = (SELECT MAX(order_id) FROM Orders);
EXEC @rc = Cancel_Order 2, @order;  SET @rc = CASE WHEN @rc = -3 THEN 1 ELSE 0 END; EXEC #check 'cancel someone else''s order -> -3', @rc;
EXEC @rc = Cancel_Order 1, @order;
SET @rc = CASE WHEN @rc = 0
                AND (SELECT status FROM Orders WHERE order_id = @order) = 'Cancelled'
                AND NOT EXISTS (SELECT 1 FROM SubOrder WHERE order_id = @order AND status <> 'Cancelled')
                AND (SELECT refunded_amount FROM Payment WHERE order_id = @order) = 265
                AND (SELECT wallet_balance FROM Customer WHERE customer_id = 1) = 265
                AND (SELECT status FROM Voucher WHERE promo_code = 'TEN') = 'Unused'
           THEN 1 ELSE 0 END;
EXEC #check 'cancel: all cancelled, 265 refunded to wallet, voucher back', @rc;
EXEC @rc = Cancel_Order 1, @order;  SET @rc = CASE WHEN @rc = -4 THEN 1 ELSE 0 END; EXEC #check 'cancel twice -> -4', @rc;

/* ---------- reorder ---------- */
UPDATE Product SET is_available = 0 WHERE product_id = 3;          -- aspirin gone
EXEC @rc = Reorder 1, @order, @cart OUTPUT;
SELECT @n = COUNT(*) FROM CartItem WHERE cart_id = @cart;
SET @rc = CASE WHEN @rc = 0 AND @n = 2 THEN 1 ELSE 0 END; EXEC #check 'reorder skips unavailable product', @rc;
EXEC @rc = Checkout_Cart 1, 'Wallet', NULL, NULL, @order OUTPUT;   -- 2x90 + 20 + one fee 20 = 220
SET @rc = CASE WHEN @rc = 0 AND (SELECT wallet_balance FROM Customer WHERE customer_id = 1) = 45 THEN 1 ELSE 0 END;
EXEC #check 'wallet checkout deducts 220', @rc;

/* ---------- address in use can't be deleted ---------- */
EXEC @rc = Update_Delete_Customer_Address 1, 1, 1;  SET @rc = CASE WHEN @rc = -4 THEN 1 ELSE 0 END; EXEC #check 'delete address used by an order -> -4', @rc;
GO
