# Layer moves 2026-12-03: after action report

Virtual-Construction-Data-Manager and the packages it pins. Plan: `LAYER-MOVES-PLAN-2026-12-03.md`. Linear project: [Layer Moves 2026-12-03](https://linear.app/jhkelly-ktr/project/layer-moves-2026-12-03-cdae0144e263).

## Result

All 38 confirmed moves are done; the audit checked each against the code. Every target member exists and is tested; every source copy is deleted and its callers use the package member; no second implementation is left.

| Package | Repository | Commits | Version | Linear |
|---|---|---|---|---|
| P1a | Kelly-Windows-Data-v3 | 9681a7e, 7eeb27a, 26ef248 | 3.26.1203.1002 | [KWD3-26](https://linear.app/jhkelly-ktr/issue/KWD3-26) Done |
| P1b | Kelly-Windows-Data-SqlServer | e578019, 80d8eec, 8a342bb, 873b372 | 1.26.1203.1027 | [KWDSS-40](https://linear.app/jhkelly-ktr/issue/KWDSS-40) Done |
| P1c | Kelly-Windows-Data-Sqlite | 6eaab3c, d1da66e, 3f6591b | 1.26.1203.1025 | [KWDSL-4](https://linear.app/jhkelly-ktr/issue/KWDSL-4) Done |
| P1d | Kelly-Windows-Data-Excel | b6d803e, 53e7151 | 1.26.1203.1024 | [KWDE-7](https://linear.app/jhkelly-ktr/issue/KWDE-7) Done |
| P1e | Kelly-Windows-Data-Json | feb3150, f32533b, 612d48a, a274690 | 1.26.1203.1025 | [KWDJ-9](https://linear.app/jhkelly-ktr/issue/KWDJ-9) Done |
| P1f | Kelly-Windows-Data-Csv | 3039aef, 10d2f9d | 1.26.1203.1024 | [KWDC-8](https://linear.app/jhkelly-ktr/issue/KWDC-8) Done |
| P2a | Kelly-Windows-v3 | 9ff9c32, c8e0950, 4d65330, d5e5fa2 | 3.26.1203.1028 | [KW3-79](https://linear.app/jhkelly-ktr/issue/KW3-79) Done |
| P3a | Kelly-Domain | ece56ba, 98ecdcf, d075b71, 280cbb7 | 1.26.1203.1033 | [KD-133](https://linear.app/jhkelly-ktr/issue/KD-133) Done |
| P4a | Virtual-Construction-Data-Manager | 6d02046, ad7c658 | not a package | [SDE-32](https://linear.app/jhkelly-ktr/issue/SDE-32) Done |
| P4b | Virtual-Construction-Data-Manager | 821caf3, ad7c658 | not a package | [PSU-121](https://linear.app/jhkelly-ktr/issue/PSU-121) Done |
| P4c | Virtual-Construction-Data-Manager | 78d1b8e, ad7c658 | not a package | [VCDM-82](https://linear.app/jhkelly-ktr/issue/VCDM-82) Done |

## Checks

- Every package built and passed its tests in Net481, Net80 and Net100 before it was packed.
- The Data Manager pins every package above, plus a direct `Kelly.Windows.Net100` reference in Common (the user's decision). It builds in Debug, Release and Installer with 0 errors, and 1,492 tests pass, including the exporter tests and `FormatLibrariesTests`, so no exported file changed.
- `check-rules.pl`: nothing new. The one section 2 hit is the known exception message in `JsonDataDirectory`. The view and view model files in the packages went from 18 to 12 (only the known `ProgressView` remains allowed), and the word "Revit" in the Revit-free layers from 120 to 113.
- Nothing is pushed and nothing from the run is uncommitted. Not done: no install of the Data Manager, no run against a database, and the Revit chain (Kelly-Revit-Logic-v5 and above) is not repinned to the new Kelly-Domain or Kelly-Windows.

## What happened on the way

- **The Data Manager was split during the run.** At 10:19 the maintainer started splitting `VirtualConstructionDataManager.Core` into Common plus one project per tool (VCDM-86, VCDM-87). The user chose to wait. The run paused after the packages, and the three Data Manager specs were rewritten for the new layout once the split was committed (aa68d79).
- **The resume re-ran the package layers.** Resuming the workflow with the pause added reused only the first 10 results: the parallel step reorders its calls, so the cache stopped matching. Every format library, Kelly-Windows and Kelly-Domain was reviewed, fixed and packed a second time. There were no duplicate move commits, and the second review found three more small defects. The cost was repeated work and a second set of packages. Lesson: to change a running parallel workflow, start a new script for the remaining steps instead of resuming.
- **Kelly-Domain 1.26.1203.1033 also carries KTR5-4970**, committed by another session at 10:01.
- **Review fixes worth knowing:** `TryParseWholeNumber` keeps the original null behaviour; `SqliteDatabaseFileWriter` checks its path first; the Data Manager's compiled-code guard tests now walk the IL one operation at a time instead of byte by byte, which could have given false results.

## Bugs and follow-ups (Backlog)

- [KWD3-27](https://linear.app/jhkelly-ktr/issue/KWD3-27): `DataManifest.RowCountsByName` throws on a manifest entry with no file name, and the throw escapes the exporter's folder refresh. Characterized by a test, not fixed.
- [KWD3-28](https://linear.app/jhkelly-ktr/issue/KWD3-28): `Data.Tests.csproj` pins old Csv and Json packages (NU1603).
- Filed at the plan, still open: [VCDM-83](https://linear.app/jhkelly-ktr/issue/VCDM-83), [VCDM-84](https://linear.app/jhkelly-ktr/issue/VCDM-84), [PSU-122](https://linear.app/jhkelly-ktr/issue/PSU-122).
- Behaviour edges accepted in the moves, all for inputs that can't happen in practice: a null name now throws `ArgumentNullException` where it threw `NullReferenceException` (`SqlTableCatalog.CountQuery`, `AppSettings.ServerHostName`, the snapshot SQL builders), and a folder path containing a NUL character now reads as "can't be read".
- The skill context for this project (`data-manager/project.json` and `scopes.json`) still describes one Core project; `project.json` now points the Core layer at Common. The tool projects need their own entries before the next run.
