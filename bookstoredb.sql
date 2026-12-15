CREATE DATABASE IF NOT EXISTS bookstore_db;
USE bookstore_db;

CREATE TABLE Authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    country VARCHAR(60) NOT NULL,
    bio VARCHAR(500)
);

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(25),
    city VARCHAR(80) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(200) NOT NULL,
    category VARCHAR(60) NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    stock_qty INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    author_id INT NOT NULL,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (order_status IN ('PENDING', 'CONFIRMED', 'SHIPPED', 'CANCELLED')),
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price > 0),
    UNIQUE (order_id, book_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

INSERT INTO Authors (full_name, country, bio) VALUES
('Cal Newport', 'United States', 'Author on deep work and productivity.'),
('Martin Kleppmann', 'United Kingdom', 'Author on distributed data systems.'),
('Jhumpa Lahiri', 'United States', 'Fiction author and short story writer.'),
('Yuval Noah Harari', 'Israel', 'Historian and non-fiction author.'),
('James Clear', 'United States', 'Author on habits and decision-making.'),
('Arundhati Roy', 'India', 'Novelist and essayist.');

INSERT INTO Customers (full_name, email, phone, city) VALUES
('Aarav Mehta', 'aarav.mehta@gmail.com', '9820111222', 'Mumbai'),
('Diya Nair', 'diya.nair@gmail.com', '9820333444', 'Bengaluru'),
('Rohan Kulkarni', 'rohan.k@gmail.com', '9820555666', 'Pune'),
('Ananya Sharma', 'ananya.sharma@gmail.com', '9820777888', 'Delhi'),
('Kabir Verma', 'kabir.verma@gmail.com', '9820999000', 'Hyderabad'),
('Meera Joshi', 'meera.joshi@egmail.com', '9820123456', 'Mumbai');

INSERT INTO Books (isbn, title, category, price, stock_qty, author_id) VALUES
('978-1455586691', 'Deep Work', 'Productivity', 499.00, 25, 1),
('978-1449373320', 'Designing Data-Intensive Applications', 'Technology', 1850.00, 12, 2),
('978-0395927212', 'Interpreter of Maladies', 'Fiction', 399.00, 30, 3),
('978-0062316097', 'Sapiens', 'History', 599.00, 18, 4),
('978-0735211292', 'Atomic Habits', 'Self-Help', 550.00, 40, 5),
('978-0679457312', 'The God of Small Things', 'Fiction', 450.00, 15, 6),
('978-0593135204', 'Slow Productivity', 'Productivity', 650.00, 10, 1),
('978-0062464316', 'Homo Deus', 'History', 620.00, 8, 4);

INSERT INTO Orders (customer_id, order_date, order_status, total_amount) VALUES
(1, '2026-11-02 10:15:00', 'SHIPPED', 2349.00),
(2, '2026-11-05 14:20:00', 'SHIPPED', 949.00),
(1, '2026-11-10 18:45:00', 'CONFIRMED', 1198.00),
(3, '2026-11-12 09:30:00', 'SHIPPED', 1850.00),
(4, '2026-11-15 16:10:00', 'PENDING', 1000.00),
(5, '2026-11-18 11:05:00', 'CONFIRMED', 1149.00),
(2, '2026-11-21 19:50:00', 'CANCELLED', 450.00),
(6, '2026-11-25 13:25:00', 'SHIPPED', 1650.00),
(3, '2026-12-01 17:40:00', 'CONFIRMED', 998.00),
(1, '2026-12-04 20:00:00', 'PENDING', 650.00);

INSERT INTO Order_Items (order_id, book_id, quantity, unit_price) VALUES
(1, 1, 1, 499.00),
(1, 2, 1, 1850.00),
(2, 3, 1, 399.00),
(2, 5, 1, 550.00),
(3, 4, 2, 599.00),
(4, 2, 1, 1850.00),
(5, 5, 1, 550.00),
(5, 6, 1, 450.00),
(6, 1, 1, 499.00),
(6, 7, 1, 650.00),
(7, 6, 1, 450.00),
(8, 5, 3, 550.00),
(9, 1, 2, 499.00),
(10, 7, 1, 650.00);

INSERT INTO Customers (full_name, email, phone, city)
VALUES ('Siddharth Rao', 'siddharth.rao@gmail.com', '9820444555', 'Chennai');
select * from Customers;
UPDATE Orders
SET order_status = 'CONFIRMED'
WHERE order_id = 5;
select * from Orders;
DELETE FROM Customers
WHERE email = 'siddharth.rao@gmail.com';

select * from customers;
 alter table customers drop created_at;

-- Two invalid operations rejected by constraints
-- 1) CHECK violation: negative stock_qty
INSERT INTO Books (isbn, title, category, price, stock_qty, author_id)
VALUES ('978-9999999999', 'Bad Stock Book', 'Technology', 500.00, -3, 1);
-- 2) FOREIGN KEY violation: fails referential integrity
DELETE FROM Customers
WHERE customer_id = 1;

