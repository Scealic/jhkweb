# ProductRange.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It takes an element's JHK Product Range number to the range whose yes/no defaults (`ProductRangeParameterDefaults.csv`) the Default Values updater writes.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** 1 (Default Values)
- **Columns used:** 2 of 3
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A missing range, or a wrong number, gives the elements of that range No for every empty JHK yes/no parameter, without a message; a wrong `Id` gives them another range's defaults or none.
- **Most important finding:** elements in a product range that has no row here, among them range 12 (Fixtures, Air Devices in `CategoryType.csv`), silently get No for every empty JHK yes/no parameter.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ProductRange.csv` |
| Size and rows | 0.3 KB, 19 rows, 3 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.USP_Table_ProductRange_ReadAll` |
| Record type | `ProductRangeRecord` in `Kelly-Domain/src/Products/ProductRangeRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.ProductRanges` (`Kelly-Domain/src/Data/DataStore.cs:218`).
2. `ProductRangeCache` builds one `ProductRange` model per row and adds the defaults whose `ProductRangeId` is the row's `Id` (`Kelly-Domain/src/Caches/ProductRangeCache.cs:16`).
3. `App.OnStartup` registers the list (`Kelly-Revit-v5/src/App.cs:68`), and the code reads it through `DataFiles.ProductRanges`. `ProductRangeTools.Find` returns the first range whose `Number` matches (`Kelly-Domain/src/Products/ProductRangeTools.cs:14`).

## Where it is used

### 1. Default of an empty JHK yes/no parameter

For each element, `CheckboxDefaultElementService` takes the writable yes/no parameters that have no value, have a name starting with `Jhk` and are not retired, and finds the range of the element's JHK Product Range (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/CheckboxDefaultElementService.cs:49`). It writes the range's default for each parameter, or 0 (No) when there is no range or no default (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/CheckboxDefaultElementService.cs:53`). A parameter that already has a value is left as it is, so a later change in the file does not reach it.

The service is part of the Default Values updater, which is on by default and runs by itself when an element is added (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/DefaultValuesAutoUpdaterConfiguration.cs:10`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Default Values updater | Host | Which defaults fill the empty JHK yes/no parameters of an added element |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

## Columns

| Column | Used | For |
|---|---|---|
| `Id` | Key | Joins the range to its rows in `ProductRangeParameterDefaults.csv` |
| `Name` | Copied only | - |
| `Number` | Key | Matched to JHK Product Range |

## What does not use it

- **`CategoryType.csv`:** it has its own product range numbers and names, and it, not this file, decides what can be spooled and which product range schedules are made.
- **The value of JHK Product Range:** on a fabrication part it is copied from the part (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/FabricationPartInstanceElementService.cs:31`), not from this file.
- **The `ComponentCategoryType` enum:** it holds product range numbers in code, and tools that use it do not follow a change in this file.

## Data findings

- **Ranges in `CategoryType.csv` with no row here:** 0, 12, 15, 24, 25, 26 and 95. Their elements get No for every empty JHK yes/no parameter.
- **Defaults without a range:** `ProductRangeParameterDefaults.csv` has four rows for `ProductRangeId` 12, and no row here has that `Id`, so they are never read. All four are 0, the same as the fallback, so nothing differs today.
- **A range without defaults:** `Id` 19 (Non-Export, number 96) has no default rows, so its elements get No.
- **`Id` and `Number` differ:** for example `Id` 20 is number 100 (Ancillaries) and `Id` 15 is number 20 (Sleeve). The defaults file points at `Id`, so editing it by product range number would change the wrong range.
- **No duplicate keys:** every `Id` and every `Number` appears once.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
