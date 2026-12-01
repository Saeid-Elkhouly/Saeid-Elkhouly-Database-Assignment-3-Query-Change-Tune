-- Task 13

-- Create website schema
IF SCHEMA_ID(N'website') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA website');
END;
GO

-- Create website catalog table
IF OBJECT_ID(N'website.CourseCatalog', N'U') IS NULL
BEGIN
    CREATE TABLE website.CourseCatalog
    (
        CourseId INT NOT NULL,
        Code VARCHAR(30) NOT NULL,
        Title NVARCHAR(200) NOT NULL,
        CreditHours DECIMAL(5,2) NOT NULL,
        IsVisible BIT NOT NULL,
        SyncedAtUtc DATETIME2 NOT NULL,

        CONSTRAINT PK_WebsiteCourseCatalog
            PRIMARY KEY (CourseId)
    );
END;
GO


-- First Run: Initial synchronization

MERGE website.CourseCatalog AS Target
USING
(
    SELECT
        Id AS CourseId,
        Code,
        Title,
        CreditHours,
        IsActive
    FROM academic.Courses
) AS Source
ON Target.CourseId = Source.CourseId

WHEN MATCHED AND
(
       Target.Code <> Source.Code
    OR Target.Title <> Source.Title
    OR Target.CreditHours <> Source.CreditHours
    OR Target.IsVisible <> Source.IsActive
)
THEN
    UPDATE SET
        Target.Code = Source.Code,
        Target.Title = Source.Title,
        Target.CreditHours = Source.CreditHours,
        Target.IsVisible = Source.IsActive,
        Target.SyncedAtUtc = SYSUTCDATETIME()

WHEN NOT MATCHED BY TARGET AND Source.IsActive = 1
THEN
    INSERT
    (
        CourseId,
        Code,
        Title,
        CreditHours,
        IsVisible,
        SyncedAtUtc
    )
    VALUES
    (
        Source.CourseId,
        Source.Code,
        Source.Title,
        Source.CreditHours,
        1,
        SYSUTCDATETIME()
    )

OUTPUT
    $action AS ActionTaken,
    inserted.CourseId,
    inserted.Code,
    inserted.Title;


-- Prepare test data

DECLARE @CourseToRename INT;
DECLARE @CourseToDeactivate INT;

SELECT @CourseToRename = MIN(Id)
FROM academic.Courses
WHERE IsActive = 1;

SELECT @CourseToDeactivate = MIN(Id)
FROM academic.Courses
WHERE IsActive = 1
  AND Id > @CourseToRename;

IF @CourseToRename IS NULL OR @CourseToDeactivate IS NULL
BEGIN
    THROW 50001, 'At least two active courses are required for this test.', 1;
END;

-- Rename one active course
UPDATE academic.Courses
SET Title = LEFT(Title, 180) + N' - Sync Test'
WHERE Id = @CourseToRename;

-- Deactivate another active course
UPDATE academic.Courses
SET IsActive = 0
WHERE Id = @CourseToDeactivate;


-- Second Run: Synchronize the changes

MERGE website.CourseCatalog AS Target
USING
(
    SELECT
        Id AS CourseId,
        Code,
        Title,
        CreditHours,
        IsActive
    FROM academic.Courses
) AS Source
ON Target.CourseId = Source.CourseId

WHEN MATCHED AND
(
       Target.Code <> Source.Code
    OR Target.Title <> Source.Title
    OR Target.CreditHours <> Source.CreditHours
    OR Target.IsVisible <> Source.IsActive
)
THEN
    UPDATE SET
        Target.Code = Source.Code,
        Target.Title = Source.Title,
        Target.CreditHours = Source.CreditHours,
        Target.IsVisible = Source.IsActive,
        Target.SyncedAtUtc = SYSUTCDATETIME()

WHEN NOT MATCHED BY TARGET AND Source.IsActive = 1
THEN
    INSERT
    (
        CourseId,
        Code,
        Title,
        CreditHours,
        IsVisible,
        SyncedAtUtc
    )
    VALUES
    (
        Source.CourseId,
        Source.Code,
        Source.Title,
        Source.CreditHours,
        1,
        SYSUTCDATETIME()
    )

OUTPUT
    $action AS ActionTaken,
    inserted.CourseId,
    inserted.Code,
    inserted.Title;


-- Third Run: No changes should be detected

MERGE website.CourseCatalog AS Target
USING
(
    SELECT
        Id AS CourseId,
        Code,
        Title,
        CreditHours,
        IsActive
    FROM academic.Courses
) AS Source
ON Target.CourseId = Source.CourseId

WHEN MATCHED AND
(
       Target.Code <> Source.Code
    OR Target.Title <> Source.Title
    OR Target.CreditHours <> Source.CreditHours
    OR Target.IsVisible <> Source.IsActive
)
THEN
    UPDATE SET
        Target.Code = Source.Code,
        Target.Title = Source.Title,
        Target.CreditHours = Source.CreditHours,
        Target.IsVisible = Source.IsActive,
        Target.SyncedAtUtc = SYSUTCDATETIME()

WHEN NOT MATCHED BY TARGET AND Source.IsActive = 1
THEN
    INSERT
    (
        CourseId,
        Code,
        Title,
        CreditHours,
        IsVisible,
        SyncedAtUtc
    )
    VALUES
    (
        Source.CourseId,
        Source.Code,
        Source.Title,
        Source.CreditHours,
        1,
        SYSUTCDATETIME()
    )

OUTPUT
    $action AS ActionTaken,
    inserted.CourseId,
    inserted.Code,
    inserted.Title;


-- Verify final website catalog

SELECT *
FROM website.CourseCatalog
ORDER BY CourseId;
GO
