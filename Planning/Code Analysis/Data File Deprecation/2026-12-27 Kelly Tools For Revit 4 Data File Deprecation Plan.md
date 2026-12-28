# Kelly Tools For Revit 4: CSV data file deprecation plan (2026-12-27)

Goal: Major Version 4 stops using each CSV data file in `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data`. This plan gives the steps for each file, one heading per file. The Major Version 5 plan is a separate document in this folder, with the same sections and the files in the same order.

"Deprecated" here means that no Major Version 4 code reads the file, and the export and the installer no longer carry it. The SQL Server databases stay as they are.

# Summary

**Recommendation: do none of the code steps below. Let the files end with Major Version 4 on 2027-01-15**, following the retirement steps under "Order of work".

| Route | Files | What replaces the file |
|---|---|---|
| **A. Remove** | `Project`, `EndPreparationsWelded`, `FabricationPartCustomData`, `GroupTypeId` | Nothing; no tool needs them. The second and third are not read at all |
| **B. Move into code** | `BuiltInCategoryBinding`, `ExternalParameterDefinition`, `CategoryType`, `ProductRange`, `ProductRangeParameterDefaults`, `Terminology`, `SizeSymbol`, `ConnectorGrouping`, `ConnectorMapping`, `ConnectorPreparations`, `Gauge`, `MaterialAndLookupsView` | Copies of the Major Version 5 rules and tables |
| **C. Decide first** | `ServiceData`, `System`, `ProjectToSystem`, `Configuration` | Tables in code, or the services in the model |
| **D. Move into the content** | `ComponentAndLookupsView`, `Product` | Values carried by the fabrication part itself |
| **E. Retire the tool** | `CustomDataUpdater`, `ItemCustomDataPivotedOnComponentId` | The same three commands in Major Version 5 |

- **None of this work is a fix.** Major Version 4 takes fixes only and stops being distributed in under three weeks.
- **Each change would need checking by hand in Revit,** because the Revit layers of Major Version 4 have no tests.
- **Installed copies keep working after that date.** Each has its own data folder, which no longer changes.
- **This version reads 22 of the 24 files.** Most routes match Major Version 5. The main difference is that the Component and Product updaters still exist here, so `ComponentAndLookupsView` and `Product` have more uses.
- **The code steps are for one case:** Major Version 4 has to stay in use after 2027-01-15 without data files.

# Decisions needed

1. **Does Major Version 4 end on 2027-01-15 as planned?** If so, no other decision is needed. If not, the fixes-only rule has to change before any code step starts.

Only if the code steps go ahead:

2. **Is a release for each data change acceptable?** Routes B and C depend on it, as in Major Version 5.
3. **May the Component and Product updaters be deleted?** Up to 11 JHK parameters would then have no writer here (route D).
4. **May the project system list be dropped?** It covers 9 numbered projects (`ProjectToSystem`).

# Order of work

**Recommended: the retirement steps.** They replace all the code steps.

