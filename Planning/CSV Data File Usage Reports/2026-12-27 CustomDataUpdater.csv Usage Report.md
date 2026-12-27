# CustomDataUpdater.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Not loaded.** Major Version 5 has no record type for it and reads none of it; the same data reaches its tools from `FabricationPartCustomData.csv`.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** None
- **Columns used:** 0 of 15
- **If the file were missing or wrong:** Nothing in Major Version 5 would change.
- **Most important finding:** an edit to this file has no effect in Major Version 5, although the tooltip of Update Custom Data (V2) still names "the Custom Data Updater file".

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/CustomDataUpdater.csv` |
| Size and rows | 10.7 MB, 166058 rows, 15 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.USP_CustomDataUpdater_SelectAll_v20260811` |
| Record type | None in Major Version 5; `manifest.json` names `CustomDataUpdaterRecord` |

## How it is loaded

1. It is not loaded. `DataStore.RecordTypes` has no `CustomDataUpdaterRecord`, and `DataStore.Load` reads only the listed types (`Kelly-Domain/src/Data/DataStore.cs:81`).
2. No cache or model is built from it, and its SHA-256 and row count are not checked, because the check is made for each record type as it is read.
3. No code names the file or its record type. The list called `DataStore.CustomDataUpdaters` holds `FabricationPartCustomData.csv` (`Kelly-Domain/src/Data/DataStore.cs:211`).

## Where it is used

None.

## Columns

| Column | Used | For |
|---|---|---|
| `CustomData100TagNumberPrefix` | No | - |
| `CustomData101ProductDotHphCode` | No | - |
| `CustomData102ProductDotUpcCode` | No | - |
| `CustomData103WeldTypeDotName` | No | - |
| `CustomData105ComponentDotId` | No | - |
| `CustomData108JhkGauge` | No | - |
| `CustomData110SupportTypeDotName` | No | - |
| `CustomData112CategoryTypeDotName` | No | - |
| `CustomData115MaterialTypeDotDescription` | No | - |
| `CustomData116BusinessModelDotName` | No | - |
| `CustomData117CategoryDotName` | No | - |
| `FabricationIdCalc` | No | - |
| `Id` | No | - |
| `MaterialTypeDotId` | No | - |
| `TradeId` | No | - |

## What does not use it

- **`DataStore.CustomDataUpdaters`:** despite its name it is filled from `FabricationPartCustomData.csv`.
- **Update Custom Data (V2) and Custom Data Report (Proposed):** both read that list, so they follow `FabricationPartCustomData.csv`.
- **The classes named Custom Data Updater:** `CustomDataUpdaterRecordMatcher` and `CustomDataUpdaterRecordReport` work on `FabricationPartCustomDataRecord`.
- **Major Version 4:** it does read this file (`Kelly-Revit-v4/src/Application/Services/DataStore.cs:132`), so the export is still needed for it.

## Data findings

- **A second copy of `FabricationPartCustomData.csv`:** all 166058 rows are equal, in the same order, column for column; only the product code column is named differently (`FabricationIdCalc` here, `ProductCode` there).
- **Empty and constant columns:** `CustomData108JhkGauge` is the null marker in every row and `Id` is -1 in every row.
- **Still shipped:** the file is in the Major Version 5 installer's staged `manifest.json` (`Kelly-Revit-v5/installer/Staging/V5/Data/manifest.json:217`), 10.7 MB that the add-in never reads.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
