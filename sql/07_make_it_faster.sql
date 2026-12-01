/*
CREATE INDEX IX_Users_Email        ON [identity].Users (Email)        INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName     ON [identity].Users (LastName)     INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number    ON finance.Invoices (InvoiceNumber);
*/

-- 7.1
--before
SET STATISTICS IO ON;
SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;
SET STATISTICS IO OFF;

--after
SET STATISTICS IO ON;
SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-01'
AND CreatedAtUtc < '2026-04-01';
SET STATISTICS IO OFF;

-- 7.2
--before
SET STATISTICS IO ON;
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc,SYSUTCDATETIME()) <= 30;
SET STATISTICS IO OFF;

--after
SET STATISTICS IO ON;
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, SYSUTCDATETIME())
AND PaidAtUtc <= SYSUTCDATETIME();
SET STATISTICS IO OFF;

-- 7.3 
--before:
SET STATISTICS IO ON;
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';
SET STATISTICS IO OFF;

--after
SET STATISTICS IO ON
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';
SET STATISTICS IO OFF;

-- 7.4 
--before
SET STATISTICS IO ON
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;
SET STATISTICS IO OFF;

--after
SET STATISTICS IO ON
SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;
SET STATISTICS IO OFF;

-- 7.5 
--before:
SET STATISTICS IO ON
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';
SET STATISTICS IO OFF;

--after
SET STATISTICS IO ON
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';
SET STATISTICS IO OFF;

-- 7.6 
DECLARE @Email NVARCHAR(320) = N'...';
--before
SET STATISTICS IO ON
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);
SET STATISTICS IO OFF;

--after
DECLARE @Email1 NVARCHAR(320) = N'...';

SET STATISTICS IO ON
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email1;
SET STATISTICS IO OFF;

-- 7.7 
DECLARE @LastName NVARCHAR(100) = N'Hassan';
--before
SET STATISTICS IO ON
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL
OR LastName = @LastName);
SET STATISTICS IO OFF;

--after
-- 7.7 
DECLARE @LastName1 NVARCHAR(100) = N'Hassan';

SET STATISTICS IO ON
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName1 IS NULL
OR LastName = @LastName1)
OPTION (RECOMPILE);
SET STATISTICS IO OFF;

-- 7.8 
--before
SET STATISTICS IO ON
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE CAST(PaidAtUtc AS DATE) = '2026-03-01';
SET STATISTICS IO OFF;

--after
SET STATISTICS IO ON
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= '2026-03-01'
AND PaidAtUtc < '2026-03-02';
SET STATISTICS IO OFF;











