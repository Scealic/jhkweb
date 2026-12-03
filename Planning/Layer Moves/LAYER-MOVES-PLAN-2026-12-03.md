# Layer moves plan - 2026-12-03 (Virtual Construction Data Manager and its packages)

The first layer analysis of Virtual-Construction-Data-Manager and the Kelly packages it pins: Kelly-Windows-Data (v3) and its five format libraries (Csv, Json, SqlServer, Sqlite, Excel), with Kelly-Windows and Kelly-Domain as move targets and checked for code the Data Manager duplicates (their own placement was analysed in five earlier runs, the last on 2026-11-25). Six finders read all 290 source files in six scopes; 14 adversarial reviewers attacked every proposed move; four compile probes built the whole-file moves in scratch copies of their target layers. Nothing has changed in any repository.

The run's project context is new: `.claude/skill-context/dotnet-architecture-analysis/data-manager/` (`project.json`, `scopes.json`, `placement-rules.md`).

## Summary

| | Count |
|---|---|
| Files read | 290 of 290 in scope |
| Moves proposed | 82 |
| Rejected by review | 32 |
| Accepted (as proposed / modified) | 50 (24 / 26), merged here into 38 moves (overlapping proposals of the same code joined; 3 dropped, below) |
| Whole-file moves that compiled in the probe | 4 of 8 in all three configurations; the other 4 compile on Net100 and Net80 and fail on Net481 only (`ArgumentNullException.ThrowIfNull`, `[GeneratedRegex]`, newer `string` overloads): each needs a mechanical Net481 rewrite while moving |
| Type and member extractions (not probed) | 30 |

