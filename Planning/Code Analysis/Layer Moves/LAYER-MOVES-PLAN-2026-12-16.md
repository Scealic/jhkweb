# Layer moves plan 2026-12-16: Virtual-Construction-Data-Manager

The maintainer asked: "dotnet-architecture-analysis, only in the VCS Data Manager repo `C:\repo\jhkweb\Virtual-Construction-Data-Manager`", right after the Product Sizes tool was deleted (VCDM-115).

## Scope and baseline

- Scopes read: the app, Common, Component Editor, ITM Product Importer, Category Type Linker and SQL Data Exporter (249 source files). The Kelly-Windows-Data format libraries were not read.
- Virtual-Construction-Data-Manager `develop` at `84c2394`, clean; builds in Debug and Release with 0 warnings; 1,664 tests pass, 52 skipped.
- `check-rules.pl` (Data Manager context): no Revit API in any package, nothing protected outside the app, no namespace off its folder. One existing hit outside this run: a message in Kelly-Windows-Data-Json that names Kelly.Windows.Data.Csv.
- Analysis: 6 finders, 9 reviewers, 2 compile probes (17 agents). 71 moves proposed, 31 kept, 40 rejected.

## Moves kept, by target layer (bottom-up)

### Kelly-Windows-Data-SqlServer (package)

| # | Source | Move | Risk | Note |
|---|---|---|---|---|
| 1 | Common `Data/Writes/WriteTimeout.cs` | Whole type: `SqlException` timeout detection, the timeout wording, `ExplainAsync` | medium | Probe: fails Net481 on `ArgumentNullException.ThrowIfNull`; needs an explicit null check. The 300-second value duplicates `SqlServerCommandReader.DefaultCommandTimeoutSeconds`. |
| 2 | Category Type Linker `SqlCategoryLinkWriter.SaveInTransactionAsync` | Member: open, begin transaction, write, roll back on a conflict, commit | medium | The same skeleton as #9 in the Component Editor. Either here (generic SQL plumbing) or once in Common (#9): the maintainer's choice. |

### Kelly-Windows (package)

| # | Source | Move | Risk | Note |
|---|---|---|---|---|
| 3 | App `Services/ShutdownBlockReason.cs` | Whole type: the two user32 calls for the sign-out reason | low | Net481 null check, as #1. |
| 4 | App `Views/Common/WindowPlacementBehavior.IsOnAnyMonitor` | Member, with its `MonitorFromWindow` call | low | Generic window question. |
| 5 | Common `Services/Logging/ActivityLogText.cs` | Whole type: before and after text of an object's public properties | low | Net481 null check. Only the Component Editor uses it: the alternative is that tool's project. |
| 6 | SQL Data Exporter `ExportedFolderReader.CanWrite` | Member: can a file be created in a folder or its nearest existing parent | low | Beside `DirectoryTools`. |
| 7 | SQL Data Exporter view model `IsSameFolder` | Member: two folder paths equal ignoring case, outer spaces and a trailing slash | low | Beside `PathTools`. |

### Kelly-Domain (package)

| # | Source | Move | Risk | Note |
|---|---|---|---|---|
| 8 | Component Editor `Models/Product.IndexError` | Member: the product index rule's message (0 to 9999, repeated index) | low | Uses `ProductIndexRules` and `NumberInputCheck`, already in the packages. |

### Data-Manager-Common (inside the repository)

| # | Source | Move | Risk | Note |
|---|---|---|---|---|
| 9 | Component Editor `ComponentWriterBase.SaveAsync` and `SaveInTransactionAsync` | One conflict-checked transactional save, shared by both writing tools | medium | Line for line the same in `SqlCategoryLinkWriter`. See #2. The refusal (`AppSettings.WriteRefusal`) stays the caller's. |
| 10 | Component Editor `Models/SaveResult.cs` | One save outcome record for both tools | low | Replaces the Category Type Linker's `LinkSaveResult`. |
| 11 | Category Type Linker `SqlCategoryLinkWriter.SaveAsync` | The refusal check plus `WriteTimeout.ExplainAsync` block, shared with #9 | low | Production safety unchanged: the same refusal, still thrown first. |

