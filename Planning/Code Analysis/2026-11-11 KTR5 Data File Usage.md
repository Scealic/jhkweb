# Kelly Tools For Revit data file needs without the Component and Product updaters (2026-11-11, recreated 2026-12-27)

Question: if the Component and Product updaters are deprecated, which CSV data files, rows and columns does Kelly Tools For Revit still need?

Method: every accessor of each major version's `DataStore` (the one place that reads the files) was traced through the caches, resolvers and lookups to the code that calls it, tests left out, with the two updaters taken away. This was done by text search on `develop`, not by running the add-in. Sizes and row counts are the installed Major Version 5 files, exported 2026-12-15. Reduced sizes were measured by writing the needed rows and columns to a new CSV.

| Repository | Commit searched |
|---|---|
| Kelly-Domain | 7edd528 |
| Kelly-Revit-Logic-v5 | 25299c4 |
| Kelly-Revit-UI | a973702 |
| Kelly-Revit-v5 | 84fae5d0 |
| Kelly-Revit-v4 | cc1ac6e |

## Summary

- **The assumption is already true in Major Version 5.** Both updaters were deleted on 2026-11-06 (KTRL5-8, KTR5-4726). Only Major Version 4 still has them.
- **No file can be dropped because of them.** Major Version 5 needs the same 21 files as before. Major Version 4 would also still need all 21 it uses today.
- **What shrinks is what is needed inside two files.** The deleted updaters leave most of `Product.csv` and `ComponentAndLookupsView.csv` exported and loaded for nothing:

| File | Now | Needed by Major Version 5 | Reduced size |
|---|---|---|---:|
| Product.csv | 181,430 rows, 15 columns, 15.9 MB | 18,313 rows, 2 columns | 0.4 MB |
| ComponentAndLookupsView.csv | 10,282 rows, 45 columns, 3.8 MB | all rows, 13 columns | 0.6 MB |

- **Decide JHK Long Description first.** No Major Version 5 code writes it any more, yet spools, supports and reports still read it. Building it from the data files again would need columns that the reduced `ComponentAndLookupsView.csv` leaves out.
- **Data Major Version 5 loads at startup:** 35.2 MB now (once the `Project.csv` change is in a build), 16.5 MB with those two files reduced, and 5.1 MB if the two Contenter files are also read only on first use.

## The two updaters

| | Component updater | Product updater |
|---|---|---|
| Major Version 5 | Deleted 2026-11-06 | Deleted 2026-11-06 |
| Major Version 4 | `ComponentUpdaterElementService`, automatic and manual | `ProductUpdaterElementService`, automatic and manual |
| Reads | `ComponentAndLookupsView.csv` | `Product.csv` (`GetProductByComponentId`, its only caller) |
| Writes | JHK Category Type, Class Description, Finish, Long Description, Manufacturer, Part Category, Product Range, Short Description, Trade Name | JHK CAHF, CIPE, Product Id, Total Weight |

No other updater depends on them for its lookup keys. In Major Version 5, `ContentIdentityElementService` copies the component id and product code from the fabrication part itself, so the Material, Schedule Gauge and Size updaters keep working.

**JHK Long Description has no writer in Major Version 5.** Fabrication parts added since the deletion get none from the add-in; parts written before it keep their old value, and families keep what their content carries. It is still read by `SpoolItem`, `ElementComponent`, `SpoolWeld`, `SuspendedSupport` (its signature), `GeometrySignatureExtensions`, `ValveData`, `ProductCodeChecks` and `FabricationCustomDataPointReport`. The Component updater built it from about 19 columns of `ComponentAndLookupsView.csv` (`Component.GetLongDescription` and its two sister methods in Major Version 4), most of them outside the 13 listed below.

**Major Version 4 would lose behavior.** Nothing else in it writes JHK Product Range or JHK Long Description. The Weld and Default Values updaters, spools and modules read the product range, and spools and suspended supports read the long description. Major Version 5 solved the product range by copying it from the fabrication part. For Major Version 4 this is a what-if only: it is fixes-only and stops being distributed on 2027-01-15.

