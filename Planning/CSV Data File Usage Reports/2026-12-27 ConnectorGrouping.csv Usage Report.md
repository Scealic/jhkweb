# ConnectorGrouping.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It decides how the run and branch sizes of a part are put together in JHK Size: which comes first, the text between them, and whether that text has spaces around it.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** 1 (Size)
- **Columns used:** 4 of 5
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A component whose grouping has no row makes the Size updater fail when its run and branch sizes differ, and no element of that run gets its size. An `Order` that is not `RunByBranch` or `BranchByRun` leaves the branch size out of JHK Size, without a message.
- **Most important finding:** `Order` is matched by exact text, so a misspelled value drops the branch size from JHK Size for every component in that grouping, and nothing reports it.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ConnectorGrouping.csv` |
| Size and rows | 0.2 KB, 6 rows, 5 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.ConnectorGrouping` |
| Record type | `ConnectorGroupingRecord` in `Kelly-Domain/src/Connectors/ConnectorGroupingRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.ConnectorGroupings` (`Kelly-Domain/src/Data/DataStore.cs:208`), and the store indexes the rows by `Id`, keeping the first of a key (`Kelly-Domain/src/Data/DataStore.cs:43`).
2. `ConnectorSizeDataResolver.GetConnectorGrouping` turns a row into a `ConnectorGrouping` model, once per id in a batch (`Kelly-Domain/src/Connectors/ConnectorSizeDataResolver.cs:29`). `Order` is read as a `ConnectorGroupingOrder` name, case included; any other text becomes `Invalid` (`Kelly-Domain/src/Connectors/ConnectorGrouping.cs:8`).
3. The row is found with `DataStore.FindConnectorGrouping` by the component's `ConnectorGroupingId` (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:187`). With no row, building the model throws.

## Where it is used

### 1. The order and separator of run and branch sizes

`ConnectorSizeFormatter.FormatGroupedSize` joins the run text and the branch text with `Separator`, adding a space on each side when `PadSeparator` is true (`Kelly-Domain/src/Connectors/ConnectorSizeFormatter.cs:39`). `RunByBranch` puts the run first and `BranchByRun` puts the branch first (`Kelly-Domain/src/Connectors/ConnectorSizeFormatter.cs:56`). With any other order, or no branch text, JHK Size is the run text alone.

The Size updater asks for the grouping only when the connector sizes are not all the same (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:150`). The updater is on by default and runs by itself when an element is added (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/SizeAutoUpdaterConfiguration.cs:6`).

It reads every element of a run before it writes any (`Kelly-Revit-Logic-v5/src/Updaters/ElementService.cs:161`), so one missing row stops the sizes of the whole run. The automatic run only logs the error (`Kelly-Revit-Logic-v5/src/Updaters/AutoUpdater.cs:74`). A manual update shows it and does not run the updaters that follow Size (`Kelly-Revit-Logic-v5/src/Updaters/ManualUpdaterRunner.cs:67`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Size updater | Host | JHK Size of an added part with different run and branch sizes |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

## Columns

| Column | Used | For |
|---|---|---|
| `Example` | Copied only | - |
| `Id` | Key | Matched to the component's connector grouping |
| `Order` | Yes | Which of run and branch comes first, or neither |
| `PadSeparator` | Yes | Spaces around the separator |
| `Separator` | Yes | The text between the run and branch sizes |

## What does not use it

- **The symbol between width and height, or between Run and Run 2:** it is the `SizeSeparator` symbol of `SizeSymbol.csv`.
- **Grouping 8, sized by product:** the code tests for id 8 itself (`Kelly-Domain/src/Products/Component.cs:87`) and takes JHK Size from the product list. The row's `Order` text `ProductList` is never read.
- **Which connector is the run or the branch:** that comes from `ConnectorMapping.csv`.

## Data findings

- **The branch is left out for grouping 1:** its `Order` is `-`, so JHK Size shows the run only. 865 components in the installed `ComponentAndLookupsView.csv` have this grouping, but only 5 of them (connector mapping 13) map a branch connector and have size symbols, so only their branch size can be missing.
- **The separator matters for few groupings:** of the components with a mapped branch, a trade with size symbols and no sizing by product, 740 use grouping 2 (`x`), 143 grouping 4 (`on`), 14 grouping 3 (`X`) and 4 grouping 5 (`into`). The default mapping 1, which reads one connector for all four names, is left out.
- **`x` and `X`:** groupings 2 and 3 differ in the case of the separator, and grouping 3 also pads it.
- **Row 8's `Separator` and `PadSeparator` are never used:** the id is handled in code before the file is read.
- **No missing or repeated ids:** every grouping id in the installed component data has one row.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
