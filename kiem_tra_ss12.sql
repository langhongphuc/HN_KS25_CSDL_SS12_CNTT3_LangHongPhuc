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




-- Câu 1: Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và
-- DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
CREATE VIEW ViewStudentBasic
AS SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s 
INNER JOIN Department d 
ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

-- Câu 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
CREATE INDEX idxFullName ON Student (FullName);

-- Câu 3: Viết Stored Procedure GetStudentsIT (không có tham số).
-- ● Chức năng: Hiển thị toàn bộ sinh viên thuộc khoa "Information Technology"
-- trong bảng Student kết hợp với DeptName từ bảng
-- Department.
-- ● Yêu cầu: Gọi procedure bằng lệnh CALL để kiểm tra.
DELIMITER //
CREATE Procedure GetStudentsIT ()

BEGIN
	SELECT s.StudentID, s.FullName, s.Gender, s.BirthDate, d.DeptName
    FROM Student s 
    INNER JOIN Department d 
    ON s.DeptID = d.DeptID
    WHERE DeptName = "Information Technology";
END //

DELIMITER ;

CALL GetStudentsIT();

-- Câu 4:
-- ● a) Tạo View ViewStudentCountByDept hiển thị: DeptName, TotalStudents
-- (số lượng sinh viên của mỗi khoa).
CREATE VIEW ViewStudentCountByDept
AS SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Student s
INNER JOIN Department d
ON s.DeptID = d.DeptID
GROUP BY DeptName;

SELECT * FROM ViewStudentCountByDept;

-- ● b) Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
SELECT * 
FROM ViewStudentCountByDept
WHERE TotalStudents =
(SELECT MAX(TotalStudents) FROM ViewStudentCountByDept);

-- Câu 5:
-- ● a) Viết Stored Procedure GetTopScoreStudent với tham số: IN
-- varCourseID VARCHAR(6).
-- ● Chức năng: Hiển thị sinh viên có điểm cao nhất trong môn học được
-- truyền vào.
DELIMITER //
CREATE Procedure GetTopScoreStudent (
	IN varCourseID VARCHAR(6)
)

BEGIN
	SELECT StudentID, FullName, CourseName, Score
    FROM Student s
    INNER JOIN enrollment e
    ON s.StudentID = e.StudentID
    INNER JOIN course c
    ON c.CourseID = e.CourseID
    WHERE e.CourseID = varCourseID
    AND e.Score =
    (SELECT MAX(
END //

DELIMITER ;

-- ● b) Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn "Database
-- Systems" (C00001).
