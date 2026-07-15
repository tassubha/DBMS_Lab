CREATE DATABASE IF NOT EXISTS UniversityDB;
USE UniversityDB;

-- allow dropping tables in any order (because of foreign keys)
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS prereq;
DROP TABLE IF EXISTS advisor;
DROP TABLE IF EXISTS takes;
DROP TABLE IF EXISTS teaches;
DROP TABLE IF EXISTS section;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS instructor;
DROP TABLE IF EXISTS department;

SET FOREIGN_KEY_CHECKS = 1;

-- DDL: Create Tables
CREATE TABLE department (
  dept_name VARCHAR(20) PRIMARY KEY,
  building  VARCHAR(15),
  budget    DECIMAL(12,2)
) ENGINE=InnoDB;

CREATE TABLE instructor (
  ID        VARCHAR(5) PRIMARY KEY,
  name      VARCHAR(20),
  dept_name VARCHAR(20),
  salary    DECIMAL(8,2),
  FOREIGN KEY (dept_name) REFERENCES department(dept_name)
) ENGINE=InnoDB;

CREATE TABLE student (
  ID        VARCHAR(5) PRIMARY KEY,
  name      VARCHAR(20),
  dept_name VARCHAR(20),
  tot_cred  DECIMAL(3,0),
  FOREIGN KEY (dept_name) REFERENCES department(dept_name)
) ENGINE=InnoDB;

CREATE TABLE course (
  course_id VARCHAR(8) PRIMARY KEY,
  title     VARCHAR(50),
  dept_name VARCHAR(20),
  credits   DECIMAL(2,0),
  FOREIGN KEY (dept_name) REFERENCES department(dept_name)
) ENGINE=InnoDB;

CREATE TABLE section (
  course_id    VARCHAR(8),
  sec_id       VARCHAR(8),
  semester     VARCHAR(6),
  year         DECIMAL(4,0),
  building     VARCHAR(15),
  room_number  VARCHAR(7),
  time_slot_id VARCHAR(4),
  PRIMARY KEY (course_id, sec_id, semester, year),
  FOREIGN KEY (course_id) REFERENCES course(course_id)
) ENGINE=InnoDB;

CREATE TABLE teaches (
  ID        VARCHAR(5),
  course_id VARCHAR(8),
  sec_id    VARCHAR(8),
  semester  VARCHAR(6),
  year      DECIMAL(4,0),
  PRIMARY KEY (ID, course_id, sec_id, semester, year),
  FOREIGN KEY (course_id, sec_id, semester, year)
    REFERENCES section(course_id, sec_id, semester, year),
  FOREIGN KEY (ID) REFERENCES instructor(ID)
) ENGINE=InnoDB;

CREATE TABLE takes (
  ID        VARCHAR(5),
  course_id VARCHAR(8),
  sec_id    VARCHAR(8),
  semester  VARCHAR(6),
  year      DECIMAL(4,0),
  grade     VARCHAR(2),
  PRIMARY KEY (ID, course_id, sec_id, semester, year),
  FOREIGN KEY (ID) REFERENCES student(ID),
  FOREIGN KEY (course_id, sec_id, semester, year)
    REFERENCES section(course_id, sec_id, semester, year)
) ENGINE=InnoDB;

CREATE TABLE advisor (
  s_ID VARCHAR(5) PRIMARY KEY,
  i_ID VARCHAR(5),
  FOREIGN KEY (s_ID) REFERENCES student(ID),
  FOREIGN KEY (i_ID) REFERENCES instructor(ID)
) ENGINE=InnoDB;

CREATE TABLE prereq (
  course_id VARCHAR(8),
  prereq_id VARCHAR(8),
  PRIMARY KEY (course_id, prereq_id),
  FOREIGN KEY (course_id) REFERENCES course(course_id),
  FOREIGN KEY (prereq_id) REFERENCES course(course_id)
) ENGINE=InnoDB;

