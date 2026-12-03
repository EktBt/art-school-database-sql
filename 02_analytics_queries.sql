USE ArtSchool;

/* 1. Группировка по датам занятий, где средняя продолжительность занятий превышает все остальные */
SELECT 
    CAST(L.LessonDate AS DATE) AS Дата, 
    AVG(DATEDIFF(MINUTE, S.StartTime, S.EndTime)) AS [Средняя продолжительность]
FROM Schedule S
INNER JOIN Lessons L ON S.LessonID = L.LessonID
GROUP BY CAST(L.LessonDate AS DATE)
HAVING AVG(DATEDIFF(MINUTE, S.StartTime, S.EndTime)) >= ALL (
    SELECT AVG(DATEDIFF(MINUTE, S2.StartTime, S2.EndTime))
    FROM Schedule S2
    INNER JOIN Lessons L2 ON S2.LessonID = L2.LessonID
    GROUP BY CAST(L2.LessonDate AS DATE)
);

/* 2. Вывести стаж каждого преподавателя */
SELECT 
    FirstName AS Фамилия, 
    MiddleName AS Имя, 
    LastName AS Отчество, 
    HireDate AS [Дата приема],
    CONCAT(
        DATEDIFF(YEAR, HireDate, '2025-12-13'), ' лет, ',
        DATEDIFF(MONTH, HireDate, '2025-12-13') - DATEDIFF(YEAR, HireDate, '2025-12-13') * 12, ' месяцев'
    ) AS [Стаж на 13.12.2025]
FROM Teachers;

/* 3. Вывести курс, на котором учится больше всего студентов */
SELECT 
    C.CourseID AS [Номер курса], 
    C.CourseName AS [Название курса], 
    C.Level AS Уровень,
    C.CourseType AS [Тип курса], 
    COUNT(*) AS [Количество студентов]
FROM Enrollments E
INNER JOIN Courses C ON E.CourseID = C.CourseID
WHERE E.Status IN ('Зачислен', 'Продолжил')
GROUP BY C.CourseID, C.CourseName, C.Level, C.CourseType
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM Enrollments E2
    WHERE E2.Status IN ('Зачислен', 'Продолжил')
    GROUP BY E2.CourseID
);
