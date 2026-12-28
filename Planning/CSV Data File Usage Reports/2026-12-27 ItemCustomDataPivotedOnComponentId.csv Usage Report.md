# ItemCustomDataPivotedOnComponentId.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It holds, for each component id, the custom data values that Update Custom Data (V1) writes to the fabrication parts of that component.

## Summary

- **Tools that depend on it:** 1 (Update Custom Data (V1))
- **Updaters that depend on it:** None
- **Columns used:** 3 of 4
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. With no rows the command stops with "Data Records Error". A part whose component id has no rows is left as it is, with only a log line. A wrong value is written to the part, and a null value ends the run at that row while keeping the changes made before it.
- **Most important finding:** 6402 of the 7960 rows are for custom data 105, which the command never writes, so four of every five rows have no effect.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ItemCustomDataPivotedOnComponentId.csv` |
| Size and rows | 168.3 KB, 7960 rows, 4 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `fabrication.USP_ItemCustomDataPivotedOnComponentIdView_SelectAll_v20260112` |
| Record type | `ItemCustomDataPivotedOnComponentIdRecord` in `Kelly-Domain/src/Products/ItemCustomDataPivotedOnComponentIdRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStore.ItemCustomDataPivotedOnComponentId` (`Kelly-Domain/src/Data/DataStore.cs:215`). `Value` is an object property; the CSV reader gives it as text, or as null for the null marker.
2. No cache or model is built from it.
3. The command reads the list through `DataFiles.Store`, and `ItemCustomDataTools.GetRecordsToWrite` takes every row with the part's `ComponentId` except those with `InternalIndex` 105, in file order (`Kelly-Domain/src/Products/ItemCustomDataTools.cs:15`).

## Where it is used

### 1. Writing custom data by component

After the user confirms, the command goes through every fabrication part in the document, takes the component id from custom data 105 and writes each row's `Value` as text into the custom data numbered `InternalIndex` (`Kelly-Revit-Logic-v5/src/Fabrication/FabricationCustomDataLegacyWriter.cs:67`). Parts owned by another user are skipped and listed. When two rows give the same component and number, the later one is written last and stays. The run is one transaction that is committed also after an error (`Kelly-Revit-Logic-v5/src/Fabrication/FabricationCustomDataLegacyWriter.cs:122`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Update Custom Data (V1) | Trade.Contenter | The custom data values of every fabrication part whose component has rows |

## Columns

| Column | Used | For |
|---|---|---|
| `ComponentId` | Key | Matched to the part's custom data 105 |
| `Id` | No | - |
| `InternalIndex` | Yes | The custom data number written; rows with 105 are left out |
| `Value` | Yes | The text written |

## What does not use it

- **Update Custom Data (V2) and Custom Data Report (Proposed):** they read `FabricationPartCustomData.csv`, which is keyed by product and holds its own values for custom data 100 to 103 and 110.
- **Custom Data Report:** it lists the values already on the parts and reads no data file.
- **The updaters:** none of them reads this file; those that need a component id read it from the part.

## Data findings

- **Rows never written:** 6402 rows have `InternalIndex` 105. The other 1558 rows are for 100 (77), 101 (540), 102 (598), 103 (34), 104 (28), 107 (9), 108 (32), 109 (5), 110 (173) and 111 (62).
- **It disagrees with `FabricationPartCustomData.csv`:** among the rows whose component that file also holds, the value matches none of that component's values there for 270 of 598 rows of custom data 102, 237 of 540 of 101, 33 of 84 of 110, 19 of 73 of 100 and 12 of 34 of 103. V1 and V2 can therefore write different values to the same part.
- **Numbers V2 leaves alone:** V1 also writes 104, 107, 109 and 111. 104 is the Stratus status in the code's list, and 27 of its 28 rows would set it to `S`.
- **Component id 0:** 97 rows. 89 of them are for 110 and give seven different support types; a part whose custom data 105 is 0 would get each in turn and keep the last.
- **Repeated component and number:** 87 pairs occur more than once (309 rows). Two of them give different values: component 7674 has two gauges for 108 (22 and 24), and component 0 has the support types for 110.
- **Placeholder text:** `N/A` is in 35 rows, mostly custom data 102, and is written as it is.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
