-- Task 4 — Next Summer's Timetable
SELECT *
FROM [delivery].[AcademicTerms]

SELECT *
FROM [academic].[Courses]


INSERT INTO [delivery].[Sections] (TermId, CourseId,SectionCode,Capacity)
SELECT 15, CourseId,SectionCode,Capacity
FROM [delivery].[Sections]
WHERE TermId = 12;

SELECT *
FROM [delivery].[Sections]
WHERE TermId =15



