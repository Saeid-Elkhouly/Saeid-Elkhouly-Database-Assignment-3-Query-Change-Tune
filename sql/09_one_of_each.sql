-- 9.1 DISTINCT on a column without an index

SELECT DISTINCT
    ActionCode
FROM operations.AuditLogs;


-- 9.2 DISTINCT on a column that is already unique

SELECT DISTINCT TOP (100)
    Id
FROM operations.AuditLogs
ORDER BY Id;