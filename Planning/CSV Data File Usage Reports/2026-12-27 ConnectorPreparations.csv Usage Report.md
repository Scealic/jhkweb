# ConnectorPreparations.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It gives the end preparation abbreviation of each fabrication connector, which is written into JHK End 1 Preparation and JHK End 2 Preparation of straights.

## Summary

- **Tools that depend on it:** 5 (Shop, Shop Tack, Field, Field Fit, Field Fit Tack)
- **Updaters that depend on it:** 1 (End Preparation)
- **Columns used:** 3 of 7
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A connector with no row gets no preparation written, so an old value stays; next to a Shop Tack or Field weld it gets `(FW)` alone. A wrong abbreviation is written as it is.
- **Most important finding:** the row is found by the connector's name and group in the fabrication database, so a connector added or renamed there gets no preparation until this file has it, and nothing reports it.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ConnectorPreparations.csv` |
| Size and rows | 144.8 KB, 2380 rows, 7 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.Connector`, joined to its domain, shape, preparation and group tables |
| Record type | `ConnectorPreparationsRecord` in `Kelly-Domain/src/Connectors/ConnectorPreparationsRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.ConnectorPreparations` (`Kelly-Domain/src/Data/DataStore.cs:210`).
2. The store indexes the rows by `ConnectorName` and `GroupName`, ignoring case and trailing spaces, keeping the first row of a pair (`Kelly-Domain/src/Data/DataStore.cs:45`). No cache or model is built.
3. The code uses `ConnectorPreparationResolver.FindPreparation`, which calls `DataStore.FindConnectorPreparation` (`Kelly-Domain/src/Data/DataStore.cs:118`) and gets no row when nothing matches.

## Where it is used

### 1. End preparations of straights

For each end connector of a fabrication straight, the connector's name and group in the fabrication database find the row, and `PreparationAbbreviation` is the preparation (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/EndPreparationElementService.cs:46`). An end that is not joined to a weld gets the abbreviation as it is. An end joined to a weld depends on the weld's JHK Weld Location (`Kelly-Domain/src/Connectors/EndPreparationTools.cs:82`):

- `S`: the abbreviation;
- `STK` and `FW`: the abbreviation followed by `(FW)` (`Kelly-Domain/src/Connectors/EndPreparationTools.cs:21`);
- `FFW` and `FTK`: fixed text in the code, not from this file;
- an empty weld location: nothing is written; any other text: the preparation is cleared.

When no row matches, nothing is written (`Kelly-Revit-Logic-v5/src/Parameters/ParameterExtensions.cs:85`), except for `STK` and `FW`, which write `(FW)` alone.

The updater is on by default and runs by itself when an element is added or changed (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/EndPreparationAutoUpdaterConfiguration.cs:6`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| End Preparation updater | Host | JHK End 1 and End 2 Preparation of added or changed straights |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

### 2. Refresh after a weld location is assigned

The five weld location buttons set the location of the selected welds and then run the same code over the straights joined to them, whether or not the updater is on (`Kelly-Revit-Logic-v5/src/Fabrication/WeldLocationService.cs:49`). Both ends of each straight are refreshed.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Shop | Trade.Pipe | The preparations of the straights joined to the selected welds |
| Shop Tack | Trade.Pipe | The same, with `(FW)` at the tack welded end |
| Field | Trade.Pipe | The same, with `(FW)` at the field welded end |
| Field Fit | Trade.Pipe | The other end of each straight; the field fit end has fixed text |
| Field Fit Tack | Trade.Pipe | The other end of each straight; the field fit tack end has fixed text |

## Columns

| Column | Used | For |
|---|---|---|
| `ConnectorName` | Key | Matched to the fabrication connector's name |
| `DomainName` | No | - |
| `GroupName` | Key | Matched to the fabrication connector's group |
| `Id` | No | - |
| `PreparationAbbreviation` | Yes | The text written into the end preparation |
| `PreparationName` | No | - |
| `ShapeName` | No | - |

## What does not use it

- **`EndPreparationsWelded.csv`:** it holds preparations by weld location, but it is not loaded; the weld location rules are in the code.
- **Connector sizes in JHK Size:** they come from `ConnectorMapping.csv`, `ConnectorGrouping.csv` and `SizeSymbol.csv`.
- **Fittings and other parts that are not straights:** the code skips them (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/EndPreparationElementService.cs:71`).

## Data findings

- **Most rows say there is no preparation:** 1,646 of 2,380 have the abbreviation `-`, which is written as it is, and as `- (FW)` next to a Shop Tack or Field weld. Another 10 rows with the preparation name `None` say `N/A`.
- **Repeated keys:** two name and group pairs are on more than one row (`Routing Zone` on ids 105 and 1205; `Rect Zone` on ids 106, 1436 and 2616). Their abbreviations agree, so keeping the first has no effect.
- **`Domain` and `Shape` do not take part in the match:** two connectors with the same name and group share one preparation.
- **Not checked:** whether every connector in a fabrication database has a row here.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
