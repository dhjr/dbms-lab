/*

4. Create the following tables.
Student (rollno, name, category, district, state),
Student-rank (rollno, mark, rank)
Generate Queries for the following.
(a) List the details of the students with the same category and same rank.
(b) List out the details of the students (rollno, name, category, district, rank) who secured the highest rank for each category in each state.
(c) List the names of the students (roll no, name, category, district, mark, rank) having either marks same but ranks different or marks different but ranks same together with the status (whether they belong to the first category or second category)
(d) Find the category with the highest academic performance and the one with the least academic performance.
(e) Find the category whose academic performance is below the average academic performance.
*/
-

- Create tables
CREATE TABLE Student (
    rollno INT PRIMARY KEY,
    name VARCHAR(50),
    category VARCHAR(20),
    district VARCHAR(50),
    state VARCHAR(50)
);

CREATE TABLE Student_rank (
    rollno INT PRIMARY KEY,
    mark INT,
    student_rank INT,
    FOREIGN KEY (rollno) REFERENCES Student(rollno)
);

-- Insert sample data
INSERT INTO Student VALUES
(1, 'Alice', 'General', 'District A', 'State X'),
(2, 'Bob', 'General', 'District A', 'State X'),
(3, 'Charlie', 'OBC', 'District B', 'State Y'),
(4, 'David', 'OBC', 'District C', 'State Y'),
(5, 'Eve', 'SC', 'District A', 'State X'),
(6, 'Frank', 'SC', 'District B', 'State Y'),
(7, 'Grace', 'General', 'District C', 'State Z'),
(8, 'Henry', 'OBC', 'District A', 'State Z'),
(9, 'Ivy', 'SC', 'District C', 'State Z'),
(10, 'Jack', 'General', 'District B', 'State X');

INSERT INTO Student_rank VALUES
(1, 95, 1),
(2, 95, 1),  -- Same category (General) and same rank (1) as Alice
(3, 85, 2),
(4, 80, 3),
(5, 75, 4),
(6, 70, 5),
(7, 90, 2),
(8, 65, 6),
(9, 60, 7),
(10, 85, 3);  -- Same mark as Charlie but different rank


--a
SELECT s.* 
FROM Student s
JOIN Student_rank sr ON s.rollno = sr.rollno
WHERE (s.category, sr.rank) IN (
    SELECT s2.category, sr2.rank
    FROM Student s2
    JOIN Student_rank sr2 ON s2.rollno = sr2.rollno
    GROUP BY s2.category, sr2.rank
    HAVING COUNT(*) > 1
);


--b

select s.* from Student s join Student_rank sr on s.rollno = sr.rollno where sr.student_rank = (select min(sr2.student_rank) from Student_rank sr2 join Student s2 on s2.rollno = sr2.rollno where s2.category = s.category and s2.state = s.state);


--c

SELECT s.rollno, s.name, s.category, s.district, sr.mark, sr.Student_rank,
       CASE 
           WHEN EXISTS (
               SELECT 1 FROM Student_rank sr2 
               WHERE sr2.mark = sr.mark AND sr2.Student_rank <> sr.Student_rank
           ) THEN 'Same Marks Different Ranks'
           WHEN EXISTS (
               SELECT 1 FROM Student_rank sr2 
               WHERE sr2.Student_rank = sr.Student_rank AND sr2.mark <> sr.mark
           ) THEN 'Different Marks Same Ranks'
       END AS status
FROM Student s
JOIN Student_rank sr ON s.rollno = sr.rollno
WHERE EXISTS (
    SELECT 1 FROM Student_rank sr2
    WHERE (sr2.mark = sr.mark AND sr2.Student_rank <> sr.Student_rank)
       OR (sr2.Student_rank = sr.Student_rank AND sr2.mark <> sr.mark)
);

--d

SELECT category, avg(mark) AS avg_marks
FROM Student s
JOIN Student_rank sr ON s.rollno = sr.rollno
GROUP BY category
HAVING avg(mark) = (
    SELECT MAX(avg_marks)
    FROM (
        SELECT category, avg(mark) AS avg_marks
        FROM Student s
        JOIN Student_rank sr ON s.rollno = sr.rollno
        GROUP BY category
    ) t
)
OR avg(mark) = (
    SELECT MIN(avg_marks)
    FROM (
        SELECT category, avg(mark) AS avg_marks
        FROM Student s
        JOIN Student_rank sr ON s.rollno = sr.rollno
        GROUP BY category
    ) t
);


-e

select category, avg(mark) from Student s join Student_rank sr on s.rollno = sr.rollno group by category having avg(mark)<(select avg(mark) from Student_rank);
