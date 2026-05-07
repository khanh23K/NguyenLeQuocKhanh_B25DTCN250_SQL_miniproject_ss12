CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO Course VALUES 
('CS101', 'Database Systems', 3),
('CS102', 'Java Programming', 4);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
('S00001', 'CS101', 8.5),
('S00002', 'CS101', 9.5),
('S00005', 'CS101', 9.5);

-- câu 1
create view ViewStudentBasic 
as
select s.StudentID,s.FullName,d.DeptName
from Student s
join Department d on s.DeptID=d.DeptID;
-- câu 2
create index idxFullName on Student(FullName);
-- câu 3
delimiter $$

create Procedure GetStudentsIT()
begin
select s.StudentID,s.FullName,s.Gender,s.BirthDate,s.DeptID,d.DeptName
from Student s
join Department d on s.DeptID=d.DeptID
where DeptName='Information Technology';

end $$
delimiter ;
call GetStudentsIT;
-- phần C
-- câu 4
CREATE VIEW ViewStudentCountByDept AS
SELECT 
    d.DeptName, 
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName;

SELECT DeptName, TotalStudents
FROM ViewStudentCountByDept
WHERE TotalStudents = (SELECT MAX(TotalStudents) FROM ViewStudentCountByDept);
-- câu 5
INSERT INTO Student VALUES ('C00001','Tran Thanh Trung','Male','2002-11-22','ACC');
DELIMITER $$

CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
    SELECT 
        s.StudentID, 
        s.FullName, 
        e.Score, 
        c.CourseName
    FROM Student s
    JOIN Enrollment e ON s.StudentID = e.StudentID
    JOIN Course c ON e.CourseID = c.CourseID
    WHERE e.CourseID = varCourseID
    AND e.Score = (
        SELECT MAX(Score) 
        FROM Enrollment 
        WHERE CourseID = varCourseID
    );
END $$

DELIMITER ;
CALL GetTopScoreStudent('C00001');
