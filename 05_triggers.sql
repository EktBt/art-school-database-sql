USE ArtSchool;
GO

/* Триггер INSTEAD OF INSERT для автоматического создания занятия 
и проверки отсутствия накладок по аудиториям и преподавателям в расписании */
CREATE TRIGGER AddScheduleLesson
ON Schedule
INSTEAD OF INSERT
AS
BEGIN
    DECLARE @NewLessonID INT;

    -- Проверка занятости аудитории в выбранный день и время
    IF EXISTS (
        SELECT 1
        FROM Schedule 
        INNER JOIN inserted ON Schedule.Weekday = inserted.Weekday 
                           AND Schedule.StartTime = inserted.StartTime 
                           AND Schedule.Audience = inserted.Audience
    )
    BEGIN
        RAISERROR ('Аудитория занята! Выберите другое время или аудиторию.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Проверка занятости преподавателя в выбранный день и время
    IF EXISTS (
        SELECT 1
        FROM Schedule 
        INNER JOIN inserted ON Schedule.Weekday = inserted.Weekday 
                           AND Schedule.StartTime = inserted.StartTime
        INNER JOIN CourseTeacher ct1 ON Schedule.CourseTeacherID = ct1.CourseTeacherID
        INNER JOIN CourseTeacher ct2 ON inserted.CourseTeacherID = ct2.CourseTeacherID
        WHERE ct1.TeacherID = ct2.TeacherID
    )
    BEGIN
        RAISERROR ('Учитель уже занят в это время! Выберите другое время.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Автоматическое создание записи о занятии в таблице Lessons
    INSERT INTO Lessons (Topic, LessonDate)
    SELECT 
        Courses.CourseName,
        CAST(CAST(GETDATE() AS DATE) AS DATETIME) + CAST(inserted.StartTime AS DATETIME)
    FROM inserted 
    INNER JOIN CourseTeacher ON inserted.CourseTeacherID = CourseTeacher.CourseTeacherID
    INNER JOIN Courses ON CourseTeacher.CourseID = Courses.CourseID;

    SET @NewLessonID = SCOPE_IDENTITY();

    -- Добавление записи в расписание с привязкой к созданному занятию
    INSERT INTO Schedule (Weekday, Audience, StartTime, EndTime, CourseTeacherID, LessonID)
    SELECT 
        Weekday,
        Audience, 
        StartTime, 
        EndTime, 
        CourseTeacherID,
        @NewLessonID
    FROM inserted;

    PRINT 'Расписание добавлено и урок создан.';
END;
GO

/* 2. Триггер AFTER INSERT, UPDATE для контроля лимита одновременных курсов у студента (не более 3) */
CREATE TRIGGER EnrollmentsMaxCourses
ON Enrollments
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @MaxCourses INT = 3;

    IF EXISTS (
        SELECT StudentID
        FROM Enrollments
        WHERE StudentID IN (SELECT StudentID FROM inserted) 
          AND Status IN ('Зачислен', 'Продолжил')
        GROUP BY StudentID
        HAVING COUNT(*) > @MaxCourses
    )
    BEGIN
        RAISERROR ('Ошибка! Студент не может учиться более чем на %d курсах одновременно!', 16, 1, @MaxCourses);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    PRINT 'Студент успешно зачислен/обновлён. Лимит курсов не превышен.';
END;