## Columns and rows still needed

**Product.csv**

- Columns: `ProductDotProductCode`, `ProductDotSize`.
- Rows: only products of components with `ConnectorGroupingId` 8 (186 components). The Size updater looks up a product for no other component.
- Major Version 5 also copies `ProductDotId`, `ProductDotComponentId`, `ProductDotFabricationUnitRate` and `ProductDotInstallationUnitRate` into `Product`, but nothing reads them. The other nine columns are not copied at all.

**ComponentAndLookupsView.csv**

| Needed for | Columns |
|---|---|
| Finding the component | `Id` |
| Size updater | `ConnectorGroupingId`, `ConnectorMappingId`, `TradeId` |
| Schedule Gauge updater, Fabrication Custom Data Proposed Report and Updater V2 | `MainScheduleDotName`, `MainScheduleDotNameAbbreviation`, `MaterialTypeDotId` |
| Material updater | `MaterialTypeDotName`, `MaterialTypeDotNameAbbreviation`, `MaterialTypeDotDescription`, `MaterialCodeDotNameAbbreviation`, `MaterialSpecificationDotName`, `MaterialGradeDotName` |

Major Version 5 also copies `CategoryDotName` and `CategoryTypeDotName` into `Component`, but nothing reads them. The other 30 columns are not copied at all.

## How the files are read

| | Major Version 5 | Major Version 4 |
|---|---|---|
| Folder | `C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\Data` | `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data` |
| Folder path in | `KellyDirectories.GetOrCreateApplicationDataDirectory` (Kelly-Revit-Logic-v5) | `App.DataFolderPath` |
| Loaded by | `DataStore.Load` (Kelly-Domain), through `DataFileService` | `DataStore.Load` (`src/Application/Services`), through `App.LoadDataFiles` |
| Reached through | `DataFiles` and `DataFiles.Store` | `App.Data` and `App.Lookups` |

Both read `manifest.json` first and check each file they load against its SHA-256 and row count. Files the manifest lists but the version has no record for are ignored.

## Per file, without the two updaters

"Both" means both major versions still need the file.

| File | Size | Verdict |
|---|---:|---|
| Product.csv | 15.9 MB | Both, **for the Size updater only**: 2 of 15 columns, 10% of the rows |
| CustomDataUpdater.csv | 11.2 MB | **Major Version 4 only** (Contenter) |
| FabricationPartCustomData.csv | 11.2 MB | **Major Version 5 only** (Contenter) |
| ComponentAndLookupsView.csv | 3.8 MB | Both, **13 of 45 columns** |
| BuiltInCategoryBinding.csv | 3.7 MB | Both |
| Project.csv | 462 KB | **Unused:** Kelly-Domain no longer loads it; Major Version 4 loads it without using it |
| ItemCustomDataPivotedOnComponentId.csv | 172 KB | Both (Contenter only) |
| ConnectorPreparations.csv | 148 KB | Both |
| ExternalParameterDefinition.csv | 77 KB | Both |
| ServiceData.csv | 69 KB | Both |
| System.csv | 64 KB | Both |
| Terminology.csv | 30 KB | Both |
| Gauge.csv | 13 KB | Both |
| MaterialAndLookupsView.csv | 6 KB | Both |
| GroupTypeId.csv | 4 KB | Both |
| ProjectToSystem.csv | 4 KB | Both |
| ProductRangeParameterDefaults.csv | 3 KB | Both |
| CategoryType.csv | 1 KB | Both |
| SizeSymbol.csv | 1 KB | Both |
| ConnectorMapping.csv | 1 KB | Both |
| EndPreparationsWelded.csv | 1 KB | **Unused:** neither loads it |
| Configuration.csv | 1 KB | Both |
| ProductRange.csv | 1 KB | Both |
| ConnectorGrouping.csv | 1 KB | Both |

## Major Version 5: what uses each file

