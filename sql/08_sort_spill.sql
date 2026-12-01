SELECT
    s.name AS SchemaName,
    t.name AS TableName,
    SUM(p.rows) AS TotalRows
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
INNER JOIN sys.partitions AS p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY SUM(p.rows) DESC;

SELECT TOP (20)
    ActionCode,
    COUNT_BIG(*) AS ActualRows
FROM operations.AuditLogs
GROUP BY ActionCode
ORDER BY COUNT_BIG(*) DESC;

SELECT
    MAX(RowNum) AS TotalRowsProcessed
FROM
(
    SELECT
        ROW_NUMBER() OVER
        (
            ORDER BY ActionCode, OccurredAtUtc
        ) AS RowNum
    FROM operations.AuditLogs
) AS SortedLogs
OPTION (MAX_GRANT_PERCENT = 0.1, MAXDOP 1);