1. Until 2027-01-15, keep exporting all 22 files this version reads, whole. `DataStore.Load` stops with an error when `manifest.json` lists no file for a record type, and a missing column blanks values without an error.
2. Make a last export and keep a copy of it with the last installer in `archives`, so the release can be reinstalled.
3. Move the remaining users to Major Version 5. Two updaters have no successor there: Component and Product. [KTRL5-79](https://linear.app/jhkelly-ktr/issue/KTRL5-79) tracks whether the content carries the JHK Long Description and Product Range they wrote.
4. After 2027-01-15, remove the Major Version 4 choice and its output folder setting from SQL Data Exporter, and the definition of `CustomDataUpdater` from `ExportCatalog.cs`. `Project` can go as well once no Major Version 5 build that reads it is installed.
5. Leave the stored procedures in the databases as they are.

**Only if the code steps are needed:**

| Step | Files | Why in this order |
|---:|---|---|
| 1 | `Project`; `EndPreparationsWelded` and `FabricationPartCustomData` need no step | No decision or replacement needed |
| 2 | `GroupTypeId`, `BuiltInCategoryBinding`, `ExternalParameterDefinition` | One change and one repack of Kelly-Revit-Logic-v4 |
| 3 | `CategoryType`, `ProductRange` with `ProductRangeParameterDefaults`, `Terminology`, `SizeSymbol`, `ConnectorGrouping`, `ConnectorMapping`, `ConnectorPreparations`, `MaterialAndLookupsView`, `Gauge` | Small tables, copied once they exist in Major Version 5 |
| 4 | `ProjectToSystem` with `Configuration`, then `ServiceData` and `System` | After decisions 2 and 4 |
| 5 | `ItemCustomDataPivotedOnComponentId`, `CustomDataUpdater` | Updater V2 also reads the component and gauge data, so it goes before step 6 |
| 6 | `Product`, `ComponentAndLookupsView` | After decision 3 and the content work in the Major Version 5 plan |
| 7 | The loading code itself | See "After the last file" |

# Steps shared by the files

If the code steps are ever needed, each file ends with **the closing steps**:

1. In Kelly-Revit-v4, remove the file's line from the `steps` list in `DataStore.Load` (`src/Application/Services/DataStore.cs`), its property or `Find` method, and its method in `App.Lookups` (`src/App.cs`).
2. Leave the record class in Kelly-Windows-Data-v2. Unused, it does no harm, and deleting it would mean repacking three layers.
3. Build Revit 2024, 2025 and 2026. A build of this repository installs the add-in.
4. Check the tools named under "Used by" by hand in Revit, on a Kelly test model.
5. Release, and only then drop the file from the export.

Where a file moves into code, the tables are the ones described in the Major Version 5 plan. They would have to be copied, because Major Version 4 has no Kelly-Domain layer.

# Data files

## Project.csv

- **Size:** 462 KB, 1,529 projects. **Route:** A, remove.
- **Used by:** nothing, but `DataStore.Load` reads it, so the add-in does not start without it.

1. Remove `Projects`, `ProjectsById` and `LoadProjects` from `DataStore`.
2. Do the closing steps.

## CustomDataUpdater.csv

- **Size:** 11.2 MB, 166,058 rows. **Route:** E, retire the commands.
- **Used by:** `FabricationCustomDataReportCommand` and `FabricationCustomDataUpdaterCommandV2` (Contenter) only. It is the only file that is exported just for Major Version 4: 11.2 MB.

1. Move the content team to the Major Version 5 Contenter tab, which has both commands and reads `FabricationPartCustomData.csv`.
2. Delete the two commands and their buttons, then do the closing steps.

## EndPreparationsWelded.csv

- **Size:** 1 KB, 7 rows. **Route:** A, not read by this version.
- **Used by:** nothing. The add-in stopped naming it on 2026-12-04 ([KTR4-77](https://linear.app/jhkelly-ktr/issue/KTR4-77)).

1. No step is needed in Major Version 4.

## GroupTypeId.csv

- **Size:** 4 KB, 121 rows, 11 of them used. **Route:** A, remove.
- **Used by:** the constructor of `ExternalParameterDefinition` (Kelly-Revit-Logic-v4), to look up the parameter group. Only `InsertInternalDefinition` and `UpdateInternalDefinition` use the group, and nothing calls them.

1. In Kelly-Revit-Logic-v4, delete `InsertInternalDefinition`, `UpdateInternalDefinition` and `DeleteInternalDefinition`, then the group type argument and `ForgeTypeId`.
2. Pack Kelly-Revit-Logic-v4 and repin it in Kelly-Revit-v4.
3. Drop the file from `LoadExternalParameterDefinitions`, then do the closing steps.

## BuiltInCategoryBinding.csv

- **Size:** 3.7 MB, 89,146 rows. **Route:** B, one flag per parameter definition.
- **Used by:** `GetMissingSharedParameterNames` (`DocumentExtensions.cs`), which asks only whether a definition has any category. The code that binds parameters to categories is never called.

1. Add a yes/no flag to `ExternalParameterDefinition` in Kelly-Revit-Logic-v4, and set it for the 214 definitions that have categories.
2. Make `GetMissingSharedParameterNames` use the flag instead of `BuiltInCategoryWrappers`.
3. Pack, repin and do the closing steps, together with `GroupTypeId.csv`.

## ExternalParameterDefinition.csv

- **Size:** 77 KB, 291 definitions. **Route:** B, a table in code.
- **Used by:** `App.GetDefinition`, and through it nearly every tool.

1. Copy the table of 291 definitions from the Major Version 5 plan into Kelly-Revit-Logic-v4.
2. Make `App.GetDefinition` and `App.Lookups.GetExternalParameterDefinitions` read the table.
3. Compare every GUID with the last export. A wrong one makes a tool read and write nothing, without an error.
4. Pack, repin and do the closing steps.

## CategoryType.csv

- **Size:** 1 KB, 30 rows. **Route:** B, a rule in code.
- **Used by:** `SpoolItem.IsSpoolAble`, and the developer command `ProductRangeSchedulesCommand`.

1. Put the spoolable product ranges into code: 1 to 12, 20, 24 and 100.
2. Delete `ProductRangeSchedulesCommand` and its button, or give it the 30 names in code.
3. Do the closing steps.

## ProductRange.csv

- **Size:** 1 KB, 19 rows. **Route:** B, together with `ProductRangeParameterDefaults.csv`.
- **Used by:** `CheckboxDefaultUpdaterElementService`, only to get from a product range number to its defaults.

1. Remove it together with `ProductRangeParameterDefaults.csv`; no table is needed.
2. Do the closing steps.

## ProductRangeParameterDefaults.csv

- **Size:** 3 KB, 76 rows. **Route:** B, a rule in code.
- **Used by:** `CheckboxDefaultUpdaterElementService`, for empty JHK yes/no parameters.

1. Copy the rule from the Major Version 5 plan, once the Ancillaries and Sleeve question there is settled.
2. Replace `App.Lookups.GetProductRanges` in the updater with the rule.
3. Delete the two model classes `ProductRange` and `ProductRangeParameterDefaults`, then do the closing steps.

## Terminology.csv

- **Size:** 30 KB, 405 rows, 6 of them needed. **Route:** B, a table in code.
- **Used by:** `WeldLocationSetCommand`, Spool Create, Spool Manager and the developer `SandboxCommand`.

1. Put the five weld location terms and their initialisms into code: Shop Weld S, Field Weld FW, Field Fit Weld FFW, Shop Tack Weld STK, Field Fit Tack FTK.
2. Put the three spool categories into code: Spool SPL, Spool - Sheet Metal SPA, Support SPT. Unlike Major Version 5, this version offers all three.
3. Use them in the two commands and Spool Manager, and remove the terminology part of `SandboxCommand`.
4. Do the closing steps.

## SizeSymbol.csv

- **Size:** 1 KB, 20 rows. **Route:** B, a table in code.
- **Used by:** `SizeElementDataModel.ReadSizeSymbols`.

1. Copy the two symbol sets from the Major Version 5 plan: sheet metal, and trades 1 to 3.
2. Make `ReadSizeSymbols` return them, with none for the other trades as today.
3. Do the closing steps.

## ConnectorGrouping.csv

- **Size:** 1 KB, 6 rows. **Route:** B, a table in code.
- **Used by:** `SizeElementDataModel.ReadConnectorGrouping`.

1. Copy the table of 6 groupings into code, keyed by id.
2. Make `ReadConnectorGrouping` use it, then do the closing steps.

## ConnectorMapping.csv

- **Size:** 1 KB, 19 rows. **Route:** B, a table in code.
- **Used by:** `SizeElementDataModel.ReadConnectorMapping`.

1. Copy the table of 19 mappings into code, keyed by id.
2. Make `ReadConnectorMapping` use it, then do the closing steps.

## ConnectorPreparations.csv

- **Size:** 148 KB, 2,380 rows. **Route:** B, a table in code.
- **Used by:** `EndPreparationUpdaterElementService`, by way of `DataStore.FindConnectorPreparation`.

1. Copy the table from the Major Version 5 plan, keyed by group and connector name, with case and trailing spaces ignored.
2. Make `FindConnectorPreparation` use it, then do the closing steps.

## Gauge.csv

- **Size:** 13 KB, 286 rows. **Route:** B, a table in code.
- **Used by:** `GaugeNameResolver`, for `ScheduleGaugeElementDataModel` and `FabricationCustomDataUpdaterCommandV2`.

1. Copy the table of 286 gauges, keyed by material type and thickness.
2. Keep matching on the exact thickness. Major Version 5 compares to 6 decimals, which would change results here.
3. Make `GaugeNameResolver` use the table, then do the closing steps.

## MaterialAndLookupsView.csv

- **Size:** 6 KB, 117 rows. **Route:** B, a table in code.
- **Used by:** `MaterialElementDataModel`, for components whose material type is `[AlternateLookup]`.

1. Copy the table of 117 materials, keyed by name and group.
2. Handle a missing material in the same change. Today the values stay null and `GetMaterialDescription` fails on them.
3. Make `DataStore.FindMaterial` use the table, then do the closing steps.

## ProjectToSystem.csv

- **Size:** 4 KB, 179 rows for 9 numbered projects and "TBD". **Route:** C, remove with a loss.
- **Used by:** `SystemDocumentCache.FillFromFabricationDatabase`, for the system combo box and for matching a service to a system.
- **What is lost:** systems assigned to a project that has no matching service. The file covers 9 numbered projects.

1. Remove `FillFromFabricationDatabase`; the list then comes from `FillFromServices` alone.
2. Check the combo box in a model of each active project in the file.
3. Do the closing steps, together with `Configuration.csv`.

## Configuration.csv

- **Size:** 1 KB, 6 rows. **Route:** C, remove with `ProjectToSystem.csv`.
- **Used by:** only `FillFromFabricationDatabase`, which throws an exception when the fabrication configuration is not in the file.

1. Remove it in the same change as `ProjectToSystem.csv`.

## ServiceData.csv

- **Size:** 69 KB, 723 rows. **Route:** C, a table in code.
- **Used by:** `ServiceOfFabricationPartElementService`, `ServiceOfNonFabricationPartElementService`, `ServiceUpdaterElementService`, `LayoutDisciplineElementDataModel`, the service fill and line color view filter commands, and Stratus Detailing Package Views (`ViewExtensionsToMove.cs`).

1. Copy the service table from the Major Version 5 plan, after its duplicates are settled there.
2. Make `App.Lookups.GetServiceData` and `FindServiceData` read it; the callers stay as they are.
3. Do the closing steps. From then on, a new service or color needs a release of Major Version 4.

## System.csv

- **Size:** 64 KB, 696 rows. **Route:** C, a table in code.
- **Used by:** `SystemUpdaterElementService`, `DetailingPhaseUpdaterElementService`, the system fill and line color view filter commands, and `SystemDocumentCache`.

1. Copy the system table from the Major Version 5 plan, after its duplicates are settled there. Keep the row order, because the first match wins.
2. Make `App.Lookups.GetSystemData`, `FindSystem` and `FindSystemBySignature` read it.
3. Do the closing steps, after `ProjectToSystem.csv` is gone, so that `SystemsById` is no longer needed.

## ItemCustomDataPivotedOnComponentId.csv

- **Size:** 172 KB, 7,960 rows. **Route:** E, retire the command.
- **Used by:** `FabricationCustomDataUpdaterCommandV1` (Contenter) only.

1. Move the content team to the Major Version 5 Contenter tab, which has the same command.
2. Delete the command and its button, then do the closing steps.

## FabricationPartCustomData.csv

- **Size:** 11.2 MB, 166,058 rows. **Route:** A, not read by this version.
- **Used by:** nothing. It is the Major Version 5 form of `CustomDataUpdater.csv`.

1. No step is needed in Major Version 4.

## Product.csv

- **Size:** 15.9 MB, 181,430 rows. **Route:** D, read the size from the part.
- **Used by:** the Product updater (`ProductElementDataModel`), which writes JHK CAHF, CIPE, Product Id and Total Weight, and `SizeElementDataModel`, for components sized by their product.

1. Decide whether anyone still needs the four values. If not, delete the Product updater, automatic and manual, as Major Version 5 did.
2. Read the size from the part (`FabricationPart.ProductSizeDescription`), once the comparison in the Major Version 5 plan shows that the content is right.
3. Do the closing steps.

## ComponentAndLookupsView.csv

- **Size:** 3.8 MB, 10,282 components. **Route:** D, read the values from the part.
- **Used by:** the Component updater (`ComponentElementDataModel`), `MaterialElementDataModel`, `ScheduleGaugeElementDataModel`, `SizeElementDataModel` and `FabricationCustomDataUpdaterCommandV2`.
- **This is the hardest file.** The Component updater writes nine JHK parameters from it. It is the only code in this version that writes JHK Product Range and JHK Long Description, which welds, defaults, spools and supports read.

1. Write JHK Product Range from the part (`FabricationPart.ProductDataRange`), as Major Version 5 does. Families must carry their own value.
2. Confirm that the content carries JHK Long Description ([KTRL5-79](https://linear.app/jhkelly-ktr/issue/KTRL5-79)).
3. Delete the Component updater, automatic and manual. JHK Category Type, Class Description, Finish, Manufacturer, Part Category, Short Description and Trade Name then have no writer.
4. Wait for the content work in the Major Version 5 plan, then read material, schedule, connector mapping and connector grouping from the part. Keep the material and gauge tables for the `[AlternateLookup]` components.
5. Remove `CustomDataUpdater.csv` first, because its command reads this file too.
6. Do the closing steps.

# After the last file

Remove `DataStore`, `App.Data`, `App.Lookups`, `App.LoadDataFiles`, `App.DataFolderPath`, the Reload Data command and the `Kelly.Windows.Data.Csv` package, and leave the data folder out of the installer.

# How this was checked

- Code was read on `develop` on 2026-12-27: Kelly-Revit-v4 cc1ac6e and Kelly-Revit-Logic-v4 f6d9a24. Nothing was run in Revit.
- Major Version 4 data files are not installed on this machine. File sizes and row counts come from the Major Version 5 files, exported 2026-12-15 by the same export definitions.
- **Not checked:** how many people still use Major Version 4, how its installer packages the data folder, and what the ITM files and families hold.
