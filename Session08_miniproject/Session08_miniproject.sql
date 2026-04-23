CREATE DATABASE Session08_miniproject;
USE Session08_miniproject;

-- Phần 1: tạo bảng
-- bảng khách hàng 
CREATE TABLE Customers (
	customer_id VARCHAR(20) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(50) NOT NULL UNIQUE,
    customer_sex VARCHAR(20) NOT NULL CHECK(customer_sex IN ('Male', 'Female')),
    date_of_birth DATE NOT NULL
);
-- bảng danh mục
CREATE TABLE Categorys (
	category_id VARCHAR(20) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);
-- bảng sản phẩm 
CREATE TABLE Products (
	products_id VARCHAR(20) PRIMARY KEY,
    producst_name VARCHAR(20) NOT NULL,
    producst_price DECIMAL(12,2) NOT NULL CHECK (producst_price > 0),
    category_id VARCHAR(20) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Categorys(category_id)
);
-- bảng đơn hàng
CREATE TABLE Orders (
	order_id VARCHAR(20) PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id VARCHAR(20) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);
-- bảng lưu chi tiết đơn hàng (bảng trung gian)
CREATE TABLE Order_Details (
	order_id VARCHAR(20) NOT NULL,
    products_id VARCHAR(20) NOT NULL,
	quantity INT NOT NULL CHECK (quantity >= 0),
    unit_price DECIMAL(18,2) NOT NULL CHECK(unit_price >= 0),
    PRIMARY KEY (order_id, products_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (products_id) REFERENCES Products(products_id)
);
-- thêm 5 bản ghi hợp lệ cho mỗi bảng
INSERT INTO Customers (customer_id, customer_name, customer_email, customer_sex, date_of_birth )
VALUES
('C01', 'Nguyen Van A', 'a@gmail.com', 'Male', '2000-05-10'),
('C02', 'Tran Thi B', 'b@gmail.com', 'Female', '1999-08-21'),
('C03', 'Le Van C', 'c@gmail.com', 'Male', '2001-03-15'),
('C04', 'Pham Thi D', 'd@gmail.com', 'Female', '1998-12-01'),
('C05', 'Hoang Van E', 'e@gmail.com', 'Male', '2002-07-07');
INSERT INTO Categorys (category_id, category_name)
VALUES 
('CAT01', 'Điện thoại'),
('CAT02', 'Laptop'),
('CAT03', 'Phụ kiện'),
('CAT04', 'Tablet'),
('CAT05', 'Đồng hồ');
INSERT INTO Products 
VALUES 
('P01', 'iPhone 13', 15000000, 'CAT01'),
('P02', 'Samsung S22', 14000000, 'CAT01'),
('P03', 'Macbook Air', 25000000, 'CAT02'),
('P04', 'Tai nghe Sony', 2000000, 'CAT03'),
('P05', 'iPad Gen 9', 10000000, 'CAT04');
INSERT INTO Orders
VALUES 
('O01', '2024-01-10', 'C01'),
('O02', '2024-02-15', 'C02'),
('O03', '2024-03-20', 'C03'),
('O04', '2024-04-05', 'C04'),
('O05', '2024-05-12', 'C05');
INSERT INTO Order_Details 
VALUES
('O01', 'P01', 1, 15000000),
('O01', 'P04', 2, 2000000),
('O02', 'P02', 1, 14000000),
('O02', 'P05', 1, 10000000),
('O03', 'P03', 1, 25000000),	
('O04', 'P04', 3, 2000000),
('O05', 'P01', 1, 15000000),
('O05', 'P05', 2, 10000000);

-- cập nhật dữ liệu
-- Cập nhật giá bán cho một sản phẩm.
-- B1: kiểm tra sản phẩm cập nhật giá có trong bảng products không
SELECT *
FROM Products
WHERE products_id = 'P01';
-- B2: viết lệnh update tại id mình muốn cập nhật
UPDATE Products
SET producst_price = 18000000
WHERE products_id = 'P01';
-- Cập nhật email cho một khách hàng.
-- B1: kiểm tra id cần cập nhật email có trong bảng Customers không
SELECT * 
FROM Customers
WHERE customer_id = 'C01';
-- B2: cập nhật email tại vị trí id bảng đó 
UPDATE Customers
SET customer_email = 'vana@gmail.com'
WHERE customer_id = 'C01';

-- Xóa dữ liệu
-- Xóa một bản ghi chi tiết đơn hàng không hợp lệ (hoặc một đơn hàng bị hủy).
-- B1: xem có Id tồn tại ở con không (Order_Details)
SELECT * 
FROM Order_Details
WHERE order_id = 'O01';
-- B2: xóa con trước rồi đến cha
DELETE 
FROM Order_Details 
WHERE order_id = 'O01';

DELETE 
FROM Orders
WHERE order_id = 'O01';

-- Truy vấn dữ liệu 
-- Lấy danh sách khách hàng gồm họ tên, email và sử dụng câu lệnh CASE để hiển thị giới tính dưới dạng văn bản ('Nam' hoặc 'Nữ'). Sử dụng AS để đặt lại tên cột.
SELECT  customer_name, customer_email,
CASE 
	WHEN customer_sex = 'Male' THEN 'Nam'
    WHEN customer_sex = 'Female' THEN 'Nữ'
    ELSE 'Khác'
END AS 'Giới tính'
FROM Customers;
-- Lấy thông tin 3 khách hàng trẻ tuổi nhất: Sử dụng hàm YEAR() và NOW() để tính tuổi, kết hợp mệnh đề ORDER BY và LIMIT.
 SELECT customer_name,
		date_of_birth,
        YEAR(NOW()) - YEAR(date_of_birth) AS age
 FROM Customers
 ORDER BY age ASC
 LIMIT 3;
 -- Hiển thị danh sách tất cả các đơn hàng kèm theo tên khách hàng tương ứng (Sử dụng INNER JOIN).
 SELECT order_id, order_date, customer_name
 FROM Orders
 INNER JOIN Customers 
 ON Customers.customer_id = Orders.customer_id;
 -- Đếm số lượng sản phẩm theo từng danh mục. Sử dụng GROUP BY và HAVING để chỉ hiển thị các danh mục có từ 2 sản phẩm trở lên.
SELECT Categorys.category_id, Categorys.category_name, COUNT(products_id) AS total_products
FROM Categorys
INNER JOIN Products 
ON Products.category_id = Categorys.category_id
GROUP BY Categorys.category_id, Categorys.category_name
HAVING total_products >= 2;
-- (Scalar Subquery) Lấy danh sách các sản phẩm có giá lớn hơn giá trị trung bình (AVG) của tất cả các sản phẩm trong cửa hàng.
SELECT products_id, producst_name, producst_price
FROM Products
WHERE producst_price > (SELECT AVG(producst_price) AS avg_product_price
						FROM Products);
-- (Column Subquery) Lấy danh sách thông tin các khách hàng chưa từng đặt bất kỳ đơn hàng nào (Sử dụng toán tử NOT IN kết hợp truy vấn lồng).
SELECT customer_id, customer_name
FROM Customers
WHERE customer_id NOT IN (SELECT DISTINCT customer_id 
					FROM Orders);
-- (Subquery với hàm tổng hợp) Tìm các phòng ban/danh mục có tổng doanh thu lớn hơn 120% doanh thu trung bình của toàn bộ cửa hàng.
SELECT t.category_id, t.total_revenue
FROM (
    SELECT p.category_id,
           SUM(od.quantity * od.unit_price) AS total_revenue
    FROM order_details od
    JOIN products p ON od.products_id = p.products_id
    GROUP BY p.category_id
) t
WHERE t.total_revenue > (
    SELECT AVG(sub.total_rev) * 1.2
    FROM (
        SELECT SUM(quantity * unit_price) AS total_rev
        FROM order_details
        GROUP BY order_id
    ) sub
);
-- 
SELECT p.products_id, p.producst_name, p.category_id, p.producst_price
FROM products p
WHERE p.producst_price = (
    SELECT MAX(p2.producst_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
);
SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE order_id IN (
        SELECT order_id
        FROM order_details
        WHERE products_id IN (  
            SELECT products_id
            FROM products
            WHERE category_id IN (
                SELECT category_id
                FROM Categorys
                WHERE category_name = 'Điện thoại'
            )
        )
    )
);


