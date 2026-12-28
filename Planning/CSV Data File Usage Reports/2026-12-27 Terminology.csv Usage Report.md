# Terminology.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It gives the code written as JHK Weld Location for each weld location choice, and the spool category that Spool Creator offers.

## Summary

- **Tools that depend on it:** 7 (Spool Creator, Spool Manager, and the Shop, Field, Field Fit, Field Fit Tack and Shop Tack weld location buttons)
- **Updaters that depend on it:** None
- **Columns used:** 3 of 7
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A file with no rows fails the terminology cache. A missing weld term makes its button fail, and Spool Manager says "Invalid Weld Location". With no spool category left, Spool Creator shows "Data Error" and does not open.
- **Most important finding:** the weld codes this file supplies are also written into the end preparation code, so changing an `Initialism` of a weld row writes a code that end preparation does not recognise.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/Terminology.csv` |
| Size and rows | 28.8 KB, 405 rows, 7 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.USP_Terminology_SelectAll` |
| Record type | `TerminologyRecord` in `Kelly-Domain/src/Products/TerminologyRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStore.Terminologies` (`Kelly-Domain/src/Data/DataStore.cs:224`).
2. `TerminologyCache` turns each row into a `Terminology` model with `Id`, `CategoryA`, `Initialism` and `Term`, and requires at least one row (`Kelly-Revit-Logic-v5/src/Caches/DataFileService.cs:74`, `Kelly-Windows-v3/src/Persistence/RecordCache.cs:59`).
3. The code reads the models through `DataFiles.Terminologies`, registered at startup (`Kelly-Revit-v5/src/App.cs:71`). `TerminologyTools.FindByTerm` takes the first row whose `Term` matches, ignoring case, in any category (`Kelly-Domain/src/Products/TerminologyTools.cs:18`).

## Where it is used

### 1. The weld location code

Each weld location button passes a term: Shop Weld, Field Weld, Field Fit Weld, Shop Tack Weld or Field Fit Tack. The row's `Initialism` (S, FW, FFW, STK, FTK) is written as JHK Weld Location, and JHK BOM Type is Shop when it starts with S, otherwise Field (`Kelly-Revit-Logic-v5/src/Fabrication/WeldLocationService.cs:154`, `Kelly-Domain/src/Fabrication/WeldLocationTools.cs:20`). The ribbon buttons then refresh end preparation; the Spool Manager path does not (`Kelly-Revit-v5/modules/Trade.All/Commands/Spools/SpoolManager/SpoolManagerViewModel.cs:330`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Shop | Trade.Pipe | JHK Weld Location and JHK BOM Type of the selected welds |
| Field | Trade.Pipe | The same, for Field Weld |
| Field Fit | Trade.Pipe | The same, for Field Fit Weld |
| Field Fit Tack | Trade.Pipe | The same, for Field Fit Tack |
| Shop Tack | Trade.Pipe | The same, for Shop Tack Weld |
| Spool Manager (the weld location Update buttons on the Welds tab) | Trade.All | JHK Weld Location and JHK BOM Type of the welds selected in the grid |

### 2. The spool category

Spool Creator takes the rows whose `CategoryA` is exactly `Assembly` and whose `Initialism` is a spool type in code (RCK, ESP or SPL), and lists them as term and initialism (`Kelly-Revit-v5/modules/Trade.All/Commands/Spools/SpoolCreate/SpoolCreateViewModel.cs:37`, `Kelly-Domain/src/Products/TerminologyTools.cs:30`). The chosen initialism goes into the spool name, and the offered initialisms are used to find existing spools of a line number.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Spool Creator | Trade.All | The spool categories offered, and through them the spool name |

## Columns

| Column | Used | For |
|---|---|---|
| `CategoryA` | Yes | Picks the spool category rows |
| `Definition` | No | - |
| `EnumCalc` | No | - |
| `Id` | Copied only | - |
| `Initialism` | Yes | The weld location code and the spool category code |
| `SortIndex` | No | - |
| `Term` | Yes | Finds the weld location row; shown in the spool category list |

## What does not use it

- **End preparation:** it compares the weld location with S, STK, FW, FFW and FTK written in the code (`Kelly-Domain/src/Connectors/EndPreparationTools.cs:58`).
- **The default weld location:** S is written in the code (`Kelly-Domain/src/Fabrication/WeldLocationTools.cs:50`).
- **The list of spool types:** RCK, ESP and SPL are in `SpoolNumber.SpoolTypes` (`Kelly-Domain/src/Spools/SpoolNumber.cs:347`). A new row in the file cannot add a type.

## Data findings

- **Only one spool category is offered:** the three `Assembly` rows are SPL, SPA and SPT, and only SPL is a spool type, so the SPA and SPT rows have no effect.
- **RCK and ESP are never offered:** the code accepts them as spool types, but the file has no `Assembly` row for either.
- **Repeated terms:** 36 terms are on more than one row (80 rows). The five weld terms are each on one row, so the lookups are not affected.
- **Few rows matter:** the code uses the five weld rows and the `Assembly` rows; changing any other row has no effect.
- **Columns nothing reads:** `Definition` is `-` in 230 rows and blank in 15; `EnumCalc` is blank in 85.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
