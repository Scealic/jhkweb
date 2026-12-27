# Kelly Tools For Revit data file usage (2026-11-11, updated 2026-12-27)

Question: which code of Kelly Tools For Revit uses each CSV data file in its `Data` folder, and which files does nothing use?

Method: every accessor of each major version's `DataStore` (the one place that reads the files) was traced through the caches, resolvers and lookups to the code that calls it, tests left out. This was done by text search on `develop`, not by running the add-in. Sizes are the installed Major Version 5 files, exported 2026-12-15.

| Repository | Commit searched |
|---|---|
| Kelly-Domain | e5e3050 |
| Kelly-Revit-Logic-v5 | 25299c4 |
| Kelly-Revit-UI | a973702 |
| Kelly-Revit-v5 | 84fae5d0 |
| Kelly-Revit-v4 | cc1ac6e |

## Summary

- **24 files, 46.9 MB,** are written by SQL Data Exporter (Virtual-Construction-Data-Manager) and installed.
- **Major Version 5 loads 22 at startup and uses 21.** It never loads `CustomDataUpdater.csv` and `EndPreparationsWelded.csv`, and it loads `Project.csv` without using it.
- **Major Version 4 loads 22 at startup and uses 21.** It never loads `FabricationPartCustomData.csv` and `EndPreparationsWelded.csv`, and it loads `Project.csv` without using it.
- **Two files, about 11.3 MB, serve three Contenter commands only** (`FabricationPartCustomData.csv` and `ItemCustomDataPivotedOnComponentId.csv` in Major Version 5), yet every user loads them at startup.

## How the files are read

| | Major Version 5 | Major Version 4 |
|---|---|---|
| Folder | `C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\Data` | `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data` |
| Folder path in | `KellyDirectories.GetOrCreateApplicationDataDirectory` (Kelly-Revit-Logic-v5) | `App.DataFolderPath` |
| Loaded by | `DataStore.Load` (Kelly-Domain), through `DataFileService` | `DataStore.Load` (`src/Application/Services`), through `App.LoadDataFiles` |
| Reached through | `DataFiles` and `DataFiles.Store` | `App.Data` and `App.Lookups` |

Both read `manifest.json` first and check each file they load against its SHA-256 and row count. Files the manifest lists but the version has no record for are ignored.

## Per file

"Both" means both major versions use the file.

| File | Size | Verdict |
|---|---:|---|
| Product.csv | 15.9 MB | Both |
| CustomDataUpdater.csv | 11.2 MB | **Major Version 4 only** (Contenter) |
| FabricationPartCustomData.csv | 11.2 MB | **Major Version 5 only** (Contenter) |
| ComponentAndLookupsView.csv | 3.8 MB | Both |
| BuiltInCategoryBinding.csv | 3.7 MB | Both |
| Project.csv | 462 KB | **Unused:** both load it, neither uses it |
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
| Product.csv | `ProductCache` → `DataFiles.Products` | Size updater (`SizeElementDataModel`) |
| FabricationPartCustomData.csv | `Store.CustomDataUpdaters` | Trade.Contenter: Fabrication Custom Data Proposed Report, Fabrication Custom Data Updater V2 |
| ItemCustomDataPivotedOnComponentId.csv | `Store.ItemCustomDataPivotedOnComponentId` | Trade.Contenter: Fabrication Custom Data Updater V1 |
| ComponentAndLookupsView.csv | `ComponentCache` → `DataFiles.Components`, `DataFiles.FindComponent` | Material, Schedule Gauge and Size updaters; Fabrication Custom Data Proposed Report and Updater V2 |
| ExternalParameterDefinition.csv, GroupTypeId.csv, BuiltInCategoryBinding.csv | `ExternalParameterDefinitionCache` → `DefinitionRegistry` | Every Kelly shared parameter, so nearly every tool; project setup (`EventService`) |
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

## Major Version 4: what uses each file

| File | Reader | Used by |
|---|---|---|
| Product.csv | `App.Lookups.GetProductByComponentId`, `GetProductByProductCode` | `ProductElementDataModel` (`ProductUpdaterElementService`), `SizeElementDataModel` |
| CustomDataUpdater.csv | `App.Data.CustomDataUpdaters` | Contenter: `FabricationCustomDataReportCommand`, `FabricationCustomDataUpdaterCommandV2` |
| ItemCustomDataPivotedOnComponentId.csv | `App.Data.ItemCustomDataByComponentId` | Contenter: `FabricationCustomDataUpdaterCommandV1` |
| ComponentAndLookupsView.csv | `App.Lookups.GetComponent`, `GetComponents` | `ComponentElementDataModel` (`ComponentUpdaterElementService`), `MaterialElementDataModel`, `ScheduleGaugeElementDataModel`, `SizeElementDataModel`; `FabricationCustomDataUpdaterCommandV2` |
| ExternalParameterDefinition.csv, GroupTypeId.csv, BuiltInCategoryBinding.csv | `App.GetDefinition`, `App.Lookups.GetExternalParameterDefinitions` | Every Kelly shared parameter, so nearly every tool |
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

1. **Project.csv** ([KD-82](https://linear.app/jhkelly-ktr/issue/KD-82), Backlog): stop loading it in Major Version 5 by removing `DataStore.Projects`, `DataStoreRecords.Projects` and `ProjectRecord` from `RecordTypes` in Kelly-Domain, then repin. Major Version 4 doesn't use it either, but its load fails when the manifest lists no `ProjectRecord` file, so the file must stay in the Major Version 4 export.
2. **The two Contenter files** ([KD-83](https://linear.app/jhkelly-ktr/issue/KD-83), Backlog): read them the first time one of the three commands runs, not at startup. `ComponentAndLookupsView.csv` must stay loaded at startup, because the Material, Schedule Gauge and Size updaters use it.
3. **CustomDataUpdater.csv** (not filed): the Major Version 5 installer staging folder and installed folder hold it, though Major Version 5 never reads it. Leaving it out of the Major Version 5 export and installer saves 11.2 MB; take it out of `manifest.json` too. The Major Version 4 export needs it until Major Version 4 stops being distributed on 2027-01-15.
4. **EndPreparationsWelded.csv:** no add-in reads it. It is exported on purpose: the maintainer asked for it again on 2026-12-04 (SDE-33).
5. **Fabrication Custom Data Updater V1:** if V2 has replaced it, retiring V1 in Major Version 5 also retires `ItemCustomDataPivotedOnComponentId.csv` there.

## Changes since 2026-11-11

- `FabricationPartCustomData.csv` is new (2026-12-13, KD-149, VCDM-112). Major Version 5 reads it in place of `CustomDataUpdater.csv`; it holds the same data with the product code column named `ProductCode`.
- `EndPreparationsWelded.csv`, dropped from the export on 2026-11-11, is exported again.
- Each major version has its own data folder.
- Major Version 4 is now checked.
- Uses missing from the 2026-11-11 table are added: `ConnectorPreparations.csv` by the Weld Location commands, `ComponentAndLookupsView.csv` by the Proposed Report, `ServiceData.csv` by Stratus Detailing Package Views, and `System.csv` by the system view filters.
