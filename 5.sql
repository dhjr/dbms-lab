
/*
5. Create the following tables.
Book (accession-no, title, publisher, year, date-of-purchase, status) Member(member-id, name, number-of-books-issued, max-limit)
Books- issue(accession-no, member-id,date-of-issue)
Generate SQL Queries for the following.
(a) List all those books which are due from the students. A Book is considered as Due if it has been issued 15 days back and not yet returned.
(b) List all members who cannot be issued any more books.
(c) List the details of the book which is taken by the maximum number of members and the book which is taken by the least number of members.
(d) List the details of the book which is taken by every member and the one that is not yet issued.
*/

-- Create Tables
CREATE TABLE Book (
    accession_no INT PRIMARY KEY,
    title VARCHAR(100),
    publisher VARCHAR(50),
    year INT,
    date_of_purchase DATE,
    status VARCHAR(20) CHECK (status IN ('Available', 'Issued'))
);

CREATE TABLE Member (
    member_id INT PRIMARY KEY,
    name VARCHAR(50),
    number_of_books_issued INT,
    max_limit INT
);

CREATE TABLE Books_issue (
    accession_no INT,
    member_id INT,
    date_of_issue DATE,
    PRIMARY KEY (accession_no, member_id),
    FOREIGN KEY (accession_no) REFERENCES Book(accession_no),
    FOREIGN KEY (member_id) REFERENCES Member(member_id)
);

-- Insert Data
INSERT INTO Book (accession_no, title, publisher, year, date_of_purchase, status) VALUES
(1, 'Database Systems', 'Tech Pub', 2020, '2020-01-15', 'Issued'),
(2, 'Algorithms', 'CS Pub', 2019, '2019-03-10', 'Available'),
(3, 'Machine Learning', 'AI Press', 2021, '2021-02-20', 'Issued'),
(4, 'Computer Networks', 'Net Pub', 2018, '2018-05-15', 'Issued'),
(5, 'Operating Systems', 'OS Press', 2020, '2020-07-01', 'Available'),
(6, 'Data Structures', 'CS Pub', 2017, '2017-08-12', 'Issued');

INSERT INTO `Member` (member_id, name, number_of_books_issued, max_limit) VALUES
(101, 'John Doe', 3, 3),  -- Cannot borrow more books (at max limit)
(102, 'Jane Smith', 2, 4),
(103, 'Bob Johnson', 1, 2),
(104, 'Alice Brown', 0, 3);

INSERT INTO Books_issue (accession_no, member_id, date_of_issue) VALUES
(1, 101, DATE_SUB(CURDATE(), INTERVAL 20 DAY)),  -- Due book (issued 20 days ago)
(3, 102, DATE_SUB(CURDATE(), INTERVAL 10 DAY)),  -- Not due (issued 10 days ago)
(4, 101, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),   -- Not due
(6, 101, DATE_SUB(CURDATE(), INTERVAL 25 DAY)),  -- Due book (issued 25 days ago)
(1, 102, DATE_SUB(CURDATE(), INTERVAL 18 DAY)),  -- Due book (issued 18 days ago)
(1, 103, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),  -- Not due
(2, 102, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),   -- Not due
(3, 101, DATE_SUB(CURDATE(), INTERVAL 22 DAY)),  -- Due book (issued 22 days ago)
(6, 104, DATE_SUB(CURDATE(), INTERVAL 16 DAY));  -- Due book (issued 16 days ago)

--a
select b.title from Book b join Books_issue bi on b.accession_no = bi.accession_no where  b.status = 'Issued' and
bi.date_of_issue <= date_sub(curdate(),interval 15 day);

--b
select name from Member where number_of_books_issued >= max_limit;

--c

with BookIssueCounts as (
select accession_no, count(*) as issue_count from Books_issue group by accession_no
)

select b.* from Book b join BookIssueCounts bic on b.accession_no = bic.accession_no where bic.issue_count = (select max(issue_count) from BookIssueCounts) or bic.issue_count = (select min(issue_count) from BookIssueCounts);

--d

