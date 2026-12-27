# ComponentAndLookupsView.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It is the component list behind each part's JHK Component Id: it feeds JHK Size, JHK Material Description, JHK Material Type, JHK Schedule Or Gauge and the gauge that Update Custom Data (V2) writes.

## Summary

- **Tools that depend on it:** 2 (Update Custom Data (V2), Custom Data Report (Proposed))
- **Updaters that depend on it:** 3 (Schedule Gauge, Material, Size)
- **Columns used:** 13 of 45
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A component with no row gets nothing from the three updaters, so values already on the part stay, and Update Custom Data (V2) skips the part with an error. A wrong row gives a wrong size, material or gauge without a message.
- **Most important finding:** the Material updater writes the text "The Default Record" into JHK Material Type for every fabrication part of a component with material type 1, which is 2,226 rows of the file.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ComponentAndLookupsView.csv` |
| Size and rows | 3.7 MB, 10282 rows, 45 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.vProd_ComponentsAndLookups` |
| Record type | `ComponentAndLookupsViewRecord` in `Kelly-Domain/src/Products/ComponentAndLookupsViewRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStore.ComponentAndLookups` (`Kelly-Domain/src/Data/DataStore.cs:206`).
2. `ComponentCache` builds one `Component` per row, copying 15 of the 45 columns (`Kelly-Domain/src/Caches/ComponentCache.cs:11`, `Kelly-Domain/src/Products/Component.cs:8`).
3. `App.OnStartup` registers the list (`Kelly-Revit-v5/src/App.cs:66`). The code reads it through `DataFiles.Components` or `DataFiles.FindComponent`, which returns the first row with the `Id` (`Kelly-Domain/src/Data/DataFiles.cs:49`).

## Where it is used

### 1. JHK Size of a part

The Size updater finds the element's component by JHK Component Id (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:71`). Connector grouping 8 takes the size from `Product.csv` (line 78 of the same file). Any other component is sized from its connectors, using `ConnectorMappingId`, `TradeId` and `ConnectorGroupingId` (lines 89 to 94 and 187).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Size updater | Host | JHK Size and the run and branch sizes and shapes of an added element |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

### 2. JHK material description and material type

For a fabrication part, the Material updater builds JHK Material Description from the component's material type abbreviation, code abbreviation, specification and grade, and JHK Material Type from the material type description (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/MaterialElementDataModel.cs:20`, `Kelly-Domain/src/Products/MaterialDescriptionTools.cs:16`). A material type named `[AlternateLookup]` takes all five values from `MaterialAndLookupsView.csv`, matched on the part's own material. A part whose product code and component id disagree gets both values emptied.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Material updater | Host | JHK Material Description and JHK Material Type of an added fabrication part |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

### 3. JHK schedule or gauge

The Schedule Gauge updater writes the component's `MainScheduleDotNameAbbreviation`. When `MainScheduleDotName` is `[AlternateLookup]`, it looks the gauge up in `Gauge.csv` by `MaterialTypeDotId` and the part's thickness (`Kelly-Domain/src/Products/GaugeNameResolver.cs:37`). With no gauge found, nothing is written.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Schedule Gauge updater | Host | JHK Schedule Or Gauge of an added fabrication part |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

### 4. The gauge in fabrication custom data

Update Custom Data (V2) finds each record's component by custom data 105 and resolves custom data 108 by the same gauge rule (`Kelly-Domain/src/Operations/CustomDataUpdaterRecordMatcher.cs:117`). A part with no component or no gauge is skipped whole, so none of its custom data points is written (`Kelly-Revit-Logic-v5/src/Updaters/CustomDataUpdateEvaluator.cs:56`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Update Custom Data (V2) | Trade.Contenter | Custom data 108, and which parts are written at all |

### 5. The proposed custom data report

