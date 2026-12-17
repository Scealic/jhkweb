/*
Kelly Tools For Revit operation log, totals by month and operation, for hours saved by year.
Read-only: two SELECT statements on dbo.OperationServiceLog in the VCS database. Nothing is written.
Run in SQL Server Management Studio with the VCS database selected.
Save each result grid as CSV (right-click the grid > Save Results As...) into this folder:
  1. "KTR Operations By Month.csv"
  2. "KTR Users By Year.csv"
*/
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT
    YEAR(TransactionTime)                     AS [Year],
    MONTH(TransactionTime)                    AS [Month],
    TransactionName                           AS OperationName,
    COUNT(*)                                  AS OperationCount,
    SUM(CAST(ObjectCountSelected AS bigint))  AS ObjectCountSelected,
    SUM(CAST(ObjectCountAdded AS bigint))     AS ObjectCountAdded,
    SUM(CAST(ObjectCountModified AS bigint))  AS ObjectCountModified,
    SUM(CAST(ObjectCountDeleted AS bigint))   AS ObjectCountDeleted,
    SUM(TransactionDuration)                  AS ApiSecondsTotal
FROM dbo.OperationServiceLog
GROUP BY YEAR(TransactionTime), MONTH(TransactionTime), TransactionName
ORDER BY [Year], [Month], OperationName;

SELECT
    YEAR(TransactionTime)                     AS [Year],
    COUNT(DISTINCT Username)                  AS UserCount,
    COUNT(DISTINCT CAST(TransactionTime AS date)) AS DaysWithUse
FROM dbo.OperationServiceLog
GROUP BY YEAR(TransactionTime)
ORDER BY [Year];
