CREATE TABLE [Students] (
    [StudentID] int NOT NULL UNIQUE,
    [FirstName] varchar(50) NOT NULL,
    [MiddleName] varchar(50),
    [LastName] varchar(50) NOT NULL,
    [BirthDate] date,
    [Email] varchar(100),
    [PhoneNumber] varchar(20),
    PRIMARY KEY ([StudentID])
);

CREATE TABLE [Courses] (
    [CourseID] int NOT NULL UNIQUE,
    [CourseName] varchar(100) NOT NULL,
    [Level] varchar(30),
    [CourseType] varchar(50),
    [Price] money NOT NULL,
    PRIMARY KEY ([CourseID])
);

CREATE TABLE [Teachers] (
    [TeacherID] int NOT NULL UNIQUE,
    [FirstName] varchar(50) NOT NULL,
    [MiddleName] varchar(50),
    [LastName] varchar(50) NOT NULL,
    [Specialization] varchar(100),
    [Email] varchar(100),
    [PhoneNumber] varchar(20),
    [HireDate] date NOT NULL,
    PRIMARY KEY ([TeacherID])
);

CREATE TABLE [Lessons] (
    [LessonID] int NOT NULL UNIQUE,
    [Topic] varchar(150) NOT NULL,
    [LessonDate] datetime NOT NULL,
    PRIMARY KEY ([LessonID])
);

CREATE TABLE [Enrollments] (
    [EnrollmentID] int NOT NULL UNIQUE,
    [EnrollmentDate] date NOT NULL,
    [Status] varchar(30) NOT NULL,
    [StudentID] int NOT NULL,
    [CourseID] int NOT NULL,
    PRIMARY KEY ([EnrollmentID])
);

CREATE TABLE [CourseTeacher] (
    [CourseTeacherID] int NOT NULL UNIQUE,
    [CourseID] int NOT NULL,
    [TeacherID] int NOT NULL,
    PRIMARY KEY ([CourseTeacherID])
);

CREATE TABLE [Schedule] (
    [ScheduleID] int NOT NULL UNIQUE,
    [Weekday] varchar(20) NOT NULL,
    [Audience] int NOT NULL,
    [StartTime] time NOT NULL,
    [EndTime] time NOT NULL,
    [LessonID] int NOT NULL,
    [CourseTeacherID] int NOT NULL,
    PRIMARY KEY ([ScheduleID])
);

ALTER TABLE [Enrollments] ADD CONSTRAINT [Enrollments_fk3] FOREIGN KEY ([StudentID]) REFERENCES [Students]([StudentID]);
ALTER TABLE [Enrollments] ADD CONSTRAINT [Enrollments_fk4] FOREIGN KEY ([CourseID]) REFERENCES [Courses]([CourseID]);

ALTER TABLE [CourseTeacher] ADD CONSTRAINT [CourseTeacher_fk1] FOREIGN KEY ([CourseID]) REFERENCES [Courses]([CourseID]);
ALTER TABLE [CourseTeacher] ADD CONSTRAINT [CourseTeacher_fk2] FOREIGN KEY ([TeacherID]) REFERENCES [Teachers]([TeacherID]);

ALTER TABLE [Schedule] ADD CONSTRAINT [Schedule_fk5] FOREIGN KEY ([LessonID]) REFERENCES [Lessons]([LessonID]);
ALTER TABLE [Schedule] ADD CONSTRAINT [Schedule_fk6] FOREIGN KEY ([CourseTeacherID]) REFERENCES [CourseTeacher]([CourseTeacherID]);
