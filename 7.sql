/*
7. A student academic system to be maintained in an engineering college should have the following facilities. (a) The system should keep
i. student details(student name, roll no, utyreg no, address, year of admin, year of pass out, branch of study, class teacher, emailid, phone no).
ii. the details of course qualification(total and the grade(first class, second class, distinction)).
iii. the details of project work done by each student (project title, project guide (a faculty from the college), period of implementation of the project, core area).
iv. the faculty details(faculty name, faculty id, emailid, designation, joining date, relieved date). (b) The system must have the facility to give the answers to the following questions.
i. The names, roll no and address of the students who have completed the course under a given branch for each year.
ii. The names and roll nos of the students who completed the course for each year of pass out and for each branch.
iii. The details of projects under taken by the students of a particular branch.
iv. The name of the faculty who guided more than a specified no. of projects in each academic year. v. The branch with highest academic performance, chosen for each academic year.
vi. The details of the students who secured the highest total for each branch and for each academic year.
vii. The list of students who secured a given grade, for a given academic year.
viii. The list of projects undertaken in each department together with the project guide name and emailid, for each academic year under a given core area.
ix. The number of total grades for each branch of study and for each year of admission.
x. The details of students in each branch admitted in a specified academic year.
xi. The details of the students, sorted on the basis of year of admission and branch of study. xii. The best mark, worst mark and the avg mark for each branch for a given academic year. Con- struct the ER diagram for this system. Maintain appropriate tables to keep the information specified in (a). Write the SQL queries for getting the results to the questions mentioned in (b).
*/


DROP TABLE IF EXISTS course_quali;
drop table if exists project;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS faculty;


CREATE TABLE student (
    roll_no INT PRIMARY KEY,
    name VARCHAR(100),
    utyreg_no VARCHAR(50) UNIQUE,
    address VARCHAR(200),
    year_of_adm INT,
    year_of_pass INT,
    branch VARCHAR(50),
    class_teacher VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15)
);


CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    designation VARCHAR(50),
    joining_date DATE,
    relieved_date DATE
);


CREATE TABLE course_quali (
    cq_id INT PRIMARY KEY AUTO_INCREMENT,
    roll_no INT,
    total_marks INT,
    grade VARCHAR(20),
    FOREIGN KEY (roll_no) REFERENCES student(roll_no)
);


CREATE TABLE project (
    project_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200),
    guide_id INT,
    roll_no INT,
    period VARCHAR(50),
    core_area VARCHAR(100),
    FOREIGN KEY (roll_no) REFERENCES student(roll_no),
    FOREIGN KEY (guide_id) REFERENCES faculty(faculty_id)
);

INSERT INTO faculty (faculty_id, name, email, designation, joining_date, relieved_date) VALUES
(101, 'Dr. Meera Nair', 'meera@college.edu', 'Professor', '2010-06-01', NULL),
(102, 'Dr. Ramesh Kumar', 'ramesh@college.edu', 'Associate Professor', '2012-07-15', NULL),
(103, 'Prof. Anita Singh', 'anita@college.edu', 'Assistant Professor', '2015-08-10', NULL),
(104, 'Dr. Joseph Mathew', 'joseph@college.edu', 'Professor', '2009-01-20', NULL),
(105, 'Prof. Kiran Rao', 'kiran@college.edu', 'Assistant Professor', '2018-09-05', NULL);


INSERT INTO student (roll_no, name, utyreg_no, address, year_of_adm, year_of_pass, branch, class_teacher, email, phone) VALUES
(201, 'Arjun Menon', 'UTY001', 'Kochi, Kerala', 2020, 2024, 'CSE', 'Dr. Meera Nair', 'arjun@college.edu', '9876543210'),
(202, 'Divya Sharma', 'UTY002', 'Trivandrum, Kerala', 2020, 2024, 'ECE', 'Dr. Ramesh Kumar', 'divya@college.edu', '9876543211'),
(203, 'Rahul Verma', 'UTY003', 'Bangalore, Karnataka', 2019, 2023, 'MECH', 'Prof. Anita Singh', 'rahul@college.edu', '9876543212'),
(204, 'Sneha Iyer', 'UTY004', 'Chennai, Tamil Nadu', 2020, 2024, 'CSE', 'Dr. Meera Nair', 'sneha@college.edu', '9876543213'),
(205, 'Vikram Patel', 'UTY005', 'Ahmedabad, Gujarat', 2021, 2025, 'EEE', 'Dr. Joseph Mathew', 'vikram@college.edu', '9876543214'),
(206, 'Anjali Nair', 'UTY006', 'Kozhikode, Kerala', 2019, 2023, 'ECE', 'Prof. Kiran Rao', 'anjali@college.edu', '9876543215');

