USE ArtSchool;
GO

/* 1. Хранимая процедура добавления нового студента с проверкой на дубликаты */
CREATE PROCEDURE AddStudent
    @FirstName NVARCHAR(50),
    @MiddleName NVARCHAR(50),
    @LastName NVARCHAR(50) = NULL,
    @BirthDate DATE,
    @Email NVARCHAR(100) = NULL,
    @PhoneNumber NVARCHAR(11) = NULL,
    @StudentID INT OUTPUT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Students
        WHERE FirstName = @FirstName 
          AND MiddleName = @MiddleName
          AND (LastName = @LastName OR (LastName IS NULL AND @LastName IS NULL)) 
          AND BirthDate = @BirthDate
    )
    BEGIN
        SET @StudentID = -1;
        RETURN;
    END

    INSERT INTO Students (FirstName, MiddleName, LastName, BirthDate, Email, PhoneNumber)
    VALUES (@FirstName, @MiddleName, @LastName, @BirthDate, @Email, @PhoneNumber);

    SET @StudentID = SCOPE_IDENTITY();
END;
GO

-- Пример вызова процедуры AddStudent
DECLARE @FirstName NVARCHAR(50), @MiddleName NVARCHAR(50), @LastName NVARCHAR(50),
        @BirthDate DATE, @Email NVARCHAR(100), @PhoneNumber NVARCHAR(11), @StudentID INT;
SET @FirstName = 'Петров';
SET @MiddleName = 'Петр';
SET @LastName = 'Дмитриевич';
SET @BirthDate = '2009-03-16';
SET @Email = NULL;
SET @PhoneNumber = '89705774894';
EXEC AddStudent @FirstName, @MiddleName, @LastName, @BirthDate, @Email, @PhoneNumber, @StudentID OUTPUT;
PRINT @StudentID;
GO

/* 2. Хранимая процедура отчисления студента с курса с многоступенчатой валидацией */
CREATE PROCEDURE StudentExpulsion
    @StudentID INT,
    @FirstName NVARCHAR(50),
    @MiddleName NVARCHAR(50),
    @LastName NVARCHAR(50) = NULL,
    @CourseID INT,
    @ResultMessage NVARCHAR(100) OUTPUT
AS
BEGIN
    DECLARE @ActualFirstName NVARCHAR(50), 
            @ActualMiddleName NVARCHAR(50), 
            @ActualLastName NVARCHAR(50);

    SELECT 
        @ActualFirstName = FirstName,
        @ActualMiddleName = MiddleName,
        @ActualLastName = LastName
    FROM Students
    WHERE StudentID = @StudentID;

    -- Проверка существования студента
    IF @ActualFirstName IS NULL
    BEGIN
        SET @ResultMessage = 'Ошибка: Студент с указанным ID не найден';
        RETURN;
    END

    -- Проверка соответствия ФИО
    IF @ActualFirstName != @FirstName 
       OR @ActualMiddleName != @MiddleName
       OR (@LastName IS NOT NULL AND @ActualLastName != @LastName)
       OR (@LastName IS NULL AND @ActualLastName IS NOT NULL)
    BEGIN
        SET @ResultMessage = 'Ошибка: ФИО не соответствуют указанному ID студента';
        RETURN;
    END

    -- Проверка наличия активного зачисления на курс
    IF NOT EXISTS (
        SELECT 1
        FROM Enrollments
        WHERE StudentID = @StudentID 
          AND CourseID = @CourseID 
          AND Status IN ('Зачислен', 'Продолжил')
    )
    BEGIN
        SET @ResultMessage = 'Ошибка: Активное зачисление не найдено';
        RETURN;
    END

    -- Обновление статуса обучения
    UPDATE Enrollments
    SET Status = 'Отчислен'
    WHERE StudentID = @StudentID AND CourseID = @CourseID;

    SET @ResultMessage = 'Студент успешно отчислен с курса';
    RETURN;
END;
GO

-- Пример вызова процедуры StudentExpulsion
DECLARE @StudentID INT, @CourseID INT, @Message NVARCHAR(100),
@FirstName NVARCHAR(50), @MiddleName NVARCHAR(50), @LastName NVARCHAR(50);

SET @StudentID = 2;
SET @CourseID = 5;
SET @FirstName = 'Харченко';
SET @MiddleName = 'Диана';
SET @LastName = 'Игоревна';

EXEC StudentExpulsion @StudentID, @FirstName, @MiddleName, @LastName, @CourseID, @Message OUTPUT; 
PRINT @Message;

