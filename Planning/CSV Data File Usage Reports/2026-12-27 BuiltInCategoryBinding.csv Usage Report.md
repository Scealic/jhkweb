# BuiltInCategoryBinding.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It decides which shared parameters a project is checked for when it is opened or created: only those with at least one category for the running Revit version. No code binds a parameter to the categories it lists.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** None
- **Columns used:** 2 of 5
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A definition with no row for the running Revit version is not checked, so a project that lacks it is not reported, without a message.
- **Most important finding:** the installed file has no rows for Revit 2026 or 2027, so in those versions the missing shared parameter check reports nothing.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/BuiltInCategoryBinding.csv` |
| Size and rows | 3.5 MB, 89146 rows, 5 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.BuiltInCategory` joined to `dbo.LinkerExternalParameterDefinitionsToCategories` and `dbo.BuiltInCategoryMeta` |
| Record type | `BuiltInCategoryBindingRecord` in `Kelly-Domain/src/Categories/BuiltInCategoryBindingRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.BuiltInCategoryBindings` (`Kelly-Domain/src/Data/DataStore.cs:204`), and the store indexes the rows by `DefinitionId` and `RevitVersion` (`Kelly-Domain/src/Data/DataStore.cs:41`).
2. `ExternalParameterDefinitionCache` gives each definition the rows for the running Revit version (`Kelly-Domain/src/Caches/ExternalParameterDefinitionCache.cs:57`), as `BuiltInCategoryModel` items in `BuiltInCategoryWrappers` (`Kelly-Domain/src/Parameters/ExternalParameterDefinition.cs:40`).
3. The rest of the code sees them only through that list; `DataStore.FindBuiltInCategoryBindings` has no other caller (`Kelly-Domain/src/Data/DataStore.cs:94`).

## Where it is used

### 1. The missing shared parameter check

`ParameterDefinitionRules.GetDefinitionsToCheck` keeps the definitions that are not deprecated, not retired and have a category count above zero (`Kelly-Domain/src/Parameters/ParameterDefinitionRules.cs:22`). `GetMissingSharedParameterNames` then looks each one up in the project by GUID (`Kelly-Revit-Logic-v5/src/Documents/DocumentExtensionsJhk.cs:104`). Which categories are listed makes no difference.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Project open and create | Host | Which parameters are reported as missing |

## Columns

| Column | Used | For |
|---|---|---|
| `DefinitionId` | Key | Finds the rows of a definition |
| `ElementId` | Copied only | - |
| `Id` | Copied only | - |
| `Name` | Copied only | - |
| `RevitVersion` | Key | Picks the rows of the running Revit version |

## What does not use it

- **The categories of a view filter:** they come from the parameter's bindings in the project (`Kelly-Revit-Logic-v5/src/Views/ViewFilterVisibility.cs:22`), not from this file.
- **Binding reports:** they read the project's own bindings.
- **`BuiltInCategoryWrapperExtensions`:** it turns a row into a Revit category, but nothing calls it from outside itself (`Kelly-Revit-Logic-v5/src/Categories/BuiltInCategoryWrapperExtensions.cs:18`), so it is not a use.

## Data findings

- **No rows for Revit 2026 or 2027:** the years are 2021 to 2025. The add-in is built for 2024 to 2027.
- **Rows that are never looked up:** 51998 rows are for Revit 2021 to 2023.
- **What the check covers:** 214 of the 291 definitions have rows, the same 214 in every year, and 211 of them are checked in Revit 2024 and 2025; `JHK BIM Lite`, `JHK Thickness` and `JHK Description Flag` are left out as retired or deprecated. The other 77 definitions are never checked.
- **Far more rows than needed:** the code asks only whether a definition has any row for the year, but all 89146 rows are read and checked at every startup.
- **No duplicate or orphan rows:** no definition has a category twice in one year, and every `DefinitionId` is a definition.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
