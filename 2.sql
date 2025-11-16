--2
/*
1. Create the following two tables:
College consisting of college-code, college-name, address
Faculty consisting of fields College-code, faculty-code, faculty-name, qualification, experience (in no. of years), department, address.
The field college-code is foreign key.
Generate Queries for the following.
(a) List all faulty members of a specified college whose experience is greater than or equal to 10 years. (b) List all Faculty Members of a specified college who have at least 10 years of experience but not having M.Tech Degree.
(c) List out the Faculty of a specified college department wise in non decreasing order of their seniority. (d) List out the Names of the Colleges having more than a specified number of faculty members.
(e) List out the names of the colleges having the least number of faculties and the largest number of faculty.

*/

create table college(college_code varchar(10) primary key, college_name varchar(50),address varchar(50));

create table faculty(college_code varchar(10), faculty_code varchar(10) primary key, faculty_name varchar(50),qualification varchar(30), experience int, department varchar(20),address varchar(50));

alter table faculty add constraint foreignKey foreign key(college_code) references college(college_code);

INSERT INTO college VALUES ('C01', 'Tech University', 'Delhi'), ('C02', 'Science Institute', 'Mumbai'), ('C03', 'Engineering College', 'Bangalore');


INSERT INTO faculty VALUES
-- College C01 (Tech University)
('C01', 'F01', 'Alice', 'PhD', 12, 'Computer Science', 'Delhi'),
('C01', 'F02', 'Bob', 'M.Tech', 15, 'Electronics', 'Delhi'),
('C01', 'F03', 'Charlie', 'B.Tech', 11, 'Computer Science', 'Delhi'),
('C01', 'F04', 'David', 'M.Sc', 8, 'Mathematics', 'Delhi'),

-- College C02 (Science Institute)
('C02', 'F05', 'Eve', 'M.Tech', 9, 'Physics', 'Mumbai'),
('C02', 'F06', 'Frank', 'M.Sc', 10, 'Chemistry', 'Mumbai'),
('C02', 'F07', 'Grace', 'B.Tech', 14, 'Physics', 'Mumbai'),

-- College C03 (Engineering College)
('C03', 'F08', 'Heidi', 'PhD', 20, 'Mechanical', 'Bangalore'),
('C03', 'F09', 'Ivan', 'M.Tech', 7, 'Civil', 'Bangalore');


--a
select faculty_code, faculty_name from faculty where experience>=10 and college_code = 'C01';

--b
SELECT faculty_code, faculty_name
FROM faculty
WHERE college_code = 'C01'
  AND experience >= 10
  AND qualification <> 'M.Tech';

--c
SELECT faculty_code, faculty_name, department, experience
FROM faculty
WHERE college_code = 'C01'
ORDER BY department, experience ASC;


--c

SELECT c.college_name, COUNT(f.faculty_code) AS num_faculties
FROM college c
JOIN faculty f ON c.college_code = f.college_code
GROUP BY c.college_name
HAVING COUNT(f.faculty_code) > 2;


--e

select max(num) as max_faculty, min(num) as min_faculty from (select count(*) as num from faculty group by college_code) as sub;

