# View and stored procedure audit: VCS and VCS Content

2026-12-13. Every view and stored procedure defined in the two schema projects, `VCS-Database-General-Schema/project` (database VCS) and `VCS-Database-Content-Schema/Project` (database VCS Content), checked for a caller in code.

## Method

- **Objects:** every `CREATE VIEW` and `CREATE PROCEDURE` in the two schema projects: 76 objects (50 stored procedures, 26 views). The one function, `dbo.StripNonAlpha`, is out of scope.
- **Code searched:** every text file (`.cs`, `.sql`, `.json`, `.xaml`, `.config`, project files and more) in every repository under `C:\repo\jhkweb`, `C:\repo\jhkweb - non KTR` (Hill-Revit-Combined-Addins) and `C:\repo\chrishildebran`, skipping `bin`, `obj`, `.git` and `archives`. A match is the object's name as a whole word, case ignored.
- **Access front ends:** the 14 Microsoft Access files in the Access-Front-Ends repository (`C:\repo\jhkweb\Access-Front-Ends`: Component Data Editor, Connector Editor, Definitions, External Definitions, Gauge Editor, Project Editor, Project Tracking, Role Editor, Specification Editor, Trade Settings, and the `Released` copies) hold no exported text, so their bytes were searched for each name in both encodings Access stores text in (single-byte compressed and UTF-16). The search sees every linked table and view in each file (`dbo.Component`, `Fabrication.SpecificationGroup`, `revit.RibbonPanel` and the rest), so a linked object or a pass-through query naming an object would show. The copies published to the `M:` drive (README "Publish Location") were not searched; they may differ from the repository.
- **What counts as a caller:** code that runs the object (`CommandType.StoredProcedure`, a `FROM` in SQL text, an `EXECUTE` in a trigger or another procedure or view). A mention in XML documentation, a Markdown document, a one-off script under `Scripts/`, the `.sqlproj` or a schema-compare report is not a caller.
- **Finding:** neither major version of the add-in reaches SQL Server; both read the CSV data files. The only application code that runs anything in these databases is SQL Data Exporter in Virtual-Construction-Data-Manager, through `src/VirtualConstructionDataManager.SqlDataExporter/Catalog/ExportCatalog.cs`. The Component Editor in Virtual-Construction-Data-Manager reads and writes tables directly and calls no view or procedure. The Access front ends link tables and views over ODBC (data sources "VCS Revit", "VCS Content" and "VCS Content Connection"); none of them runs a stored procedure (no `EXEC` and no procedure name in any file), and seven views are linked.
- **Not checked:** callers outside the source code: SQL Agent jobs, Excel workbooks, Power BI or other reports, people running queries in SQL Server Management Studio, and older add-in installs that still query SQL Server. The `vProd_*` and `vStats_*` views in particular look like views written for people to query by hand. Before anything is dropped, check the production execution history (`sys.dm_exec_procedure_stats`, Query Store) and ask the owners of the `JHKELLY\Detailing` connections.

## Summary

| | Stored procedures | Views | Total |
|---|---|---|---|
| Run by application code (SQL Data Exporter) | 9 | 1 | 10 |
| Linked by an Access front end (or read by a view that is) | 0 | 7 | 7 |
| Run only from inside the database (trigger) | 3 | 0 | 3 |
| New write procedures, not yet called (planned for Virtual-Construction-Data-Manager) | 8 | 0 | 8 |
| **No caller in code or in the Access front ends** | **30** | **18** | **48** |
| Total | 50 | 26 | 76 |

Of the 30 stored procedures with no caller, 20 already carry the `Deprecated` extended property (drop on 2027-01-01); 10 do not. None of the 18 views carries it.

## Referenced

### Run by SQL Data Exporter (`ExportCatalog.cs`)

