# ProductRangeParameterDefaults.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It says, per product range, whether the Default Values updater fills an element's empty JHK Do Not Tag, Do Not Number, Do Not Schedule and Do Not Bill Material with Yes or No.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** 1 (Default Values)
- **Columns used:** 3 of 5
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A missing row, or a value that is not a whole number, gives No without a message; a wrong value stays on every element it was written to, because only empty parameters are filled.
- **Most important finding:** `Value` is read as a whole number only, so writing `True` or `Yes` for a default silently gives No, even though every row declares the type `bool`.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ProductRangeParameterDefaults.csv` |
| Size and rows | 2.5 KB, 76 rows, 5 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.ProductRangeParameterDefaults` |
| Record type | `ProductRangeParameterDefaultsRecord` in `Kelly-Domain/src/Products/ProductRangeParameterDefaultsRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.ProductRangeParameterDefault` (`Kelly-Domain/src/Data/DataStore.cs:219`), and the store indexes the rows by `ProductRangeId` (`Kelly-Domain/src/Data/DataStore.cs:49`).
2. `ProductRangeCache` adds each range's rows, as `ProductRangeParameterDefault` models, to its `ProductRange` from `ProductRange.csv` (`Kelly-Domain/src/Caches/ProductRangeCache.cs:20`).
3. `ProductRange.GetDefaultIntValue` takes the first row whose `Parameter` matches the parameter name, ignoring case, and reads its `Value` as a whole number (`Kelly-Domain/src/Products/ProductRange.cs:28`).

## Where it is used

### 1. Default of an empty JHK yes/no parameter

For each writable JHK yes/no parameter that has no value and is not retired, `CheckboxDefaultElementService` writes the default of the element's product range (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/CheckboxDefaultElementService.cs:53`). With no row for the range and parameter it writes 0 (No) (`Kelly-Domain/src/Products/ProductRangeTools.cs:21`), which is what every JHK yes/no parameter other than the four in this file gets.

The values then count elsewhere: an item marked Do Not Number or Do Not Tag is not numbered in a spool (`Kelly-Domain/src/Spools/SpoolItemRules.cs:15`), and one marked Do Not Bill Material is left out of the spool's bill of material (`Kelly-Domain/src/Spools/SpoolBillOfMaterialBuilder.cs:24`). Do Not Schedule is read into the spool item (`Kelly-Revit-Logic-v5/src/Spools/SpoolItem.cs:38`), but no code found by the search uses it after that; whether Revit schedules filter on it was not checked.

The Default Values updater is on by default and runs by itself when an element is added (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/DefaultValuesAutoUpdaterConfiguration.cs:10`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Default Values updater | Host | The Yes or No written into four empty JHK parameters of an added element |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

## Columns

| Column | Used | For |
|---|---|---|
| `Id` | Copied only | - |
| `Parameter` | Key | Matched to the name of the empty parameter |
| `ProductRangeId` | Key | Joins the row to the `Id` of a range in `ProductRange.csv` |
| `Value` | Yes | The value written, 1 for Yes and 0 for No |
| `ValueDataType` | No | - |

## What does not use it

- **The product range number:** `ProductRangeId` is the `Id` column of `ProductRange.csv`, not the JHK Product Range number. For example `Id` 20 is number 100.
- **The `DefaultValue` column of `ExternalParameterDefinition.csv`:** the updater does not use it for these parameters.
- **The defaults of BOM type and field trim:** the same updater fills them by other services that do not read this file.

## Data findings

- **What the values say today:** Do Not Bill Material is Yes for Joints (number 10). All four are Yes for Connectors (13), Layout Point (14), Clearance (97), Topworks (98), Place Holder (99) and Ancillaries (100). All other rows are 0, the same as a missing row.
- **Rows that are never read:** the four rows for `ProductRangeId` 12, because `ProductRange.csv` has no row with that `Id`. All four are 0.
- **A range with no rows:** `ProductRange.csv` `Id` 19 (Non-Export, number 96) has none, so its elements get No.
- **`ValueDataType` is constant:** `bool` in all 76 rows, while `Value` holds 1 (25 rows) and 0 (51 rows).
- **No duplicate keys:** no range has two rows for one parameter.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
