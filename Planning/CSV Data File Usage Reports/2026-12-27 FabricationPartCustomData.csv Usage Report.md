# FabricationPartCustomData.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It holds the custom data values, one row per product, that Update Custom Data (V2) writes to the fabrication parts of a model and that Custom Data Report (Proposed) lists.

## Summary

- **Tools that depend on it:** 2 (Update Custom Data (V2), Custom Data Report (Proposed))
- **Updaters that depend on it:** None
- **Columns used:** 12 of 15
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A part with no matching row is skipped and listed in the error report. A wrong value in a matched row is written to the part as it stands.
- **Most important finding:** in a ducting model a part is matched on its component id alone, and 146 of the 725 sheet metal components have more than one row, so Update Custom Data (V2) never updates their parts.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/FabricationPartCustomData.csv` |
| Size and rows | 10.7 MB, 166058 rows, 15 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.USP_FabricationPartCustomData_SelectAll` |
| Record type | `FabricationPartCustomDataRecord` in `Kelly-Domain/src/Operations/FabricationPartCustomDataRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStore.CustomDataUpdaters`, a list that keeps the older file's name (`Kelly-Domain/src/Data/DataStore.cs:211`).
2. No cache or model is built at load. Update Custom Data (V2) indexes the rows on each run: on `CustomData105ComponentDotId` in a ducting model, on `ProductCode` otherwise, ignoring case (`Kelly-Domain/src/Operations/CustomDataUpdaterRecordMatcher.cs:57`). The model's fabrication configuration decides which.
3. The two commands read the rows through `DataFiles.Store.CustomDataUpdaters`. Every row under a key is kept, and a key with more than one row is refused as ambiguous (`Kelly-Domain/src/Operations/CustomDataUpdaterRecordMatcher.cs:189`).

## Where it is used

### 1. Writing custom data to fabrication parts

The command reads every fabrication part in the document (`Kelly-Revit-v5/modules/Trade.Contenter/Commands/FabricationCustomDataUpdaterV2/FabricationCustomDataUpdaterCommandV2.cs:50`). For each part it finds the row (`Kelly-Revit-Logic-v5/src/Updaters/CustomDataUpdateEvaluator.cs:49`) and, after the user confirms, writes custom data 100 to 103, 108, 110, 112 and 115 to 117 (`Kelly-Revit-Logic-v5/src/Updaters/FabricationPartCustomDataWriter.cs:102`). The gauge written to 108 is worked out from the component and `Gauge.csv`, not read from this file (`Kelly-Revit-Logic-v5/src/Updaters/FabricationPartCustomDataWriter.cs:88`). A blank value in the row is written too.

A part is skipped, and listed with the reason, when its component id in the shared parameter differs from custom data 105, another user owns it, no row or more than one row matches, the row's component id differs from the part's, or no component or gauge is found.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Update Custom Data (V2) | Trade.Contenter | Custom data 100 to 103, 110, 112 and 115 to 117 of every matched fabrication part, and which parts are matched |

### 2. The proposed values report

The command writes one CSV line per row of the file to the project's Logs folder; it reads no model elements (`Kelly-Revit-v5/modules/Trade.Contenter/Commands/FabricationCustomDataProposedReport/FabricationCustomDataProposedReportCommand.cs:11`). The values are joined with commas without quoting (`Kelly-Domain/src/Operations/CustomDataUpdaterRecordReport.cs:51`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Custom Data Report (Proposed) | Trade.Contenter | Every line of the report |

## Columns

| Column | Used | For |
|---|---|---|
| `CustomData100TagNumberPrefix` | Yes | Custom data 100 and the report |
| `CustomData101ProductDotHphCode` | Yes | Custom data 101 and the report |
| `CustomData102ProductDotUpcCode` | Yes | Custom data 102 and the report |
| `CustomData103WeldTypeDotName` | Yes | Custom data 103 and the report |
| `CustomData105ComponentDotId` | Yes | The ducting match key, the check against the part, the component and gauge lookup, and the report; never written to a part |
| `CustomData108JhkGauge` | No | - |
| `CustomData110SupportTypeDotName` | Yes | Custom data 110 and the report |
| `CustomData112CategoryTypeDotName` | Yes | Custom data 112 and the report |
| `CustomData115MaterialTypeDotDescription` | Yes | Custom data 115 and the report |
| `CustomData116BusinessModelDotName` | Yes | Custom data 116 and the report |
| `CustomData117CategoryDotName` | Yes | Custom data 117 and the report |
| `Id` | No | - |
| `MaterialTypeDotId` | Yes | The report; the gauge lookup takes the material type from the component instead |
| `ProductCode` | Yes | The match key outside ducting, matched to JHK Product Code, and the report |
| `TradeId` | Copied only | - |

## What does not use it

- **`CustomDataUpdater.csv`:** the same data under the older column name `FabricationIdCalc`. Major Version 5 does not load it, so editing it changes nothing, although the tooltip of Update Custom Data (V2) names "the Custom Data Updater file".
- **Custom Data Report:** it lists the values already on the parts and reads no data file.
- **Update Custom Data (V1):** it writes from `ItemCustomDataPivotedOnComponentId.csv`.
- **The updaters:** none of them reads this file.

## Data findings

- **Sheet metal components on several rows:** 146 of 725 components of trade 4 have more than one row (5,253 rows), and so do 83 of 176 All Trades components (trade 7). A ducting part of any of them gets "Ambiguous Custom Data Record Error" and is not updated.
- **Product code `n/a`:** 2250 rows share it, so a part whose JHK Product Code is `n/a` matches all of them in a piping model and is skipped. Every other product code is on one row.
- **Blank values overwrite:** `CustomData100TagNumberPrefix` is blank in 164786 rows, 103 in 164297 and 110 in 164778. Update Custom Data (V2) writes the blank over whatever the part holds.
- **Placeholder values are written as text:** `-` is in 109501 rows of `CustomData116BusinessModelDotName`, 5763 of 102, 5756 of 101 and 3294 of 115.
- **Empty and constant columns:** `CustomData108JhkGauge` is the null marker in every row and `Id` is -1 in every row.
- **The report's lines:** no value in the installed file holds a comma, so the unquoted report does not shift its columns today.
- **Same content as `CustomDataUpdater.csv`:** all 166058 rows are equal, in the same order, column for column.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
