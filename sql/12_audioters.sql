-- Task 12.1: 

-- Create the history table if it does not exist
IF OBJECT_ID(N'operations.CoursePassingScoreHistory', N'U') IS NULL
BEGIN
    CREATE TABLE operations.CoursePassingScoreHistory
    (
        CourseId INT NOT NULL,
        CourseCode VARCHAR(30) NOT NULL,
        CourseTitle NVARCHAR(200) NOT NULL,
        OldPassingScore DECIMAL(5,2) NOT NULL,
        NewPassingScore DECIMAL(5,2) NOT NULL,
        ChangedAtUtc DATETIME2 NOT NULL,
        ChangedBy SYSNAME NOT NULL
    );
END;

-- Change the passing score of CS courses and record the changes
UPDATE academic.Courses
SET PassingScore = 70
OUTPUT
    inserted.Id,
    inserted.Code,
    inserted.Title,
    deleted.PassingScore,
    inserted.PassingScore,
    SYSUTCDATETIME(),
    ORIGINAL_LOGIN()
INTO operations.CoursePassingScoreHistory
(
    CourseId,
    CourseCode,
    CourseTitle,
    OldPassingScore,
    NewPassingScore,
    ChangedAtUtc,
    ChangedBy
)
WHERE DepartmentId = 1
  AND PassingScore <> 70;


-- Task 12.2: Archive and Delete Expired Announcements

-- Create the archive table if it does not exist
IF OBJECT_ID(N'communication.AnnouncementsArchive', N'U') IS NULL
BEGIN
    CREATE TABLE communication.AnnouncementsArchive
    (
        Id BIGINT NOT NULL,
        SectionId BIGINT NULL,
        Title NVARCHAR(200) NOT NULL,
        Body NVARCHAR(MAX) NOT NULL,
        PublishedAtUtc DATETIME2 NULL,
        ExpiresAtUtc DATETIME2 NULL,
        CreatedByUserId BIGINT NOT NULL,
        CreatedAtUtc DATETIME2 NOT NULL,
        UpdatedAtUtc DATETIME2 NOT NULL,
        Status TINYINT NOT NULL
    );
END;

-- Archive expired announcements while deleting them
DELETE FROM communication.Announcements
OUTPUT
    deleted.Id,
    deleted.SectionId,
    deleted.Title,
    deleted.Body,
    deleted.PublishedAtUtc,
    deleted.ExpiresAtUtc,
    deleted.CreatedByUserId,
    deleted.CreatedAtUtc,
    deleted.UpdatedAtUtc,
    deleted.Status
INTO communication.AnnouncementsArchive
(
    Id,
    SectionId,
    Title,
    Body,
    PublishedAtUtc,
    ExpiresAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    UpdatedAtUtc,
    Status
)
WHERE ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME());
GO


-- Verify Task 12.1
SELECT *
FROM operations.CoursePassingScoreHistory
ORDER BY ChangedAtUtc DESC;

-- Verify Task 12.2
SELECT *
FROM communication.AnnouncementsArchive
ORDER BY Id;