-- DML: Insert Data
INSERT INTO department VALUES ('Comp. Sci.', 'Taylor', 100000);
INSERT INTO department VALUES ('Biology', 'Watson', 90000);
INSERT INTO department VALUES ('Finance', 'Painter', 120000);

-- FIX: these are required because you insert instructors in Physics + History
INSERT INTO department VALUES ('Physics', 'EinsteinHall', 110000);
INSERT INTO department VALUES ('History', 'Heritage', 80000);

INSERT INTO instructor VALUES ('10101', 'Srinivasan', 'Comp. Sci.', 65000);
INSERT INTO instructor VALUES ('12121', 'Wu', 'Finance', 90000);
INSERT INTO instructor VALUES ('22222', 'Einstein', 'Physics', 95000);
INSERT INTO instructor VALUES ('32343', 'El Said', 'History', 60000);
INSERT INTO instructor VALUES ('83821', 'Brandt', 'Comp. Sci.', 92000);

INSERT INTO course VALUES ('CS-101', 'Intro to CS', 'Comp. Sci.', 4);
INSERT INTO course VALUES ('CS-315', 'Robotics', 'Comp. Sci.', 3);
INSERT INTO course VALUES ('BIO-101', 'Intro to Bio', 'Biology', 3);
INSERT INTO course VALUES ('FIN-201', 'Investment', 'Finance', 3);

INSERT INTO section VALUES ('CS-101', '1', 'Fall', 2024, 'Taylor', '3128', 'A');
INSERT INTO section VALUES ('CS-315', '1', 'Spring', 2025, 'Taylor', '3128', 'B');

INSERT INTO teaches VALUES ('10101', 'CS-101', '1', 'Fall', 2024);
INSERT INTO teaches VALUES ('83821', 'CS-315', '1', 'Spring', 2025);

INSERT INTO student VALUES ('00128', 'Zhang', 'Comp. Sci.', 102);
INSERT INTO student VALUES ('12345', 'Shankar', 'Comp. Sci.', 32);
INSERT INTO student VALUES ('76543', 'Brown', 'Comp. Sci.', 58);

INSERT INTO takes VALUES ('00128', 'CS-101', '1', 'Fall', 2024, 'A');
INSERT INTO takes VALUES ('12345', 'CS-315', '1', 'Spring', 2025, 'A');

INSERT INTO advisor VALUES ('00128', '10101');
INSERT INTO prereq VALUES ('CS-315', 'CS-101');

-- test
SELECT * FROM teaches;

-- beginner
SELECT name, dept_name FROM instructor;

SELECT name
FROM instructor
WHERE salary > 70000;

SELECT name, tot_cred
FROM student
WHERE dept_name = 'Comp. Sci.';

SELECT title, credits
FROM course
WHERE credits = 3;

-- intermediate
SELECT name, salary
FROM instructor
WHERE dept_name = 'Finance'
  AND salary > 80000;

SELECT name
FROM instructor
WHERE dept_name <> 'Comp. Sci.';

SELECT i.name, i.dept_name, d.budget
FROM instructor AS i, department AS d
WHERE i.dept_name = d.dept_name;

SELECT s_ID
FROM advisor
WHERE i_ID = '10101';

-- advanced
SELECT s.name, t.course_id
FROM student AS s, takes AS t
WHERE s.ID = t.ID;

SELECT DISTINCT i.name
FROM instructor AS i, teaches AS t, section AS s
WHERE i.ID = t.ID
  AND t.course_id = s.course_id
  AND t.sec_id = s.sec_id
  AND t.semester = s.semester
  AND t.year = s.year
  AND s.building = 'Taylor';

SELECT c.title AS course_title, p.title AS prereq_title
FROM prereq AS r, course AS c, course AS p
WHERE r.course_id = c.course_id
  AND r.prereq_id = p.course_id;

SELECT name
FROM instructor
WHERE salary >
(
  SELECT salary
  FROM instructor
  WHERE name = 'Einstein'
);

select * from student
where dept_name = "comp sci";
