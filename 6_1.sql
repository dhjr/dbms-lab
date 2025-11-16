/*

6. Create the following tables. Branch(branch-id, branch-name, branch-city)
Customer(customer-id, customer-name, customer-city) Savings(customer-id, branch-id, Saving-accno, balance)
Loan (customer-id, branch-id, loan-accno, balance)
Generate the Queries for the following.
(a) List out the details of the customers who live in the same city as they have savings or loan account.
(b) List out the customers who have an account in a given branch-city.
(c) List out the customers who have an account in more than one branch.
(d) List out details of the customer who have
i. neither a saving account but a loan
ii. neither a loan but has a saving account.
iii. having both loan and saving.
(e) List the names of the customers who have no saving at all but having loan in more than two branches. (f) For each branch produce a list of the total number of customers, total number of customers with loan only, total number of customers with saving only and the total number of customers with both loan and saving.
(g) Find the details of the branch which has issued max amount of loan.
(h) Find the details of the branch which has not yet issued any loan at all.
(i) For each customer produce a list consisting of the total saving balance, loan balance for those branches where he has either a loan or a saving account or both.




*/


-- Drop tables if they exist
DROP TABLE IF EXISTS Savings;
DROP TABLE IF EXISTS Loan;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Branch;

-- Create Branch table
CREATE TABLE Branch (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(50),
    branch_city VARCHAR(50)
);

-- Create Customer table
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    customer_city VARCHAR(50)
);

-- Create Savings table
CREATE TABLE Savings (
    customer_id INT,
    branch_id INT,
    saving_accno INT,
    balance DECIMAL(10,2),
    PRIMARY KEY (saving_accno),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id)
);

-- Create Loan table
CREATE TABLE Loan (
    customer_id INT,
    branch_id INT,
    loan_accno INT,
    balance DECIMAL(10,2),
    PRIMARY KEY (loan_accno),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id)
);

-- Insert sample data into Branch
INSERT INTO Branch VALUES
(1, 'MainBranch', 'NewYork'),
(2, 'CityBranch', 'LosAngeles'),
(3, 'MetroBranch', 'Chicago'),
(4, 'TownBranch', 'Houston');

-- Insert sample data into Customer
INSERT INTO Customer VALUES
(101, 'Alice', 'NewYork'),
(102, 'Bob', 'LosAngeles'),
(103, 'Charlie', 'Chicago'),
(104, 'David', 'Houston'),
(105, 'Eva', 'NewYork'),
(106, 'Frank', 'Chicago');

-- Insert sample data into Savings
INSERT INTO Savings VALUES
(101, 1, 201, 5000),
(102, 2, 202, 3000),
(103, 3, 203, 7000),
(105, 1, 204, 2000);

-- Extra row so Alice has savings in 2 branches → ensures (c) returns non-empty
INSERT INTO Savings VALUES (101, 2, 205, 4000);

-- Insert sample data into Loan
INSERT INTO Loan VALUES
(101, 1, 301, 10000),
(102, 2, 302, 5000),
(103, 3, 303, 2000),
(104, 2, 304, 8000),
(106, 3, 305, 6000);

-- Extra rows so Frank has loans in 3 branches but no savings → ensures (e) returns non-empty
INSERT INTO Loan VALUES (106, 1, 306, 3000);
INSERT INTO Loan VALUES (106, 2, 307, 2500);

-- (a) Customers who live in the same city as their branch (savings or loan)
SELECT DISTINCT c.*
FROM Customer c
JOIN Savings s ON c.customer_id = s.customer_id
JOIN Branch b ON s.branch_id = b.branch_id
WHERE c.customer_city = b.branch_city
UNION
SELECT DISTINCT c.*
FROM Customer c
JOIN Loan l ON c.customer_id = l.customer_id
JOIN Branch b ON l.branch_id = b.branch_id
WHERE c.customer_city = b.branch_city;

-- (b) Customers who have an account in a given branch-city (example: Chicago)
SELECT DISTINCT c.*
FROM Customer c
JOIN Savings s ON c.customer_id = s.customer_id
JOIN Branch b ON s.branch_id = b.branch_id
WHERE b.branch_city = 'Chicago'
UNION
SELECT DISTINCT c.*
FROM Customer c
JOIN Loan l ON c.customer_id = l.customer_id
JOIN Branch b ON l.branch_id = b.branch_id
WHERE b.branch_city = 'Chicago';



