# GroupTypeId.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** Only as a check while the data loads: the group named by each shared parameter definition must exist and be a group Revit knows. No tool or updater uses the group afterwards.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** None
- **Columns used:** 2 of 3
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A missing row for a group that a definition names stops the load with the same prompt. A group name Revit does not have also stops the load, but with an error the loader does not catch.
- **Most important finding:** the only thing that reads the group name is the check that can stop the add-in from starting, so the file can only cause failures.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/GroupTypeId.csv` |
| Size and rows | 4.2 KB, 121 rows, 3 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `revit.GroupTypeId` |
| Record type | `GroupTypeIdRecord` in `Kelly-Domain/src/Parameters/GroupTypeIdRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.GroupTypeIds` (`Kelly-Domain/src/Data/DataStore.cs:214`), and the store indexes the rows by `Id`, first row wins (`Kelly-Domain/src/Data/DataStore.cs:47`).
2. `ExternalParameterDefinitionCache` takes the row of each definition's `GroupTypeId` (`Kelly-Domain/src/Caches/ExternalParameterDefinitionCache.cs:57`) and keeps its `Name`, trimmed and in capitals, as `GroupTypeName` (`Kelly-Domain/src/Parameters/ExternalParameterDefinition.cs:36`).
3. The rest of the code finds a row only through `DataStore.FindGroupTypeId`, which matches on `Id` (`Kelly-Domain/src/Data/DataStore.cs:131`).

## Where it is used

### 1. The check of each definition's group

A definition whose group has no row throws while it is built (`Kelly-Domain/src/Parameters/ExternalParameterDefinition.cs:21`), and `DataFileLoader` turns that into the data error prompt (`Kelly-Revit-Logic-v5/src/Caches/DataFileLoader.cs:75`). `DataFileService` also looks up each name among the properties of Revit's `GroupTypeId`, case ignored (`Kelly-Revit-Logic-v5/src/Caches/DataFileService.cs:74`). An unknown name throws `ArgumentNullException` (`Kelly-Revit-Logic-v5/src/Common/GroupTypeIdTools.cs:17`), which is not among the exceptions `DataFileLoader` catches, and its message does not say which group or definition is wrong. The result is thrown away.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Startup and Reload Data | Host | Whether the data loads |

## Columns

| Column | Used | For |
|---|---|---|
| `Description` | No | - |
| `Id` | Key | Matched to the definition's `GroupTypeId` |
| `Name` | Yes | The load check |

## What does not use it

- **The group a parameter sits in on screen:** it comes from the project or family parameter itself; no code creates a shared parameter in a group taken from this file.
- **The revision stamp:** it adds its family parameters to Identity Data, written in the code (`Kelly-Revit-Logic-v5/src/Documents/DocumentExtensions.cs:1738`).
- **`GroupName` and `GroupInProperties` of `ExternalParameterDefinition.csv`:** separate columns that are never read.

## Data findings

- **Rows that are never looked up:** the 291 definitions name 11 groups, so 110 of the 121 rows are not used.
- **The groups in use:** Geometry 80, Data 47, Materials 38, Construction 34, IdentityData 34, Text 24, Phasing 10, Electrical 10, Graphics 7, MechanicalAirflow 6 and General 1.
- **No duplicate keys or names:** `Id` and `Name` are unique and no name has leading or trailing spaces. Three descriptions repeat, which has no effect.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