| Database | Object | Kind |
|---|---|---|
| VCS | `core.USP_System_SelectAll_v20241010` | Stored procedure |
| VCS | `dbo.USP_ExternalParameterDefinition_SelectAll_v20261117` | Stored procedure |
| VCS | `dbo.USP_ServiceData_SelectAll_v20241010` | Stored procedure |
| VCS | `dbo.USP_Table_ProductRange_ReadAll` | Stored procedure |
| VCS | `dbo.USP_Terminology_SelectAll` | Stored procedure |
| VCS Content | `dbo.USP_Table_Product_ReadAll` | Stored procedure |
| VCS Content | `dbo.USP_CustomDataUpdater_SelectAll_v20260811` | Stored procedure |
| VCS Content | `dbo.USP_FabricationPartCustomData_SelectAll` | Stored procedure |
| VCS Content | `Fabrication.USP_ItemCustomDataPivotedOnComponentIdView_SelectAll_v20260112` | Stored procedure |
| VCS Content | `dbo.vProd_ComponentsAndLookups` | View (the `ComponentAndLookupsView` query) |

### Linked by an Access front end

All in VCS Content, all from Component Data Editor. "Current" is `Component Data Editor/Component Data Editor.accdb`; "Released 2023" is `Component Data Editor/Released/Component Data Editor_v20230411.accdb`. Which of the two is the copy published to `M:\Content\Content Data Editor` was not checked, so both count as callers.

| Object | Current | Released 2023 |
|---|---|---|
| `dbo.vCategoryTypeLinkedToCategory` | Yes | Yes |
| `dbo.vComponentsWithLinkedTables` | Yes | Yes |
| `dbo.vDistinctCategoryTypeNameWithTradeId` | Yes | Yes |
| `dbo.vProductInformation_LookupData` | Yes | Yes |
| `dbo.vProductInformation_Core` | Through `vProductInformation_LookupData` | Yes, linked directly |
| `dbo.[vBusiness and Types]` | – | Yes |
| `dbo.vMainClassAndModifiers` | – | Yes |

The Access front ends also link views that are not in either schema project, so are either gone from the databases (a broken link in the front end) or schema drift: in VCS Content `dbo.vDuplicateButtonCodes`, `dbo.vDuplicateFileNames`, `dbo.vDuplicateFilePaths`, `dbo.vDuplicateFullPaths`, `dbo.vDuplicateLongDescriptions`, `dbo.vNameSchemaButtonCode`, `dbo.vPartitionTest`, `dbo.vPasteComponentDataRemote`, `dbo.vSupplierInformation` (all Released 2023 Component Data Editor); in VCS `dbo.vDev_ExternalParameterDefinitions_CategoryBindings` (External Definitions).

Component Data Editor, Gauge Editor, Specification Editor, Connector Editor and Trade Settings link VCS Content tables directly (`dbo.Component`, `dbo.Product`, `dbo.Gauge`, `Fabrication.Specification` and others) and, being editors, most likely write them (not checked in their forms), which matters to the Virtual Construction Data Manager write procedures plan's list of other writers.

### Run from inside the database

| Database | Object | Caller |
|---|---|---|
| VCS Content | `dbo.VCS_Update_Component_SetFilePathAndName_v20261124` | Trigger `dbo.Trig_Component_SetDerivedFieldsOnInsertAndUpdate` on `dbo.Component` (also exercised by the Virtual-Construction-Data-Manager integration tests) |
| VCS Content | `dbo.VCS_Update_Component_SetLongDescription_v20261124` | Same trigger |
| VCS Content | `dbo.VCS_Update_Component_SetShortDescription_v20261124` | Same trigger |

### New write procedures, not yet called

Added 2026-12-13 for the Virtual Construction Data Manager write path (`Planning/Databases/Virtual Construction Data Manager Write Procedures`). No code calls them yet; that is expected until the Component Editor is moved onto them.

`dbo.USP_Component_Insert`, `dbo.USP_Component_UpdateWhereUnchanged`, `dbo.USP_Product_Insert`, `dbo.USP_Product_InsertWhereMissing`, `dbo.USP_Product_UpdateWhereUnchanged`, `dbo.USP_Product_UpdateSizeWhereUnchanged`, `dbo.USP_Product_DeleteWhereUnchanged`, `dbo.USP_Product_SelectIndexesWhereComponentIdEqualsParameter`.