-- (c) Customers who have an account in more than one branch
SELECT c.customer_id, c.customer_name
FROM Customer c
JOIN (
    SELECT customer_id, COUNT(DISTINCT branch_id) AS branch_count
    FROM (
        SELECT customer_id, branch_id FROM Savings
        UNION
        SELECT customer_id, branch_id FROM Loan
    ) x
    GROUP BY customer_id
    HAVING COUNT(DISTINCT branch_id) > 1
) y ON c.customer_id = y.customer_id;

-- (d) Customers by type of account
-- i. Only loan
SELECT c.* FROM Customer c
WHERE c.customer_id IN (SELECT customer_id FROM Loan)
AND c.customer_id NOT IN (SELECT customer_id FROM Savings);

-- ii. Only savings
SELECT c.* FROM Customer c
WHERE c.customer_id IN (SELECT customer_id FROM Savings)
AND c.customer_id NOT IN (SELECT customer_id FROM Loan);

-- iii. Both savings and loan
SELECT c.* FROM Customer c
WHERE c.customer_id IN (SELECT customer_id FROM Savings)
AND c.customer_id IN (SELECT customer_id FROM Loan);

-- (e) Customers with no saving but loan in more than two branches
SELECT c.customer_id, c.customer_name
FROM Customer c
JOIN Loan l ON c.customer_id = l.customer_id
WHERE c.customer_id NOT IN (SELECT customer_id FROM Savings)
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 2;

-- (f) For each branch: total_customers, loan_only, saving_only, both
SELECT
  b.branch_id,
  b.branch_name,
  COUNT(DISTINCT x.customer_id) AS total_customers,
  SUM(CASE WHEN x.has_loan = 1 AND x.has_saving = 0 THEN 1 ELSE 0 END) AS loan_only,
  SUM(CASE WHEN x.has_saving = 1 AND x.has_loan = 0 THEN 1 ELSE 0 END) AS saving_only,
  SUM(CASE WHEN x.has_saving = 1 AND x.has_loan = 1 THEN 1 ELSE 0 END) AS both_count
FROM Branch b
LEFT JOIN (
  SELECT customer_id, branch_id,
         MAX(has_saving) AS has_saving,
         MAX(has_loan) AS has_loan
  FROM (
    SELECT customer_id, branch_id, 1 AS has_saving, 0 AS has_loan FROM Savings
    UNION ALL
    SELECT customer_id, branch_id, 0, 1 FROM Loan
  ) y
  GROUP BY customer_id, branch_id
) x ON b.branch_id = x.branch_id
GROUP BY b.branch_id, b.branch_name;

-- (g) Branch with max loan
SELECT b.branch_id, b.branch_name, COALESCE(SUM(l.balance),0) AS total_loan
FROM Branch b
LEFT JOIN Loan l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY total_loan DESC
LIMIT 1;

-- (h) Branches with no loan issued
SELECT b.*
FROM Branch b
LEFT JOIN Loan l ON b.branch_id = l.branch_id
WHERE l.branch_id IS NULL;

-- (i) For each customer, total saving and loan balance per branch
SELECT
  c.customer_id,
  c.customer_name,
  b.branch_id,
  b.branch_name,
  COALESCE(SUM(s.balance),0) AS total_saving_balance,
  COALESCE(SUM(l.balance),0) AS total_loan_balance
FROM Customer c
JOIN (
    SELECT customer_id, branch_id FROM Savings
    UNION
    SELECT customer_id, branch_id FROM Loan
) cb ON cb.customer_id = c.customer_id
JOIN Branch b ON b.branch_id = cb.branch_id
LEFT JOIN Savings s ON s.customer_id = c.customer_id AND s.branch_id = b.branch_id
LEFT JOIN Loan l ON l.customer_id = c.customer_id AND l.branch_id = b.branch_id
GROUP BY c.customer_id, c.customer_name, b.branch_id, b.branch_name
ORDER BY c.customer_id, b.branch_id;

