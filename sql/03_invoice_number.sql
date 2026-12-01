--- Task 3 — Invoice Numbers
-- 3.1
SELECT *
FROM [finance].[Invoices]

CREATE SEQUENCE finance.InvoiceSequence
START WITH 1
INCREMENT BY 1

SELECT NEXT VALUE FOR  finance.InvoiceSequence

DECLARE @SequenceNumber BIGINT = NEXT VALUE FOR  finance.InvoiceSequence
DECLARE @InvoiceNumber VARCHAR(50) = CONCAT('LAB-INV-',YEAR(SYSUTCDATETIME()),'-',RIGHT('000000'+CAST(@SequenceNumber As varchar(20)),6))
SELECT @InvoiceNumber AS InvoiceNumber


--3.2
SELECT *
FROM [identity].[StudentProfiles]

INSERT INTO [finance].[Invoices](InvoiceNumber,StudentId,TermId,TotalAmount,DueAtUtc)
OUTPUT inserted.InvoiceNumber
VALUES(@InvoiceNumber,1,1,4500,DATEADD(Day,30,SYSUTCDATETIME())) 


-- 3.3
BEGIN TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceSequence
    AS NumberInsideTransaction; --51

ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceSequence
    AS NumberAfterRollback;  -- 52