### Data-Manager-ItmProductImporter (inside the repository)

Common types that only ITM Product Importer uses now that Product Sizes is gone (checked by grep: no other tool, the shell or Home names them; the app builds `FileLastFolderStore`).

| # | Source (Common) | Types |
|---|---|---|
| 12 | `ProductList/` | `ProductListParser`, `ProductEntry`, `ProductListReadResult`, `WorkbookProblem`, `WorkbookProblemKind`, `IProductListReader` |
| 13 | `Data/Products/` | `SqlProductReader`, `ISqlProductReader`, `SqlProductEntry`, `SqlProductRow`, `SqlComponentRow`, `SqlComponentEntry` |
| 14 | `Services/Stores/` | `FileLastFolderStore`, `ILastFolderStore`, `LastFolderStoreExtensions` |

Risk medium for the parser and the reader (namespaces change; `ProjectBoundaryTests`' expected lists and the README and SPECIFICATION folder notes change with them); low for the rest.

### Data-Manager-CategoryTypeLinker (inside the repository)

Rules out of `CategoryTypeLinkerViewModel` into a non-MVVM type (`LinkerCatalog` or a new `LinkStaging`); the view model keeps the bindings.

| # | Member | Rule |
|---|---|---|
| 15 | `Stage`, `IsChanged`, copy counts | What ticking or unticking stages |
| 16 | `SaveAsync` | Which staged removals are links components still use |
| 17 | `BuildRows` | Which categories the list shows, and the filter match |
| 18 | `LoadCoreAsync` | Which trade is selected after a load |
| 19 | `SkippedText`, `InUseLine`, `NameOf`, `ChangesText` | Message wording with plurals (`SaveText` stays: button text) |

## Rejected (40)

- SQL Data Exporter record types (24): the exporter keeps its own record types by design (AGENTS.md, `RecordTypesTests`); using Kelly-Domain's would tie the exported files to Kelly-Domain releases.
- SQL Data Exporter catalog (`SqlColumnType`, `SqlTableCatalog`, `ExportCatalog` name parse, `SqlTableDefinitions`): the exporter's own policy, not neutral plumbing.
- Common settings (`AppSettings.IsDevelopmentDatabase`, `ConnectionString`, `SqlDataExportSettings`, `RevitAddInMajorVersion`): production-safety policy or the one settings model; they stay.
- `JsonFileStore` and `WindowPlacement` to Kelly-Windows: JSON belongs in the JSON library, which uses another serializer.
- `DatabaseConnectionCheck`, `ApplicationStartup` messages, `ProductCsv`, `SqlComponentRepository` SQL, `ResettableCollection` (binding infrastructure), the four logging writers (similar shape, no shared code), and one empty placeholder proposal.

## Implementation order

1. Inside the repository first, no package needed: #12 to #14, then #15 to #19, then #9 to #11 (or #2 instead of #9).
2. Packages, bottom-up, only if kept: Kelly-Windows-Data-SqlServer (#1, #2), Kelly-Windows (#3 to #7), Kelly-Domain (#8); pack each, repin Virtual-Construction-Data-Manager, switch it to the moved code and delete the copies. The Revit add-in chain also pins Kelly-Windows and Kelly-Domain: its pins stay until its own repin.

## Decisions (2026-12-16)

- The maintainer kept the 11 moves inside Virtual-Construction-Data-Manager (#9 to #19); the 8 package moves (#1 to #8) stay here, not done.
- The shared save goes to Data-Manager-Common (#9), not Kelly-Windows-Data-SqlServer (#2 dropped).

## After action report (2026-12-16)

Linear project: [Layer Moves 2026-12-16](https://linear.app/jhkelly-ktr/project/layer-moves-2026-12-16-615a391e8fbd).

| Package | Moves | Commit | Issue | State |
|---|---|---|---|---|
| ITM Product Importer | #12 to #14: 15 Common types into `ItmProductImporter/ProductList`, `Database`, `Files`; Common drops `Kelly.Domain` and `Kelly.Windows.Data.Excel` | `5fc40d3` | IPI-130 | Done |
| Category Type Linker | #15 to #19: `LinkStaging`, `LinkerCatalog.ListedCategories` and `TradeToSelect`, `LinkerText` | `3238bc7` | CTL-4 | Done |
| Common save | #9 to #11: `ConflictCheckedSave` and one `SaveResult` in Common `Data/Writes` | `90e5581` | VCDM-117 | In Review |

- Builds: Debug and Release, 0 warnings. Tests: 1,710 pass, 52 skipped (from 1,664: 8 boundary cases, 33 Category Type Linker tests, 7 save tests, 2 `LinkSaveResult` tests replaced).
- `check-rules.pl`: nothing new; the one existing hit (Kelly-Windows-Data-Json naming Kelly.Windows.Data.Csv) is outside this run.
- Not verified: the writers' LocalDB integration tests (LocalDB did not start on this machine; VCDM-117 waits on them); nothing checked by hand in the running application; nothing pushed.

## Deferred package moves filed (2026-12-16)

The package moves are filed as Backlog issues in their teams. Move #2 is not filed: the shared save went to Data-Manager-Common instead (VCDM-117).

| # | Move | Target | Issue |
|---|---|---|---|
| 1 | `WriteTimeout` | Kelly-Windows-Data-SqlServer | KWDSS-58 |
| 3 | `ShutdownBlockReason` | Kelly-Windows | KW3-101 |
| 4 | `WindowPlacementBehavior.IsOnAnyMonitor` | Kelly-Windows | KW3-102 |
| 5 | `ActivityLogText` | Kelly-Windows | KW3-103 |
| 6 | `ExportedFolderReader.CanWrite` | Kelly-Windows | KW3-104 |
| 7 | `SqlDataExporterViewModel.IsSameFolder` | Kelly-Windows | KW3-105 |
| 8 | `Product.IndexError` | Kelly-Domain | KD-164 |

## Package moves done (2026-12-16)

The maintainer then asked for the 7 package moves. Each helper was added to its package with its tests first, packed, and Virtual-Construction-Data-Manager repinned with its copies deleted.

| # | Package | Commit | Package version | Issue |
|---|---|---|---|---|
| 1 | Kelly-Windows-Data-SqlServer: `WriteTimeout` (`Seconds` is now `SqlServerCommandReader.DefaultCommandTimeoutSeconds`) | `f120589` | 1.26.1216.928 | KWDSS-58 Done |
| 3 to 7 | Kelly-Windows-v3: `ShutdownBlockReason`, `WindowExtensions.IsOnAnyMonitor`, `ActivityLogText`, `DirectoryTools.CanWrite`, `PathTools.IsSameFolder` | `ba134ee` | 3.26.1216.928 | KW3-101 to KW3-105 Done |
| 8 | Kelly-Domain: `ProductIndexRules.IndexError` | `6af25dd` | 1.26.1216.929 | KD-164 Done |
| all | Virtual-Construction-Data-Manager: repins the three, plus `Kelly.Windows.Data` 3.26.1214.601, and deletes the copies | `eae84b8` | – | – |

- Tests: Kelly-Windows-Data-SqlServer 101 pass (27 skipped), Kelly-Windows 1,223, Kelly-Domain 2,449, each in Net481, Net80 and Net100; Virtual-Construction-Data-Manager 1,764 pass (51 skipped), Debug and Release with 0 warnings. `check-rules.pl`: nothing new.
- Not done: Kelly-Domain still pins Kelly.Windows 3.26.1214.603, and Kelly-Revit-Logic-v5 and the add-in keep their pins; none of them needs the new members yet. Nothing pushed; nothing checked by hand in the running application.