## No caller in code or in the Access front ends

"Mentioned in" lists where the name still appears without being run: XML documentation that says which procedure the CSV lookup replaces, test cases asserting the exporter no longer uses it, or a copy of its source.

### Stored procedures: VCS

| Object | Deprecated property | Mentioned in |
|---|---|---|
| `core.USP_ProjectToSystem_SelectWhereNumberAndConfigurationEquals` | Yes | Kelly-Domain XML docs (`DataStore`, `ProjectSystemQueries`) |
| `core.USP_System_SelectWhereIdEquals` | Yes | – |
| `core.USP_System_SelectWhereNameAndAbbreviationEquals` | Yes | – |
| `core.USP_System_SelectWhereSignatureEquals` | **No** | Kelly-Domain and Kelly-Revit-v4 XML docs (`DataStore`) |
| `dbo.USP_BuiltInCategory_SelectWhereDefinitionIdAndRevitVersionEquals` | Yes | Kelly-Domain, Kelly-Windows-Data-v2 and SQL Data Exporter XML docs (`BuiltInCategoryBindingRecord`) |
| `dbo.USP_ConnectorPreparation_Select` | Yes | Kelly-Domain and Kelly-Revit-v4 XML docs |
| `dbo.USP_EndPreparationsWelded_Select` | Yes | Kelly-Windows-Data-v2 XML docs; the exporter now selects from `dbo.Linker_WeldLocationToEndPreparationWelded` |
| `dbo.usp_ExportTablesToJson` | **No** | A copy of its source, `Kelly-Windows-v2/SqlQuery_1.sql` |
| `dbo.USP_ExternalParameterDefinition_SelectAll_v20240113` | **No** | – (replaced by `_v20261117`) |
| `dbo.USP_ProjectSession_Insert` | Yes | – |
| `dbo.USP_ProjectSession_Update` | Yes | – |
| `dbo.USP_Project_Insert_v20241205` | **No** | – |
| `dbo.USP_Project_SelectWhereFilePathAndFileStoreEquals` | **No** | – |
| `dbo.USP_Project_UpdateWhereIdEquals` | **No** | – |
| `dbo.USP_Table_ApplicationSession_CreateOne` | Yes | – |
| `dbo.USP_Table_ApplicationSession_CreateOne_20261014` | **No** | – |
| `dbo.USP_Table_ApplicationSession_UpdateWhereIdEqualsParameter` | Yes | – |
| `dbo.USP_Table_ApplicationSession_UpdateWhereIdEqualsParameter_20261014` | **No** | – |
| `dbo.USP_Table_ProductRangeParameterDefaults_ReadWhereProductRangeIdEqualsId` | Yes | – |
| `dbo.USP_Table_ProjectMetricsLog_Insert` | Yes | – |
| `Development.USP_CodeTimer_Insert_v20241112` | Yes | – |
| `revit.USP_GroupTypeId_SelectWhere_v20250110` | Yes | Kelly-Domain XML docs (`DataStore`) |

### Stored procedures: VCS Content

| Object | Deprecated property | Mentioned in |
|---|---|---|
| `dbo.USP_CategoryType_SelectAll_v20250221` | **No** | SQL Data Exporter tests; the exporter now selects from `dbo.CategoryType` |
| `dbo.USP_ConnectorMapping_SelectWhereIdEqualsParameter_v20240716` | Yes | – |
| `dbo.USP_SizeSymbol_SelectWhereTradeIdEqualsParameter_v20240716` | Yes | – |
| `dbo.USP_Table_ConnectorGrouping_ReadWhereIdEqualsParameter` | Yes | – |
| `dbo.USP_Table_Gauge_ReadWhereEquals` | **No** | Kelly-Domain and Kelly-Revit-v4 XML docs |
| `dbo.USP_View_ComponentAndLookups_ReadAll` | Yes | SQL Data Exporter tests; the exporter selects from `dbo.vProd_ComponentsAndLookups` directly |
| `dbo.USP_View_MaterialAndLookups_ReadWhereEquals` | Yes | Kelly-Domain and Kelly-Revit-v4 XML docs |
| `Fabrication.USP_Configuration_SelectWhereGuidEquals` | Yes | Kelly-Domain XML docs |

