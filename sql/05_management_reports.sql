-- Task 5 — Management Reports

--5.1
SELECT Code,Title,CreditHours
FROM [academic].[Courses]
ORDER BY CreditHours DESC,Title

--5.2
SELECT TOP(5) Id
FROM [identity].[StudentProfiles]

--5.3
SELECT *
FROM [identity].[Users]
WHERE Email LIKE ' % '

--5.4
SELECT Email
FROM [identity].[Users]
WHERE Email <> LOWER(Email) COLLATE Latin1_General_CS_AS;

--5.5
SELECT Email
FROM [identity].[Users]
WHERE Email NOT LIKE '%@%.%'

--5.6
SELECT DISTINCT 
    SUBSTRING(Email, CHARINDEX('@', Email)+1, LEN(Email)) AS EmailProvider
FROM [identity].[Users]
WHERE Email LIKE '%@%' --بما ان ال where بتتنفذ الاول احنا علشان نمنع اي error بنشوف ان اصلا فيه @ ولا لا
ORDER BY EmailProvider ASC;

--5.7
SELECT *
FROM [identity].[Users]
ORDER BY LastLoginAtUtc DESC,CreatedAtUtc

--5.8
SELECT *
FROM [finance].[Payments]
WHERE PaidAtUtc >= '2026-10-01' AND PaidAtUtc <'2026-11-01'

--5.9
SELECT * FROM sys.time_zone_info
ORDER BY name

SELECT *
FROM [finance].[Payments]
WHERE CAST(
        CreatedAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' 
        AS TIME
      ) >= '00:00:00'
  AND CAST(
        CreatedAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' 
        AS TIME
      ) < '05:00:00';

--5.10
SELECT DATENAME(WEEKDAY,SessionDate )
FROM [attendance].[AttendanceSessions]

SELECT *
FROM [attendance].[AttendanceSessions]
WHERE DATENAME(WEEKDAY,SessionDate ) = 'Friday'

--5.11
SELECT *
FROM [identity].[Users]
WHERE 
    -- Local 11-digit format (e.g., 01012345678)
    PhoneNumber LIKE '01[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
    -- International format with +20 (13 chars, e.g., +201012345678)
    OR PhoneNumber LIKE '+201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
    -- International format with 20 (12 digits, e.g., 201012345678)
    OR PhoneNumber LIKE '201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
    -- International format with 0020 (14 digits, e.g., 00201012345678)
    OR PhoneNumber LIKE '00201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]';

--5.12
SELECT CONCAT(
    SUBSTRING(PhoneNumber, 1, 3),
    REPLICATE('*', LEN(PhoneNumber) - 5),
    SUBSTRING(PhoneNumber, LEN(PhoneNumber) - 1, 2)
) AS MaskedPhone
FROM [identity].[Users]; --دا حل 

SELECT 
    STUFF(
        PhoneNumber, 
        4, 
        LEN(PhoneNumber) - 5, 
        REPLICATE('*', CASE WHEN LEN(PhoneNumber) > 5 THEN LEN(PhoneNumber) - 5 ELSE 0 END)
    ) AS MaskedPhone
FROM [identity].[Users]; -- دا حل تاني ب method stuff

--5.13
SELECT 
    InvoiceNumber,
    TRY_CAST(
        RIGHT(InvoiceNumber, CHARINDEX('-', REVERSE(InvoiceNumber)) - 1) 
        AS BIGINT
    ) AS RunningNumber
FROM [finance].[Invoices]
ORDER BY RunningNumber;

--5.14
SELECT 
    EstimatedMinutes,
    Title,
    CASE 
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        ELSE CONCAT(EstimatedMinutes / 60, ' h ', EstimatedMinutes % 60, ' min')
    END AS FormattedLength
FROM [content].[Lessons];

--5.15
SELECT *
FROM [communication].[Announcements]
WHERE Title LIKE '%[0-9][%]%';

SELECT *
FROM [communication].[Announcements]
WHERE Body LIKE '%[0-9][%]%';

--5.16
SELECT TOP (5) WITH TIES
    Id,
    InvoiceNumber,
    TotalAmount
FROM [finance].[Invoices]
ORDER BY TotalAmount DESC;

--5.17
SELECT TOP (10) PERCENT
    InvoiceID
FROM [finance].[Payments]
ORDER BY Amount DESC;

--5.18
SELECT *
FROM [delivery].[Sections]
WHERE Location <> 'Hall A' 
   OR Location IS NULL;

--5.19
SELECT 
    Id,
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS AmountOwed,

    -- 1. Payment Status
    CASE 
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS PaymentStatus,

    -- 2. Overdue Status
    CASE 
        WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS OverdueStatus,

    -- 3. Percentage Paid to 1 decimal place
    CAST(
        ISNULL((PaidAmount * 100.0) / NULLIF(TotalAmount, 0), 0) 
        AS DECIMAL(5, 1)
    ) AS PercentagePaid

FROM [finance].[Invoices]
WHERE TotalAmount > PaidAmount
ORDER BY AmountOwed DESC;

--5.20
DECLARE @PageNumber INT = 3;
DECLARE @PageSize INT = 20;

SELECT *
FROM [identity].[Users]
ORDER BY CreatedAtUtc DESC
OFFSET ((@PageNumber-1)* @PageSize) ROWS
FETCH NEXT @PageSize ROWS ONLY

--5.21
DECLARE @LastSeenId BIGINT = 500000; 
SELECT TOP (50) *
FROM [operations].[AuditLogs] 
WHERE Id > @LastSeenId
ORDER BY Id ASC;

--5.22
SELECT TOP (10) *
FROM [finance].[Payments]
ORDER BY PaidAtUtc DESC, Id DESC; 

--5.23
SELECT DISTINCT TOP (10)
       UPPER(TRIM(Title)) AS Title,
       LEN(TRIM(Title)) AS TitleLength,
       CASE
           WHEN EstimatedMinutes IS NULL THEN 'Not set'
           WHEN EstimatedMinutes <= 15 THEN 'Quick'
           WHEN EstimatedMinutes <= 45 THEN 'Standard'
           ELSE 'Long'
       END AS DurationCategory
FROM content.Lessons
WHERE IsPublished = 1
AND LEN(LTRIM(RTRIM(Title))) > 40
ORDER BY TitleLength DESC;

--5.24
SELECT DISTINCT TOP (12)
       CONVERT(CHAR(7), DueAtUtc, 120) AS DueMonth,
       CurrencyCode,
       CASE
           WHEN PaidAmount = 0 THEN 'Not paid'
           ELSE 'Partially paid'
       END AS PaymentState
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
AND PaidAmount < TotalAmount
ORDER BY DueMonth DESC;









