# Kelly Tools For Revit 5: CSV data file deprecation plan (2026-12-27)

Goal: Major Version 5 stops using each CSV data file in `C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\Data`. This plan gives the steps for each file, one heading per file. The Major Version 4 plan is a separate document in this folder.

"Deprecated" here means that no Major Version 5 code reads the file, and the export and the installer no longer carry it. The SQL Server databases stay as they are.

# Summary

| Route | Files | What replaces the file |
|---|---|---|
| **A. Remove** | `Project`, `CustomDataUpdater`, `EndPreparationsWelded`, `GroupTypeId` | Nothing; no tool needs them |
| **B. Move into code** | `BuiltInCategoryBinding`, `ExternalParameterDefinition`, `CategoryType`, `ProductRange`, `ProductRangeParameterDefaults`, `Terminology`, `SizeSymbol`, `ConnectorGrouping`, `ConnectorMapping`, `ConnectorPreparations`, `Gauge`, `MaterialAndLookupsView` | Rules and fixed tables in Kelly-Domain |
| **C. Decide first** | `ServiceData`, `System`, `ProjectToSystem`, `Configuration` | Tables in code, or the services in the model |
| **D. Move into the content** | `ComponentAndLookupsView`, `Product` | Values carried by the fabrication part itself |
| **E. Retire the tool** | `FabricationPartCustomData`, `ItemCustomDataPivotedOnComponentId` | Nothing in the add-in; three Contenter commands go |

- **Four files hold 34.6 of the 35.2 MB loaded at startup:** `Product`, `FabricationPartCustomData`, `ComponentAndLookupsView` and `BuiltInCategoryBinding`. If the aim is a faster startup, those four are enough. Moving the other files pays off only if the aim is no data files at all.
- **`BuiltInCategoryBinding.csv` is the cheapest large win.** The add-in uses its 89,146 rows for one yes/no answer per parameter.
- **Routes D and E depend on content work outside the add-in.** They cannot start until the ITM files and families carry the values.
- **The cost of route B and C:** a changed value needs a new add-in release. Today a new export and Reload Data are enough.

# Decisions needed

1. **Is a release for each data change acceptable?** Routes B and C depend on it. It matters most for `ServiceData` and `System`, which have about 700 rows each. How often each table changes was not checked.
2. **Can the ITM files carry more custom data, and the families more parameters?** The values are the material description, the connector mapping, the connector grouping, and for some parts the gauge material (route D).
3. **May the three custom data commands be retired, and what replaces them for the content team?** (route E)
4. **May the project system list be dropped?** It covers 9 numbered projects (`ProjectToSystem`).

# Order of work

| Step | Files | Why in this order |
|---:|---|---|
| 1 | `GroupTypeId`, `Project`, `CustomDataUpdater`, `EndPreparationsWelded` | No decision or replacement needed |
| 2 | `ExternalParameterDefinition` with `BuiltInCategoryBinding` | One change; removes 3.7 MB |
| 3 | `CategoryType`, `ProductRange` with `ProductRangeParameterDefaults`, `Terminology`, `SizeSymbol`, `ConnectorGrouping`, `ConnectorMapping`, `ConnectorPreparations`, `MaterialAndLookupsView`, `Gauge` | Independent small tables |
| 4 | `ProjectToSystem` with `Configuration`, then `ServiceData` and `System` | After decisions 1 and 4 |
| 5 | Put the values into the content | After decision 2; the longest step |
| 6 | `ItemCustomDataPivotedOnComponentId`, `FabricationPartCustomData` | Their commands also read the component and gauge data, so they go before step 7 |
| 7 | `Product`, `ComponentAndLookupsView` | Needs steps 5 and 6 |
| 8 | The loading code itself | See "After the last file" |

# Steps shared by the files

Each file below ends with **the closing steps**. They are the same every time:

1. **Kelly-Domain:** remove the record type from `DataStore.RecordTypes`, `DataStore.Load` and `DataStoreRecords`, remove its property or `Find` method, and delete the record class. Update `DataStoreTests` (`RecordTypes_AreTheTwentyOneFilesTheStoreReads`), `README.md` and `Changelog.md`.
2. **Pack and repin** Kelly-Domain → Kelly-Revit-Logic-v5 → Kelly-Revit-UI → Kelly-Revit-v5, build all configurations and run the tests.
3. **Release the add-in.**
4. **Drop the file from the export and installer** only when no older Major Version 5 build is still installed. `DataStore.Load` stops with an error when `manifest.json` lists no file for a record type it reads, so an older build would not start. The definition in `ExportCatalog.cs` (Virtual-Construction-Data-Manager) serves both major versions, so it stays until Major Version 4 stops being distributed on 2027-01-15.

A file the manifest lists but the code no longer reads is ignored, so code first and export later is always safe.

Files moved into code also get **a parity test**: before the CSV is removed, a test compares the new table with the last export, key by key. It is deleted together with the file.

# Data files

## Project.csv

- **Size:** 462 KB, 1,529 projects. **Route:** A, remove.
- **Used by:** nothing. Kelly-Domain stopped loading it on 2026-12-27 ([KD-82](https://linear.app/jhkelly-ktr/issue/KD-82), In Review). The installed build 5.26.1216.1123 still loads it.

1. Do closing steps 2 and 3; closing step 1 is done.
2. Change the installer scripts in `Kelly-Revit-v5/installer` first: `prepare-third-party-data.py` stops when `manifest.json` does not list `Project.csv`, and `check-installer.py` opens the file.
3. Remove requirement R9 on `Project.csv` from `docs/Specification.md`.
4. Do closing step 4. Close [KD-161](https://linear.app/jhkelly-ktr/issue/KD-161), whose type no longer exists.

## CustomDataUpdater.csv

- **Size:** 11.2 MB, 166,058 rows. **Route:** A, remove.
- **Used by:** Major Version 4 only. Major Version 5 reads the same data from `FabricationPartCustomData.csv`.

1. No code change is needed in Major Version 5.
2. Leave the file out of the Major Version 5 export and installer now. Check first that SQL Data Exporter writes a complete `manifest.json` when this table is not ticked.
3. After 2027-01-15, delete its definition from `ExportCatalog.cs`, with `CustomDataUpdaterRecord` and its tests.

## EndPreparationsWelded.csv

- **Size:** 1 KB, 7 rows. **Route:** A, remove.
- **Used by:** nothing, in either version. It is exported at the maintainer's request ([SDE-33](https://linear.app/jhkelly-ktr/issue/SDE-33)).

1. Confirm that the request of 2026-12-04 no longer holds, or keep the file outside the add-in's data folder.
2. Remove the definition from `ExportCatalog.cs`, with `EndPreparationsWeldedRecord` and its tests.
3. No add-in release is needed. The rule itself is already in code (`EndPreparationTools`).

## GroupTypeId.csv

- **Size:** 4 KB, 121 rows, 11 of them used. **Route:** A, remove.
- **Used by:** only a check at startup that each parameter definition's group exists (`DataFileService` calls `GetGroupTypeId`). No tool uses the group.

1. Remove the `groupTypeRecord` argument and `GroupTypeName` from `ExternalParameterDefinition`, and `ParameterGroupType` if nothing else needs it (Kelly-Domain).
2. Remove the `validateDefinition` argument from `ExternalParameterDefinitionCache`.
3. In Kelly-Revit-Logic-v5, remove `ExternalParameterDefinitionExtensions.GetGroupTypeId`, `GroupTypeIdTools`, and the call in `DataFileService`.
4. Do the closing steps.

## BuiltInCategoryBinding.csv

- **Size:** 3.7 MB, 89,146 rows. **Route:** B, one flag per parameter definition.
- **Used by:** `ParameterDefinitionRules.GetDefinitionsToCheck`, which asks only whether a definition has any category. The result decides which missing shared parameters are reported when a project opens. No Major Version 5 code binds a parameter to a category from this file.
- **Side benefit:** the file has no rows for Revit 2026 and 2027, so the missing parameter check finds nothing there. A flag without a year fixes that ([KTR5-5024](https://linear.app/jhkelly-ktr/issue/KTR5-5024)).

1. Add a flag to `ExternalParameterDefinition` that says whether a project is checked for the parameter. Set it for the 214 definitions that have categories in the 2025 rows.
2. Make `GetDefinitionsToCheck` use the flag instead of `BuiltInCategoryWrappers`.
3. Check in Revit 2026 or 2027 that a project without the parameters now gets the warning. This is a visible change for users of those years.
4. Delete `BuiltInCategoryWrappers`, `BuiltInCategoryModel` and `BuiltInCategoryRecord` (Kelly-Domain) and `BuiltInCategoryWrapperExtensions` (Kelly-Revit-Logic-v5).
5. Do the closing steps. Do this together with `ExternalParameterDefinition.csv`, so the flag never has to be a CSV column.

## ExternalParameterDefinition.csv

- **Size:** 77 KB, 291 definitions. **Route:** B, a table in code.
- **Used by:** `DefinitionRegistry`, and through it nearly every tool. The 97 names used in Kelly-Domain are already constants in `Names.DefinitionsInternal`; the file adds the GUIDs.

1. Generate a C# table in Kelly-Domain from the last export. Keep the members the code reads: name, GUID, data type, `IsDeprecated`, `IsAssignerContext` (14 definitions), the two sort orders, and the new flag from `BuiltInCategoryBinding.csv`.
2. Leave out the members nothing reads: `DocumentBinding`, `IsForceDeleteFromDocument` and the group type.
3. Add tests: every GUID and name is unique, and every constant in `Names.DefinitionsInternal` is found.
4. Make `DefinitionRegistry` resolve from the table. In `App.cs`, remove `FindExternalParameterDefinitionOrReport` and the two `Caches.GetExternalParameterDefinitions...` methods, and give `ProjectSetUpServices` the table.
5. Add the parity test and compare all 291 GUIDs. A wrong GUID makes a tool read and write nothing, without an error.
6. Decide where a new shared parameter is entered from now on: in the database, in code, or in both.
7. Do the closing steps, and delete `ExternalParameterDefinitionCache`.

## CategoryType.csv

- **Size:** 1 KB, 30 rows. **Route:** B, a rule in code.
- **Used by:** `SpoolItemRules.IsSpoolableProductRange` (what may go in a spool), and the Trade.Developer command Product Range Schedules.

1. Add the spoolable product ranges to `ProductRangeRules`: 1 to 12, 20, 24 and 100.
2. Make `IsSpoolableProductRange` use them, with the parity test.
3. For Product Range Schedules, either move the 30 names and abbreviations into code or delete the command.
4. Settle [KD-111](https://linear.app/jhkelly-ktr/issue/KD-111) at the same time: the hidden Stratus product ranges are already in code and overlap `IsValidForStratus`.
5. Remove `DataFiles.CategoryTypes` and its registration in `App.cs`, then do the closing steps.

## ProductRange.csv

- **Size:** 1 KB, 19 rows. **Route:** B, together with `ProductRangeParameterDefaults.csv`.
- **Used by:** `CheckboxDefaultElementService` (Default Values updater), only to get from a product range number to its defaults.

1. No table is needed once the defaults below are keyed by product range number.
2. Delete `ProductRange`, `ProductRangeCache`, `ProductRangeTools.Find`, and the registration in `App.cs`.
3. Do the closing steps in one change with the defaults file.

## ProductRangeParameterDefaults.csv

- **Size:** 3 KB, 76 rows. **Route:** B, a rule in code.
- **Used by:** the Default Values updater, for empty JHK yes/no parameters.
- **What it says:** only the 25 rows with value 1 matter, because a missing row also gives 0 (No).

| Product range number | Defaults to Yes |
|---|---|
| 10 Joints | JHK Do Not Bill Material |
| 13 Connectors, 14 Layout Point, 97 Clearance, 98 Topworks, 99 Place Holder, 100 Ancillaries | JHK Do Not Tag, Do Not Number, Do Not Schedule, Do Not Bill Material |

1. **Confirm the table before fixing it in code.** Ancillaries (number 100, row id 20) default to Yes, while Sleeve (number 20) and Non-Export (number 96) default to No. The matching 20s may be a mix-up of id and number.
2. Add the rule to `ProductRangeRules`, taking the product range number and the parameter name.
3. Make `CheckboxDefaultElementService` call it, with the parity test for all 19 ranges and four parameters.
4. Delete `ProductRangeParameterDefault` and do the closing steps with `ProductRange.csv`.

## Terminology.csv

- **Size:** 30 KB, 405 rows, 6 of them needed. **Route:** B, the existing enumeration.
- **Used by:** the Weld Location commands (`WeldLocationService.SetWeldLocationByTerm`), Spool Manager and Spool Create.

1. Add the initialism to `WeldLocationTools`: Shop Weld S, Field Weld FW, Field Fit Weld FFW, Shop Tack Weld STK, Field Fit Tack FTK.
2. Make `WeldLocationService` and `SpoolManagerViewModel` work with the `WeldLocation` enumeration instead of a term. The weld location buttons in `SpoolManagerView.xaml` pass the term as their command parameter, so change those too.
3. Give Spool Create its one spool category, Spool (SPL), from code. SPA and SPT are already filtered out.
4. Remove the "Terminology.csv ... has no spool categories" message, which can no longer occur.
5. Delete `Terminology`, `TerminologyTools`, `TerminologyCache` and the registration in `App.cs`, then do the closing steps.

## SizeSymbol.csv

- **Size:** 1 KB, 20 rows. **Route:** B, a table in code.
- **Used by:** the Size updater, through `ConnectorSizeDataResolver.GetSizeSymbols`.
- **What it says:** trades 1, 2 and 3 have the same symbols. Only sheet metal (trade 4) differs: Ø for diameter and Ꝋ for oval.

1. Add two symbol sets in Kelly-Domain, one for sheet metal and one for trades 1 to 3.
2. Keep "no symbols" for trades 5, 6 and 7, so their 291 components still get no JHK Size, or decide to give them the standard set.
3. Make `GetSizeSymbols` return the sets, with the parity test. Save the source file as UTF-8, because of the two special characters.
4. Do the closing steps.

## ConnectorGrouping.csv

- **Size:** 1 KB, 6 rows. **Route:** B, a table in code.
- **Used by:** the Size updater, to order and separate the connector sizes ("6'' on 12''").

1. Add the six groupings to Kelly-Domain by id: order, separator and separator padding.
2. Make `ConnectorSizeDataResolver.GetConnectorGrouping` use them, with the parity test.
3. Do the closing steps. The id still comes from `ComponentAndLookupsView.csv` until that file is replaced.

## ConnectorMapping.csv

- **Size:** 1 KB, 19 rows. **Route:** B, a table in code.
- **Used by:** the Size updater, to tell which connector is the run and which the branch.

1. Add the 19 mappings to Kelly-Domain by id: the four connector ids.
2. Make `ConnectorSizeDataResolver.GetConnectorMapping` use them, with the parity test.
3. When all three size tables are in code, remove the `DataStore` argument from `ConnectorSizeDataResolver`.
4. Do the closing steps. The id still comes from `ComponentAndLookupsView.csv` until that file is replaced.

## ConnectorPreparations.csv

- **Size:** 148 KB, 2,380 rows. **Route:** B, a table in code.
- **Used by:** the End Preparation updater and the Weld Location commands that run it (`ConnectorPreparationResolver`).
- **What it says:** 724 rows have a real abbreviation. The other 1,656 say "-" or "N/A". The connector group alone does not decide the abbreviation, so the connector name is needed as well.

1. Find out whether users rely on the "-" and "N/A" values. If they do, keep those rows in the table; without a row the updater writes no abbreviation.
2. Generate a table in Kelly-Domain, keyed by connector name and group with the same matching as today (case and trailing spaces ignored).
3. Make `ConnectorPreparationResolver` use it, with the parity test over all 2,380 rows.
4. Agree how a new connector in the fabrication configuration reaches the code. Without a row its end preparation stays empty, without a message.
5. Do the closing steps.

## Gauge.csv

- **Size:** 13 KB, 286 rows. **Route:** B, a table in code.
- **Used by:** `GaugeNameResolver`, for the Schedule Gauge updater and Fabrication Custom Data Updater V2. It is needed for the 325 components whose schedule is `[AlternateLookup]`: their gauge depends on the thickness of the placed part, so the content cannot hold it.

1. Decide what to do about the 223 of those 325 components that can never match, because `Gauge.csv` has no rows for their material type (218 are `[AlternateLookup]`, 5 are Carbon Steel). A table in code would make that gap permanent.
2. Generate a table in Kelly-Domain, keyed by material type and thickness to 6 decimals.
3. Make `GaugeNameResolver` use the table instead of the `DataStore`, with the parity test.
4. Do the closing steps. The material type still comes from `ComponentAndLookupsView.csv` until that file is replaced.

## MaterialAndLookupsView.csv

- **Size:** 6 KB, 117 rows. **Route:** B, a table in code.
- **Used by:** the Material updater, for the 568 components whose material type is `[AlternateLookup]`. Their material is that of the placed part, so the content cannot hold it.

1. Fix the missing material case first: when a material is not in the table, `MaterialElementDataModel` throws an exception and stops the rest of the manual update. Write nothing instead.
2. Compare the materials of the fabrication configurations in use with the 117 rows, and add what is missing.
3. Generate the table in Kelly-Domain, keyed by material name and group.
4. Make `MaterialAndLookups.TryLoadFrom` use it, with the parity test, and do the closing steps.

## ProjectToSystem.csv

- **Size:** 4 KB, 179 rows for 9 numbered projects and "TBD". **Route:** C, remove after decision 4.
- **Used by:** `SystemDocumentCache.GetProjectSystems`, which adds a project's own systems to the system lists in the ribbon and the Assigner pane.
- **Without it:** the lists still show the systems that match the services in the model. Systems assigned to a project without a matching service disappear.

1. Check which of the projects are still active: 24177, 24306, 24307, 25202, 25594, 25768, 25786, 26077 and 26233.
2. Compare each active project's list with and without the file, in its model.
3. If systems are missing that people need, offer the full system list in the Assigner pane before removing the file. Do not move project numbers into code.
4. Remove `GetProjectSystems` from `SystemDocumentCache` and `ProjectSystemQueries`.
5. Do the closing steps, together with `Configuration.csv`.

## Configuration.csv

- **Size:** 1 KB, 6 rows. **Route:** C, remove with `ProjectToSystem.csv`.
- **Used by:** only `GetProjectSystems`, to turn the fabrication configuration's GUID into an id.
- **Side benefit:** a configuration that is not in the file makes the system lists fail today (`ProjectSystemQueries.GetConfiguration` throws). That error goes away.

1. Remove `ProjectSystemQueries.GetConfiguration` in the same change as `ProjectToSystem.csv`.
2. Change `installer/build-installers.sh`: it stops when the data folder has no `Configuration.csv`. Let it check `manifest.json` only.
3. Do the closing steps.

## ServiceData.csv

- **Size:** 69 KB, 723 rows. **Route:** C, after decision 1.
- **Used by:** the service updaters (`ServiceElementWriter`), the Layout Discipline updater, the service fill and line color view filters, and Stratus Detailing Package Views.
- **What the model can supply:** a fabrication part has its own service name and abbreviation. The color, layout discipline and layout color exist only in this file.

1. Settle the 12 service signatures that appear twice; for 8 of them the rows differ in layout discipline or layout color. Today the first row wins.
2. Generate one table in Kelly-Domain with name, abbreviation, color, layout discipline and layout color.
3. Decide what happens to a service without a row. Today `ServiceElementWriter` clears the four service parameters. Writing the part's own name and abbreviation would be safer when a new service needs a release.
4. Replace `DataFiles.Services` in `ServiceElementWriter`, `LayoutDisciplineElementDataModel`, `SignatureViewFilterTools` and `ViewFilterExtensions`, with the parity test.
5. Delete `ServiceCache` and the registration in `App.cs`, then do the closing steps.

If decision 1 is no, keep this file and `System.csv`: together they are 0.13 MB, and they are the ones most likely to change between releases.

## System.csv

- **Size:** 64 KB, 696 rows. **Route:** C, after decision 1.
- **Used by:** the System and Detailing Phase updaters, the system fill and line color view filters, and the system lists (`SystemDocumentCache`).
- **Overlap:** 691 of the 723 services have a system with the same name and abbreviation, but the rows do not always agree: 18 differ in activity code, 33 in layout color, 10 in layout discipline and 5 in color.

1. Settle the 8 system signatures that appear twice; 3 of them differ in activity code (Compressed Air CA, Non-Potable Water NPW, Natural Gas NG).
2. Decide whether services and systems become one table. That needs the differences above settled first; otherwise generate two tables.
3. Generate the table in Kelly-Domain with name, abbreviation, color and activity code.
4. Replace `DataFiles.Systems`, `FindSystemsBySignatures`, `FindSystemBySignature` and `Store.SystemRecords` in `SystemElementService`, `DetailingPhaseElementService`, `SignatureViewFilterTools` and `SystemDocumentCache`, with the parity test.
5. Delete `SystemCache` and the registration in `App.cs`, then do the closing steps.

## ItemCustomDataPivotedOnComponentId.csv

- **Size:** 172 KB, 7,960 rows. **Route:** E, retire the command.
- **Used by:** Trade.Contenter, Fabrication Custom Data Updater V1 only. Versions V1 and V2 do much the same job ([KTR5-4750](https://linear.app/jhkelly-ktr/issue/KTR5-4750)).
- **What V1 adds:** it writes 1,558 values for 1,024 components. 104 of them are in fields V2 does not write: 104 (Stratus status), 107 (Stratus QR code), 109 (non-stock) and 111 (support size).

1. Ask the content team whether those 104 values are still needed. If so, put them into the ITM files or into V2.
2. Delete the V1 command, its push button, and `FabricationCustomDataLegacyWriter` and `ItemCustomDataTools` if nothing else uses them.
3. Update the ribbon, user guide, specification and testing checklist.
4. Do the closing steps. If this waits, reading the file on first use ([KD-83](https://linear.app/jhkelly-ktr/issue/KD-83)) takes it out of the startup.

## FabricationPartCustomData.csv

- **Size:** 11.2 MB, 166,058 rows. **Route:** E, retire the commands.
- **Used by:** Trade.Contenter only: Fabrication Custom Data Updater V2 and the Fabrication Custom Data Proposed Report.
- **What is lost:** the only tool in the add-in that writes custom data 100 to 103, 108, 110, 112 and 115 to 117 in bulk.

1. **Now:** read the file on first use ([KD-83](https://linear.app/jhkelly-ktr/issue/KD-83)). It removes 11.2 MB from every user's startup, without a decision.
2. Agree with the content team where the custom data is written instead. The aim is that the ITM file already holds it when a part is placed.
3. Use V2 and its report one last time to list the parts whose values differ from the file, and correct the ITM files.
4. Delete both commands, their push buttons, `CustomDataUpdateEvaluator`, `CustomDataUpdaterRecordMatcher` and `CustomDataUpdaterRecordReport`.
5. Update the ribbon, user guide, specification and testing checklist, then do the closing steps.

## Product.csv

- **Size:** 15.9 MB, 181,430 rows. **Route:** D, read the size from the part.
- **Used by:** the Size updater only, for the 186 components with connector grouping 8. All 186 are fabrication items, no families. They have 18,313 products, and only the product code and size are read.
- **Candidate replacement:** `FabricationPart.ProductSizeDescription`, the product list size held by the part. The property exists in the Revit API; whether the content fills it was not checked.

1. **Now:** export only the two columns `ProductDotProductCode` and `ProductDotSize`, and only for those components, in the Major Version 5 export. That cuts the file to 0.4 MB. Major Version 4 needs the whole file until 2027-01-15, so the two exports must differ until then.
2. Add a temporary developer report that lists the product code, `ProductSizeDescription` and the size in the file for placed parts with connector grouping 8.
3. Correct the ITM files where the two differ or the property is empty.
4. In `SizeElementDataModel`, write the part's own size. Write nothing when it is empty, so an existing JHK Size is not lost.
5. Delete `Product`, `ProductCache`, `ProductTools.GetSizeByProductCode` and the registration in `App.cs`, then do the closing steps. This also makes [KD-114](https://linear.app/jhkelly-ktr/issue/KD-114) unnecessary.

## ComponentAndLookupsView.csv

- **Size:** 3.8 MB, 10,282 components, 13 of 45 columns needed. **Route:** D, the hardest file. Do it last.
- **Used by:** the Material, Schedule Gauge and Size updaters, the Fabrication Custom Data Proposed Report and Updater V2.

| Value needed | Can the part supply it? |
|---|---|
| JHK material type | Yes, custom data 115, once stamped. In the export it equals the component's material type description in all 166,058 rows |
| JHK schedule or gauge | Yes, custom data 108, once stamped. V2 works it out the same way as the updater |
| JHK material description | No. It is built from type, code, specification and grade: 423 combinations |
| Connector mapping and grouping | No. They cannot be worked out from the fabrication pattern: a rule by pattern gives the wrong mapping for 2,016 components and the wrong grouping for 1,443 |
| Size symbol set | Only "sheet metal or not" matters, and the part's domain may tell |

**The exception is 675 components** with an `[AlternateLookup]` material, schedule or both. Their values depend on the placed part. They keep using the material and gauge tables in code, and the content must mark them as such.

1. **Now:** export only the 13 needed columns in the Major Version 5 export (3.8 MB to 0.6 MB). Settle [KTRL5-79](https://linear.app/jhkelly-ktr/issue/KTRL5-79) first, because writing JHK Long Description again would need more columns.
2. Add custom data fields to the fabrication configurations for the material description, the connector mapping id and the connector grouping id. The 102 components whose gauge can be looked up also need their gauge material type. Check that the numbers after 117 are free.
3. Fill the new fields, and 108 and 115, in every ITM file. 9,589 of the 10,282 components have custom data rows today. The 693 without are all Revit families.
4. Give those families the connector mapping, grouping and trade as parameters. Only the Size updater runs on families; the Material and Schedule Gauge updaters run on fabrication parts only.
5. Find out how parts already placed in projects get the new values: by reloading the content, or by one last run of a stamping tool.
6. Change the three data models to read the part. For one release, use the file when the part has no value and log each time it was needed. Remove the file when the log stays empty.
7. Write nothing when a value is missing, so existing parameter values stay.
8. Delete `Component`, `ComponentCache` and `DataFiles.FindComponent`, make `GaugeNameResolver` take the material type from the part, then do the closing steps. The slow lookups of [KD-162](https://linear.app/jhkelly-ktr/issue/KD-162) go with them.

# After the last file

When no file is left, remove what loads them:

1. **Kelly-Domain:** `DataStore`, `DataStoreRecords`, `DataFiles` and the caches.
2. **Kelly-Revit-Logic-v5:** `DataFileService`, `DataFileLoader` and the data folder path in `KellyDirectories`.
3. **Kelly-Revit-v5:** the `Caches` class and registrations in `App.cs`, the Reload Data command and button, and the `Kelly.Windows.Data.Csv` package.
4. **Installer:** `Staging/V5/Data`, `prepare-third-party-data.py`, the data checks in `check-installer.py`, and the Modify permission on `V5\Data`. An upgrade should delete the old folder.
5. **SQL Data Exporter:** the Major Version 5 choice; the whole tool if nothing else uses it.
6. **Documents:** section 1.3 Data of `docs/Specification.md`, the README, the Reload Data user guide and the testing checklist.

If any file stays, all of this stays too. That is the main argument for finishing the plan, or for stopping after the four large files.

# How this was checked

- Code was read on `develop` on 2026-12-27: Kelly-Domain 7edd528, Kelly-Revit-Logic-v5 25299c4, Kelly-Revit-UI a973702, Kelly-Revit-v5 84fae5d0. Nothing was run in Revit.
- Counts come from the installed Major Version 5 files, exported 2026-12-15.
- Starting points: `2026-11-11 KTR5 Data File Usage.md` and `2026-12-27 KTR Updater Data File Usage.md`, one folder up.
- **Correction to both:** they say that Kelly shared parameters bind to no category in Revit 2026 and 2027 because of `BuiltInCategoryBinding.csv`. Major Version 5 does not bind parameters from that file; what fails there is the check for missing shared parameters.
- **Not checked:** what the ITM files and families hold, how custom data gets into the ITM files, which custom data numbers are free, how often the tables change, and whether another program reads the CSV files.
