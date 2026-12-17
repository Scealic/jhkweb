# Layer moves - 2026-12-11: after action report

This run covered Virtual Construction Data Manager and the packages it pins. The moves went bottom-up through four stages:

- An analysis agent proposed each move, and an adversarial reviewer challenged it.
- Whole-file moves into a package were compile-probed.
- Each move was implemented test-first, built and committed as one package.
- The audit below checked the result.

Linear project: [Layer Moves 2026-12-11](https://linear.app/jhkelly-ktr/project/layer-moves-2026-12-11-16865a657daf), Completed.

## What was planned

The analysis covered six scopes, 292 files in all: data and formats, the app, Common, the Component Editor, the products tools, and SQL Data Exporter. Sixteen agents proposed 80 moves. Review kept 29: 17 as proposed and 12 modified. The other 51 were rejected.

At the plan, Chris made three decisions:

- **Deferred:** #1 and #2, the `MinimalXlsxWriter` and `XlsxSheet` move into the Excel library. It breaks Kelly-Windows and reaches the Revit chain, so it is filed as KW3-86.
- **CSV quoting:** #6 and #7 became one Kelly-Windows member with an edge-space parameter.
- **Product Code sort:** #9 became a fix, not a move: "it should be using Kelly-Domain's ProductCode struct."

That gave eight packages: three package layers and five Data Manager commits.

## What happened

| Repository | Run commits | Package | NUnit tests after the run |
|---|---|---|---|
| Kelly-Windows-Data-Excel | `bc5c232`, `1fd8df7` | `1.26.1211.1406` | 178 per configuration (Net481, Net80, Net100) |
| Kelly-Windows-v3 | `e31482d`, `65440a3` | `3.26.1211.1407` | 1,187 per configuration |
| Kelly-Domain | `d7868c2`, `1419b41` | `1.26.1211.1410` | 2,436 per configuration |
| Virtual-Construction-Data-Manager | `34dc0a6` … `122106b` (5) | not a package (Debug and Release built, 0 errors) | 1,536 after P4a → 1,674 after P4e, all passing (Debug) |

| Package | Linear | Moves | Status | Commit |
|---|---|---|---|---|
| P1a-excel | [KWDE-8](https://linear.app/jhkelly-ktr/issue/KWDE-8) | #3, #4 | Done | `bc5c232` |
| P2a-windows-text | [KW3-85](https://linear.app/jhkelly-ktr/issue/KW3-85) | #5, #6/#7 | Done | `e31482d` |
| P3a-domain-products | [KD-146](https://linear.app/jhkelly-ktr/issue/KD-146) | #8, #10 | Done | `d7868c2` |
| P4a-common | [VCDM-95](https://linear.app/jhkelly-ktr/issue/VCDM-95) | #11 to #19, source half of #5 | Done | `34dc0a6` |
| P4b-component-editor | [VCDM-96](https://linear.app/jhkelly-ktr/issue/VCDM-96) | #20 to #26, #29, source halves of #6 and #8 | Done | `73d241d` |
| P4c-products | [IPI-126](https://linear.app/jhkelly-ktr/issue/IPI-126) | source halves of #7 and #10 | Done | `5f521b1` |
| P4d-exporter | [SDE-34](https://linear.app/jhkelly-ktr/issue/SDE-34) | #27, #28, source halves of #3, #4 and #11 | Done | `6c56396` |
| P4e-products-fix | [IPI-127](https://linear.app/jhkelly-ktr/issue/IPI-127) | #9 (fix) | Done | `122106b` |

- 29 moves planned: 26 done, 1 turned into a fix and done (#9), 2 deferred (#1, #2), 0 partial, 0 skipped.
- Every package built with 0 errors in each of its configurations.
- The rules held (`check-rules.pl`, before and after):
  - no lower layer gained a reference to a higher one;
  - every namespace matches its folder;
  - the one hit, in `JsonDataDirectory.cs`, was there at the baseline;
  - every type the run added is in its own file.
- The old copies are gone from the Data Manager (checked by search and by guard tests).
- Pins in the Data Manager:
  - Excel `1.26.1211.1406`, Kelly.Windows `3.26.1211.1407`, Kelly.Domain `1.26.1211.1410`.
  - Csv and Json stay at `1.26.1203.1024` and `1.26.1203.1025`.

## What moved, by layer

### Into Kelly-Windows-Data-Excel
- `ExcelSheetNames.Unique` and `ExcelSheetNames.Part`, and `ExcelFormat.FitCellValue`, from SQL Data Exporter's `ExcelDataExporter` (#3, #4). The exporter's copies are deleted, and its output is byte-identical.

### Into Kelly-Windows
- `ExceptionExtensions.ChainText` (`Kelly.Windows.Common`), from Common's `DevelopmentResetPreparation.Reason` (#5).
- `CsvFieldText.Field(value, quoteEdgeSpaces)` (`Kelly.Windows.Text`), replacing the Component Editor's `ProductCsv.Cell` and ITM Product Importer's `ItmProductImporterCsvExport.Field` (#6, #7).

### Into Kelly-Domain
- `ProductIndexRules.FreeIndexes`, from `ComponentWriterBase.ParkMovedProductsAsync` (#8).
- `SizeSyntax.HasDoubleQuote`, beside the existing `FitsColumn`, from the ITM Product Importer planner and plan (#10).

### Within Virtual Construction Data Manager
- **Common** has a new `JsonFileStore<T>`. It is used by `WindowPlacementStore` and by SQL Data Exporter's choices store (#11).
- **Common's matching and ITM file types moved to the tools that use them:**
  - the ITM file types went to ITM Product Importer `Files` (#12 to #14);
  - the comparison types went to Product Sizes `Comparison` (#15 to #18); Common's `Matching` folder is gone;
  - `IFolderDialogService` went to SQL Data Exporter (#19).
- **Component Editor:** the view model and view keep only presentation (#20 to #26, #29). New types took over the rules:
  - `ComponentChangeSet`, the save set and dirty check;
  - `ProductRowCheck.InvalidRowsMessage`;
  - `ComponentSearchQuery`;
  - `ComponentSharingText`.

  `LookupCascade` gained `FindMatch` and `Narrow`.
- **SQL Data Exporter:**
  - `PartialExportCheck.MissingCount` holds the partial-export count (#27).
  - `ExportDefinition.Matches` holds the search rule (#28).

## Not done

### Partial
None.
### Skipped
None.
### Dropped (by the user, at the plan)
None. #9 changed from a move into a fix (P4e).
### Deferred
- #1, #2, `MinimalXlsxWriter` and `XlsxSheet` into the Excel library: [KW3-86](https://linear.app/jhkelly-ktr/issue/KW3-86), Backlog, taken out of the project. The move breaks Kelly-Windows, and Kelly-Revit-Logic-v5's `ScheduleExportService`, Kelly-Revit-UI and the add-in would need repinning, plus an in-Revit check of schedule export.

## Behaviour you may notice

- **ITM Product Importer sort and grouping** ([IPI-127](https://linear.app/jhkelly-ktr/issue/IPI-127), on purpose):
  - Codes that `ProductCode` rejects now sort last and group under "No Component Id": `0-001`, `1234567890-001`, `1-1234567890`, `8650-001x`, `8650-001-002`, `8650-abc`.
  - A code with surrounding spaces, ` 8650-001 `, now sorts as `8650-001`.
  - The planner's component checks (a component in more than one ITM file, the component filters) leave out the rejected codes.
- **SQL Data Exporter:** a sheet definition with no name now throws `ArgumentException` instead of `NullReferenceException`. Names are never null in practice.
- **Kelly-Windows on Net481:** `ChainText` shows the `AggregateException` message the framework gives, without the inner messages. The Data Manager runs on .NET 10, where nothing changes.

## Bugs found and deliberately NOT fixed

### Low
- [CDED-48](https://linear.app/jhkelly-ktr/issue/CDED-48): the Component Editor's product export (`ProductCsv.Cell`) doesn't quote a value with a leading or trailing space, while ITM Product Importer's export does. A test in `ProductCsvTests` pins the current behaviour.
- The plan's note for #25 (rows deleted with the Delete key never unsubscribed from change tracking) was not a bug. The code unsubscribes them, and a new test shows it.

## What went well

- The adversarial review caught conditions the finders had left out. For example, #27's `!IsTable` check is now kept, and is tested.
- Every source half checked that the package members give the same output as the old copies before deleting them. No exported file changed.
- Sequential implementer agents, one commit per package, worked well in a repository where other sessions were committing at the same time. No other session's file was swept into a commit.

## What went wrong

- **The implementation workflow couldn't drive the Data Manager.** `layer-moves.workflow.js` has no build or pin keys for the Data Manager's projects, and would pack every step. The packages ran as hand-orchestrated agents instead. Cost: none in rework, but more orchestration turns.
- **`Kelly.Windows.Data.Csv` and `.Json` `1.26.1203.1258` are bad packages.** They were built against the Major Version 4 core `2.26.1203.1257`, so the Data Manager kept the earlier pins. The bad packages are still in `C:\Repo\NugetPackages`.
- **A lingering .NET Host locked the test logger DLL (MSB3021).** Fixed by setting `MSBUILDDISABLENODEREUSE=1` on every build.
- **The Workflow tool refused a `scriptPath` in the skills folder.** The script was copied into the working folder, run from there, then deleted. This is noted in the context file.
- **Other sessions committed in the same repositories during the run:**
  - the key and history sweep, f3fb03d, 9882fbe and 835fb92;
  - the brand-colour work, VCDM-93 and VCDM-94;
  - KW3-60, after the run, which re-packed Kelly.Windows and Kelly.Domain;
  - reformatting.

  Agents rechecked `git status` before each commit, and nothing collided.

## What to change next time

- Give the data-manager `project.json` build and pin keys for the Data Manager (`kbuild.sh datamanager`), so `layer-moves.workflow.js` can drive it. A Data Manager step must not pack. Not done in this run: it needs a workflow change, which should be tested on a smaller run.
- The Workflow `scriptPath` note has been added to the context file.

## Things to check

- The ITM Product Importer grid order on a real CSV: the codes listed above now sort last.
- Remove or mark the bad `Kelly.Windows.Data.Csv` and `.Json` `1.26.1203.1258` packages in `C:\Repo\NugetPackages`, so that a repin does not pick them up.
- The Data Manager pins Kelly.Windows `3.26.1211.1407` and Kelly.Domain `1.26.1211.1410`. Since then, KW3-60 packed `3.26.1211.1438` and `1.26.1211.1444`; repin when the shared WPF style dictionaries are wanted.

## Next

Push the Data Manager's last commit (`122106b`) when ready. The packages and the other Data Manager commits are already on `origin/develop`.
