CREATE TABLE employees (
	id SERIAL PRIMARY KEY,
	name VARCHAR(50),
	position VARCHAR(100),
	salary NUMERIC(10,2)
);

CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT,
    operation VARCHAR(10),
    old_data JSONB,
    new_data JSONB,
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--Yêu cầu tạo một Trigger để ghi lại mọi thay đổi (thêm mới, sửa, xóa) vào bảng log employees_log với các thông tin:
--employee_id
-- operation (INSERT/UPDATE/DELETE)
--old_data (dữ liệu trước khi thay đổi)
--new_data (dữ liệu sau khi thay đổi)
--change_time (thời gian thay đổi)

CREATE OR REPLACE FUNCTION log_employee_changes()
RETURNS TRIGGER AS
$$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data)
        VALUES (
            NEW.id,
            'INSERT',
            NULL,
            to_jsonb(NEW)
        );
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data)
        VALUES (
            NEW.id,
            'UPDATE',
            to_jsonb(OLD),
            to_jsonb(NEW)
        );
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data)
        VALUES (
            OLD.id,
            'DELETE',
            to_jsonb(OLD),
            NULL
        );
        RETURN OLD;
    END IF;

END;
$$
LANGUAGE plpgsql;


--Tạo Trigger gắn với bảng employees
CREATE TRIGGER trg_log_employee
AFTER INSERT OR UPDATE OR DELETE
ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

--Thực hành: chèn, cập nhật và xóa dữ liệu nhân viên, kiểm tra log có chính xác không
INSERT INTO employees (name, position, salary)
VALUES ('Nguyen Van A', 'IT', 2000000);

UPDATE employees
SET salary = 10000000
WHERE id = 1;

DELETE FROM employees
WHERE id = 1;

SELECT * FROM employees_log
ORDER BY change_time DESC;