| File | Reader | Used by |
|---|---|---|
| Product.csv | `ProductCache` → `DataFiles.Products` | Size updater (`SizeElementDataModel`), for components sized by their product |
| FabricationPartCustomData.csv | `Store.CustomDataUpdaters` | Trade.Contenter: Fabrication Custom Data Proposed Report, Fabrication Custom Data Updater V2 |
| ItemCustomDataPivotedOnComponentId.csv | `Store.ItemCustomDataPivotedOnComponentId` | Trade.Contenter: Fabrication Custom Data Updater V1 |
| ComponentAndLookupsView.csv | `ComponentCache` → `DataFiles.Components`, `DataFiles.FindComponent` | Material, Schedule Gauge and Size updaters; Fabrication Custom Data Proposed Report and Updater V2 |
| ExternalParameterDefinition.csv, GroupTypeId.csv | `ExternalParameterDefinitionCache` → `DefinitionRegistry` | Every Kelly shared parameter, so nearly every tool; project setup (`EventService`) |
| BuiltInCategoryBinding.csv | `ExternalParameterDefinitionCache` → `ParameterDefinitionRules.GetDefinitionsToCheck` | The check for missing shared parameters when a project opens (`GetMissingSharedParameterNames`), which asks only whether a definition has any category |
| ConnectorPreparations.csv | `ConnectorPreparationResolver` | End Preparation updater (`EndPreparationElementService`); the five Weld Location commands, which run it (`WeldLocationService`) |
| ConnectorMapping.csv, ConnectorGrouping.csv, SizeSymbol.csv | `ConnectorSizeDataResolver` | Size updater |
| MaterialAndLookupsView.csv | `FindMaterial` → `MaterialAndLookups` | Material updater |
| Gauge.csv | `FindGauge` → `GaugeNameResolver` | Schedule Gauge updater; Fabrication Custom Data Updater V2 |
| ProductRange.csv, ProductRangeParameterDefaults.csv | `ProductRangeCache` → `DataFiles.ProductRanges` | Default Values updater (`CheckboxDefaultElementService`) |
| ServiceData.csv | `ServiceCache` → `DataFiles.Services` | Service updaters (`ServiceElementWriter`), Layout Discipline updater, service fill and line color view filters, Stratus Detailing Package Views |
| System.csv | `SystemCache` → `DataFiles.Systems`; `FindSystemBySignature`; `SystemDocumentCache` | System and Detailing Phase updaters, system fill and line color view filters, system lists (next row) |
| ProjectToSystem.csv, Configuration.csv | `ProjectSystemQueries` → `SystemDocumentCache` | System lists in the ribbon and the Assigner pane; the ribbon's service combo box, to find the matching system |
| Terminology.csv | `TerminologyCache` → `DataFiles.Terminologies` | Weld Location commands, Spool Create, Spool Manager |
| CategoryType.csv | `DataFiles.CategoryTypes` | What may go in a spool (`SpoolItemRules`); Trade.Developer: Product Range Schedules |

## Major Version 4: what uses each file, without the two updaters

