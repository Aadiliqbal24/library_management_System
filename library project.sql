CREATE DATABASE library;
USE library;
create table branch(
           branch_id VARCHAR(10) PRIMARY KEY,
		   manager_id VARCHAR(10),
		   branch_address VARCHAR(30),
		   contact_no VARCHAR(15)
);
create table employees(
            emp_id VARCHAR(10) PRIMARY KEY,
            emp_name VARCHAR(30),
            position VARCHAR(30),
            salary DECIMAL(10,2),
            branch_id VARCHAR(10),
            FOREIGN KEY (branch_id) REFERENCES  branch(branch_id)
);
create table books(
            isbn VARCHAR(50) PRIMARY KEY,
            book_title VARCHAR(80),
            category VARCHAR(30),
            rental_price DECIMAL(10,2),
            status VARCHAR(10),
            author VARCHAR(30),
            publisher VARCHAR(30)
);
CREATE TABLE members
(
            member_id VARCHAR(10) PRIMARY KEY,
            member_name VARCHAR(30),
            member_address VARCHAR(30),
            reg_date DATE
);
CREATE TABLE issued_status
(
            issued_id VARCHAR(10) PRIMARY KEY,
            issued_member_id VARCHAR(30),
            issued_book_name VARCHAR(80),
            issued_date DATE,
            issued_book_isbn VARCHAR(50),
            issued_emp_id VARCHAR(10),
            FOREIGN KEY (issued_member_id) REFERENCES members(member_id),
            FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id),
            FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn) 
);
CREATE TABLE return_status
(
            return_id VARCHAR(10) PRIMARY KEY,
            issued_id VARCHAR(30),
            return_book_name VARCHAR(80),
            return_date DATE,
            return_book_isbn VARCHAR(50),
            FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);
select * from branch;
select * from employees;
select * from books;
select * from members;
select * from issued_status;
select * from return_status;

insert into books values('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
SELECT * FROM books;
update members set member_address='125 Oak St' WHERE member_id = 'C103';
select * from members;
delete from issued_status where issued_id='IS121';
select * from issued_status;
select * from issued_status where issued_emp_id='E101';
select issued_emp_id,count(*) from issued_status
group by issued_emp_id 
having count(*)>1;
create table book_issued_cnt AS
select b.isbn, b.book_title, COUNT(ist.issued_id) AS issue_count
from issued_status ist
inner join books b on ist.issued_book_isbn = b.isbn
group by b.isbn, b.book_title;
select * from book_issued_cnt;
SELECT * FROM books
WHERE category = 'Classic';
SELECT b.category,SUM(b.rental_price),COUNT(*)
FROM issued_status ist JOIN
books b
ON b.isbn = ist.issued_book_isbn
GROUP BY b.category;
select e.emp_id,e.emp_name,e.position,e.salary,b.*,e1.emp_name
from employees e 
join branch b on e.branch_id=b.branch_id
join employees e1 on b.manager_id=e1.emp_id;
CREATE TABLE expensive_books AS
SELECT * FROM books
WHERE rental_price > 7.00;
SELECT * FROM issued_status ist
LEFT JOIN
return_status rs
ON rs.issued_id = ist.issued_id
WHERE rs.return_id IS NULL;
SELECT 
    ist.issued_member_id,
    m.member_name,
    bk.book_title,
    ist.issued_date,
    -- rs.return_date,
    CURRENT_DATE - ist.issued_date as over_dues_days
FROM issued_status as ist
JOIN 
members as m
    ON m.member_id = ist.issued_member_id
JOIN 
books as bk
ON bk.isbn = ist.issued_book_isbn
LEFT JOIN 
return_status as rs
ON rs.issued_id = ist.issued_id
WHERE 
    rs.return_date IS NULL
    AND
    (CURRENT_DATE - ist.issued_date) > 30
ORDER BY 1;
CREATE TABLE branch_reports
AS
SELECT 
    b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) as number_book_issued,
    COUNT(rs.return_id) as number_of_book_return,
    SUM(bk.rental_price) as total_revenue
FROM issued_status as ist
JOIN 
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN
branch as b
ON e.branch_id = b.branch_id
LEFT JOIN
return_status as rs
ON rs.issued_id = ist.issued_id
JOIN 
books as bk
ON ist.issued_book_isbn = bk.isbn
GROUP BY 1, 2;

SELECT * FROM branch_reports;
SELECT 
    e.emp_name,
    b.*,
    COUNT(ist.issued_id) as no_book_issued
FROM issued_status as ist
JOIN
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN
branch as b
ON e.branch_id = b.branch_id
GROUP BY 1, 2;