The report shows, for each custom data record, the gauge that the update would write: the abbreviation, "(from the part's thickness)", or "(no component)" (`Kelly-Domain/src/Operations/CustomDataUpdaterRecordReport.cs:58`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Custom Data Report (Proposed) | Trade.Contenter | The 108 JhkGauge column of the report |

## Columns

| Column | Used | For |
|---|---|---|
| `BusinessDotName` | No | - |
| `BusinessModelDotName` | No | - |
| `CatalogGroupDotName` | No | - |
| `CategoryDotName` | Copied only | - |
| `CategoryTypeDotName` | Copied only | - |
| `CategoryTypeDotProductRange` | No | - |
| `ComponentGroupDotName` | No | - |
| `ComponentModifierDotName` | No | - |
| `ConnectionTypeDotName` | No | - |
| `ConnectorGroupingId` | Yes | 8 takes JHK Size from the product list; otherwise picks the connector grouping that joins run and branch sizes |
| `ConnectorMappingId` | Key | Picks the connector mapping that says which connectors are run and branch |
| `FabricationPatternDotName` | No | - |
| `FabricationPatternDotPattern` | No | - |
| `FabricationPatternOptionsTypeDotName` | No | - |
| `FileName` | No | - |
| `FileNameModifierDotName` | No | - |
| `FilePath` | No | - |
| `FileTypeDotName` | No | - |
| `FinishDotName` | No | - |
| `Id` | Key | Matched to the element's JHK Component Id and to custom data 105 |
| `IsBoughtOut` | No | - |
| `IsProjectSpecific` | No | - |
| `MainClassDotName` | No | - |
| `MainClassModifierDotName` | No | - |
| `MainClassModifierDotNameAbbreviation` | No | - |
| `MainScheduleDotName` | Yes | `[AlternateLookup]` sends the gauge to `Gauge.csv`; any other value uses the abbreviation |
| `MainScheduleDotNameAbbreviation` | Yes | JHK Schedule Or Gauge, custom data 108 and the proposed report |
| `MaterialCodeDotName` | No | - |
| `MaterialCodeDotNameAbbreviation` | Yes | JHK Material Description |
| `MaterialConfigurationId` | No | - |
| `MaterialGradeDotName` | Yes | JHK Material Description |
| `MaterialGroupDotName` | No | - |
| `MaterialSpecificationDotName` | Yes | JHK Material Description |
| `MaterialTypeDotDescription` | Yes | JHK Material Type |
| `MaterialTypeDotId` | Key | With the part's thickness, finds the gauge in `Gauge.csv` |
| `MaterialTypeDotName` | Yes | `[AlternateLookup]` takes the material from the fabrication part instead |
| `MaterialTypeDotNameAbbreviation` | Yes | JHK Material Description |
| `ReducingClassDotName` | No | - |
| `ReducingClassModifierDotName` | No | - |
| `ReducingScheduleDotName` | No | - |
| `SubCategoryDotName` | No | - |
| `SubCategoryModifierAlphaDotName` | No | - |
| `SubCategoryModifierBravoDotName` | No | - |
| `TradeDotName` | No | - |
| `TradeId` | Key | Finds the trade's rows in `SizeSymbol.csv` |

## What does not use it

- **The descriptive columns** (business, finish, connection type, class, sub-category and the like): the code reads none of them. The custom data for model number and part category comes from `FabricationPartCustomData.csv` (`Kelly-Revit-Logic-v5/src/Updaters/FabricationPartCustomDataWriter.cs:92`).
- **`CategoryTypeDotProductRange`:** not read. The spooling rule checks the element's JHK Product Range against `CategoryType.csv`.
- **`FileName` and `FilePath`:** not read from this file. `ItemPathKey` in Kelly-Domain could build a key from them, but nothing calls it.
- **Update Custom Data (V1):** it reads `ItemCustomDataPivotedOnComponentId.csv`, not this file.

## Data findings

- **"The Default Record" as a material type:** 2,226 rows have material type 1, whose description is that text. Only a single `-` is left out (`Kelly-Domain/src/Products/MaterialDescriptionTools.cs:41`), so it is written to the part. 1,789 of these rows are fabrication file types; this looks like a defect.
- **Gauges that can never be found:** of 325 rows with an `[AlternateLookup]` schedule, 223 sheet metal rows have no gauge rows for their material type: 218 with material type `[AlternateLookup]` and 5 Carbon. The Schedule Gauge updater writes nothing for them, and Update Custom Data (V2) skips their parts.
- **A dash as schedule or gauge:** 7,766 rows without a lookup have `-` as `MainScheduleDotNameAbbreviation`, and the Schedule Gauge updater writes that dash to their fabrication parts.
- **Components sized by product with no product:** 4 rows with connector grouping 8 have no row in `Product.csv` (ids 7841, 8348, 8349 and 9254, all nipples). The Size updater writes an empty JHK Size for them.
- **Constant columns:** `MaterialConfigurationId` is 0 in every row (the export could not fill it), and `MaterialGroupDotName` and `ReducingClassModifierDotName` are `-` in every row. None of them is read.
- **Ids are sound:** no `Id` is repeated, every connector mapping and grouping id exists, and every component id in `FabricationPartCustomData.csv` has a row.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
