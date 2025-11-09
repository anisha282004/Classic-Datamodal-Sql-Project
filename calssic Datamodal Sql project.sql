-- Table Creation Scripts 
CREATE DATABASE  bookstore_exams; 
USE bookstore_exam;

 -- Table 1: Authors 
CREATE TABLE authors ( 
author_id INT AUTO_INCREMENT PRIMARY KEY, 
author_name VARCHAR(100) NOT NULL, 
country VARCHAR(50), 
rating DECIMAL(3,2) DEFAULT 4.0 
); 

-- Table 2: Books 
CREATE TABLE books ( 
book_id INT AUTO_INCREMENT PRIMARY KEY, 
title VARCHAR(150) NOT NULL, 
author_id INT, 
genre VARCHAR(50), 
price DECIMAL(10,2), 
stock INT, 
published_year YEAR, 
FOREIGN KEY (author_id) REFERENCES authors(author_id) 
);

 -- Table 3: Customers 
CREATE TABLE customers ( 
customer_id INT AUTO_INCREMENT PRIMARY KEY, 
customer_name VARCHAR(100), 
email VARCHAR(100), 
city VARCHAR(50), 
join_date DATE 
);

 -- Table 4: Orders 
CREATE TABLE orders ( 
order_id INT AUTO_INCREMENT PRIMARY KEY, 
customer_id INT,
book_id INT, 
order_date DATE, 
quantity INT, 
total_amount DECIMAL(10,2), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id), 
FOREIGN KEY (book_id) REFERENCES books(book_id) 
);

-- Insert Sample Data 
-- ➤ Authors (6 records) 
INSERT INTO authors (author_name, country, rating) VALUES 
('J.K. Rowling', 'UK', 4.8), 
('George R.R. Martin', 'USA', 4.7), 
('Agatha Christie', 'UK', 4.5), 
('Chetan Bhagat', 'India', 3.9), 
('Stephen King', 'USA', 4.6), 
('Ruskin Bond', 'India', 4.2); 
-- ➤ Books (10 records) 
INSERT INTO books (title, author_id, genre, price, stock, published_year) 
VALUES 
('Harry Potter', 1, 'Fantasy', 550.00, 50, 2001), 
('Game of Thrones', 2, 'Fantasy', 650.00, 30, 2005), 
('Murder on the Orient Express', 3, 'Mystery', 400.00, 40, 1974), 
('Half Girlfriend', 4, 'Romance', 300.00, 60, 2014), 
('It', 5, 'Horror', 500.00, 25, 1986), 
('The Shining', 5, 'Horror', 480.00, 20, 1977), 
('The Blue Umbrella', 6, 'Children', 250.00, 70, 1980), 
('The Casual Vacancy', 1, 'Drama', 450.00, 35, 2012), 
('The Alchemist', 4, 'Motivation', 350.00, 55, 2010), 
('And Then There Were None', 3, 'Mystery', 420.00, 45, 1939); 
-- ➤ Customers (6 records) 
INSERT INTO customers (customer_name, email, city, join_date) VALUES 
('Amit Sharma', 'amit@example.com', 'Delhi', '2023-01-15'), 
('Priya Patel', 'priya@example.com', 'Mumbai', '2023-03-10'), 
('Ravi Kumar', 'ravi@example.com', 'Chennai', '2023-06-05'), 
('Neha Singh', 'neha@example.com', 'Delhi', '2024-01-12'), 
('John Smith', 'john@example.com', 'New York', '2024-02-18'), 
('Riya Das', 'riya@example.com', 'Kolkata', '2024-06-09'); 
-- ➤ Orders (12 records) 
INSERT INTO orders (customer_id, book_id, order_date, quantity, total_amount) 
VALUES 
(1, 1, '2024-01-10', 1, 550.00), 
(1, 3, '2024-02-05', 2, 800.00), 
(2, 2, '2024-02-15', 1, 650.00), 
(2, 4, '2024-03-12', 1, 300.00), 
(3, 5, '2024-03-20', 1, 500.00), 
(3, 7, '2024-04-10', 2, 500.00), 
(4, 8, '2024-05-11', 1, 450.00), 
(4, 6, '2024-06-02', 1, 480.00), 
(5, 9, '2024-07-08', 3, 1050.00),
(6, 10, '2024-08-01', 1, 420.00), 
(6, 1, '2024-08-20', 1, 550.00), 
(2, 5, '2024-09-05', 2, 1000.00);
-- Q1. (Medium — Data Retrieval, Joins & Aggregation) 
-- Display each customer’s total number of books ordered and total amount spent. 
-- Show only those who spent more than ₹1000 in total.

   
   SELECT 
  c.customer_name, 
  SUM(o.quantity) AS total_books_ordered, 
  SUM(o.total_amount) AS total_amount_spent
FROM 
  customers c
JOIN 
  orders o ON c.customer_id = o.customer_id
GROUP BY 
  c.customer_name
HAVING 
  SUM(o.total_amount) > 1000;

   --------------------------------------------------------------
  --  Q2. (Medium — Multi-table Join & Filtering) 
-- List all books with their author names and total quantity sold so far. 
-- Show only those books which have sold at least 2 copies.

SELECT 
  b.title, 
  a.author_name, 
  SUM(o.quantity) AS total_quantity_sold
FROM 
  books b
  JOIN authors a ON b.author_id = a.author_id
  JOIN orders o ON b.book_id = o.book_id
GROUP BY 
  b.title, 
  a.author_name
HAVING 
  SUM(o.quantity) >= 2;

-------------------------------------------------

-- Q 3. Find the author(s) whose average book price is higher than the overall average book price 
-- across all authors. 

SELECT 
    a.author_name,
    AVG(b.price) AS author_avg_price
FROM 
    authors a
JOIN 
    books b ON a.author_id = b.author_id
GROUP BY 
    a.author_id, a.author_name
HAVING 
    AVG(b.price) > (
        SELECT AVG(price) FROM books
    );
-----------------------------------------------------------------------------------

-- Q4. (Stored Procedure — Insert with Calculated Value) 
Create a stored procedure named place_new_order that: 
 Takes input parameters: 
(p_customer_id INT, p_book_id INT, p_quantity INT) 
 Fetches the book’s price from the books table. 
 Calculates total_amount = price * p_quantity. 
 Inserts a new record into orders table with today’s date. 
 Reduces the stock of that book by the ordered quantity. 


DELIMITER //

CREATE PROCEDURE place_new_order(
  p_customer_id INT, 
  p_book_id INT, 
  p_quantity INT
)
BEGIN
  DECLARE book_price DECIMAL(10, 2);
  DECLARE total_amount DECIMAL(10, 2);

  -- Fetch the book's price
  SELECT price INTO book_price 
  FROM books 
  WHERE book_id = p_book_id;

  -- Check if book exists
  IF book_price IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book not found';
  END IF;

  -- Calculate total amount
  SET total_amount = book_price * p_quantity;

  -- Insert a new record into orders table
  INSERT INTO orders (customer_id, book_id, quantity, total_amount, order_date)
  VALUES (p_customer_id, p_book_id, p_quantity, total_amount, CURDATE());

  -- Reduce the stock of that book
  UPDATE books 
  SET stock = stock - p_quantity 
  WHERE book_id = p_book_id;
END //

DELIMITER ;

-- Assuming we have a book with book_id = 1 and stock > 0
CALL place_new_order(1, 1, 2);

-- Check the orders table
SELECT * FROM orders;
-- Check the updated stock in books table
SELECT book_id, stock FROM books WHERE book_id = 1;



  