INSERT INTO course_quali (roll_no, total_marks, grade) VALUES
(201, 870, 'Distinction'),
(202, 720, 'First Class'),
(203, 650, 'Second Class'),
(204, 910, 'Distinction'),
(205, 780, 'First Class'),
(206, 890, 'Distinction');


INSERT INTO project (title, guide_id, roll_no, period, core_area) VALUES
('AI Chatbot for College', 101, 201, 'Jan 2023 - May 2023', 'AI'),
('IoT Based Smart Home', 102, 202, 'Feb 2023 - Jun 2023', 'IoT'),
('Hybrid Engine Design', 103, 203, 'Jan 2022 - Apr 2022', 'Mechanical'),
('Blockchain Voting System', 101, 204, 'Jan 2023 - May 2023', 'Blockchain'),
('Solar Inverter System', 104, 205, 'Feb 2024 - Jul 2024', 'Power Systems'),
('5G Signal Optimization', 105, 206, 'Jan 2022 - May 2022', 'Telecom');


select name,roll_no,address,year_of_pass from student where branch = 'CSE' order by year_of_pass,roll_no;


select name, roll_no, year_of_pass,branch from student order by branch, year_of_pass, roll_no;

select p.title,p.period,p.core_area,s.name,s.branch from project p join student s on p.roll_no = s.roll_no where s.branch = 'MECH';

select f.name,f.faculty_id, count(p.project_id) as project_count 
from faculty f join project p on f.faculty_id = p.guide_id join student s on s.roll_no = p.roll_no group by f.faculty_id,f.name,s.year_of_pass having count(p.project_id) > 1
order by s.year_of_pass,f.name;

select branch, year_of_pass,avg(total_marks) as avg_marks  from student s join course_quali c on s.roll_no = c.roll_no group by branch,year_of_pass order by avg_marks desc limit 1;


SELECT S.name, S.roll_no, S.branch, S.year_of_pass, C.total_marks
FROM student S JOIN course_quali C ON S.roll_no = C.roll_no WHERE (branch, year_of_pass, total_marks) IN (
    SELECT branch, year_of_pass, MAX(total_marks) FROM student S2 JOIN course_quali C2 ON S2.roll_no = C2.roll_no
    GROUP BY branch, year_of_pass
);


SELECT S.name, S.roll_no, S.branch, C.grade
FROM student S
JOIN course_quali C ON S.roll_no = C.roll_no
WHERE C.grade = 'Distinction' AND S.year_of_pass = 2024;


SELECT P.title, P.core_area, F.name AS guide_name, F.email, S.branch, S.year_of_pass
FROM project P
JOIN student S ON P.roll_no = S.roll_no
JOIN faculty F ON P.guide_id = F.faculty_id
WHERE S.year_of_pass = 2024 AND P.core_area = 'AI';


SELECT S.branch, S.year_of_adm, C.grade, COUNT(*) AS total
FROM student S
JOIN course_quali C ON S.roll_no = C.roll_no
GROUP BY S.branch, S.year_of_adm, C.grade;

SELECT *
FROM student
WHERE year_of_adm = 2021 AND branch = 'EEE';

SELECT *
FROM student
ORDER BY year_of_adm, branch;


SELECT S.branch, S.year_of_pass,
       MAX(C.total_marks) AS best,
       MIN(C.total_marks) AS worst,
       AVG(C.total_marks) AS average
FROM student S
JOIN course_quali C ON S.roll_no = C.roll_no
WHERE S.year_of_pass = 2024
GROUP BY S.branch, S.year_of_pass;

