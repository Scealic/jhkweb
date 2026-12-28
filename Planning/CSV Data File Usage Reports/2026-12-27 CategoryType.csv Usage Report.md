# CategoryType.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It decides which product ranges can go into a spool, and it is the list that Create Product Range Schedules builds its schedules from.

## Summary

- **Tools that depend on it:** 7 (Spool Creator, Spool Manager, Module Manager, Spool Clean By View, the Spool Number assigner on the ribbon, the Kelly Assigners pane, Create Product Range Schedules)
- **Updaters that depend on it:** None
- **Columns used:** 4 of 7
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A row wrongly marked not valid for spooling keeps those elements out of new spools, and Spool Clean By View removes them from existing ones.
- **Most important finding:** two rows can share a product range, and one row marked valid for spooling is enough to allow it, so changing only one of the two has no effect.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/CategoryType.csv` |
| Size and rows | 1.1 KB, 30 rows, 7 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.CategoryType` |
| Record type | `CategoryTypeRecord` in `Kelly-Domain/src/Categories/CategoryTypeRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStore.CategoryTypes` (`Kelly-Domain/src/Data/DataStore.cs:205`).
2. No cache or model is built from it; the code uses the rows as they are.
3. `App.OnStartup` registers the list (`Kelly-Revit-v5/src/App.cs:72`), and the code reads it through `DataFiles.CategoryTypes` or `DataFiles.Store.CategoryTypes`. There is no lookup by key.

## Where it is used

### 1. Which elements can be spooled

`SpoolItemRules.IsSpoolableProductRange` accepts an element's JHK Product Range when any row with that `ProductRange` has `IsValidForSpool` true (`Kelly-Domain/src/Spools/SpoolItemRules.cs:24`). `SpoolItem.IsSpoolableElement` applies it, together with separate checks on insulation and the Revit category (`Kelly-Revit-Logic-v5/src/Spools/SpoolItem.cs:217`). A product range with no row is not spoolable.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Spool Creator | Trade.All | Which selected elements go into the new spool |
| Spool Manager | Trade.All | The invalid items flag and report, item numbering, and the numbered items and welds listed |
| Module Manager | Trade.All | The invalid items flag on each spool |
| Spool Clean By View | Trade.All | Which items are removed from spools as not spoolable |
| Spool Number assigner (ribbon): add to selected, remove | Trade.All | Which selected elements are added to or removed from the spool |
| Kelly Assigners pane, Spool Number | Trade.All | The same as the ribbon; both use the same code |

### 2. Product range schedules

`ProductRangeSchedulesCommand` passes every row to `CreateOrRebuildProductRangeSchedules`, which makes one schedule per row, named `KTR - Product Range NN (Name - Abbreviation)` and filtered on the row's `ProductRange` (`Kelly-Revit-Logic-v5/src/Views/ProductRangeScheduleExtensions.cs:19`). With no rows the command stops with an error.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Create Product Range Schedules | Trade.Developer | How many schedules are made, their names and their filters |

## Columns

| Column | Used | For |
|---|---|---|
| `Description` | No | - |
| `Id` | No | - |
| `IsValidForSpool` | Yes | The spooling rule |
| `IsValidForStratus` | No | - |
| `Name` | Yes | The schedule name |
| `NameAbbreviation` | Yes | The schedule name |
| `ProductRange` | Yes | Matched to JHK Product Range in the spooling rule; the schedule name and filter |

## What does not use it

- **The `ComponentCategoryType` enum:** it holds product range numbers in code. Tools that filter by it, such as Valve Clearance Spheres and Suspended Support Manage, do not follow a change in this file.
- **Fabrication custom data 112 (JHK Category Type):** its text comes from `FabricationPartCustomData.csv`, not from this file.
- **`ProductRange.csv`:** a separate file with its own record type and its own list of ranges.

## Data findings

- **Product ranges on two rows:** 6 (Valves, Dampers), 9 (Accessory, Duct Accessory), 12 (Fixtures, Air Devices) and 96 (Non-Export, Temporary). Both rows of each pair agree today. To stop a range from being spooled, both rows must change.
- **Schedules with the same content:** each of those four pairs gives two schedules with the same filter, so they list the same elements under two names.
- **The default record:** row 1 (name `-`, product range 0) also gets a schedule, of elements whose JHK Product Range is 0.
- **`Description` is nearly empty:** 28 of 30 rows hold only `-`.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
