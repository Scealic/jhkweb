# EndPreparationsWelded.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Not loaded.** Major Version 5 does not read it: the weld location rules for end preparations are written in the code, and changing this file changes nothing.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** None
- **Columns used:** 0 of 7
- **If the file were missing or wrong:** Nothing in Major Version 5 would change.
- **Most important finding:** the file reads like the rule table for welded end preparations, but the code has its own rules, and for shop, shop tack and field welds they can give a different result from the file's `BVL`.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/EndPreparationsWelded.csv` |
| Size and rows | 0.5 KB, 7 rows, 7 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.Terminology`, joined through `dbo.Linker_WeldLocationToEndPreparationWelded` to `dbo.EndPreparationsWelded`, weld location terms only |
| Record type | None in Major Version 5; `manifest.json` names `EndPreparationsWeldedRecord` |

## How it is loaded

1. It is not loaded. `DataStore.RecordTypes` has no record type for it (`Kelly-Domain/src/Data/DataStore.cs:81`), and the store ignores files of other record types.
2. No source in Kelly-Domain, Kelly-Revit-Logic-v5, Kelly-Revit-UI or Kelly-Revit-v5 names the file or its record.
3. SQL Data Exporter still writes it (`Virtual-Construction-Data-Manager/src/VirtualConstructionDataManager.SqlDataExporter/Catalog/ExportCatalog.cs:70`), and notes that no add-in reads it.

## Where it is used

None.

## Columns

| Column | Used | For |
|---|---|---|
| `EndPreparationsAbbreviation` | No | - |
| `EndPreparationsCanHaveFieldTrim` | No | - |
| `EndPreparationsHasFieldTrim` | No | - |
| `EndPreparationsName` | No | - |
| `Id` | No | - |
| `WeldLocationInitialism` | No | - |
| `WeldLocationTerm` | No | - |

## What does not use it

- **The End Preparation updater and the five weld location buttons** (Shop, Shop Tack, Field, Field Fit, Field Fit Tack): they apply the rules in `Kelly-Domain/src/Connectors/EndPreparationTools.cs:82`.
- **`SQ (FW)` and the field trim text:** the code writes its own (`Kelly-Domain/src/Connectors/EndPreparationTools.cs:42`).
- **The `(FW)` of shop tack and field welds:** added in code to the connector's abbreviation (`Kelly-Domain/src/Connectors/EndPreparationTools.cs:21`), which comes from `ConnectorPreparations.csv`.

## Data findings

- **Field fit rows agree with the code:** for `FFW` and `FTK` the file has `SQ (FW)` and `SQ (FW) (+{n} FT)`, the two forms the code writes.
- **The other rows do not:** the file gives `BVL` for `S` and `BVL (FW)` for `FW` and `STK`. The code writes the connector's own abbreviation, with `(FW)` added for `FW` and `STK`, so the result is `BVL` only for a beveled connector.
- **Two rows for each field fit location:** `FFW` and `FTK` each have a row with and without field trim. The code chooses by whether JHK Field Trim is above zero.
- **The deprecation plan says the rule is already in code:** `Planning/Code Analysis/Data File Deprecation/2026-12-27 Kelly Tools For Revit 5 Data File Deprecation Plan.md` is right for the field fit rows and the `(FW)` suffix; the `BVL` values are not in the code.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
