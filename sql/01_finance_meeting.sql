-- Task 1 — The Finance Meeting
SELECT *
INTO #LateUnpaidInvoices
FROM finance.Invoices
WHERE DueAtUtc IS NOT NULL
    AND DueAtUtc < SYSUTCDATETIME()
    AND PaidAmount < TotalAmount;


-- Task 1.1
SELECT
    InvoiceNumber,
    StudentId,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS [Remaining Amount],
    DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME()) AS [Late Days]
FROM #LateUnpaidInvoices;


-- Task 1.2
SELECT
    InvoiceNumber,
    CASE
        WHEN SYSUTCDATETIME() > DATEADD(MONTH, 2, DueAtUtc)
            OR (TotalAmount - PaidAmount) > 10000
            THEN 'Urgent'
        WHEN SYSUTCDATETIME() > DATEADD(MONTH, 1, DueAtUtc)
            THEN 'Medium'
        ELSE 'Low'
    END AS [Priority]
FROM #LateUnpaidInvoices;


-- Task 1.3
SELECT
    InvoiceNumber,
    StudentId,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS [Remaining Amount],
    DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME()) AS [Late Days],
    CASE
        WHEN SYSUTCDATETIME() > DATEADD(MONTH, 2, DueAtUtc)
            OR (TotalAmount - PaidAmount) > 10000
            THEN 'Urgent'
        WHEN SYSUTCDATETIME() > DATEADD(MONTH, 1, DueAtUtc)
            THEN 'Medium'
        ELSE 'Low'
    END AS [Priority]
FROM #LateUnpaidInvoices
ORDER BY
    CASE
        WHEN SYSUTCDATETIME() > DATEADD(MONTH, 2, DueAtUtc)
            OR (TotalAmount - PaidAmount) > 10000
            THEN 1
        WHEN SYSUTCDATETIME() > DATEADD(MONTH, 1, DueAtUtc)
            THEN 2
        ELSE 3
    END,
    (TotalAmount - PaidAmount) DESC;