| File | Reader | Used by |
|---|---|---|
| Product.csv | `App.Lookups.GetProductByProductCode` | `SizeElementDataModel`, for components sized by their product |
| CustomDataUpdater.csv | `App.Data.CustomDataUpdaters` | Contenter: `FabricationCustomDataReportCommand`, `FabricationCustomDataUpdaterCommandV2` |
| ItemCustomDataPivotedOnComponentId.csv | `App.Data.ItemCustomDataByComponentId` | Contenter: `FabricationCustomDataUpdaterCommandV1` |
| ComponentAndLookupsView.csv | `App.Lookups.GetComponent`, `GetComponents` | `MaterialElementDataModel`, `ScheduleGaugeElementDataModel`, `SizeElementDataModel`; `FabricationCustomDataUpdaterCommandV2` |
| ExternalParameterDefinition.csv, GroupTypeId.csv | `App.GetDefinition`, `App.Lookups.GetExternalParameterDefinitions` | Every Kelly shared parameter, so nearly every tool |
| BuiltInCategoryBinding.csv | `App.Lookups.GetExternalParameterDefinitions` | The same check as in Major Version 5 (`GetMissingSharedParameterNames`). The code that binds parameters to these categories, `InsertInternalDefinition` and `UpdateInternalDefinition`, is never called |
| ConnectorPreparations.csv | `App.Data.FindConnectorPreparation` | `EndPreparationUpdaterElementService` |
| ConnectorMapping.csv, ConnectorGrouping.csv, SizeSymbol.csv | `App.Data` | `SizeElementDataModel` |
| MaterialAndLookupsView.csv | `App.Data.FindMaterial` → `MaterialAndLookups` | `MaterialElementDataModel` |
| Gauge.csv | `GaugeNameResolver` | `ScheduleGaugeElementDataModel`, `FabricationCustomDataUpdaterCommandV2` |
| ProductRange.csv, ProductRangeParameterDefaults.csv | `App.Lookups.GetProductRanges` | `CheckboxDefaultUpdaterElementService` |
| ServiceData.csv | `App.Lookups.GetServiceData`, `FindServiceData` | The three service element services, `LayoutDisciplineElementDataModel`, service fill and line color view filters, Stratus Detailing Package Views (`ServiceSignatureLineColorFilters`) |
| System.csv | `App.Lookups.GetSystemData`, `App.Data.FindSystemBySignature`, `SystemDocumentCache` | `SystemUpdaterElementService`, `DetailingPhaseUpdaterElementService`, system fill and line color view filters, system combo box |
| ProjectToSystem.csv, Configuration.csv | `SystemDocumentCache` | System combo box; the service combo box, to find the matching system |
| Terminology.csv | `App.Lookups.GetTerminologies` | `WeldLocationSetCommand`, Spool Create, Spool Manager, the developer `SandboxCommand` |
| CategoryType.csv | `App.Lookups.GetCategoryTypes`, `App.Data.CategoryTypes` | `SpoolItem`; developer `ProductRangeSchedulesCommand` |

## What follows

1. **Reduce Product.csv** (not filed): export two columns, for components with connector grouping 8 only, and remove the four unread members from `Product`. The largest saving, 15.5 MB.
2. **Reduce ComponentAndLookupsView.csv** (not filed): export the 13 columns and remove the two unread members from `Component`. Saves 3.2 MB. Wait for item 9: if the add-in is to build JHK Long Description again, more columns stay.
3. **Keep the Major Version 4 files whole.** Its two updaters still read the other columns, and the CSV reader does not report a missing column, so a reduced file would blank the parameters without an error. Reduce only the Major Version 5 export, or wait until 2027-01-15.
4. **Read the two Contenter files on first use** ([KD-83](https://linear.app/jhkelly-ktr/issue/KD-83), Backlog): `FabricationPartCustomData.csv` and `ItemCustomDataPivotedOnComponentId.csv` serve three commands only.
5. **CustomDataUpdater.csv** (not filed): leave it out of the Major Version 5 export, installer and `manifest.json`. Major Version 5 never reads its 11.2 MB. Major Version 4 needs it.
6. **Project.csv** ([KD-82](https://linear.app/jhkelly-ktr/issue/KD-82)): Kelly-Domain stopped loading it on 2026-12-27. The installed add-in still loads it until Kelly-Domain is packed and the layers above are repinned and rebuilt. Major Version 4 does not use it, but its load fails without it.
7. **EndPreparationsWelded.csv:** no add-in reads it. It is exported on purpose, at the maintainer's request of 2026-12-04 (SDE-33).
8. **BuiltInCategoryBinding.csv** ([KTR5-5024](https://linear.app/jhkelly-ktr/issue/KTR5-5024), In Review): the installed file has rows for Revit 2021 to 2025 only, none for 2026 or 2027, so the check for missing shared parameters reports nothing there until the data files are exported again. Neither major version binds a parameter to a category from this file.
9. **JHK Product Range and JHK Long Description** ([KTRL5-79](https://linear.app/jhkelly-ktr/issue/KTRL5-79), Backlog): settle this before item 2. Major Version 5 writes the product range to fabrication parts only and the long description to nothing, so the ITM files and families must carry the rest. The XML remark on `GetJhkProductRange` still says the Component updater writes it.

Not checked: whether any program other than the two add-ins reads these CSV files.
