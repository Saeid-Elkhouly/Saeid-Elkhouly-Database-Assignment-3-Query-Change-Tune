-- 11.1 
UPDATE academic.Courses
SET PassingScore = 65
WHERE DepartmentId = 18;


-- 11.2 
UPDATE delivery.Enrollments
SET FinalGrade =
    CASE
        WHEN FinalScore >= 90 THEN 'A'
        WHEN FinalScore >= 80 THEN 'B'
        WHEN FinalScore >= 70 THEN 'C'
        WHEN FinalScore >= 60 THEN 'D'
        ELSE 'F'
    END
WHERE EnrollmentStatusId = 4
  AND FinalScore IS NOT NULL;

-- 11.3
UPDATE [identity].Roles
SET IsDeleted = 1
WHERE Id = 6
  AND IsDeleted = 0;


-- 11.4 C
IF OBJECT_ID(N'finance.PaymentStaging', N'U') IS NULL
BEGIN
    SELECT TOP (0)
        InvoiceId,
        PaymentMethodId,
        Amount,
        CurrencyCode,
        ExternalReference,
        PaidAtUtc,
        CreatedByUserId,
        CreatedAtUtc,
        Kind,
        Status
    INTO finance.PaymentStaging
    FROM finance.Payments;
END;

INSERT INTO finance.PaymentStaging
(
    InvoiceId,
    PaymentMethodId,
    Amount,
    CurrencyCode,
    ExternalReference,
    PaidAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    Kind,
    Status
)
SELECT TOP (3)
    InvoiceId,
    PaymentMethodId,
    Amount,
    CurrencyCode,
    ExternalReference,
    PaidAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    Kind,
    Status
FROM finance.Payments
ORDER BY Id;

-- Verify the 3 loaded rows
SELECT *
FROM finance.PaymentStaging;

-- Empty the staging table
TRUNCATE TABLE finance.PaymentStaging;