# ProjectToSystem.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It adds a project's own assigned systems to the System list on the ribbon and in the Kelly Assigners pane, on top of the systems that match the model's services.

## Summary

- **Tools that depend on it:** 2 (System assigner on the ribbon, the Kelly Assigners pane)
- **Updaters that depend on it:** None
- **Columns used:** 3 of 5
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A missing or wrong row leaves its system out of the project's list, unless a service in the model matches it, or adds a system the project should not have. Nothing is written to the model by the file alone.
- **Most important finding:** it only matters for the 10 project numbers in it (9 numbers and `TBD`), and only to lengthen a list: every other model lists just the systems that match its services.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ProjectToSystem.csv` |
| Size and rows | 3.8 KB, 179 rows, 5 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `core.ProjectToSystem` |
| Record type | `ProjectToSystemRecord` in `Kelly-Domain/src/Projects/ProjectToSystemRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it (`Kelly-Domain/src/Data/DataStore.cs:220`), and the store indexes the rows by project number and configuration id (`Kelly-Domain/src/Data/DataStore.cs:50`).
2. No cache or model is built from it.
3. `DataStore.FindProjectToSystems` returns the rows of a project number (ignoring case and trailing spaces) and configuration id (`Kelly-Domain/src/Data/DataStore.cs:149`). Its one caller is `ProjectSystemQueries.GetProjectSystems` (`Kelly-Domain/src/Projects/ProjectSystemQueries.cs:49`).

## Where it is used

### 1. The project's own systems

`SystemDocumentCache` takes the model's Project Number and the id of its fabrication configuration (from `Configuration.csv`) and asks for the matching rows (`Kelly-Revit-Logic-v5/src/Caches/SystemDocumentCache.cs:54`). Each row's `SystemId` is looked up in `System.csv`; a row whose system is not there is skipped without a message (`Kelly-Domain/src/Projects/ProjectSystemQueries.cs:55`). With no rows, the list holds only the systems matched from the model's services.

| Tool or updater | Module | What the file affects |
|---|---|---|
| System assigner (ribbon): list | Trade.All | The extra systems listed for the project, also the ones a chosen service can select |
| Kelly Assigners pane, System | Trade.All | The same list |

## Columns

| Column | Used | For |
|---|---|---|
| `ConfigurationId` | Key | With `ProjectNumber`, finds the rows of the model |
| `Id` | No | - |
| `ProjectId` | No | - |
| `ProjectNumber` | Key | Matched to the model's Project Number |
| `SystemId` | Key | Finds the system in `System.csv` |

## What does not use it

- **`Project.csv`:** it is not loaded. The project number comes from the model's Project Information, and `ProjectId` is never followed to a project.
- **The system writers and view filters:** they look systems up in `System.csv` by signature. A system assigned here is listed, but the assignment itself is not checked when it is written.

## Data findings

- **Repeated assignments:** 29 of the 179 rows repeat an assignment (same project number, configuration and system). There is no visible effect: the ribbon skips a list item it already has, and the pane removes repeats.
- **The default configuration:** the only rows with configuration id 1, the all-zero GUID, are the 2 for project number `TBD`.
- **Configurations without rows:** rows exist only for configuration ids 1, 2 and 5. A model on the configurations with ids 3, 4 or 7 gets no project systems.
- **All systems exist:** every `SystemId` is in `System.csv`.
- **`ProjectId` disagrees with the number on 18 rows:** the project of that id in `Project.csv` has a different number. No effect, because the code never reads `ProjectId`.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
