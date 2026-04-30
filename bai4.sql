CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0)
);

CREATE OR REPLACE FUNCTION update_stock()
RETURNS TRIGGER AS
$$
DECLARE
    current_stock INT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        
        SELECT stock INTO current_stock
        FROM products
        WHERE id = NEW.product_id;

        IF current_stock < NEW.quantity THEN
            RAISE EXCEPTION 'Khong du hang trong kho!';
        END IF;

        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        
        IF OLD.product_id <> NEW.product_id THEN
           
            UPDATE products
            SET stock = stock + OLD.quantity
            WHERE id = OLD.product_id;

            SELECT stock INTO current_stock
            FROM products
            WHERE id = NEW.product_id;

            IF current_stock < NEW.quantity THEN
                RAISE EXCEPTION 'Khong du hang trong kho!';
            END IF;

            UPDATE products
            SET stock = stock - NEW.quantity
            WHERE id = NEW.product_id;

        ELSE
            SELECT stock INTO current_stock
            FROM products
            WHERE id = NEW.product_id;

            IF current_stock + OLD.quantity < NEW.quantity THEN
                RAISE EXCEPTION 'Khong du hang trong kho!';
            END IF;

            UPDATE products
            SET stock = stock + OLD.quantity - NEW.quantity
            WHERE id = NEW.product_id;
        END IF;

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        RETURN OLD;
    END IF;

END;
$$
LANGUAGE plpgsql;

CREATE TRIGGER trg_update_stock
BEFORE INSERT OR UPDATE OR DELETE
ON orders
FOR EACH ROW
EXECUTE FUNCTION update_stock();


INSERT INTO products (name, stock)
VALUES
('Quần', 200000),
('Áo', 50000);

INSERT INTO orders (product_id, quantity)
VALUES (1, 3); 

UPDATE orders
SET quantity = 5
WHERE id = 1;

DELETE FROM orders WHERE id = 1;

SELECT * FROM products;
SELECT * FROM orders;
