create database universityDB_2nd;
use universityDB_2nd;

-- 1. CLEANUP
DROP TRIGGER IF EXISTS update_tot_cred;
DROP PROCEDURE IF EXISTS register_student;
DROP TABLE IF EXISTS takes; 
DROP TABLE IF EXISTS section; 
DROP TABLE IF EXISTS course; 
DROP TABLE IF EXISTS instructor; 
DROP TABLE IF EXISTS student; 
DROP TABLE IF EXISTS department;
 
-- 2. DDL
CREATE TABLE department (dept_name VARCHAR(20), building VARCHAR(15), budget NUMERIC(12,2), PRIMARY KEY (dept_name));
CREATE TABLE instructor (ID VARCHAR(5), name VARCHAR(20), dept_name VARCHAR(20), salary NUMERIC(8,2), PRIMARY KEY (ID), FOREIGN KEY (dept_name) REFERENCES department(dept_name));
CREATE TABLE student (ID VARCHAR(5), name VARCHAR(20), dept_name VARCHAR(20), tot_cred NUMERIC(3,0) DEFAULT 0, PRIMARY KEY (ID), FOREIGN KEY (dept_name) REFERENCES department(dept_name));
CREATE TABLE course (course_id VARCHAR(8), title VARCHAR(50), dept_name VARCHAR(20), credits NUMERIC(2,0), PRIMARY KEY (course_id), FOREIGN KEY (dept_name) REFERENCES department(dept_name));
CREATE TABLE section (course_id VARCHAR(8), sec_id VARCHAR(8), semester VARCHAR(6), year NUMERIC(4,0), PRIMARY KEY (course_id, sec_id, semester, year), FOREIGN KEY (course_id) REFERENCES course(course_id));
CREATE TABLE takes (ID VARCHAR(5), course_id VARCHAR(8), sec_id VARCHAR(8), semester VARCHAR(6), year NUMERIC(4,0), grade VARCHAR(2), PRIMARY KEY (ID, course_id, sec_id, semester, year), FOREIGN KEY (ID) REFERENCES student(ID),
 FOREIGN KEY (course_id, sec_id, semester, year) REFERENCES section(course_id, sec_id, semester, year));
 
-- 3. DML
INSERT INTO department VALUES ('Comp. Sci.', 'Taylor', 100000);
INSERT INTO department VALUES ('Biology', 'Watson', 90000);
 
INSERT INTO instructor VALUES ('10101', 'Srinivasan', 'Comp. Sci.', 65000);
INSERT INTO instructor VALUES ('22222', 'Einstein', 'Biology', 95000);
 
INSERT INTO course VALUES ('CS-101', 'Intro to CS', 'Comp. Sci.', 4);
INSERT INTO course VALUES ('CS-315', 'Robotics', 'Comp. Sci.', 3);
INSERT INTO course VALUES ('BIO-101', 'Intro to Bio', 'Biology', 3);
 
INSERT INTO section VALUES ('CS-101', '1', 'Fall', 2024);
INSERT INTO section VALUES ('CS-315', '1', 'Spring', 2025);
 
INSERT INTO student VALUES ('00128', 'Zhang', 'Comp. Sci.', 0);
INSERT INTO student VALUES ('12345', 'Shankar', 'Comp. Sci.', 0);

-- section A (chapter 3)

SELECT name   -- subquery
FROM student
WHERE ID NOT IN (
    SELECT ID
    FROM takes
);

SELECT SUM(credits) AS total_credits  -- use of aggregate function
FROM course
WHERE dept_name = 'Comp. Sci.';

UPDATE department     -- update
SET budget = budget * 0.95; 

-- section B (stored procedure)

DELIMITER $$

CREATE PROCEDURE get_dept_instructors(
IN department VARCHAR(20))
BEGIN
    SELECT ID, name
    FROM instructor
    WHERE dept_name = department;
END $$

DELIMITER ;

CALL get_dept_instructors('Comp. Sci.');

DELIMITER $$

CREATE PROCEDURE register_student(
    IN p_student_id VARCHAR(5),
    IN p_course_id VARCHAR(8),
    IN p_sec_id VARCHAR(8),
    IN p_semester VARCHAR(6),
    IN p_year NUMERIC(4,0)
)
BEGIN
    INSERT INTO takes (ID, course_id, sec_id, semester, year, grade)
    VALUES (p_student_id, p_course_id, p_sec_id, p_semester, p_year, NULL);
END $$

DELIMITER ;

CALL register_student('00128', 'CS-101', '1', 'Fall', 2024);
SELECT * FROM takes;

-- section C (trigger) 

DELIMITER $$

CREATE TRIGGER check_salary
BEFORE INSERT ON instructor
FOR EACH ROW
BEGIN
    IF NEW.salary > 150000 THEN
        SET NEW.salary = 150000;
    END IF;
END $$

DELIMITER ;

INSERT INTO instructor VALUES ('33333', 'Newton', 'Comp. Sci.', 200000);

SELECT * FROM instructor WHERE ID = '33333';

DELIMITER $$

CREATE TRIGGER update_tot_cred
AFTER UPDATE ON takes
FOR EACH ROW
BEGIN
    DECLARE course_credits NUMERIC(2,0);

    IF OLD.grade IS NULL AND NEW.grade IN ('A', 'B', 'C') THEN
        SELECT credits
        INTO course_credits
        FROM course
        WHERE course_id = NEW.course_id;

        UPDATE student
        SET tot_cred = tot_cred + course_credits
        WHERE ID = NEW.ID;
    END IF;
END $$

DELIMITER ;

UPDATE takes
SET grade = 'A'
WHERE ID = '00128'
  AND course_id = 'CS-101'
  AND sec_id = '1'
  AND semester = 'Fall'
  AND year = 2024;
  
  SELECT * FROM student WHERE ID = '00128';