### Views: VCS

None of the twelve views is mentioned anywhere outside its own file and the `.sqlproj`, except where noted.

| Object | Note |
|---|---|
| `core.vProd_System_Duplicates` | Data-quality check |
| `dbo.vExternalParameterDefinition_CountOfBindings` | |
| `dbo.vProd_Connectors_Duplicates` | Data-quality check |
| `dbo.vProd_OperationsByName` | Usage report over operations |
| `dbo.vProd_OperationsByNameAndDetailerSince20250101` | Usage report, fixed start date |
| `dbo.vProd_OperationsByNameSince20250101` | Usage report, fixed start date |
| `dbo.vProd_ServiceData_Duplicates` | Data-quality check |
| `dbo.vProd_SharedParameterFileOutput` | Shared parameter file output |
| `dbo.vProd_SharedParameterFileOutput_FamilyOnly` | Shared parameter file output |
| `dbo.vStatistics_UpdaterUseage` | Usage report |
| `dbo.vStats_TransactionLog_Aggregates` | Usage report over the missing `dbo.RevitTransactionsLog`; deleted from the project on 2026-12-13 (KWDSS-52, commit ebdd5eb), not yet dropped from any database |
| `dbo.vw_DuplicateOperationNameCounts` | Data-quality check |

### Views: VCS Content

| Object | Note |
|---|---|
| `dbo.vComponentAndLookups` | Superseded by `dbo.vProd_ComponentsAndLookups` |
| `dbo.vMaterialAndLookups` | The exporter's `MaterialAndLookupsView` query reads the tables instead |
| `dbo.vProdCompanyCatalog` | |
| `dbo.vProductInformation_LookupData_EST` | Reads `vProductInformation_Core` |
| `dbo.vProductInformation_LookupData_SheetMetal` | Reads `vProductInformation_Core` |
| `Estimating.[Labor Product List]` | The normalization plan notes "nothing reads the view" and plans to repoint it at `dbo.Product` |

## Suggested next steps

Stored procedures are not to be dropped while KWDSS-1 is on hold; these steps change nothing in a database.

1. Done 2026-12-13 (KWDSS-26): the 10 unmarked stored procedures carry the `Deprecated` extended property in the schema projects (General commit ef629b8, Content commit 279a168); not yet published to any database.
2. Have a database administrator check production execution history for all 48 objects before any decision. The maintainer's login may not read it: `sys.dm_exec_procedure_stats` needs `VIEW SERVER STATE`, and Query Store needs `VIEW DATABASE STATE`. Both are read only. The procedure statistics cover only plans still in the cache since the last restart, so a procedure missing from them is not proof it is never run. The query below, run in each database, lists every procedure with its last run, or none:

   ```sql
   SELECT SCHEMA_NAME(p.schema_id) AS SchemaName, p.name AS ProcedureName,
          s.execution_count AS ExecutionCount, s.last_execution_time AS LastExecutionTime,
          (SELECT sqlserver_start_time FROM sys.dm_os_sys_info) AS CachedSince
   FROM sys.procedures AS p
   LEFT JOIN sys.dm_exec_procedure_stats AS s ON s.object_id = p.object_id AND s.database_id = DB_ID()
   ORDER BY s.last_execution_time;
   ```

   For views, and for a record that survives a restart, the administrator can instead run an Extended Events session on `sql_batch_completed` and `rpc_completed`, filtered to the object names, for a few weeks.
3. Ask the maintainer which of the 18 views are read by people, Excel workbooks or reports, and record the answer in each view's `MS_Description`.
4. Check which copy of each Access front end is published on the `M:` drive, and whether the ten views it links that no schema project holds still exist.
5. Remove the stale procedure names from the XML documentation in Kelly-Domain, Kelly-Windows-Data-v2 and Kelly-Revit-v4, or keep them as the record of which lookup the CSV replaces.
