--Tạo bảng products với các cột: id, name, price, last_modified
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--Viết Function update_last_modified() bằng PL/pgSQL để tự động cập nhật 
--last_modified mỗi khi bản ghi được cập nhật
CREATE OR REPLACE FUNCTION update_last_modified()
RETURNS TRIGGER AS
$$
BEGIN
    NEW.last_modified := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$
LANGUAGE plpgsql;

--Tạo Trigger trg_update_last_modified gắn với 
--bảng products để gọi Function trước khi thực hiện UPDATE
CREATE TRIGGER trg_update_last_modified
BEFORE UPDATE
ON products
FOR EACH ROW
EXECUTE FUNCTION update_last_modified();

--Dữ liệu mẫu
INSERT INTO products (name, price)
VALUES
('Quần', 150000),
('Áo', 250000),
('Dép', 90000);

SELECT * FROM products;

--UPDATE giá sản phẩm
UPDATE products
SET price = 140000
WHERE id = 2;