-- 12 sql queries

select b.title, a.full_name as 'author',b.stock_qty from books b join authors a on b.author_id=a.author_id where stock_qty<20;

select c.customer_id,c.full_name, count( distinct b.category) as 'distinct categories', sum(oi.quantity) as 'total quantity'
 from customers c join orders o on c.customer_id=o.customer_id join order_items oi on o.order_id=oi.order_id 
join books b on b.book_id=oi.book_id where o.order_status not in ('cancelled') group by c.customer_id, c.full_name having 
count(distinct b.category)>=2;

select b.title from Books b WHERE b.book_id not in (select oi.book_id from Order_Items oi join Orders o on oi.order_id = o.order_id
join Customers c on o.customer_id = c.customer_id where c.city = 'Mumbai');

select oi.order_item_id,o.order_id, b.title, oi.unit_price from order_items oi join books b on oi.book_id=b.book_id 
join orders o on oi.order_id=o.order_id where unit_price>(select avg(unit_price) from order_items ) 
group by oi.order_item_id,o.order_id, b.title, oi.unit_price;


select b.book_id, b.title, oi.order_item_id, oi.quantity from books b left join order_items oi on b.book_id=oi.book_id;

select book_id,isbn,title,category,price,stock_qty from Books where category in ('History', 'Technology', 'Self-Help')
and price between 500.00 and 2000.00 and stock_qty between 10 and 100 and (title like '%e%' or isbn like '978-%')
order by price desc, title asc;

 select order_id, total_amount, order_status, order_date from orders where (order_status 
 like 'S%' or order_status like 'C%') and total_amount between 400.00 and 2500.00 and order_status in ('SHIPPED', 'CONFIRMED', 'PENDING')
  and order_date between '2025-01-01' and '2026-12-31';

select order_item_id, quantity,  unit_price from order_items where order_item_id between 1 and 12 and quantity in (1,2,3,5) and
  unit_price between 400.00 and 2000.00;

select c.customer_id, c.full_name, count(distinct oi.order_id) as 'distinct_orders',sum(oi.quantity*oi.unit_price) as 'total_spend' from customers c
join orders o on c.customer_id=o.customer_id join order_items oi on o.order_id=oi.order_id where o.order_status not in ('cancelled') 
group by c.customer_id, c.full_name having distinct_orders>=2 and total_spend>1500.00;

select b.category,sum(oi.quantity) as units_sold, avg(b.price) as average_selling_price, sum(oi.quantity*oi.unit_price) as gross_revenue from books b
join order_items oi on b.book_id=oi.book_id group by b.category ;

select c.full_name,count(o.order_id) as total_orders,SUM(o.total_amount) AS total_spent, AVG(o.total_amount) AS avg_order_value
from customers c join orders o on c.customer_id = o.customer_id where o.order_status = 'CONFIRMED' group by c.customer_id, c.full_name
having SUM(o.total_amount) > 1000.00 order by total_spent desc;

select b.book_id,b.title,count(oi.order_item_id) as times_ordered,sum(oi.quantity) as total_copies_sold,avg(oi.quantity) as avg_copies_per_line,
sum(oi.quantity * oi.unit_price) as total_book_revenue from books b join order_items oi on b.book_id = oi.book_id
group by b.book_id, b.title having sum(oi.quantity * oi.unit_price) > 1000.00 order by total_book_revenue desc;


select * from orders;
select * from customers;
select * from books;

START TRANSACTION;
-- inserting the order into orders table
INSERT INTO orders (customer_id, order_date, order_status, total_amount)
VALUES (1, '2026-12-14', 'CONFIRMED', 600.00);
-- inserting into order_items table
INSERT INTO order_items (order_id, book_id, quantity, unit_price)
VALUES (LAST_INSERT_ID(), 1, 1, 600.00);
-- updating the value
UPDATE books
SET stock_qty = stock_qty - 1
WHERE book_id = 1
  AND stock_qty >= 1;

-- to save all changes permanently:
COMMIT;


