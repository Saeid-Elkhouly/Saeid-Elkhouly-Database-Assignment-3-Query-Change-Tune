-- Task 2 — A New Department
--2.1
INSERT INTO [academic].[Departments](Name,Code)
VALUES('Data Science & Artificial Intelligence','DSAI')

Select Id
FROM [academic].[Departments]
Where Code = 'DSAI'

--2.2
INSERT INTO [academic].[Courses](Title,Code,CreditHours,PassingScore,DepartmentId)
VALUES(N'Introduction to Data Analysis','(DSAI-101)',3,60,18)

--2.3
SELECT *
FROM [delivery].[AcademicTerms]

INSERT INTO [delivery].[AcademicTerms](AcademicYear,Name,TermCode,StartDate,EndDate,RegistrationStartDate,RegistrationEndDate)
VALUES(2027,'Summer 2027','SUMMER','2027-06-15', '2027-08-31','2027-05-1','2027-06-10') 

--2.4
SELECT *
FROM [communication].[Announcements]

INSERT INTO [communication].[Announcements](Title, Body, CreatedByUserId)
VALUES(N'Summer 2027 Registration',N'Summer 2027 registration opens on 1 May 2027.',1) --انا مش عارف الصراحه ال column دا [CreatedByUserId] المفروض يخش فيه ايه

--2.5
SELECT *
FROM [identity].[Roles]

INSERT INTO [identity].[Roles](Code,Name)
VALUES('TEACHING_ASSISTANS','Teaching Assistants')
