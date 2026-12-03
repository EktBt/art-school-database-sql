USE ArtSchool;

/* 1. Вывести названия курсов с базовым уровнем. */
SELECT CourseName
FROM Courses
WHERE Level = 'Базовый';

/* 2. Вывести, сколько каждый студент посещает курсов. */
SELECT 
    StudentID, 
    COUNT(*) AS CoursesCount
FROM Enrollments
WHERE Status IN ('Зачислен', 'Продолжил')
GROUP BY StudentID;

/* 3. Вывести расписание на определенную дату (17 сентября 2025) с учителями. */
SELECT 
    l.Topic,
    s.Audience,
    s.StartTime,
    t.FirstName,
    t.LastName
FROM Lessons l
INNER JOIN Schedule s ON l.LessonID = s.LessonID
INNER JOIN CourseTeacher ct ON s.CourseTeacherID = ct.CourseTeacherID
INNER JOIN Teachers t ON ct.TeacherID = t.TeacherID
WHERE CAST(l.LessonDate AS DATE) = '2025-09-17';

/* 4. Группировка по датам занятий, где средняя продолжительность занятий превышает все остальные */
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

/* 5. Вывести стаж каждого преподавателя */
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

/* 6. Вывести курс, на котором учится больше всего студентов */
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

/* 7. Вывести информацию о самом недорогом курсе и сколько там учится студентов. */
SELECT 
    C.CourseID, 
    C.CourseName AS [Название курса], 
    C.Level AS [Уровень], 
    C.CourseType AS [Тип курса], 
    C.Price AS [Цена], 
    COUNT(E.StudentID) AS [Кол-во студентов]
FROM Courses C
LEFT JOIN Enrollments E 
    ON C.CourseID = E.CourseID 
    AND E.Status IN ('Зачислен', 'Продолжил')
WHERE C.Price = (SELECT MIN(Price) FROM Courses)
GROUP BY C.CourseID, C.CourseName, C.Level, C.CourseType, C.Price;

/* 8. Вывести информацию о преподавателях, которые ведут больше 3 курсов. */
SELECT 
    T.TeacherID, 
    T.FirstName AS [Фамилия], 
    T.MiddleName AS [Имя], 
    T.LastName AS [Отчество],
    T.Specialization AS [Специализация], 
    T.Email AS [Эл.почта], 
    T.PhoneNumber AS [Номер телефона], 
    T.HireDate AS [Дата принятия на работу], 
    COUNT(DISTINCT Ct.CourseID) AS [Кол-во курсов]
FROM Teachers T
INNER JOIN CourseTeacher Ct ON T.TeacherID = Ct.TeacherID
GROUP BY T.TeacherID, T.FirstName, T.MiddleName, T.LastName, T.Specialization, T.Email, T.PhoneNumber, T.HireDate
HAVING COUNT(DISTINCT Ct.CourseID) > 3;

/* 9. Вывести в каждой группе самого молодого студента. */
SELECT 
    E.CourseID AS [Номер группы], 
    S.FirstName AS [Фамилия], 
    S.MiddleName AS [Имя],
    S.LastName AS [Отчество], 
    S.BirthDate AS [Дата рождения]
FROM Students S
INNER JOIN Enrollments E ON S.StudentID = E.StudentID
WHERE E.Status IN ('Зачислен', 'Продолжил')
  AND S.BirthDate = (
      SELECT MAX(S2.BirthDate)
      FROM Students S2
      INNER JOIN Enrollments E2 ON S2.StudentID = E2.StudentID
      WHERE E2.CourseID = E.CourseID 
        AND E2.Status IN ('Зачислен', 'Продолжил')
  );

/* 10. Средний возраст студентов по каждому курсу. */
SELECT 
    E.CourseID AS [Номер группы], 
    CONCAT(
        AVG(DATEDIFF(MONTH, S.BirthDate, GETDATE())) / 12, ' лет ', 
        AVG(DATEDIFF(MONTH, S.BirthDate, GETDATE())) % 12, ' мес.'
    ) AS [Средний возраст]
FROM Students S
INNER JOIN Enrollments E ON S.StudentID = E.StudentID
WHERE E.Status IN ('Зачислен', 'Продолжил')
GROUP BY E.CourseID;

