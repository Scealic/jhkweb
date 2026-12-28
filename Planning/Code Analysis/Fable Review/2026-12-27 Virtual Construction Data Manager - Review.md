# Virtual Construction Data Manager: Faster, Better, Stronger review (2026-12-27)

Scope: the Virtual-Construction-Data-Manager repository at `develop` 00aa68f (with another session's uncommitted Parameter Category Linker view edits left alone), the parts of the Kelly libraries it calls, and the VCS Content and VCS database objects it reads or writes. Read-only: nothing was built, run, tested or connected to. Every claim that depends on run time is marked **to verify** with the test that settles it.

## Verification (2026-12-27)

Every finding was checked against the source after the review. Production was read with catalog and count queries only. Where this section and a finding below disagree, this section holds.

| # | Verdict | Evidence |
|---|---|---|
| 1 | Confirmed | `DataFolderWriter.Commit` replaces the files one by one, `manifest.json` last, with no restore. Both failure messages say nothing was changed. `DataStore` reads through `ReadAllVerified`, which rejects a file whose SHA-256 differs from the manifest's. The statement below that KWD3-29 covers only Net481 is wrong: it already describes the file-by-file replace and the missing backup. |
| 2 | Confirmed | `MainViewModel.CanCloseAsync` asks only the selected tool. ITM Product Importer and SQL Data Exporter don't override `CanLeaveAsync`; the two linker tools do, but ask only about staged changes. |
| 3 | Confirmed as a missing safeguard | Nothing in the application reads `MissingProperties` or `UnmappedColumns`. The export of 2026-12-27 has no harmful gap: it lists only known ones (`Id`, `MaterialConfigurationId`, `CustomData108JhkGauge`) and no empty file. |
| 4 | Confirmed by reading; how often it happens is not measured | Snapshot isolation and read committed snapshot are off on production for both databases, and each file has its own connection. |
| 5 | **Dropped** | `VCS` and `VCS Content` are both at compatibility level 130 on production, so `OPENJSON` works. |
| 6 | Confirmed | No log is passed to SQL Data Exporter, `InsertAsync` is not logged, and `retainedFileCountLimit` is 14. |
| 7 | **Narrowed to the manufacturer code** | Production has 3,999 empty manufacturer codes and 11 of `-`, but 117 sizes of `-` and no empty size, so the size rule matches the data and must stay. Kelly-Domain marks the manufacturer code as not mapped to a shared parameter. Belongs in VCDM-109. |
| 8 | **Dropped** | The log's own time stamps give 0.22 s for 19,305 lines and 0.12 s for 13,289. The size of the log is covered by finding 6. |
| 9 | Code confirmed, cost to verify | A changed selection re-queries Update Selection and Add; `SizeChangesFor` scans every row of the plan. Time it before changing it. |
| 10 | Code confirmed, cost to verify | Three calls, one after another, each on its own connection. |
| 11 | Confirmed | `CanOpenLastCsv` and `CanOpenTool` don't look at the busy state, and `OpenPathCoreAsync` clears the plan before the read that is dropped. |
| 12 | Confirmed | `LeaveAsync` returns true on No without restoring the component. |
| 13 | **Dropped** | The 204,578 rows of the `Product.csv` exported on 2026-12-27 are already in `Id` order. The order is not guaranteed, but no problem was found. |
| 14 | **Widened to both linker tools** | The Parameter Category Linker refreshes its grid, but it too shows "Could not save the links" after a save that succeeded. Belongs in VCDM-119. |

## Filed in Linear (2026-12-27)

The maintainer chose to group the findings into a few issues.

| Findings | Issue |
|---|---|
| 1 (the library half) | KWD3-29, already filed; comment added |
| 1 (the message), 3, 4, 6 (exports) | SDE-39, blocked by KWD3-29 |
| 2, 6 (log files kept), 11 | VCDM-129 |
| 6 (added components), 10, 12 | VCDM-130 |
| 9 | IPI-134 |
| 7 | VCDM-109, comment added |
| 14 | VCDM-119, comment added |

Findings are ranked by value to the people using the application. The exported CSV files are loaded by a Revit add-in at startup, so the export findings come first.

| # | Category | Finding | Effort | Risk of the fix |
|---|---|---|---|---|
| 1 | Stronger | A failed export commit leaves new data files beside the old manifest, and the message says nothing was changed | 2 | Low |
| 2 | Stronger | The window can be closed while an export or an ITM Product Importer write is running | 1 | Low |
| 3 | Stronger | An export with a lost column or an empty table is committed without a word | 2 | Low |
| 4 | Stronger | The export reads each file at a different moment, so files can disagree (to verify) | 2 | Medium |
| 5 | Better | The Parameter Category Linker's new save uses `OPENJSON`, which needs database compatibility level 130 (to verify on production) | 1 | Low |
| 6 | Stronger | Logging gaps: exports and added components are not logged, and the write record is deleted after 14 files | 2 | Low |
| 7 | Stronger | The Component Editor rewrites an empty manufacturer code or size to `-` on any product edit, against the schema's empty string | 1 | Low |
| 8 | Faster | A bulk write logs one line per product, one file write each, on the user interface thread (to verify) | 1 | Low |
| 9 | Faster | ITM Product Importer: every button and menu "can run" check scans the whole plan (to verify) | 2 | Low |
| 10 | Faster | Component Editor: showing a component takes three database round trips on three connections (to verify) | 2 | Low |
| 11 | Better | Work asked for while the application is busy is dropped silently (Home buttons during the startup check) | 1 | Low |
| 12 | Better | Component Editor: "No" on leaving keeps the discarded edits on screen, and a tool switch is called "closing" | 1 | Low |
| 13 | Stronger | `Product.csv` has no row order, so its checksum changes when the data did not (to verify) | 1 | Low |
| 14 | Better | Category Type Linker: when the read after a save fails, the saved links look unsaved | 1 | Low |

---

## 1. A failed export commit leaves new data files beside the old manifest, and the message says nothing was changed

**Category:** Stronger (export integrity).

**Where:**

- Kelly-Windows-Data-v3, `src/Services/DataFolderWriter.cs`, `Commit`, lines 41 to 44: `foreach (var fileName in _files.Select(f => f.FileName).Append(DataManifest.ManifestFileName)) { Replace(TemporaryPath(fileName), ...); }`; `Replace`, line 182: `File.Move(temporary, path, true);`
- Virtual-Construction-Data-Manager, `src/VirtualConstructionDataManager.SqlDataExporter/SqlDataExporterViewModel.cs`, lines 324 and 326: `ResultText = $"Export failed: nothing in {folder} was changed.";`
- Kelly-Windows-Data-v3, `src/Services/DataDirectory.cs`, `ReadAllVerified`, lines 162 to 165: a file whose SHA-256 differs from the manifest's throws "The file was changed or replaced after the export; export the data again."

**What happens:** staging is safe (every file is written as `<name>.tmp` first), but the commit replaces the data files one at a time and the manifest last. If any one replace fails, the files before it are already new, the manifest is still the old one, and `Dispose` deletes the remaining `.tmp` files. The view model then tells the user nothing was changed.

**Scenario:** someone has `Product.csv` open in Excel (Excel locks the file), or Revit is computing a file's checksum at that moment (`ComputeSha256` opens with `FileShare.Read`, which blocks a replace). A full export of 23 definitions replaces the files ahead of `Product.csv` in catalog order, then `File.Move` throws on `Product.csv`. The folder now holds about a dozen new files whose checksums do not match the old manifest. The next Revit start fails verification on those files. A partial re-export does not repair it either: `StageExistingFile` (line 91) refuses the kept files because they no longer match the manifest; only a full export does.

**Checked:** no caller prevents it. `folderReader.CanWrite(folder)` (view model line 264) tests that files can be created, not that the existing ones can be replaced. [KWD3-29](https://linear.app/jhkelly-ktr/issue/KWD3-29) covers only the Net481 delete-then-move. The QA review of 2026-12-13, finding M5, states "the folder is never left half-written"; that holds for staging and cancelling, not for the commit loop. Process end during the loop (finding 2) has the same effect.

**Fix (in `DataFolderWriter.Commit`, then repin):**

1. Before the first replace, open every target that exists with `FileAccess.ReadWrite, FileShare.None` and close it again; if one is locked, throw naming that file, with nothing replaced.
2. Replace with a backup (`File.Replace(temporary, path, path + ".bak")` when the target exists), and on any failure move the backups back, so the old files and the old manifest stay a matching set; delete the backups after the manifest is in place.
3. In `SqlDataExporterViewModel`, say "nothing was changed" only for failures before the commit; a new exception type from `Commit` (for example `DataFolderCommitException` with the files replaced and restored) lets the message be exact.

**Effort:** 2 points. **Risk:** low; the Net481 path needs the same order and its own test.

## 2. The window can be closed while an export or an ITM Product Importer write is running

**Category:** Stronger (robustness, log completeness).

**Where:**

- `src/VirtualConstructionDataManager.Common/Shell/MainViewModel.cs`, lines 94 to 97: `return SelectedTool.CanLeaveAsync();`
- `src/VirtualConstructionDataManager.Common/Shell/ITool.cs`, lines 41 to 44: the default `CanLeaveAsync` returns `Task.FromResult(true)`. ITM Product Importer and SQL Data Exporter do not override it.
- `src/VirtualConstructionDataManager/MainWindow.xaml.cs`, lines 52 to 68: `OnClosing` asks only `ViewModel.CanCloseAsync()`.

**What happens:** the sidebar and the database switch are disabled while `Work.IsBusy` (`MainWindow.xaml` lines 118 and 172), but the window's close button is not. Only the Component Editor refuses to close while busy (`ComponentEditorViewModel.ConfirmCloseAsync`, lines 166 to 171).

**Scenario 1:** the user starts an export and closes the window. The export runs on a thread-pool thread (`Task.Run`, view model line 303), which ends with the process. Ended during staging, `.tmp` files stay in the data folder; ended during the commit loop, the folder is left as in finding 1.

**Scenario 2:** the user starts "Update All In SQL" for 19,305 products on production over the virtual private network (4.8 s measured) and closes the window. The transaction either commits or is rolled back by the server, and the log has neither the "saved" line nor the per-product lines (`LoggingProductSizeWriter`, lines 64 to 69, run after the write returns), so nobody can tell which from the log.

**Checked:** the Category Type Linker and the Parameter Category Linker only ask about staged changes; neither looks at `Work.IsBusy`.

**Fix:** in `MainViewModel.CanCloseAsync`, return `false` while `Work.IsBusy`, after showing "Please wait for the current work to finish, then close the window again." (the Component Editor's wording). One place covers every tool. Add the same check to `SessionEndingWarning` so a sign-out during a write is held.

**Effort:** 1 point. **Risk:** low. A hung write would then block closing; the write timeout (300 s, `WriteTimeout.Seconds`) bounds it.

## 3. An export with a lost column or an empty table is committed without a word

**Category:** Stronger (export completeness).

**Where:**

- Kelly-Windows-Data-v3, `src/Services/RecordMapper.cs`, lines 50 and 51: `UnmappedColumns = ...; MissingProperties = ...;` (recorded, never thrown).
- `src/VirtualConstructionDataManager.SqlDataExporter/Exporters/DataExporter.cs`, lines 86 to 94: the staged file's row count is the only thing reported (`progress?.Report(new ExportProgress(definition, index, definitions.Count, file.RowCount))`).
- `src/VirtualConstructionDataManager.SqlDataExporter/SqlDataExporterViewModel.cs`, line 307: `table.MarkDone(file.RowCount);`. No file under `src` reads `MissingProperties` or `UnmappedColumns` (searched); they only reach `manifest.json`.

**What happens:** the exporter maps reader columns to record properties by name. A column that a procedure or view no longer returns under that name becomes a "missing property": the CSV column is still written, with the type's default in every row (empty text, 0). Zero rows are equally accepted. The grid shows a row count and "Done".

**Scenario:** `dbo.USP_Table_Product_ReadAll` is changed in the schema project and deployed with `Size AS ProductSize` instead of `ProductDotSize` (the Normalization Plan already schedules a new version of this procedure). The next export writes `Product.csv` with 179,876 rows and an empty `ProductDotSize` in each. The checksum and row count verify, Revit loads it, and every product has no size. The same holds for a view that returns no rows after a join change: a header-only file is committed.

**Checked:** some missing properties are normal today (the Component Table Field Usage document, line 160, describes one that "the export reports as missing and every row reads 0"; `FabricationPartCustomDataRecord.CustomData108JhkGauge` is another), so the guard must compare against the previous export, not against zero. The view model already holds the previous manifest (`folderManifest`, line 271). `DataExporterTests` lines 147 to 151 pin that the lists are written to the manifest; nothing tests that a person sees them.

**Fix:** between staging and `folder.Commit` in `DataExporter.Export`, compare each staged `DataManifestFile` with the folder's current manifest entry of the same file name, and collect: a property missing now that was not missing before; a file with zero rows that had rows; a row count that fell by more than a set share (for example 20 percent). Pass the list to a `Func<IReadOnlyList<ExportWarning>, bool>` supplied by the view model, which asks "Export anyway?" with the list (default No); on No, nothing is committed. With no previous manifest, list missing properties and zero-row files in the result text.

**Effort:** 2 points. **Risk:** low; a first export after an intended change asks one question.

## 4. The export reads each file at a different moment, so files can disagree (to verify)

**Category:** Stronger (consistency between tables).

**Where:**

- `src/VirtualConstructionDataManager.SqlDataExporter/Sources/SqlExportSource.cs`, line 32: `return SqlServerCommandReader.OpenDataReader(ConnectionStringFor(definition.Database), definition.Source, definition.CommandType);` (a new connection per definition, default isolation).
- `src/VirtualConstructionDataManager.SqlDataExporter/Exporters/DataExporter.cs`, lines 73 to 95: the definitions are read one after another.
- Both schema projects set `<AllowSnapshotIsolation>False</AllowSnapshotIsolation>` (`Project.sqlproj` line 61).

**What happens:** `ComponentAndLookupsView.csv`, `Product.csv`, `FabricationPartCustomData.csv` and `ItemCustomDataPivotedOnComponentId.csv` all describe the same components and products, but each is a separate read committed at its own moment. A write that lands between two reads is in one file and not in the other.

**Scenario:** one person exports while another adds 947 products in ITM Product Importer (1.2 s measured) or saves a component. `Product.csv` (read earlier) lacks the products; `FabricationPartCustomData.csv` (read later) has their product codes. The add-in then holds custom data for product codes it has no product for, until the next export. Nothing reports it.

**To verify:** time a full CSV export (no timing exists). The exposure is the time between the first and last Content read; with 33 MB of CSV over the virtual private network it is likely tens of seconds. A LocalDB test settles the behaviour: start an export with a reader delayed by the test, add a product in between, and compare the product codes of the two files.

**Fix, cheapest first:**

1. Detect instead of prevent: before the first and after the last Content read, read one fingerprint row (`COUNT_BIG(*)` and `MAX(RowStartUtc)` of `dbo.Product` and `dbo.Component`, both temporal on production). If it changed, do not commit; say "The database changed during the export" and offer to run again. No database setting changes. 2 points.
2. Prevent: turn on `ALLOW_SNAPSHOT_ISOLATION` for VCS Content and read all Content definitions on one connection in one `SNAPSHOT` transaction. This is a database setting on production (tempdb version store) and needs the database administrator. See redesign option B.

**Effort:** 2 points for the detection. **Risk:** medium only for option 2 (a production database setting).

## 5. The Parameter Category Linker's new save uses `OPENJSON`, which needs database compatibility level 130 (to verify on production)

> **Dropped on verification**; see the Verification section.

**Category:** Better (correctness on production).

**Where:** `src/VirtualConstructionDataManager.ParameterCategoryLinker/Data/SqlDefinitionLinkWriter.cs`, lines 58 and 63: `JOIN OPENJSON(@Removed) WITH (Id int, DefinitionId int, CategoryId int) AS removed` and `FROM OPENJSON(@Added) WITH (DefinitionId int, CategoryId int) AS added` (commit a83c856 of 2026-12-27, [VCDM-124](https://linear.app/jhkelly-ktr/issue/VCDM-124)).

**What happens:** `OPENJSON` exists only at database compatibility level 130 or higher, whatever the server version. Below it, the statement fails with "Invalid object name 'OPENJSON'" and every save in this tool fails (nothing is written; the transaction rolls back).

**Checked:** the schema project declares `<CompatibilityMode>130</CompatibilityMode>` (`VCS-Database-General-Schema/project/project.sqlproj` line 65), but that is the project's setting, and the production VCS database was migrated from older systems. `SPECIFICATION.md` line 289 records that ITM Product Importer avoided JSON on purpose: "no JSON, so any compatibility level runs it" ([PSU-95](https://linear.app/jhkelly-ktr/issue/PSU-95)). The one-command save was measured on the Development copy (LocalDB, created from the project at level 130).

**To verify:** read `compatibility_level` from `sys.databases` for VCS on `lvsqlp03\misc` (a read-only query), or save one link on production.

**Fix if the level is below 130:** send the two lists as a `VALUES` list in chunks, as `SqlProductSizeWriter.ChunkStatement` does, or as table-valued parameters with two new table types in VCS-Database-General-Schema. If the level is 130 or higher, add a line to `SPECIFICATION.md` that this tool depends on it.

**Effort:** 1 point. **Risk:** low.

## 6. Logging gaps: exports and added components are not logged, and the write record is deleted after 14 files

**Category:** Stronger (audit, support).

**Where:**

- `src/VirtualConstructionDataManager/App.xaml.cs`, line 77: the composition root passes the activity log to four tool factories; `SqlDataExporterFactory.Create` gets none, and no file in the SQL Data Exporter project names `IActivityLog` (searched).
- `src/VirtualConstructionDataManager.ComponentEditor/Data/SqlComponentRepository.cs`, lines 75 to 80: `INSERT INTO dbo.Component DEFAULT VALUES; SELECT CAST(SCOPE_IDENTITY() AS int);` runs on the repository, outside `LoggingComponentWriter`.
- Kelly-Windows-v3, `src/Logging/FileLoggerFactory.cs`, line 47: `int? retainedFileCountLimit = 14;`

**What happens and effect:**

- An export replaces the files every Revit session loads, yet the log has no line for it: not who exported, which definitions, the row counts, the folder, or that it failed. Only `manifest.json` records the last successful export, and the next export overwrites it. Scenario: users report wrong data on Monday; the manifest shows Tuesday's export, and nothing shows what Friday's contained or whether an export failed half way (finding 1).
- "Add component" writes a row to production at once (the confirmation text says so, view model line 340) and the log does not record it. The temporal table records the row, but the log is where the other writes are looked up.
- The log is described as the record of "every database write" (`App.xaml.cs` line 137). With per-product lines (8.3 MB in one day), 14 retained files cover about two weeks of use, after which that record is gone.

**Checked:** `LoggingMessageService` logs only error dialogs, so an export failure is logged as an error text but a success is not.

**Fix:**

1. Give `SqlDataExporterFactory.Create` the log and write one line per export: user, format, folder, and each file with its row count; one line on cancel or failure.
2. Move `InsertAsync` behind `IComponentWriter` (or wrap the repository) so `LoggingComponentWriter` logs "Component {id} added".
3. Pass the retention to `FileLoggerFactory.CreateFileLogger` as a parameter (default 14 stays for other applications) and keep, for example, 365 daily files here; with finding 8 the files shrink.

**Effort:** 2 points. **Risk:** low.

## 7. The Component Editor rewrites an empty manufacturer code or size to `-` on any product edit

> **Corrected on verification**; see the Verification section.

**Category:** Stronger (data consistency in `Product.csv`).

**Where:** `src/VirtualConstructionDataManager.ComponentEditor/Data/SqlComponentWriter.cs`, lines 43 and 44: `ManufacturerCode = COALESCE(NULLIF(@ManufacturerCode, ''), '-')` and `Size = COALESCE(NULLIF(@Size, ''), '-')`; line 23 does the same on insert.

**What happens:** `dbo.Product` defaults both columns to an empty string, ITM Product Importer adds products with an empty manufacturer code (`ItmProductImporterPlan.AdditionsFor`), and the schema repository's latest commit (c6e113e, [KWDSS-59](https://linear.app/jhkelly-ktr/issue/KWDSS-59)) made `USP_Product_UpdateWhereUnchanged` write "an empty string for an empty manufacturer code or size, as on production". The Component Editor's inline SQL still writes `-`.

**Scenario:** ITM Product Importer adds product 8650-012 with an empty manufacturer code. Later someone corrects its weight in the Component Editor. The update statement rewrites the untouched manufacturer code from an empty string to `-`, and the next `Product.csv` carries `-` in `ProductDotManufacturerCode` for that product and an empty string for its neighbours.

**Checked:** ITM Product Importer treats both as empty (`ManufacturerCodeRules.IsEmpty`), so its fill still works; the effect is in the exported values and in the temporal history (a change nobody made). [VCDM-109](https://linear.app/jhkelly-ktr/issue/VCDM-109) notes that the `-` default "lives in the C# SQL text" and will move the save to the procedures, which fixes this when it lands; it is in Backlog. This finding is the interim fix.

**Fix:** write `COALESCE(@ManufacturerCode, '')` and `COALESCE(@Size, '')` in the three statements now, with the pinning tests changed; or raise the priority of [VCDM-109](https://linear.app/jhkelly-ktr/issue/VCDM-109). Confirm first that the add-in reads `-` and an empty string alike (to verify in Kelly-Domain's `Product`).

**Effort:** 1 point. **Risk:** low.

## 8. A bulk write logs one line per product, one file write each, on the user interface thread (to verify)

> **Dropped on verification**; see the Verification section.

**Category:** Faster.

**Where:**

- `src/VirtualConstructionDataManager.ItmProductImporter/Database/LoggingProductSizeWriter.cs`, lines 64 to 67: `foreach (var change in changes) { log.Write(...); }`
- Kelly-Windows-v3, `src/Logging/FileLoggerFactory.cs`, lines 42 and 43: `var buffered = false; var shared = true;`

**What happens:** after the database write returns, the continuation runs on the user interface thread and writes one Serilog event per changed product. The file sink is unbuffered and shared, so each event takes the cross-process lock and a write of its own. For the manufacturer code fill of 19,305 products that is 19,305 synchronous writes while the window is frozen, before the grid refresh starts.

**To verify:** time the loop for 19,305 changes with a stopwatch test against a real `FileActivityLog` in a temporary folder. If it is under about 100 ms, drop this finding. It is not part of the "Write … to SQL Server" step time shown, only if the stopwatch at view model line 633 stops after `sizeWriter.WriteAsync` returns, which it does (line 655), so the logging time is inside the measured 4.8 s.

**Fix:** add `WriteMany(IEnumerable<string> messages)` to `IActivityLog`; `FileActivityLog` joins the lines into one event (or writes them inside `Task.Run`). Or write one summary line to the log and the per-product lines to a file of their own per run beside it (`<log folder>\Writes\<time> Size update.txt`), which also keeps the main log readable and small (see finding 6).

**Effort:** 1 point. **Risk:** low; keep the exact line text, which tests pin.

## 9. ITM Product Importer: every "can run" check scans the whole plan (to verify)

**Category:** Faster.

**Where:** `src/VirtualConstructionDataManager.ItmProductImporter/ItmProductImporterViewModel.cs`:

- line 222: `plan.AdditionsFor(AddRows).Count > 0`
- line 234: `plan.ChangesFor(VisibleRows, write).Count > 0`
- line 237: `plan.ChangesFor(SelectedRows.OfType<ItmProductImporterRow>(), write).Count > 0`
- lines 379 and 387: the same for the two context-menu commands, per row.

and `Planning/ItmProductImporterPlan.cs`, `SizeChangesFor`, lines 110 to 122: `var bad = Rows.Where(r => r.Findings != SizeFindings.None && r.Product is not null)...ToHashSet();` rebuilt over all rows on every call.

**What happens:** each query builds hash sets over the visible or selected rows, then filters every change, only to compare a count with zero. WPF asks again on every selection change, filter change and `NotifyCanExecuteChanged`, on the user interface thread. With a CSV file of about 180,000 rows that is several passes over 180,000 rows per click.

**To verify:** with the largest real CSV file open, select all rows and time `CanUpdateSelected`; or profile a filter change. If each pass is under about 20 ms, drop this.

**Fix:** in `ItmProductImporterPlan`, compute once per plan (lazily) the set of product ids with a finding and the set of product ids that have a writable change per `ProductWrite`; add `HasChangesFor(rows, write)` that returns at the first matching row instead of building the list. Cache `CanUpdateDatabase` per (plan, filter, visible rows) and clear it where `visibleRows` is cleared.

**Effort:** 2 points. **Risk:** low; the write itself keeps calling `ChangesFor`.

## 10. Component Editor: showing a component takes three database round trips on three connections (to verify)

**Category:** Faster.

**Where:** `src/VirtualConstructionDataManager.ComponentEditor/ViewModels/ComponentEditorViewModel.cs`, `ShowAsync`: line 822 `shown = await components.GetAsync(ids[newPosition]);`, line 841 `await components.CountDuplicatesAsync(shown)`, line 842 `await products.GetForComponentAsync(shown.Id)`. Each repository method opens its own connection (`SqlComponentRepository.cs` lines 16 and 36).

**What happens:** Next, Previous, a search hit and every save's re-read wait for three sequential request-and-answer cycles. On production over the virtual private network each cycle costs a network round trip plus a pooled connection reset; the duplicate count also runs three `COUNT(*)` scans of `dbo.Component` (`LongDescription` has no index).

**To verify:** log the three durations for 20 Next clicks on production. A 1-product size update took 0.23 s in total there, so one round trip is likely 30 to 80 ms and the saving about two of them per component shown.

**Fix:** one `QueryMultipleAsync` in a new `IComponentRepository.GetWithDetailsAsync(int id)` that returns the component, the duplicate counts (computed in SQL from the row itself, not from parameters) and its products. Keep the three methods for their other callers.

**Effort:** 2 points. **Risk:** low.

## 11. Work asked for while the application is busy is dropped silently

**Category:** Better (misleading empty state).

**Where:**

- `src/VirtualConstructionDataManager.Common/Shell/WorkRunner.cs`, line 42: `return IsBusy ? Task.FromResult(false) : RunBusyCoreAsync(failureTitle, work);`
- `src/VirtualConstructionDataManager.Common/Shell/HomeViewModel.cs`, lines 60 to 68: `CanOpenLastCsv` and `CanOpenTool` do not look at the runner; line 93 calls `itmProductImporter.OpenPathAsync(path)`.
- `src/VirtualConstructionDataManager.ItmProductImporter/ItmProductImporterViewModel.cs`, lines 479 to 487: `CsvPath = path; ... Plan = null; csv = null; await Work.RunBusyAsync(ReadFailureTitle, ...)`.

**Scenario:** the application starts and checks the database (`MainViewModel.InitializeAsync`, one busy run; several seconds on a cold virtual private network connection). Home is already usable. The user clicks "Open in ITM Product Importer" for the last CSV file. `CsvPath` is set, the plan is cleared, the read is dropped because the runner is busy, and the tool shows the file name above an empty grid with no message. The same click on a tool card selects the Component Editor, whose first load is dropped; it shows no components until the tool is selected again.

**Checked:** the sidebar is disabled while busy (`MainWindow.xaml` line 172), so this is reachable only from Home's own buttons, during the startup check or its "try again" loop. Reload recovers ITM Product Importer.

**Fix:** make `HomeViewModel` take the `WorkRunner`, add `Work.IsIdle` to both `CanExecute` methods and re-query them on `IsBusy` changes (as `MainViewModel.OnWorkChanged` does). Optionally have `OpenPathCoreAsync` leave `CsvPath` unchanged when `RunBusyAsync` returns false without having run.

**Effort:** 1 point. **Risk:** low.

## 12. Component Editor: "No" on leaving keeps the discarded edits, and a tool switch is called "closing"

**Category:** Better.

**Where:** `src/VirtualConstructionDataManager.ComponentEditor/ViewModels/ComponentEditorViewModel.cs`, `LeaveAsync`, lines 748 to 751: `if (answer == false) { return true; }`; line 174: `mayClose = await LeaveAsync(true)` is what `ComponentEditorTool.CanLeaveAsync` reaches for a tool switch as well as for closing the window.

**Scenario:** the user edits component 211, clicks SQL Data Exporter in the sidebar, is asked "Save the changes to component 211 before closing?" (the window is not closing) and answers No, "discards them". Back in the Component Editor the edits are still on screen and the component is still dirty; Ctrl+S now saves what was discarded. After a failed save the follow-up asks "Close anyway and lose the changes?" and Yes switches tools with the changes kept.

**Checked:** when the window really closes, keeping the edits does no harm. The two linker tools clear their staged changes on No (`CategoryTypeLinkerViewModel` lines 153 to 157).

**Fix:** pass the reason to `LeaveAsync` (closing the window, leaving the tool, leaving the component); on No for a tool switch, restore the shown component from `original` (the clone taken in `ShowAsync` line 845) so it comes back clean; word the question "before leaving the Component Editor".

**Effort:** 1 point. **Risk:** low.

## 13. `Product.csv` has no row order, so its checksum changes when the data did not (to verify)

> **Dropped on verification**; see the Verification section.

**Category:** Stronger (reproducible exports).

**Where:** VCS-Database-Content-Schema, `Project/dbo/Stored Procedures/USP_Table_Product_ReadAll.sql`: `FROM dbo.Product END` with no `ORDER BY`. Every inline query in `ExportCatalog.cs` and the two custom data procedures do order their rows.

**What happens:** SQL Server may return the 179,876 rows in any order (plan, parallelism, an index change). Two exports of unchanged data can then differ byte for byte, so the manifest's SHA-256 cannot be used to tell "nothing changed", and two exports cannot be compared line by line when a data question comes up.

**To verify:** export twice on production and compare the two `Product.csv` checksums; and check that no reader in the add-in depends on row order (Kelly-Domain `ProductCache`).

**Fix:** alter the procedure (it is kept, not dropped) to end with `ORDER BY Id`, the clustered key, which costs no sort.

**Effort:** 1 point. **Risk:** low.

## 14. Category Type Linker: when the read after a save fails, the saved links look unsaved

> **Corrected on verification**; see the Verification section.

**Category:** Better.

**Where:** `src/VirtualConstructionDataManager.CategoryTypeLinker/ViewModels/CategoryTypeLinkerViewModel.cs`, lines 424 to 426: `var result = await writer.SaveAsync(save); ClearPending(); await LoadCoreAsync();`

**Scenario:** the save commits, then the read fails (the virtual private network drops). `LoadCoreAsync` throws before `data` is replaced, so the tool shows "Could not save the links" (the runner's failure title) over the old links with no staged changes and no refresh: the user's changes appear lost although they are in the database. Staging them again and saving gives a conflict message.

**Checked:** the Parameter Category Linker handles the same case with a `try`/`catch` (lines 408 to 417). [VCDM-119](https://linear.app/jhkelly-ktr/issue/VCDM-119) will share this flow; carry this case into it.

**Fix:** after a successful save, catch a failed read separately: call `Refresh(true)` and show "The links were saved, but could not be read again: reload."

**Effort:** 1 point. **Risk:** low.

---

## Checked and found sound (no finding)

- **Row counts under triggers and `SET NOCOUNT`:** every conflict-checked write counts through `OUTPUT … INTO` a table variable, in all four writers and the three table-valued-parameter procedures.
- **Null handling in conflict checks:** the editable `dbo.Component` columns are `NOT NULL`, and the product checks use explicit null comparisons.
- **ITM Product Importer matching:** a Product Code that is not in `<ComponentId>-<three digit index>` form is rejected at parse time (`ProductListParser.RowProblem`, lines 87 to 97), so two spellings of one product cannot both be planned; lengths and the index limit are checked before an add (`CanBeAdded`).
- **Writes without a question:** deliberate ([PSU-100](https://linear.app/jhkelly-ktr/issue/PSU-100), `SPECIFICATION.md` line 289).
- **Switching tool or database during work:** both controls are disabled while busy.
- **Grid virtualization:** on in the ITM Product Importer grid, also when grouping.
- **Package pins:** none lags behind something the application uses. Kelly.Domain is pinned at 1.26.1216.929 against 1.26.1227.1130, whose changes ([KD-165](https://linear.app/jhkelly-ktr/issue/KD-165), [KD-82](https://linear.app/jhkelly-ktr/issue/KD-82), [KTRL5-298](https://linear.app/jhkelly-ktr/issue/KTRL5-298)) do not touch `ProductCode`, `SizeSyntax` or `ProductIndexRules`. The Csv, Json and Sqlite libraries were compiled against Kelly.Windows.Data 3.26.1203.1002 while the application pins 3.26.1214.601; the only source change between them ([KWD3-30](https://linear.app/jhkelly-ktr/issue/KWD3-30)) changes no signature they call. The exporter's own record types have the same properties as Kelly-Domain's records today (compared by script), though no test keeps them in step.
- **Scripts:** the two refresh scripts drop and replace only databases on `(localdb)\MSSQLLocalDB`, by hard-coded name; production is read only (`sqlpackage` extract, `bcp queryout` with read-only intent). `refresh-general-development-database.sh` empties the five tables before loading them without a transaction, so a failed load leaves the Development copy empty until it is run again; that affects only the Development copy.
- **Export catalog against the schema:** all eight procedures and the view the catalog names exist in the two schema repositories; the columns of `USP_Table_Product_ReadAll` match `ProductRecord`.

## Larger redesign options (not findings)

**A. Versioned export folder with one atomic switch.** Write each export into a new subfolder (`Data\<time>`), then replace one small pointer file (or the manifest, naming the subfolder) in a single rename. Readers never see a mixed set and a failed export leaves no trace; old sets give a rollback. Trade-off: the add-in's loader (Kelly-Domain `DataStore`, Kelly-Windows-Data `DataDirectory`) and Major Version 4's reader must follow the pointer, and old sets need pruning. Finding 1's fix gets most of the safety without changing the reader contract.

**B. One consistent read for the Content files.** Either snapshot isolation on VCS Content with all Content definitions in one transaction, or one export procedure that returns every result set from a single statement batch. Trade-off: a production database setting (version store load, database administrator's approval) or a large procedure that must change with every data file; the detection in finding 4 costs far less and tells the user when to run again.

**C. The write record in the database instead of local files.** `dbo.Component` and `dbo.Product` are already temporal with `UpdatedBy`; making the two linker tables temporal too, and adding one small `dbo.ExportLog` row per export, would give a record that is central, queryable and not lost when a workstation's files are rotated or reimaged. The local log would keep errors only. Trade-off: schema changes in both databases, production deployment, and history-table growth for the linker tables (small).

## What was read, and what was not

**Read:**

- Virtual-Construction-Data-Manager: `AGENTS.md`; `SPECIFICATION.md` and `Changelog.md` by search for the decisions behind each candidate finding (not line by line); `docs/QA Review 2026-12-13.md`; `Directory.Packages.props`; `appsettings.json`; the four `scripts/*.sh` in full.
- Common: settings, `ConflictCheckedSave`, `LoggedSave`, `DatabaseSession`, `DatabaseTargetSwitch`, `MainViewModel`, `WorkRunner`, `ITool`, `HomeViewModel`, `AppFactory`, `ApplicationStartup`, `FileActivityLog`, `LoggingMessageService`, the unexpected error types, `JsonFileStore`, the development reset types.
- Application project: `App.xaml.cs`, `MainWindow.xaml` and its code-behind, `HomeView.xaml`, the ITM Product Importer view's bindings, the grid binding helpers.
- Component Editor: the writer, repositories, change set, tool, factory and the whole view model.
- ITM Product Importer: the adder, size writer, reader, logging wrappers, CSV reader and parser, planner, plan, rules, filters, summary, export and the whole view model.
- SQL Data Exporter: `DataExporter`, `SqlDataExport`, `SqlExportSource`, `ExportCatalog`, `ExportDefinition`, the table catalog types, `PartialExportCheck`, the factory and the whole view model; the record types by property list.
- Category Type Linker and Parameter Category Linker: repositories, writers, staging, catalog (Parameter Category Linker) and both view models' load, save, leave and reload code.
- Libraries: Kelly-Windows-Data-v3 `DataFolderWriter`, `DataDirectory`, `DataManifest`, `DataManifestFile`, `DataWriteResult`, `RecordMapper`, `ProgressReportingDataReader`; Kelly-Windows-Data-Csv `CsvDataWriter`; Kelly-Windows-Data-SqlServer `SqlServerCommandReader`, `WriteTimeout`; Kelly-Domain `ProductCode`; Kelly-Windows-v3 `FileLoggerFactory`; the commit logs of all eight library repositories since the pinned versions.
- Database: VCS-Database-Content-Schema `Product.sql`, `Component.sql`, `LinkerCategoryTypeAndCategory.sql`, the four ITM Product Importer procedures and table types, `USP_Table_Product_ReadAll`, `USP_FabricationPartCustomData_SelectAll`, `USP_CustomDataUpdater_SelectAll_v20260811` (first 60 lines); VCS-Database-General-Schema `LinkerExternalParameterDefinitionsToCategories.sql`, `BuiltInCategoryMeta.sql`; both project files' isolation and compatibility settings.
- Known items: the open-issues list, the QA review, and `Planning\Databases` by search for the export sources.

**Not read:**

- `README.md`; `SPECIFICATION.md` and `Changelog.md` beyond the searched passages.
- `ExcelDataExporter` and `SqliteDataExporter` beyond how they commit their file; the exporter's `Choices` types; `LookupFieldViewModel`; the Category Type Linker's `LinkerCatalog`; view code-behind other than `MainWindow`; the uncommitted Parameter Category Linker view files (work in progress, as instructed).
- The installer project and `installer/Staging/appsettings.json`.
- The tests, except by search to confirm three gaps (finding 3, the record comparison, the manifest lists).
- Kelly-Windows-Data-Json, -Sqlite and -Excel writers; `SqlServerSnapshot`, `SqlServerService`, `DatabaseServiceBase`; Kelly-Domain `SizeSyntax`, `ItemPathKey`, `ProductIndexRules`; Kelly-Windows-v3 apart from `FileLoggerFactory`.
- `dbo.vProd_ComponentsAndLookups`, the General procedures' bodies, the Component trigger's three procedures (known, [KWDSS-57](https://linear.app/jhkelly-ktr/issue/KWDSS-57)), and every database object the application does not use.
- Nothing was measured: all timings quoted are the ones given in the brief.
