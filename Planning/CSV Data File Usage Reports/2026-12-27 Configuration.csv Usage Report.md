# Configuration.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It turns the GUID of a model's fabrication configuration into the id that picks the project's systems for the System list.

## Summary

- **Tools that depend on it:** 2 (System assigner on the ribbon, the Kelly Assigners pane)
- **Updaters that depend on it:** None
- **Columns used:** 2 of 5
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A model whose configuration GUID has no row raises an error when the system list is read, which also leaves other assigner lists unfilled. A row with a wrong `Id` picks another configuration's project systems.
- **Most important finding:** a fabrication configuration that is not in the file does not just lose the System list: the Detailing Package, Line Number, Spool Number and Module Number lists on the ribbon are not filled when the model opens, and the Kelly Assigners pane gets no lists.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/Configuration.csv` |
| Size and rows | 0.4 KB, 6 rows, 5 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `Fabrication.Configuration` |
| Record type | `ConfigurationRecord` in `Kelly-Domain/src/Projects/ConfigurationRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it (`Kelly-Domain/src/Data/DataStore.cs:207`), and the store indexes the rows by `Guid`; the first row of a GUID wins (`Kelly-Domain/src/Data/DataStore.cs:42`).
2. No cache or model is built from it.
3. `DataStore.FindConfiguration` returns the row of a GUID (`Kelly-Domain/src/Data/DataStore.cs:100`). Its one caller, `ProjectSystemQueries.GetConfiguration`, throws when there is none (`Kelly-Domain/src/Projects/ProjectSystemQueries.cs:14`).

## Where it is used

### 1. The configuration of the model

`SystemDocumentCache` reads the GUID of the model's fabrication configuration, gets the row's `Id`, and reads that configuration's project systems from `ProjectToSystem.csv` (`Kelly-Revit-Logic-v5/src/Caches/SystemDocumentCache.cs:50`).

With no row the error is not handled there. When a model opens, one error handler covers all the ribbon lists, and they are filled in the order Service, System, Detailing Package, Line Number, Spool Number, Module Number (`Kelly-Revit-v5/modules/Trade.All/Commands/Assigners/AssignerComboBoxPopulator.cs:54`), so the error at System stops the four after it. The pane reads the systems before any context's list (`Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerValueReader.cs:40`), so it loads none. Choosing a service on the ribbon raises the same error (`Kelly-Revit-v5/modules/Trade.All/Commands/Assigners/ServiceContext/ComboBox/ServiceComboBoxEventHandler.cs:39`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| System assigner (ribbon): list | Trade.All | Which project systems are listed; an error for an unknown configuration |
| Kelly Assigners pane | Trade.All | Its System list, and every other list when the configuration is unknown |

## Columns

| Column | Used | For |
|---|---|---|
| `Description` | No | - |
| `Guid` | Key | Matched to the model's fabrication configuration GUID |
| `Id` | Key | Matched to `ConfigurationId` in `ProjectToSystem.csv` |
| `Name` | No | - |
| `Notes` | No | - |

## What does not use it

- **The configuration name:** the match is on GUID only, so renaming a row, or a configuration with a familiar name and a new GUID, changes nothing or is not found.
- **Materials, connectors and other fabrication data:** their files do not look up this one; the only caller of the lookup is the system list.

## Data findings

- **One GUID on two rows:** ids 3 (SheetMetalDatabase) and 7 (JHK Sheet Metal Database 2025) share a GUID. A model on it gets id 3; id 7 is never used. No effect today, because `ProjectToSystem.csv` has no rows for either.
- **Ids without project systems:** `ProjectToSystem.csv` has rows only for ids 1, 2 and 5.
- **The default record:** id 1 has the all-zero GUID and the name `-`, and 2 `ProjectToSystem.csv` rows point to it.
- **Constant column:** `Notes` is `-` in every row.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
