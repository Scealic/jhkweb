# Layer moves plan - 2026-12-11

Virtual-Construction-Data-Manager and the packages it pins (Kelly-Windows-Data-v3 and its five format libraries; Kelly-Windows-v3 and Kelly-Domain were checked against, not scanned). 289 of 292 files in six scopes were read by one finder each. 82 verdicts came from adversarial reviewers, and the one whole-file target that can be built alone (Kelly-Windows-Data-Excel) was compile-probed in Net100, Net80 and Net481. Nothing in the repositories has changed yet.

The run used the `data-manager` project context, updated today for the lean split (VCDM-86): Data-Manager-Common, four tool projects (ComponentEditor, ProductSizes, ItmProductImporter, SqlDataExporter) and the WPF app.

## Summary

| | Count |
|---|---|
| Files read | 289 of 292 in scope (the app finder counted 37 of 39 `.cs`/`.xaml` files) |
| Moves proposed | 80 |
| Rejected by review | 51 |
| Accepted (as proposed / modified) | 29 (17 / 12) |
| Whole-file moves that compiled in the probe | 2 of 2 probed (#1, #2, into Kelly-Windows-Data-Excel, all three configurations) |
| Whole-file moves between Data Manager projects (not probed; checked by hand) | 8 |
| Type and member extractions (not probed) | 19 |

| Target | From | Moves | Risk low/medium/high |
|---|---|---|---|
| Kelly-Windows-Data-Excel | Kelly-Windows, SQL Data Exporter | 4 | 2/1/1 |
| Kelly-Windows | Common, Component Editor, ITM Product Importer | 3 | 2/1/0 |
| Kelly-Domain | Component Editor, ITM Product Importer | 3 | 2/1/0 |
| Data-Manager-Common | SQL Data Exporter | 1 | 1/0/0 |
| Data Manager tool projects | Common, the app, Component Editor view model, SQL Data Exporter view model | 17 | 16/1/0 |
| Kelly-Windows (already there: source half only) | the app | 1 | 1/0/0 |

## Moves by target layer

### Kelly-Windows-Data-Excel (P1a-excel)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 1 | Kelly-Windows `src/Files/Xlsx/MinimalXlsxWriter.cs` | `MinimalXlsxWriter` | file | `src`, `Kelly.Windows.Data.Excel` | A second .xlsx writer beside the Excel library's; BCL only. **Breaking** in Kelly-Windows; Kelly-Revit-Logic-v5 `ScheduleExportService` must reference the Excel package, so the Revit chain is repacked. **Decision 1** | high | compiled |
| 2 | Kelly-Windows `src/Files/Xlsx/XlsxSheet.cs` | `XlsxSheet` | file | same | Travels with #1, kept as its own type (no merge into `ExcelSheetContent`) | medium | compiled |
| 3 | SQL Data Exporter `Exporters/ExcelDataExporter.cs` | `SheetNames`, `PartSheetName`, `Cut` | member | new `ExcelSheetNames` | Unique sheet names (31-character cut, `~n`, ` (n)`) are generic workbook rules; the reserved "Contents" name stays the tool's. Sheet names must not change | low | – |
| 4 | SQL Data Exporter `Exporters/ExcelDataExporter.cs` | `CellValue` | member | `ExcelFormat` | Cutting text to Excel's 32,767-character cell limit with the length marker; byte-identical output | low | – |

### Kelly-Windows (P2a-windows-text)

| # | From | Symbol | Granularity | To | Why | Risk |
|---|---|---|---|---|---|---|
| 5 | Common `Data/Development/DevelopmentResetPreparation.cs` | `Reason` | member | `src/Common`, `ExceptionExtensions` | Generic inner-exception chain text (`Type: message ← …`); output unchanged | low |
| 6 | Component Editor `Services/ProductCsv.cs` | `Cell` | member | `src/Text`, new CSV field type | Duplicate CSV field quoting (comma, quote, CR, LF) in two tools; tools may not reference the Csv library. **Decision 2** | medium |
| 7 | ITM Product Importer `Files/ItmProductImporterCsvExport.cs` | `Field` | member | same | The other copy; also quotes a leading or trailing space | low |

### Kelly-Domain (P3a-domain-products)

| # | From | Symbol | Granularity | To | Why | Risk |
|---|---|---|---|---|---|---|
| 8 | Component Editor `Data/ComponentWriterBase.cs` | free-index selection in `ParkMovedProductsAsync` | member | `ProductIndexRules` | Highest free product indexes; a pure product-index rule beside `IsValidIndex`. The SQL and the exception stay | low |
| 9 | ITM Product Importer `Filtering/ItmProductImporterRowOrder.cs` | `ProductCodeOrder`, `ComponentOf` | member | `src/Identifiers`, new type | A second, lenient Product Code parser (sort key). Not the same as `ProductCode.TryParse`, so it moves as a separate lenient sort key with exact behaviour. **Decision 3** | medium |
| 10 | ITM Product Importer `Planning/ItmProductImporterPlanner.cs`, `ItmProductImporterPlan.cs` | double-quote and length checks in `PlanCode`, `CanBeAdded` | member | `SizeSyntax.HasDoubleQuote`; existing `SizeSyntax.FitsColumn` | The size rules written out by hand twice | low |

Kelly-Domain and Kelly-Windows only gain members, so the Revit chain needs no repin for #5 to #10.

### Data-Manager-Common (P4a-common)

| # | From | Symbol | Granularity | To | Why | Risk |
|---|---|---|---|---|---|---|
| 11 | SQL Data Exporter `Choices/FileSqlDataExporterChoicesStore.cs` (and Common `WindowPlacementStore`) | `Load`, `Save` | member | `Services/Stores`, new `JsonFileStore<T>` | Same tolerant JSON file load and save in two stores; System.Text.Json and options kept so the files' bytes don't change | low |

### Data Manager tool projects (P4a-common, P4b-component-editor, P4c-products, P4d-exporter)

| # | From | Symbol | Granularity | To | Why | Risk |
|---|---|---|---|---|---|---|
| 12 | Common `Services/Stores/FileLastFileStore.cs` | `FileLastFileStore` | file | ITM Product Importer `Files` | Used only by ITM Product Importer | low |
| 13 | Common `Services/Stores/ILastFileStore.cs` | `ILastFileStore` | file | same | Used only by ITM Product Importer (Home goes through `ILastCsvTool`) | low |
| 14 | Common `Services/Stores/PreferredFolderStore.cs` | `PreferredFolderStore` | file | same | Built only by the ITM Product Importer factory | low |
| 15 | Common `Matching/OriginalItemFinder.cs` | `OriginalItemFinder` | file | Product Sizes `Comparison` | Used only by Product Sizes | low |
| 16 | Common `Matching/OriginalItemNote.cs` | `OriginalItemNote` | file | same | Travels with #15 | low |
| 17 | Common `Matching/OriginalItemNoteKind.cs` | `OriginalItemNoteKind` | file | same | Travels with #15 | low |
| 18 | Common `Matching/OriginalItems.cs` | `OriginalItems` | file | same | Travels with #15 | low |
| 19 | Common `Services/Dialogs/IFolderDialogService.cs` | `IFolderDialogService` | file | SQL Data Exporter root | Used only by SQL Data Exporter | low |
| 20 | `ComponentEditorViewModel` | `EditedProducts`, the save set in `SaveCurrentAsync`, the dirty condition | member | Component Editor `Services`, new type | Change detection is a rule, not presentation | medium |
| 21 | `ComponentEditorViewModel` | invalid-rows message in `SaveCurrentAsync` | member | same | Row validation text; title and early return stay | low |
| 22 | `ComponentEditorViewModel` | search text classification in `SearchAsync` | member | Component Editor `Models` | Id-or-filter parsing beside `ComponentFilter` | low |
| 23 | `ComponentEditorViewModel` | `SharingText`, `SharingTip` wording | member | Component Editor `Services`, new static type | Count and plural wording; bound labels stay | low |
| 24 | `LookupFieldViewModel` | typed-text matching in `AcceptMatch`, `OnSearchTextChanged` | member | `LookupCascade` | Matching rules beside `Filter` and `Sort` | low |
| 25 | `ComponentEditorView.xaml.cs` | row-deletion rule in `OnProductsGridPreviewKeyDown` | member | `ComponentEditorViewModel` | Logic in code-behind; the view keeps the key and selection | low |
| 26 | `ComponentEditorView.xaml.cs` | notice rule in `OnProductCellError` | member | `ComponentEditorViewModel` | View model state logic in code-behind | low |
| 27 | `SqlDataExporterViewModel` | partial-export count in `ExportAsync`, `InFolder` | member | SQL Data Exporter `Exporters`, new type | Business rule; the view model only asks and confirms | low |
| 28 | `SqlDataExporterViewModel` | `Matches` | member | `ExportDefinition.Matches` | Search rule over the catalog record | low |
| 29 | `ComponentEditorView.xaml.cs` | private `FindDescendant` | member | existing `Kelly.Windows.Wpf.VisualTreeExtensions.FindDescendant` | Duplicate; the pinned Kelly.Windows already has it, so only the copy is deleted | low |

Moves #12 to #19 change `ProjectBoundaryTests`' expected lists and move their tests to the tool's test folder.

## Decisions (2026-12-11)

- #1, #2: **deferred** to a KW3 Backlog issue; the Revit chain stays out of this run.
- #6, #7: **one Kelly-Windows member with an edge-space parameter**; neither export changes.
- #9: Chris: "Honestly, it should be using Kelly-Domain's ProductCode struct." Not a move: a FIX in ITM Product Importer (P4e-products-fix). The grid's sort reads codes with `ProductCode`: an empty code first, codes `ProductCode` rejects last.
- The rest: go ahead, with the Linear project.

## Decisions asked

1. **#1 and #2, the second .xlsx writer.** Moving `MinimalXlsxWriter` and `XlsxSheet` out of Kelly-Windows is a breaking change there. It also adds the Excel package to Kelly-Revit-Logic-v5 and repacks Logic, UI and the add-in, with schedule export to check in Revit. Recommendation: defer it to its own issue (KW3, Backlog) and leave the Revit chain out of this run.
2. **#6 and #7, CSV field quoting.** The two copies differ: ITM Product Importer quotes a value with a space at either end, the Component Editor does not. Recommendation: one member with a parameter for the edge-space rule, so neither export changes; note the Component Editor difference as a possible bug, not fixed.
3. **#9, the lenient Product Code sort key in Kelly-Domain.** PSU-111 allows only `ProductCode` to read codes. This lenient key sorts codes `ProductCode` rejects (component 0, text). Recommendation: move it to `Kelly.Domain.Identifiers` as a separately named sort key with exact behaviour, so Kelly-Domain owns every reading of a Product Code.
4. **Whole plan.** Confirming also creates the Linear project "Layer Moves 2026-12-11", with work package issues: KWDE 1, KW3 1, KD 1, VCDM 2, IPI 1, SDE 1. With decision 1 deferred, add 1 more KW3 issue (Backlog).

## Rejected (and why)

- **Exporter record types (23 files).** They duplicate Kelly-Domain records, but hard rule 4 and `RecordTypesTests` keep them as the exporter's own, as the 2026-12-03 plan decided.
- **Production safety (rule 3).** `AppSettings.IsDevelopmentDatabase`, `AppSettings.ConnectionString` (PoolBlockingPeriod is the application's decision) and `DatabaseConnectionCheck` with its interface.
- **Undoing earlier decisions.** `RecordIndex` and `SqlMatch` (moved into the core on 2026-11-04).
- **Not duplicates once read.** `SizeDifference` (ignores less than `SizeSyntax.AreEquivalent`), the `Replace` methods of `SqliteDatabaseFileWriter` and `DataFolderWriter` (Net481 atomicity differs), `ExportCatalog.SchemaOf` (not the inverse of `SqlServerText.Identifier`), `PartSheetName` against `WorksheetNameTools`.
- **Target can't satisfy it.** `WindowPlacement` and `WindowPlacementStore` (System.Text.Json and Net481), the chunked transaction loop of `SqlProductAdder` (Net481 has no async transactions), `SqlColumnType` and `SqlTableDefinitions.Select` (the exporter's policy).
- **Provisional or tool-specific rules.** `SizeCheck.ForSize` and `SizeFindings` (the content team's rules, still changing), `ItmProductImporterRowFilter.IsComponentId` (typing behaviour of one search box).
- **Churn or presentation.** `ProductListParser.Columns`, `ComponentWriterBase.SaveAsync`, `SqlComponentRepository.FileNameMatches`, `ShowAsync` navigation, `UpdateStepTime.DurationText`, `ItmProductImporterRowOrder.Sort` reflection, `SqlTableCatalog.CountQuery` and `ColumnsQuery`, the progress reader in `ExcelDataExporter.DefinitionSheets`, `CsvDataFileReader.Read`'s one guard.

## Kept on purpose

- The core's JSON pieces (`StrictJsonReader`, `DataFileSerializerSettings`, `BoolJsonConverter`). The core's manifest and Kelly-Domain's record attributes need them.
- `RuntimeRecordType`, `ProgressReportingDataReader`: generic and used only by the exporter, but the exporter may hold only its own code.
- `JsonSettingsFile` (Newtonsoft) is not the same as the Data Manager's System.Text.Json stores, so #11 stays in Common.
- The app's WPF helpers (`AppTheme`, `TextScale`, `WindowPlacementBehavior`) have no Kelly-Windows copy.
- `CsvProductListReader` (KWDC-5 exception).

## Rules baseline

`check-rules.pl` with the data-manager `project.json`: section 2 has 1 hit, which is a false positive. `Kelly-Windows-Data-Json/src/JsonDataDirectory.cs` names `Kelly.Windows.Data.Csv` in an exception message. Sections 1, 3 and 4 have none; ProgressView is the known exception. Every package builds in Net481, Net80 and Net100 with 0 errors, and the Data Manager builds in Debug with 0 errors.

The Data Manager's pins are older than the newest local packages for Kelly.Windows (3.26.1203.1028, newest 3.26.1210.1434), Kelly.Domain (1.26.1203.1033, newest 1.26.1210.1434), Csv and Json. This run repins them.

## Implementation order

1. **P1a-excel** (KWDE): #3, #4 (and #1, #2 unless deferred). Pack.
2. **P2a-windows-text** (KW3): #5, #6/#7. Pack. (With #1 and #2: the source half deletes the writer, breaking; Kelly-Revit-Logic-v5, Kelly-Revit-UI and Kelly-Revit-v5 are repinned and repacked, and schedule export is compiled, not run, in Revit.)
3. **P3a-domain-products** (KD): repin on the new Kelly-Windows; #8, #9, #10. Pack.
4. **Virtual-Construction-Data-Manager** (not a package; Debug, Release and Installer builds and all tests):
   - **P4a-common** (VCDM): repin every package; #11, and #12 to #19 (Common to the tools); source half of #5.
   - **P4b-component-editor** (VCDM): #20 to #26, #29; source halves of #6 and #8.
   - **P4c-products** (IPI): source halves of #7, #9, #10.
   - **P4d-exporter** (SDE): #27, #28; source halves of #3, #4 and #11.
