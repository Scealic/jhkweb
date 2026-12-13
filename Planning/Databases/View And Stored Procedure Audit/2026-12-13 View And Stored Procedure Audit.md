# View and stored procedure audit: VCS and VCS Content

2026-12-13. Every view and stored procedure defined in the two schema projects, `VCS-Database-General-Schema/project` (database VCS) and `VCS-Database-Content-Schema/Project` (database VCS Content), checked for a caller in code.

## Method

- **Objects:** every `CREATE VIEW` and `CREATE PROCEDURE` in the two schema projects: 76 objects (50 stored procedures, 26 views). The one function, `dbo.StripNonAlpha`, is out of scope.
- **Code searched:** every text file (`.cs`, `.sql`, `.json`, `.xaml`, `.config`, project files and more) in every repository under `C:\repo\jhkweb`, `C:\repo\jhkweb - non KTR` (Hill-Revit-Combined-Addins) and `C:\repo\chrishildebran`, skipping `bin`, `obj`, `.git` and `archives`. A match is the object's name as a whole word, case ignored.
- **What counts as a caller:** code that runs the object (`CommandType.StoredProcedure`, a `FROM` in SQL text, an `EXECUTE` in a trigger or another procedure or view). A mention in XML documentation, a Markdown document, a one-off script under `Scripts/`, the `.sqlproj` or a schema-compare report is not a caller.
- **Finding:** neither major version of the add-in reaches SQL Server; both read the CSV data files. The only application code that runs anything in these databases is SQL Data Exporter in Virtual-Construction-Data-Manager, through `src/VirtualConstructionDataManager.SqlDataExporter/Catalog/ExportCatalog.cs`. The Component Editor in Virtual-Construction-Data-Manager reads and writes tables directly and calls no view or procedure.
- **Not checked:** callers outside the source code: SQL Agent jobs, Excel workbooks, Power BI or other reports, people running queries in SQL Server Management Studio, and older add-in installs that still query SQL Server. The `vProd_*` and `vStats_*` views in particular look like views written for people to query by hand. Before anything is dropped, check the production execution history (`sys.dm_exec_procedure_stats`, Query Store) and ask the owners of the `JHKELLY\Detailing` connections.

## Summary

| | Stored procedures | Views | Total |
|---|---|---|---|
| Run by application code (SQL Data Exporter) | 9 | 1 | 10 |
| Run only from inside the database (trigger) | 3 | 0 | 3 |
| New write procedures, not yet called (planned for Virtual-Construction-Data-Manager) | 8 | 0 | 8 |
| **No caller in code** | **30** | **25** | **55** |
| Total | 50 | 26 | 76 |

Of the 30 stored procedures with no caller, 20 already carry the `Deprecated` extended property (drop on 2027-01-01); 10 do not. None of the 25 views carries it.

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

### Run from inside the database

| Database | Object | Caller |
|---|---|---|
| VCS Content | `dbo.VCS_Update_Component_SetFilePathAndName_v20261124` | Trigger `dbo.Trig_Component_SetDerivedFieldsOnInsertAndUpdate` on `dbo.Component` (also exercised by the Virtual-Construction-Data-Manager integration tests) |
| VCS Content | `dbo.VCS_Update_Component_SetLongDescription_v20261124` | Same trigger |
| VCS Content | `dbo.VCS_Update_Component_SetShortDescription_v20261124` | Same trigger |

### New write procedures, not yet called

Added 2026-12-13 for the Virtual Construction Data Manager write path (`Planning/Databases/Virtual Construction Data Manager Write Procedures`). No code calls them yet; that is expected until the Component Editor is moved onto them.

`dbo.USP_Component_Insert`, `dbo.USP_Component_UpdateWhereUnchanged`, `dbo.USP_Product_Insert`, `dbo.USP_Product_InsertWhereMissing`, `dbo.USP_Product_UpdateWhereUnchanged`, `dbo.USP_Product_UpdateSizeWhereUnchanged`, `dbo.USP_Product_DeleteWhereUnchanged`, `dbo.USP_Product_SelectIndexesWhereComponentIdEqualsParameter`.

## No caller in code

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
| `dbo.vStats_TransactionLog_Aggregates` | Usage report |
| `dbo.vw_DuplicateOperationNameCounts` | Data-quality check |

### Views: VCS Content

| Object | Note |
|---|---|
| `dbo.[vBusiness and Types]` | |
| `dbo.vCategoryTypeLinkedToCategory` | Named in Component Editor XML docs (`LookupKind`), which reads the tables instead |
| `dbo.vComponentAndLookups` | Superseded by `dbo.vProd_ComponentsAndLookups` |
| `dbo.vComponentsWithLinkedTables` | |
| `dbo.vDistinctCategoryTypeNameWithTradeId` | Named in Component Editor XML docs (`LookupKind`), which reads the tables instead |
| `dbo.vMainClassAndModifiers` | |
| `dbo.vMaterialAndLookups` | The exporter's `MaterialAndLookupsView` query reads the tables instead |
| `dbo.vProdCompanyCatalog` | |
| `dbo.vProductInformation_Core` | Used only by the three `vProductInformation_LookupData*` views below, which have no caller; tuned on 2026-12-11, so a person or report outside the code likely reads it |
| `dbo.vProductInformation_LookupData` | Reads `vProductInformation_Core` |
| `dbo.vProductInformation_LookupData_EST` | Reads `vProductInformation_Core` |
| `dbo.vProductInformation_LookupData_SheetMetal` | Reads `vProductInformation_Core` |
| `Estimating.[Labor Product List]` | The normalization plan notes "nothing reads the view" and plans to repoint it at `dbo.Product` |

## Suggested next steps

Stored procedures are not to be dropped while KWDSS-1 is on hold; these steps change nothing in a database.

1. Mark the 10 unmarked stored procedures with the `Deprecated` extended property, as the other 20 are, so the 2027-01-01 review sees them.
2. Check production execution history (read only) for all 55 objects before any decision: `sys.dm_exec_procedure_stats` for procedures, Query Store for views.
3. Ask the maintainer which of the 25 views are read by people, Excel workbooks or reports, and record the answer in each view's `MS_Description`.
4. Remove the stale procedure names from the XML documentation in Kelly-Domain, Kelly-Windows-Data-v2 and Kelly-Revit-v4, or keep them as the record of which lookup the CSV replaces.
