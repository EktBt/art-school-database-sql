USE ArtSchool;
GO

/* 1. Создание представления для объединения данных о студентах, курсах и статусах зачисления */
CREATE VIEW StudentsEnrollmentsCourses AS
SELECT 
    Students.LastName + ' ' + Students.FirstName + ' ' + Students.MiddleName AS Student,
    Courses.CourseName AS Course,
    Courses.Level,
    Courses.CourseType AS Type,
    Courses.Price,
    Enrollments.EnrollmentDate,
    Enrollments.Status
FROM Students
INNER JOIN Enrollments ON Students.StudentID = Enrollments.StudentID
INNER JOIN Courses ON Enrollments.CourseID = Courses.CourseID;
GO

-- Примеры запросов к представлению
SELECT * FROM StudentsEnrollmentsCourses;

SELECT * FROM StudentsEnrollmentsCourses 
WHERE Status = 'Зачислен' AND Price > 20000;
GO

/* 2. Создание обновляемого представления для работы со студентами, указавшими Email */
CREATE VIEW StudentsWithActiveEmail AS
SELECT 
    StudentID,
    LastName,
    FirstName,
    MiddleName,
    BirthDate,
    Email,
    PhoneNumber
FROM Students
WHERE Email IS NOT NULL;
GO

-- Просмотр данных, добавление новой записи и обновление через представление
SELECT * FROM StudentsWithActiveEmail;

INSERT INTO StudentsWithActiveEmail (LastName, FirstName, MiddleName, BirthDate, Email, PhoneNumber) 
VALUES ('Иванов', 'Иван', 'Иванович', '2009-05-15', 'ivan@mail.ru', '89058786375');

UPDATE StudentsWithActiveEmail 
SET PhoneNumber = '89000000011' 
WHERE StudentID = 7;
