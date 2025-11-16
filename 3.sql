--3
/*

Create the following tables for a Library Management System.
Book: consisting of fields accession-no, title, publisher, author, date-of-purchase, date-of-publishing, status
Status can be "issued", "present in the Library", "reference", "cannot be issued".
Write SQL Queries for the following.
(a) List out the total number of copies of each book in the library.
(b) List out the total number of reference copies for each book in the Library.
(c) For each book in the Library obtain a count of the total number of issued copies, number copies existing at present in the library and the number of reference copies.
(d) List out the details of various books of each publisher with status of the books set to "cannot be issued".
(e) List out the details of the books which are new arrivals. The books which are purchased during the last 6 months are categorized as new arrivals.
(f) List out the details of each famous book. Each Famous book should be purchased within 1 year of its date-of-publishing and the number of total copies is more than 10.

*/


-- Create Book table

-- order of execution: SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT

CREATE TABLE Book (
    accession_no INT PRIMARY KEY,
    title VARCHAR(255),
    publisher VARCHAR(255),
    author VARCHAR(255),
    date_of_purchase DATE,
    date_of_publishing DATE,
    status VARCHAR(50) CHECK (status IN ('issued', 'present in the Library', 'reference', 'cannot be issued'))
);



-- Insert sample data
INSERT INTO Book VALUES
(101, 'The Great Gatsby', 'Penguin', 'F. Scott Fitzgerald', '2023-01-15', '1925-04-10', 'issued'),
(102, 'The Great Gatsby', 'Penguin', 'F. Scott Fitzgerald', '2023-01-15', '1925-04-10', 'present in the Library'),
(103, 'The Great Gatsby', 'Penguin', 'F. Scott Fitzgerald', '2023-01-15', '1925-04-10', 'reference'),
(104, '1984', 'HarperCollins', 'George Orwell', '2023-06-01', '1949-06-08', 'cannot be issued'),
(105, '1984', 'HarperCollins', 'George Orwell', '2023-06-01', '1949-06-08', 'issued'),
(106, 'To Kill a Mockingbird', 'Penguin', 'Harper Lee', '2023-03-10', '1960-07-11', 'present in the Library'),
(107, 'To Kill a Mockingbird', 'Penguin', 'Harper Lee', '2023-03-10', '1960-07-11', 'issued'),
(108, 'The Catcher in the Rye', 'Little Brown', 'J.D. Salinger', '2022-12-05', '1951-07-16', 'reference'),
(109, 'The Hobbit', 'HarperCollins', 'J.R.R. Tolkien', '2023-05-20', '1937-09-21', 'cannot be issued'),
(110, 'The Hobbit', 'HarperCollins', 'J.R.R. Tolkien', '2023-05-20', '1937-09-21', 'present in the Library'),
(111, 'Famous Book', 'Best Publisher', 'Famous Author', '2023-01-01', '2022-12-01', 'present in the Library'),
(112, 'Famous Book', 'Best Publisher', 'Famous Author', '2023-01-01', '2022-12-01', 'issued');


--a
select title, count(title) as total_copies from Book group by title;


--b
SELECT title, author, COUNT(*) AS reference_copies
FROM Book WHERE status = 'reference' GROUP BY title, author;

--c
select count(*) as total_copies, sum(case when status="issued" then 1 else 0 end) as issued_copies, sum(case when status="reference" then 1 else 0
 end) as reference_copies from Book;

--d
select * from Book where status = 'cannot be issued';

--e
select * from Book where date_of_purchase <= date_sub(curdate(),interval '6' month);


--f

select title, count(*) as total_copies from Book where date_of_purchase >= date_sub(curdate(),interval 1 year) group by title having total_copies>10;


