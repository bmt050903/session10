CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    credit_limit NUMERIC(12,2) NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    order_amount NUMERIC(12,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

--Function check_credit_limit() để kiểm tra tổng giá trị đơn hàng của
---khách hàng trước khi insert đơn mới. Nếu vượt hạn mức, raise exception
CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS
$$
DECLARE
    tong_don_hang NUMERIC(12,2);
    han_muc NUMERIC(12,2);
BEGIN
    SELECT COALESCE(SUM(order_amount),0)
    INTO tong_don_hang
    FROM orders
    WHERE customer_id = NEW.customer_id;

    SELECT credit_limit
    INTO han_muc
    FROM customers
    WHERE id = NEW.customer_id;
   
    IF tong_don_hang + NEW.order_amount > han_muc THEN
        RAISE EXCEPTION 'Vuot han muc tin dung cua khach hang!';
    END IF;

    RETURN NEW;
END;
$$
LANGUAGE plpgsql;

--Tạo Trigger trg_check_credit gắn với bảng orders để gọi Function trước khi insert
CREATE TRIGGER trg_check_credit
BEFORE INSERT
ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (name, credit_limit)
VALUES
('Nguyen Van A', 5000),
('Tran Thi B', 10000);

INSERT INTO orders (customer_id, order_amount)
VALUES
(1, 2000),
(1, 1500),
(2, 3000);

SELECT * FROM customers;
SELECT * FROM orders;


INSERT INTO orders (customer_id, order_amount)
VALUES (1, 50000000);

