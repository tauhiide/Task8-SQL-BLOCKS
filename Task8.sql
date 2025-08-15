# I’m setting up a sample database to keep my task organized
CREATE DATABASE IF NOT EXISTS InternshipTask8;
USE InternshipTask8;

# This is my Students table to store student info like names and grades
CREATE TABLE IF NOT EXISTS Students (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    GPA DECIMAL(3, 2) NOT NULL,
    Major VARCHAR(50) NOT NULL,
    EnrollmentDate DATE NOT NULL
);

# Here’s my Courses table for course details to make things more interesting
CREATE TABLE IF NOT EXISTS Courses (
    CourseID INT AUTO_INCREMENT PRIMARY KEY,
    CourseName VARCHAR(100) NOT NULL
);

# Adding sample courses so I can test my code
INSERT INTO Courses (CourseName) VALUES 
('Computer Science'), 
('Mathematics'), 
('Biology'), 
('History');

-- Populating Students with some fake data to work with
INSERT INTO Students (Name, GPA, Major, EnrollmentDate) VALUES 
('Aliza Jai', 3.50, 'Computer Science', '2023-09-01'),
('Tayyab Patel', 3.20, 'Mathematics', '2023-09-15'),
('Jordan Kim', 3.80, 'Biology', '2023-10-01'),
('Kavita Chaudhray', 3.60, 'History', '2023-10-10');

# My first procedure: Inserts a student but checks if the major exists, thought that was a neat validation
DELIMITER //
CREATE PROCEDURE InsertStudent(
    IN p_Name VARCHAR(100),
    IN p_GPA DECIMAL(3, 2),
    IN p_Major VARCHAR(50),
    IN p_EnrollmentDate DATE
)
BEGIN
    DECLARE major_count INT;
    SELECT COUNT(*) INTO major_count FROM Courses WHERE CourseName = p_Major;
    IF major_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Major does not exist';
    ELSE
        INSERT INTO Students (Name, GPA, Major, EnrollmentDate) 
        VALUES (p_Name, p_GPA, p_Major, p_EnrollmentDate);
    END IF;
END //
DELIMITER ;

# Fixed procedure: Updates GPA with performance logic and caps GPA at 4.0 properly
DELIMITER //
CREATE PROCEDURE UpdateStudentGPA(
    IN p_StudentID INT,
    IN p_Adjustment DECIMAL(3, 2),
    IN p_Performance VARCHAR(10)  -- Like 'Excellent', 'Good', 'Average'
)
BEGIN
    DECLARE current_gpa DECIMAL(3, 2);
    SELECT GPA INTO current_gpa FROM Students WHERE StudentID = p_StudentID;
    IF current_gpa IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student ID does not exist';
    END IF;
    IF p_Performance = 'Excellent' THEN
        SET p_Adjustment = p_Adjustment + 0.50;  -- Extra boost
    ELSEIF p_Performance = 'Average' THEN
        SET p_Adjustment = p_Adjustment / 2;  -- Half the adjustment
    END IF;
    SET current_gpa = current_gpa + p_Adjustment;
    IF current_gpa > 4.00 THEN
        SET current_gpa = 4.00;  -- Cap at 4.0
    END IF;
    UPDATE Students SET GPA = current_gpa WHERE StudentID = p_StudentID;
END //
DELIMITER ;

# Procedure with a loop: Updates GPAs for all students in a major using a cursor
DELIMITER //
CREATE PROCEDURE BatchGPAUpdate(
    IN p_Major VARCHAR(50),
    IN p_Adjustment DECIMAL(3, 2)
)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE stu_id INT;
    DECLARE cur CURSOR FOR SELECT StudentID FROM Students WHERE Major = p_Major;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO stu_id;
        IF done THEN
            LEAVE read_loop;
        END IF;
        CALL UpdateStudentGPA(stu_id, p_Adjustment, 'Good');  -- Calling my other procedure, pretty cool
    END LOOP;
    CLOSE cur;
END //
DELIMITER ;

# Scalar function: Calculates scholarship based on GPA, simple logic I came up with
DELIMITER //
CREATE FUNCTION CalculateScholarship(

    p_GPA DECIMAL(3, 2)
) RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE scholarship DECIMAL(10, 2);
    IF p_GPA > 3.50 THEN
        SET scholarship = 5000.00;  -- High achievers get more
    ELSE
        SET scholarship = 2000.00;  -- Standard amount
    END IF;
    RETURN scholarship;
END //
DELIMITER ;

# Procedure instead of table-valued function: Gets students by major with scholarship, since MySQL doesn’t do RETURNS TABLE
DELIMITER //
CREATE PROCEDURE GetStudentsByMajor(
    IN p_Major VARCHAR(50)
)
BEGIN
    SELECT 
        StudentID, 
        Name, 
        GPA, 
        Major, 
        EnrollmentDate, 
        CalculateScholarship(GPA) AS Scholarship  -- Using my function here
    FROM Students 
    WHERE Major = p_Major;
END //
DELIMITER ;

# Trigger: Sets enrollment date to today if not provided, thought it’d be a nice touch
DELIMITER //
CREATE TRIGGER BeforeInsertStudent
BEFORE INSERT ON Students
FOR EACH ROW
BEGIN
    IF NEW.EnrollmentDate IS NULL THEN
        SET NEW.EnrollmentDate = CURDATE();
    END IF;
END //
DELIMITER ;

# Testing everything: Calling my procedures and functions to make sure it all works
# Inserting a new student
CALL InsertStudent('New Student', 3.00, 'Computer Science', '2025-08-15');

# Updating GPA for one student
CALL UpdateStudentGPA(1, 0.20, 'Excellent');

# Batch updating for a major
CALL BatchGPAUpdate('Computer Science', 0.10);

# Querying students by major
CALL GetStudentsByMajor('Computer Science');

# Using my scalar function in a select
SELECT Name, GPA, CalculateScholarship(GPA) AS Scholarship FROM Students;


