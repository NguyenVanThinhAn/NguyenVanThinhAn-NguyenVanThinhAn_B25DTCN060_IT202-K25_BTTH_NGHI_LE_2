SET SQL_SAFE_UPDATES = 0; -- Tắt safe mode
DROP DATABASE IF EXISTS mini_mart; -- Có thể ctrl + shift + enter test nhanh
CREATE DATABASE mini_mart;

USE mini_mart;

CREATE TABLE customers(
	id varchar(5) primary key,
    full_name varchar(100) not null,
    phone varchar(15) not null unique,
    address varchar(255) not null,
    customer_type varchar(10) not null CHECK(customer_type IN ('Normal', 'VIP'))
);

CREATE TABLE products(
	id int primary key not null auto_increment,
    product_name varchar(50) not null,
    category varchar(20) not null,
    price decimal(10,2) not null,
    stock int not null
);

CREATE TABLE orders(
	id int primary key not null auto_increment,
    customer_id varchar(5) not null,
    order_date date not null,
    status varchar(20) not null CHECK(status IN ('completed', 'cancelled')),
    FOREIGN KEY(customer_id) REFERENCES customers(id)
);

CREATE TABLE order_details(
	id int primary key not null auto_increment,
    order_id int not null,
    product_id int not null,
    quantity int not null,
    total_price decimal(10,2) not null,
    FOREIGN KEY(order_id) REFERENCES orders(id),
    FOREIGN KEY(product_id) REFERENCES products(id)
);

INSERT INTO customers
VALUES
("C001","Nguyen Anh Tu","0987654321","Hanoi","VIP"),
("C002","Tran Thi Mai","0987654322","Ho Chi Minh","VIP"),
("C003","Le Minh Hoang","0987654323","Danang","Normal"),
("C004","Pham Hoang Nam","0987654324","Hue","Normal"),
("C005","Vu Minh Thu","0987654325","Hai Phong","Normal"),
("C006","Dao Van Binh","0987654326","Can Tho","Normal"), -- Chưa từng mua hàng
("C007","Bui Thi Hoa","0987654327","Quang Ninh","VIP"); -- Chưa từng mua hàng

INSERT INTO products (product_name, category, price, stock)
VALUES
("Laptop Dell","Electronics",15000.00,10), -- ID = 1
("iPhone 15","Electronics",20000.00,5),    -- ID = 2
("T-Shirt","Clothing",200.00,50),          -- ID = 3
("Running Shoes","Clothing",1500.00,20),   -- ID = 4
("Apple","Food",10.00,100),                -- ID = 5
("Bread","Food",5.00,50),                  -- ID = 6
("Milk","Food",15.00,0),                   -- ID = 7 (Cố tình để stock = 0)
("TV Samsung","Electronics",10000.00,10),  -- ID = 8
("Jacket","Clothing",500.00,25),           -- ID = 9
("Banana","Food",8.00,200);                -- ID = 10

INSERT INTO orders (customer_id, order_date, status)
VALUES
("C001","2025-06-01","completed"),
("C002","2025-06-02","completed"),
("C003","2025-06-03","completed"),
("C004","2025-06-04","cancelled"), -- Trạng thái cancelled
("C005","2025-06-05","completed");

INSERT INTO order_details (order_id, product_id, quantity, total_price)
VALUES
-- Đơn hàng 1: Chứa 3 sản phẩm khác nhau
(1,1,2,30000.00),
(1,2,1,20000.00),
(1,3,5,1000.00),
-- Đơn hàng 2: Chứa 2 sản phẩm khác nhau
(2,4,1,1500.00),
(2,5,10,100.00),
-- Đơn hàng 3: Chứa 2 sản phẩm khác nhau
(3,8,1,10000.00),
(3,9,2,1000.00),
-- Đơn hàng 4: Chứa 2 sản phẩm khác nhau
(4,10,5,40.00),
(4,3,2,400.00),
-- Đơn hàng 5: Chứa 3 sản phẩm khác nhau
(5,6,4,20.00),
(5,1,1,15000.00),
(5,4,2,3000.00);