| Target | From | Moves | Risk low / medium / high |
|---|---|---|---|
| Kelly-Windows-Data | Data-Manager-Core, Kelly-Windows-Data-Json | 8 (#1–#8) | 4 / 4 / 0 |
| Kelly-Windows-Data-SqlServer | Data-Manager-Core | 4 (#9–#12) | 3 / 1 / 0 |
| Kelly-Windows-Data-Sqlite | Data-Manager-Core | 2 (#13–#14) | 1 / 1 / 0 |
| Kelly-Windows-Data-Excel | Data-Manager-Core | 1 (#15) | 1 / 0 / 0 |
| Kelly-Windows-Data-Json, -Csv (existing members) | Data-Manager-Core | 1 (#16) | 1 / 0 / 0 |
| Kelly-Windows | Data-Manager-Core, Data-Manager | 9 (#17–#25) | 9 / 0 / 0 |
| Kelly-Domain | Data-Manager-Core | 6 (#26–#31) | 5 / 1 / 0 |
| Data-Manager-Core (out of view models) | Data-Manager-Core | 7 (#32–#38) | 7 / 0 / 0 |

## Moves by target layer

Every move preserves behaviour exactly. Every move out of the Data Manager has a source half in the Data Manager step: switch to the new member, delete the copy, guard test. Package XML docs name no application; provenance goes in the Changelog.

### Kelly-Windows-Data (P1a-data)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 1 | Kelly-Windows-Data-Json `src/StrictJsonReader.cs` | `StrictJsonReader` | file (delete the copy) | core `src/Services`, made public | Line-for-line copy of the core's internal `StrictJsonReader`; Json uses the core one | low | compiled |
| 2 | Kelly-Windows-Data-Json `src/DataFileSerializerSettings.cs` (+ `DataManifest.SerializerSettings`, `JsonLinesFileWriter`'s inline settings) | `DataFileSerializerSettings` | file | core `src/Services` | The same four Newtonsoft settings written three times; the core owns `DataFileFormat.DateFormat` and Newtonsoft already. `JsonLinesFileWriter` keeps `Formatting.None` (a parameter). Breaking in Json (type leaves it) | medium | compiled |
| 3 | Data-Manager-Core `SqlDataExporter/Exporters/ProgressReportingDataReader.cs` | `ProgressReportingDataReader` | file | core `src/Services` | Generic `DbDataReader` decorator (cancel and count per `Read`); companion of `RecordMapper` | medium | Net481 rewrite of guard calls |
| 4 | Data-Manager-Core `SqlDataExporter/Catalog/RuntimeRecordType.cs` | `RuntimeRecordType` | file | core `src/Services` | Builds record types at run time for `RecordMapper`; knows no table. The emitted type name is never exported | medium | Net481 rewrite of guard calls |
| 5 | Data-Manager-Core `SqlDataExporter/ExportedFolderReader.cs`, `Exporters/DataExporter.cs` | `ReadManifest` / `KeptFiles` pair | member | `DataDirectory.ReadManifestIfPresent` | Two copies of "manifest.json exists, then read it" | low | – |
| 6 | Data-Manager-Core `Exporters/DataExporter.cs` | `KeptFiles` selection, `CopyFile` staging | member | `DataManifest` / `DataFolderWriter` | Keeping an earlier export's files in a partial export is data-folder logic; the manifest entry must stay byte-identical | medium | – |
| 7 | Data-Manager-Core `SqlDataExporter/SqlDataExporterViewModel.cs` | `InFolder` predicate | member | `DataManifest` | "Listed (ignoring case) and present" re-implements #6's predicate inside a view model | low | – |
| 8 | Data-Manager-Core `SqlDataExporterViewModel.RefreshFolderData` | rows per export name | member | `DataManifest.RowCountsByName` | A query on the manifest inside a view model | low | – |

### Kelly-Windows-Data-SqlServer (P1b-sqlserver)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 9 | Data-Manager-Core `Data/SqlServerSnapshotReset.cs`, `SqlDataExporter/Catalog/SqlColumnType.cs`, `SqlTableCatalog.cs` | `Bracket`, `SqlColumnType.Quote`, `Text`, the inline `N'…'` in `CountQuery` | member | new `SqlServerText` (`Identifier`, `UnicodeLiteral`) | T-SQL identifier and literal quoting written twice each, identically; no VCS meaning. `SqlColumnType`'s type policy (SDE-18) stays | low | Net481 rewrite |
| 10 | Data-Manager-Core `ComponentEditor/Data/SqlLike.cs` | `SqlLike` | file | `src` | T-SQL LIKE escaping; generic | low | Net481 rewrite |
| 11 | Data-Manager-Core `Data/SqlServerSnapshotReset.cs` | `CreateSnapshotSql`, `RestoreSql`, `EnsureBaselineAsync`, `ResetAsync`, `SnapshotExistsAsync` | member | new `SqlServerSnapshot` | Snapshot create and restore is generic SQL Server plumbing. **Stays in the app:** `For(AppSettings)` (only a Development LocalDB with `ResetOnClose`), the name `Baseline`, `IDevelopmentDatabaseReset` | medium | Net481 rewrite |
| 12 | Data-Manager-Core `Data/AppSettings.cs` | `ServerHostName` parsing | member | new `SqlServerAddress.HostName` | Strip `tcp:`, cut at `\` or `,`; generic. The property and the VPN check stay | low | – |

### Kelly-Windows-Data-Sqlite (P1c-sqlite)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 13 | Data-Manager-Core `SqlDataExporter/Exporters/SqliteDataExporter.cs` | `WriteManifest` | member | new `SqliteManifestWriter` | Writes the core manifest as `_Manifest` and `_ManifestTable`; no catalog meaning. `Execute` stays (the exporter also uses it) | low | – |
| 14 | same | temporary-file build of the database file | member | new all-or-nothing writer beside `SqliteRecordWriter` | SQLite counterpart of `DataFolderWriter`. `File.Move(…, overwrite)` is missing on Net481: the Net481 branch must keep the same replace semantics | medium | – |

### Kelly-Windows-Data-Excel (P1d-excel)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 15 | Data-Manager-Core `SqlDataExporter/Exporters/ExcelDataExporter.cs` | `MaxCellLength` (32,767), `MaxRowsPerSheet` (1,048,575) | member | public `ExcelFormat.MaxCellLength`, `ExcelFormat.MaxRows` | The library holds both limits as internal constants of `WorksheetPart`; the exporter repeats them. The exporter keeps its header row (`MaxRows - 1`) and its `[cut: …]` marker text | low | – |

### Existing format library members (no package change)

| # | From | Symbol | To | Why | Risk |
|---|---|---|---|---|---|
| 16 | Data-Manager-Core `Exporters/DataExporter.cs`, `SqlDataExporterViewModel.InFolder` | `JsonFileExtension`, `".csv"`/`".json"` literals | `JsonDataFormat.FileExtension`, `CsvDataFormat.FileExtension` | Public constants exist; the app re-declares them | low |

### Kelly-Windows (P2a-windows)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 17 | Data-Manager-Core `Services/ActionProgress.cs` | `ActionProgress<T>` | file | `src/Common` | Synchronous `IProgress<T>`; generic | low | compiled |
| 18 | Data-Manager-Core `Documentation/XmlDocumentation.cs` | `XmlDocumentation` | file | `src/Reflection` | Reads a member's XML summary at run time; BCL only; no equivalent in Kelly-Windows | low | Net481 rewrite (`[GeneratedRegex]` → static `Regex`) |
| 19 | Data-Manager-Core `ViewModels/CountText.cs` | `CountText` | file | `src/Text` | `N0` number and count-plus-noun text; not an MVVM type despite its folder. Differs from `PluralizedCount` (thousands separators) | low | Net481 rewrite |
| 20 | Data-Manager-Core `Services/RememberedTextFile.cs` | `RememberedTextFile` | file | `src/Files` | Read trimmed text or empty; write creating the folder; generic | low | compiled |
| 21 | Data-Manager-Core `ComponentEditor/Services/ProductCsv.cs` | invalid file name characters → `_` in `FileNameFor` | member | `PathTools` | Generic; `TextFileWriter.CleanFileName` behaves differently, so it is not reused | low | – |
| 22 | Data-Manager-Core `ProductList/ProductListParser.cs` | `WholeNumber` | member | `InvariantNumberText` | Invariant whole-number reader (`3` and `3.0`) | low | – |
| 23 | Data-Manager-Core `Data/DnsNetworkHostCheck.cs` | `CanFindAsync` body | member | `src/Workstation` | DNS lookup, false on `SocketException`; the VPN meaning stays | low | – |
| 24 | Data-Manager `Services/ShowInFolderCommand.cs` | `explorer.exe /select` start | member | `ShellTools` | Sibling of `ShellTools.OpenInExplorer`; the command stays | low | – |
| 25 | Data-Manager `Views/ComponentEditor/NumberValidationRule.cs` | parse and range check, message | member | `src/Text` | Non-presentation body of a WPF `ValidationRule`; the rule type stays | low | – |

Kelly-Windows reaches the Data Manager only through Kelly-Domain (Core has no direct Kelly.Windows reference): see decision 3.

### Kelly-Domain (P3a-domain)

| # | From | Symbol | Granularity | To | Why | Risk | Probe |
|---|---|---|---|---|---|---|---|
| 26 | Data-Manager-Core `Sizes/SizeSyntax.cs` | `SizeSyntax` | file | `src/Products` | The `dbo.Product.Size` syntax (inch marks, olets "on", equivalence, olet from ITM file name, 40-character limit): a Kelly product-size rule, BCL only | medium | Net481 rewrite (`[GeneratedRegex]`) |
| 27 | Data-Manager-Core `ProductSizeUpdater/ProductSizeUpdaterPlanner.cs`, `SqlProductSizeWriter`, `SqlProductAdder` | `MaximumSizeLength`, `DoubleQuotes`, both `SizeLength` | member | `SizeSyntax` (after #26) | 40 is defined four times, the quote set twice | low | – |
| 28 | Data-Manager-Core `ProductList/ProductListParser.cs` | `IsDatabaseForm`, `ShortIndex` | member | `ProductCode` (additive) | A second product code parser, which PSU-111 forbids | low | – |
| 29 | Data-Manager-Core `ComponentEditor/Models/Product.cs` (+ `ProductSizeUpdaterPlan.MaximumProductIndex`) | `MaxProductIndex` (9999) | member | `src/Products` | Product index range; defined twice. The model stays | low | – |
| 30 | Data-Manager-Core `ComponentEditor/ViewModels/ComponentEditorViewModel.cs` | duplicate index rule in `MarkDuplicateIndexes` | member | `src/Products` | "An index is used once per component"; the view model keeps the loop | low | – |
| 31 | Data-Manager-Core `Matching/ItemPathKey.cs` | `ItemPathKey` | file | `src/Fabrication` | ITM path key after `items`, the Projects, Generic and Deprecated copy folders; BCL only | low | Net481 rewrite |

Use `Kelly.Domain.Products` by alias in the Data Manager: the Core's `Product` and `Component` models clash with Kelly-Domain's.

### Data-Manager-Core: code out of view models (P4a-datamanager)

| # | From | Symbol | To | Why | Risk |
|---|---|---|---|---|---|
| 32 | `Shell/HomeViewModel.cs` | `DatabaseText` | `Data` | Picks one of three sentences from the settings; a rule | low |
| 33 | `ComponentEditor/ViewModels/ComponentEditorViewModel.cs` | default `WriteExport` | `ITextFileWriter` | Same UTF-8-with-BOM write as `TextFileWriter.WriteAsync` | low |
| 34 | `ProductSizeUpdater/ProductSizeUpdaterViewModel.cs` | products with written sizes in `RefreshAsync` | `ProductSizeUpdaterPlanner` | A calculation on products and size changes | low |
| 35 | same | rows left out in `WriteAsync`, `AddProductsAsync` | `ProductSizeUpdaterPlan` | Repeats `ChangesFor`/`AdditionsFor` selection; can drift | low |
| 36 | `ProductSizes/ProductSizesViewModel.cs` | corrected sheet row count | `CorrectedSheet` | Repeats `CorrectedSheet.Build`'s row selection | low |
| 37 | `ProductSizes/PreviewViewModel.cs` | `Passes` | new non-MVVM filter type | Filter predicate, as `ProductSizeUpdaterRowFilter` already is | low |
| 38 | `SqlDataExporter/SqlDataExporterViewModel.cs` | `WrittenFile`, the file-name switch in `ExportAsync` | `SqlDataExporter/Exporters` | Which file each format writes; spelled twice | low |

## Decisions needed

1. **Run size.** 38 moves touch nine repositories, and the packages chain: Kelly-Windows-Data → its five format libraries (each pins it) → Kelly-Windows → Kelly-Domain → the Data Manager. *Recommendation:* do all 38, bottom-up, in one run.
2. **Kelly-Domain has about 150 uncommitted files** (the user's or another session's work). Domain moves #26–#31 need a commit and a pack there. *Recommendation:* wait for that work to be committed before the Kelly-Domain step; the run stops at Kelly-Domain until it is, or you choose to skip #26–#31 this round.
3. **How Kelly-Windows reaches the Data Manager.** Core uses Kelly-Windows only through Kelly-Domain. *Recommendation:* add a direct `Kelly.Windows.Net100` pin to Core, so a Kelly-Windows change doesn't need a Kelly-Domain release.
4. **Breaking change in Kelly-Windows-Data-Json** (#2: `DataFileSerializerSettings` leaves it for the core). Only the Json library and the Data Manager use it; the Revit chain doesn't. *Recommendation:* accept, `### Breaking` in the Json Changelog.
5. **MVVM rule for the Data Manager.** The add-in's rule (views, view models, bound models, `ICommand`, converters and behaviours never leave) was applied here by analogy. *Recommendation:* keep it.
6. **Medium-risk moves near the database:** #11 (snapshot reset of the Development database; the policy stays in the app) and #14 (SQLite file replace on Net481). *Recommendation:* do both, test-first, against LocalDB only.

## Dropped while merging

- `ProductSizeUpdaterCsvExport.Field` to `CsvDataFormat`: the library quotes on any white space at either end, the export only on a space; switching would change the export.
- `ExcelDataExporter.SheetNames`, `PartSheetName`, `Cut` to the Excel library: the suffix forms (`~2`, ` (2)`) and the reserved `Contents` sheet are the exporter's choices; one reviewer rejected, one accepted.
- `ExcelDataExporter.CellValue`'s `[cut: n characters in all]` marker: the wording is the exporter's; only the limit moves (#15).

## Rejected (and why)

- **Would change behaviour or output:** CSV `Field`/`Cell` quoting copies (three different rules); `CsvDataFormat.FormatValue` and `SqliteRecordWriter.ToDatabaseValue` (different result types); the 23 exporter record types against Kelly-Domain's; `SizeDifference`, `SizeFindings`, `SizeCheck.ForSize`, `SizeSyntax.ValueOf` as separate moves; the JSON settings stores (System.Text.Json vs Newtonsoft, file layout).
- **Used by the Revit chain, can't go up:** Kelly-Windows `MinimalXlsxWriter`, `WorksheetNameTools`.
- **Production-safety policy (rule 3):** `AppSettings.IsDevelopmentDatabase`, `AppSettings.ConnectionString`.
- **Presentation or MVVM:** `ComponentEditorView` key and cell-error handlers, `ResettableCollection<T>`, `UpdateStepTime.DurationText`, the export file name and `AddedText` of the Product Size Updater view model.
- **Churn or too little shared:** the transaction wrapper of `SqlProductSizeWriter`, `SqlProductAdder` and `ComponentWriterBase` (about five shared lines, rejected twice); `ComponentWriterBase.ParkMovedProductsAsync`; `ProductSizeUpdaterRowOrder` members.
- **Exporter's own catalog (rule 4):** `SqlColumn`, `SqlTableCatalog` queries, `SqlTableDefinitions.Select`, `ExportCatalog.SchemaOf`, `FileSqlDataExporterChoicesStore`.
- **Application settings, not generic:** `WindowPlacement`, `WindowPlacementStore`, `PreferredFolderStore`, `ILastFolderStore`, `LastFolderStoreExtensions.SaveFolderOf`.

## Kept on purpose

- `BoolJsonConverter` stays in the core: Kelly-Domain and the Data Manager's records use it as an attribute and can't reference the Json library.
- `SqlMatch` and `RecordIndex` stay in the core: Kelly-Domain needs them and can't reference the SQL Server library.
- `DataExportOrigin`, `DataManifest`, `DataManifestFile`: names persisted in `manifest.json`, read by the Revit add-in.
- Atomic file replacement written three times (`JsonFileRepository`, `ExcelWorkbookWriter`, `DataFolderWriter.Replace`): Excel references nothing, so there is no shared home.
- `CsvProductListReader` (KWDC-5), `ExportDefinition.ManifestRecordType` (older add-ins match on it).

## Findings that are not moves

- **Documentation (rule 1):** package XML docs name applications or carry provenance: `DataDirectory`, `DataManifest`, `CsvDataFormat` (Kelly-Revit-Data-Exporter), `DataFileSerializerSettings`, `JsonDataWriter`, `JsonDataDirectory` ("Moved from …"), `JsonFileLoadMode` (the add-in's Data folder), `SqlServerCommandReader`, `SqliteRecordWriter`, `ExcelSheetContent` (issue keys). To be filed as one documentation issue per library with the plan.
- **Possibly unused:** `JsonFileRepository`, `JsonDataDirectory`, `JsonFileLoadMode` (no consumer in any repository); `SqlServerService`, `IDatabaseReader`, `IDatabaseWriter`, `DatabaseServiceBase` used only by the Data Manager. For the dead-code search, not this run.
- **Duplicated tests:** `BoolJsonConverterTests` and `JsonFileInternalsTests` exist in both the core and the Json tests.
- **Bugs noted, not fixed:** `DatabaseSession.CanReachAsync` repeats the "Can't connect to …" prefix; `DatabaseTargetSwitch.ConfirmMessage` hard-codes the production server and database names; `SizeSyntax.Standardize` throws `DivideByZeroException` for an olet with a zero denominator (`1/0'' on 2''`); `FormatLibrariesTests` guards only a fixed list of old type names.

## Rules baseline

`check-rules.pl` with `data-manager/project.json`, before any change: no Revit API anywhere; one section 2 hit that is a string in an exception message (`JsonDataDirectory` tells the caller to use `Kelly.Windows.Data.Csv`), not a reference; no protected file outside the Data Manager except the approved `ProgressView`; every namespace matches its folder. All 24 package builds (8 repositories × Net100, Net80, Net481) and the Data Manager's Debug build pass with no errors.

## Implementation order

1. **Kelly-Windows-Data:** P1a (#1–#8), pack.
2. **Format libraries**, each repinned to the new core: P1b SqlServer (#9–#12), P1c Sqlite (#13–#14), P1d Excel (#15, references no core), Json (#1, #2 source halves), Csv (repin only); pack each.
3. **Kelly-Windows:** repin the core, P2a (#17–#25), pack.
4. **Kelly-Domain:** repin Kelly-Windows, P3a (#26–#31), pack (waits on decision 2).
5. **Data Manager:** repin every package (and Kelly.Windows directly, decision 3), every source half (switch to the new members, delete the copies, guard tests), P4a (#32–#38); build Debug, Release and Installer, run every test.

The Revit add-in chain is not repinned in this run: it gets the new core, Kelly-Windows and Kelly-Domain the next time it is repinned, and none of the moves removes anything it uses. No in-Revit tests apply.
