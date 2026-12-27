# ConnectorMapping.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It says which connector of a part is the run, the second run, the branch and the second branch, so it decides what the Size updater writes into JHK Size and the run and branch sizes and shapes.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** 1 (Size)
- **Columns used:** 5 of 7
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A component whose mapping has no row makes the Size updater fail, and no element of that run gets its size. A connector number the part does not have leaves JHK Size unwritten, without a message.
- **Most important finding:** when a mapped connector is missing from a part, the sizes and shapes of the connectors read before it are still written while JHK Size keeps its old value.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ConnectorMapping.csv` |
| Size and rows | 0.9 KB, 19 rows, 7 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.ConnectorMapping` |
| Record type | `ConnectorMappingRecord` in `Kelly-Domain/src/Connectors/ConnectorMappingRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.ConnectorMappings` (`Kelly-Domain/src/Data/DataStore.cs:209`), and the store indexes the rows by `Id`, keeping the first of a key (`Kelly-Domain/src/Data/DataStore.cs:44`).
2. `ConnectorSizeDataResolver.GetConnectorMapping` turns a row into a `ConnectorMapping` model, once per id in a batch (`Kelly-Domain/src/Connectors/ConnectorSizeDataResolver.cs:47`).
3. The row is found with `DataStore.FindConnectorMapping` by the component's `ConnectorMappingId` (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:197`). With no row, building the model throws.

## Where it is used

### 1. Which connector gives which size

The Size updater makes one entry for each of Run, Run 2, Branch and Branch 2 whose connector number is 0 or more; -1 means the part has no such connector (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:219`). Each entry reads the dimensions and shape of the part's end connector with that number, and fills the matching size and shape parameters.

When the part has no end connector with a mapped number, the updater stops at that connector (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:110`). JHK Size is then not written, but the values of the earlier connectors are.

The updater is on by default and runs by itself when an element is added (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/SizeAutoUpdaterConfiguration.cs:6`). It reads every element of a run before it writes any (`Kelly-Revit-Logic-v5/src/Updaters/ElementService.cs:161`), so one missing row stops the sizes of the whole run. The automatic run only logs the error (`Kelly-Revit-Logic-v5/src/Updaters/AutoUpdater.cs:74`). A manual update shows it and does not run the updaters that follow Size (`Kelly-Revit-Logic-v5/src/Updaters/ManualUpdaterRunner.cs:67`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Size updater | Host | JHK Size and the run and branch sizes and shapes of an added part |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

## Columns

| Column | Used | For |
|---|---|---|
| `BranchConnectorId` | Yes | The connector read as the branch |
| `BranchTwoConnectorId` | Yes | The connector read as the second branch |
| `Description` | Copied only | - |
| `Id` | Key | Matched to the component's connector mapping |
| `Notes` | Copied only | - |
| `RunConnectorId` | Yes | The connector read as the run |
| `RunTwoConnectorId` | Yes | The connector read as the second run |

## What does not use it

- **The order and separator of run and branch in JHK Size:** they come from `ConnectorGrouping.csv`.
- **Components sized by product** (connector grouping 8, 186 components): JHK Size comes from the product list, and no mapping is read (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:78`).
- **End preparations:** they follow the connector's number on the straight itself, 0 for End 1, not this file.

## Data findings

- **The default mapping reads one connector four times:** row 1 sets all four numbers to 0. 2,975 components use it in the installed `ComponentAndLookupsView.csv`. For the 2,686 of them in a trade with size symbols, connector 0 fills the run, second run, branch and second branch sizes and shapes.
- **Trades without size symbols:** components of trades 5, 6 and 7 have a mapping, but the updater writes nothing for them because `SizeSymbol.csv` has no rows for those trades.
- **One unused row:** no component uses mapping 12.
- **`Description` does not identify a row:** `Two Connector` appears four times and `Three Connector` three times. `Description` and `Notes` are for people only; changing them has no effect.
- **No missing or repeated ids:** every mapping id in the installed component data has one row.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