-- sửa (Yêu cầu đề bài: Khách hàng vừa mua mất 5 sản phẩm có ID = 1)
UPDATE products SET stock = stock - 5 WHERE id = 1;

-- xóa (Bổ sung theo format cũ)
DELETE FROM order_details WHERE order_id = 4;
DELETE FROM orders WHERE status = 'cancelled';

-- Hiển thị (Bổ sung theo format cũ)
SELECT id,product_name,price FROM products WHERE category = "Electronics" AND price > 10000;
SELECT full_name,phone,address FROM customers WHERE full_name LIKE "Nguyen%";
SELECT id,order_date,status FROM orders ORDER BY order_date DESC;
SELECT * FROM products LIMIT 3 OFFSET 2;


-- Lấy danh sách các sản phẩm thuộc danh mục 'Nước giải khát' có giá bán từ 10.000đ đến 50.000đ và vẫn còn hàng trong kho.
SELECT * FROM products 
WHERE category = 'Nước giải khát' 
  AND price BETWEEN 10000 AND 50000 
  AND stock > 0;

-- Tìm những khách hàng có họ là "Nguyễn" HOẶC địa chỉ ở "Hà Nội".
SELECT * FROM customers 
WHERE full_name LIKE 'Nguyen%' 
   OR address LIKE '%Hanoi%' 
   OR address LIKE '%Hà Nội%';

-- In ra danh sách tổng quan Đơn hàng gồm: Mã Đơn, Ngày Mua, Trạng thái và Tên Khách Hàng. Sắp xếp kết quả theo ngày mua mới nhất lên đầu.
SELECT o.id AS Ma_Don, o.order_date AS Ngay_Mua, o.status AS Trang_Thai, c.full_name AS Ten_Khach_Hang
FROM orders o
JOIN customers c ON o.customer_id = c.id
ORDER BY o.order_date DESC;

-- Một khách hàng gọi lên tổng đài hỏi về chi tiết hóa đơn. Hãy in ra biên lai gồm: Tên khách hàng, Ngày mua, Tên sản phẩm, Số lượng mua, Đơn giá.
SELECT c.full_name AS Ten_Khach_Hang, o.order_date AS Ngay_Mua, p.product_name AS Ten_San_Pham, od.quantity AS So_Luong_Mua, p.price AS Don_Gia
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
JOIN products p ON od.product_id = p.id;

-- Phòng Marketing cần danh sách những khách hàng chưa từng mua bất kỳ đơn hàng nào để gửi mã giảm giá kích cầu. Lấy ra thông tin của họ. 
SELECT c.* FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;


-- Tính tổng số tiền thu được từ siêu thị (Chỉ tính các đơn có trạng thái 'completed').
SELECT SUM(od.total_price) AS Tong_Tien_Thu_Duoc
FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.status = 'completed';

-- Thống kê xem mỗi danh mục sản phẩm đang có bao nhiêu mặt hàng và giá trung bình của danh mục đó.
SELECT category AS Ten_Danh_Muc, COUNT(id) AS So_Luong_SP, AVG(price) AS Gia_Trung_Binh
FROM products
GROUP BY category;

-- Tìm những Khách hàng đã chi tổng cộng trên 500.000đ (Chỉ tính đơn có trạng thái 'completed'). In ra Tên khách và Tổng tiền đã chi.
SELECT c.full_name AS Ten_Khach, SUM(od.total_price) AS Tong_Tien_Da_Chi
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
WHERE o.status = 'completed'
GROUP BY c.id, c.full_name
HAVING SUM(od.total_price) > 500000;

-- Tìm những sản phẩm có giá bán cao hơn mức giá bán trung bình của toàn bộ siêu thị.
SELECT * FROM products 
WHERE price > (SELECT AVG(price) FROM products);