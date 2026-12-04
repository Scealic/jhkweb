# Linear issue splits, 2026-12-04

Split review (`linear-issue-split-review`) of every open issue in the Kelly teams, sub-teams included; Hasa skipped. Parents that already have open sub-issues were skipped and their sub-issues reviewed. Nothing has been changed in Linear yet: this is the proposal.

## Summary

| Team | Open issues reviewed | Fine | Split | Unclear | New issues proposed | Existing issues to link |
|---|---|---|---|---|---|---|
| KTR5 | 286 | 280 | 3 | 3 | 9 | 0 |
| KTR4 / KTRL4 | 60 | 56 | 4 | 0 | 10 | 1 ([KTR4-24](https://linear.app/jhkelly-ktr/issue/KTR4-24) pieces block [KTR4-25](https://linear.app/jhkelly-ktr/issue/KTR4-25) pieces) |
| KTRL5 / KTRUI | 90 | 88 | 2 | 0 | 6 | 0 |
| KD / KW3 / KWD3 / KW2 / KWD2 | 84 | 81 | 0 | 3 | 0 | 0 |
| KWDC / KWDJ / KWDSS / KWDSL / KWDE | 32 | 32 | 0 | 0 | 0 | 0 |
| VCDM / PSU / SDE / CDED / CDEB / CDEC | 44 | 44 | 0 | 0 | 0 | 0 |
| **Total** | **596** | **581** | **9** | **6** | **25** | **1** |

KTR5's count includes parents and sub-issues screened out rather than rated. KWDSL, KWDE, CDED, CDEB and CDEC have no open issues.

## Split issues

### [KTR5-4581](https://linear.app/jhkelly-ktr/issue/KTR5-4581): Tool to recover OperationService logs (.json, .jsonl), 8 points

Signals: crosses layers (the reader in Kelly-Revit-Logic-v5, the command in `modules/Trade.Developer`), two deliverables. Shape: sub-issues. Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KTRL5 | `OperationService` logs: read `.jsonl` and older `.json` logs into `OperationServiceLogRecord` lists | 4 | sub-issue, blocks 2 | A reader for both log formats, beside `OperationService.cs` and `OperationServiceLogRecord.cs` in `src/Operations`, with tests in `test/Revit.Logic.RevitTests/Operations` |
| 2 | KTR5 | Developer tab: Operation Service log viewer with grid and CSV export | 4 | sub-issue, needs 1 packed and repinned | Command, window and view model in `modules/Trade.Developer` that show the operations and export them to CSV |

### [KTR5-4525](https://linear.app/jhkelly-ktr/issue/KTR5-4525): Element services: commands call only `ProcessSelected`; updaters only `ProcessElements`, 4 points

Signals: crosses layers (Kelly-Revit-Logic-v5 `src/Updaters/ElementServices` and an add-in contract test), three independent "Done when" points. Shape: sub-issues. Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KTRL5 | `SystemUpdaterElementService` and `ServiceOfFabricationPartElementService`: own `ProcessSelected` | 2 | sub-issue, blocks 3 | A command path of their own instead of falling back to `ProcessElements`, or a recorded decision that it matches the updater |
| 2 | KTRL5 | `ModuleNumberElementService`: move it out of the `Updaters.ElementServices` namespace | 1 | sub-issue, blocks 3 | Namespace matches its use; callers in `modules/Trade.All` and `SharedHelperSwitchTests` follow |
| 3 | KTR5 | Contract test: add-in code never calls `ElementService.ProcessElements` directly | 2 | sub-issue, needs 1 and 2 packed and repinned | A test in `test/Tests.Revit` that fails on a direct call, with `WeldLocationService` as the documented exception |

### [KTR5-3794](https://linear.app/jhkelly-ktr/issue/KTR5-3794): Module Creator: optionally create the module's views, filters and sheet, 8 points

Signals: three deliverables (filters, view, sheet), crosses layers (creation code in Kelly-Revit-Logic-v5, option in `modules/Trade.All/Commands/Spools/ModuleCreator`). Shape: sub-issues. Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KTRL5 | Module filters: create the Module and Module Group view filters for a module number | 2 | sub-issue, blocks 4 | Filters named after the module number |
| 2 | KTRL5 | Module view: create a view that shows only one module | 4 | sub-issue, blocks 4 | A view with the module filters and a view template applied (`src/Views`) |
| 3 | KTRL5 | Module sheet: create a sheet that holds the module view | 2 | sub-issue, blocks 4 | A sheet with the title block and the module view placed |
| 4 | KTR5 | Module Creator: option to create the filters, view and sheet with the module | 2 | sub-issue, needs 1 to 3 packed and repinned | A check box in the window (`ModuleCreatorViewModel`, `ModuleCreatorSettings`); off creates nothing extra |

### [KTR4-3](https://linear.app/jhkelly-ktr/issue/KTR4-3): Move the feet-and-inches check into Kelly-Windows-v2 ConstructionServices, 8 points

Signals: crosses layers (Kelly-Windows-v2, then Kelly-Revit-v4), estimate 8. Shape: sub-issues. Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KW2 | `ConstructionServices.TryConvertFractionToInches`, with the shared `CleanFraction` | 4 | sub-issue, blocks 3 | Add `TryConvertFractionToInches` (digit required, `FormatException` and `OverflowException` handled), make `ConvertFractionToDecimalFeet` use it, drop the private `CleanFraction` for `StringExtensions.CleanFraction`, with tests |
| ~~2~~ | ~~KTRL4~~ | ~~Repin Kelly-Revit-Logic-v4 on the new Kelly-Windows-v2 package~~ | ~~1~~ | dropped (question 1) | The repin goes inside pieces 1 and 3 |
| 3 | KTR4 | Racker: use `TryConvertFractionToInches` in `TryParseDesiredElevation` | 2 | sub-issue, needs 1 packed and repinned | Replace the copied pattern check and `CleanFraction` call in `ViciousInstanceElevationAssignViewModel` |

### [KTR4-24](https://linear.app/jhkelly-ktr/issue/KTR4-24): Add the brand colors once as named colors and brushes, 8 points

Signals: crosses layers (Kelly-Windows-v2, then Kelly-Revit-v4), estimate 8. Shape: sub-issues (KTR4-24 stays a sub-issue of [KTR4-2](https://linear.app/jhkelly-ktr/issue/KTR4-2)). Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KW2 | Brand colors as named colors and brushes beside `QualityCheckColors` | 4 | sub-issue, blocks 2 and the [KTR4-25](https://linear.app/jhkelly-ktr/issue/KTR4-25) pieces | Revit-free named colors and brushes with tests; pack |
| 2 | KTR4 | Brand color resource dictionary merged into the application resources | 4 | sub-issue, needs 1 packed and repinned | A resource dictionary of the brand brushes in `src/Application`, merged into the application resources |

### [KTR4-25](https://linear.app/jhkelly-ktr/issue/KTR4-25): Replace the off-palette colors in the views and converters, 8 points

Signals: crosses layers (Kelly-Windows-v2 converters, then Kelly-Revit-v4 views), two deliverables, estimate 8. Shape: sub-issues (KTR4-25 stays a sub-issue of KTR4-2). Original keeps: parent only. Both pieces are Blocked By the KW2 piece of KTR4-24.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KW2 | Color converters: replace `IndianRed`, `Ivory` and `Beige` with the named brand colors | 4 | sub-issue, blocks 2 | The seven `IValueConverter` color converters in `src/IValueConverter/` and `ColorConverterTests`; pack |
| 2 | KTR4 | Views: replace the off-palette hex colors with brand brushes | 4 | sub-issue, needs 1 packed and repinned | `AssignerContext.xaml`, `AssignerDockablePanel.xaml`, `LayoutPointToCommaSeparatedValueFileExportView.xaml`, `SpoolCreateView.xaml`, `WindowMockupView.xaml` |

### [KTR4-68](https://linear.app/jhkelly-ktr/issue/KTR4-68): Vicious commands, Arranger, Spool Sheet Open: scope collector and refactor notes, 8 points

Signals: three independent deliverables, a sweep over many commands (6 "Implement Scope Collector Class" notes and 6 "All Vicious Commands should be refactored" notes, confirmed in the code), estimate 8. Shape: sub-issues (KTR4-68 stays a sub-issue of [KTR4-18](https://linear.app/jhkelly-ktr/issue/KTR4-18)). Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KTR4 | Shared scope collector for Arranger, Disconnect, Level Assign, Rotate Move and Spool Sheet Open | 4 | sub-issue, blocks 2 | One scope collector class used at the six marked sites; the six notes removed |
| 2 | KTR4 | Vicious commands: refactor the six commands to the common command pattern | 4 | sub-issue | Disconnect, Hanger Place, Level Assign, Point to Pipe, Racker, Rotate Move; the six notes removed |
| 3 | KTR4 | Point to Pipe: handle exceptions properly and decide its JSON settings file | 2 | sub-issue | The two catch notes and the settings-file note handled and removed; check overlap with [KTR4-38](https://linear.app/jhkelly-ktr/issue/KTR4-38) and [KTR4-39](https://linear.app/jhkelly-ktr/issue/KTR4-39) |

### [KTRL5-91](https://linear.app/jhkelly-ktr/issue/KTRL5-91): Updater configurations: review all auto and manual updaters and their dependencies, 8 points

Signals: five independent deliverables over a large area (19 auto and 14 manual configurations, element services, data models). Shape: sub-issues. Original keeps: parent only.

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KTRL5 | Updaters: table of every configuration with order, trigger, filter, duty, reads and writes | 2 | sub-issue, blocks 2 | One row per updater (deliverable 1 of the issue), written to `Planning/Features` |
| 2 | KTRL5 | Updaters: map which updater writes what another reads, and list the overlaps | 4 | sub-issue, blocks 3 and 4 | Dependency map and overlap list (deliverables 2 and 3), the Weld trigger filter included |
| 3 | KTRL5 | Updaters: decide merge, refine or delete for each overlap found | 2 | sub-issue | Decisions recorded and new issues filed for the findings (deliverable 4) |
| 4 | KTRL5 | Updaters: in-Revit 2024 check that a pipe with weld, valve and hanger fills every parameter | 2 | sub-issue | Deliverable 5, on the Kelly test model in `RevitTestModels\2024`; type Verify |

### [KTRUI-26](https://linear.app/jhkelly-ktr/issue/KTRUI-26): RibbonHost static locator; RibbonExtensions bypasses UserPrompt, 4 points

Signals: two independent findings; removing the locator reaches the add-in. Shape: mixed. Original keeps: `RibbonExtensions`: show its two dialogs through `UserPrompt`, 1 point (stays a sub-issue of [KTR5-4751](https://linear.app/jhkelly-ktr/issue/KTR5-4751)).

| # | Team | Title | Est. | Relation | Goal |
|---|---|---|---|---|---|
| 1 | KTRUI | Ribbon: pass `UIControlledApplication` in place of the `RibbonHost` static locator | 4 | related to KTRUI-26, blocks 2 | Replace the `RibbonHost.UiControlledApplication` reads in `IRibbonModule`, `RibbonComboBox` and `RibbonExtensions`, with their tests |
| 2 | KTR5 | Ribbon modules: pass the application to the ribbon helpers | 2 | related to KTRUI-26, needs 1 packed and repinned | Switch `App.cs`, `RibbonService` and the module ribbon code to the new signatures |

## Unclear

Run these through `linear-issue-information-review` first.

| Key | Title | Why |
|---|---|---|
| [KTR5-4778](https://linear.app/jhkelly-ktr/issue/KTR5-4778) | This will be the driving force for code moving forward. | A link to a talk on spec-driven development and integration testing; no deliverable to size |
| [KTR5-2967](https://linear.app/jhkelly-ktr/issue/KTR5-2967) | Validation: move tools that validate through IValueConverters to property validation | The tools are not listed yet; only two files in `modules` mention `IValueConverter`, so it may be small or mostly done. Split one per tool once listed |
| [KTR5-4582](https://linear.app/jhkelly-ktr/issue/KTR5-4582) | Refactor the application services if needed | One line, no named types or goal |
| [KD-52](https://linear.app/jhkelly-ktr/issue/KD-52) | Infrastructure in the domain: USP_ names, SqlServerService, file reads | The `SqlServerService` uses are gone and `USP_` remains only in XML docs; what is left is the file reads in `Pcf/PcfFileReader.cs` and `Pcf/PointToPipeSettings.cs`. Rewrite and lower the estimate rather than split |
| [KW3-20](https://linear.app/jhkelly-ktr/issue/KW3-20) | Progress reporting: rename LoopBegin/LoopEnd/LoopSkipped and move callers to Track | The names are gone from every v5 `src`; only test names in `Kelly-Windows-v3/tests/Wpf/WpfTests.cs` and the v4 repositories keep them. Close or narrow |
| [KD-121](https://linear.app/jhkelly-ktr/issue/KD-121) | `DataFileService`: move into Kelly-Domain (deferred) | Looks like a duplicate of [KD-102](https://linear.app/jhkelly-ktr/issue/KD-102) |

Also noted, not a split: [KTR5-4979](https://linear.app/jhkelly-ktr/issue/KTR5-4979) (progress window, linked exporter) is a subset of [KTR5-4978](https://linear.app/jhkelly-ktr/issue/KTR5-4978); merge it or make it a sub-issue. [KW3-50](https://linear.app/jhkelly-ktr/issue/KW3-50) (`GetService<T>` rename) was left whole as a rename with its callers, though it touches about 45 sites in three repositories; its "about 100 in every layer" is out of date.

## Questions, answered 2026-12-04

1. KTR4-3: a separate KTRL4 repin issue? **No**: the repin goes inside the pieces; piece 2 is dropped, so KTR4-3 gets two pieces (KW2 blocks KTR4).
2. KTR4-25: wait for the status color decision in [KTR4-26](https://linear.app/jhkelly-ktr/issue/KTR4-26)? **Yes**: both pieces are also Blocked By KTR4-26.
3. KTR4-68: pieces 1 and 2 touch the same commands. **Two issues, in order**: piece 1 blocks piece 2.
4. KTRL5-91: split even though [KTRL5-80](https://linear.app/jhkelly-ktr/issue/KTRL5-80) to -88 are closed? **Yes, four pieces**; the decisions piece covers new findings only.
5. KTRUI-26: remove the static locator? **Yes, split as proposed.**
6. KTR5-4525: does the System and Service command path match the updater's? **Undecided**: piece 1 stays as written (own path, or record the decision).
7. KTR5-3794: which views? **Left open** in the view piece; sizes stay 4 and 2.

With answer 1 the total of new issues is 24.

## Applied 2026-12-04

All nine splits applied as approved, with the answers above. 24 new issues, all Backlog, assigned to the maintainer; no call was refused. Parents lost their estimate and got a "Split on 2026-12-04" line; KTRUI-26 was narrowed instead.

| Original | New issues | Order (Blocks) |
|---|---|---|
| [KTR5-4581](https://linear.app/jhkelly-ktr/issue/KTR5-4581) | [KTRL5-233](https://linear.app/jhkelly-ktr/issue/KTRL5-233), [KTR5-4981](https://linear.app/jhkelly-ktr/issue/KTR5-4981) | KTRL5-233 → KTR5-4981 |
| [KTR5-4525](https://linear.app/jhkelly-ktr/issue/KTR5-4525) | [KTRL5-234](https://linear.app/jhkelly-ktr/issue/KTRL5-234), [KTRL5-235](https://linear.app/jhkelly-ktr/issue/KTRL5-235), [KTR5-4982](https://linear.app/jhkelly-ktr/issue/KTR5-4982) | KTRL5-234, KTRL5-235 → KTR5-4982 |
| [KTR5-3794](https://linear.app/jhkelly-ktr/issue/KTR5-3794) | [KTRL5-236](https://linear.app/jhkelly-ktr/issue/KTRL5-236), [KTRL5-237](https://linear.app/jhkelly-ktr/issue/KTRL5-237), [KTRL5-238](https://linear.app/jhkelly-ktr/issue/KTRL5-238), [KTR5-4983](https://linear.app/jhkelly-ktr/issue/KTR5-4983) | KTRL5-236 → KTRL5-237 → KTRL5-238; all three → KTR5-4983 |
| [KTR4-3](https://linear.app/jhkelly-ktr/issue/KTR4-3) | [KW2-2](https://linear.app/jhkelly-ktr/issue/KW2-2), [KTR4-87](https://linear.app/jhkelly-ktr/issue/KTR4-87) | KW2-2 → KTR4-87 |
| [KTR4-24](https://linear.app/jhkelly-ktr/issue/KTR4-24) | [KW2-3](https://linear.app/jhkelly-ktr/issue/KW2-3), [KTR4-88](https://linear.app/jhkelly-ktr/issue/KTR4-88) | KW2-3 → KTR4-88, KW2-4, KTR4-89 |
| [KTR4-25](https://linear.app/jhkelly-ktr/issue/KTR4-25) | [KW2-4](https://linear.app/jhkelly-ktr/issue/KW2-4), [KTR4-89](https://linear.app/jhkelly-ktr/issue/KTR4-89) | KTR4-26 → KW2-4 → KTR4-89; KTR4-26 → KTR4-89 |
| [KTR4-68](https://linear.app/jhkelly-ktr/issue/KTR4-68) | [KTR4-90](https://linear.app/jhkelly-ktr/issue/KTR4-90), [KTR4-91](https://linear.app/jhkelly-ktr/issue/KTR4-91), [KTR4-92](https://linear.app/jhkelly-ktr/issue/KTR4-92) | KTR4-90 → KTR4-91; KTR4-92 Related to KTR4-38, KTR4-39 |
| [KTRL5-91](https://linear.app/jhkelly-ktr/issue/KTRL5-91) | [KTRL5-239](https://linear.app/jhkelly-ktr/issue/KTRL5-239), [KTRL5-240](https://linear.app/jhkelly-ktr/issue/KTRL5-240), [KTRL5-241](https://linear.app/jhkelly-ktr/issue/KTRL5-241), [KTRL5-242](https://linear.app/jhkelly-ktr/issue/KTRL5-242) | KTRL5-239 → KTRL5-240 → KTRL5-241, KTRL5-242 |
| [KTRUI-26](https://linear.app/jhkelly-ktr/issue/KTRUI-26) (narrowed to the `UserPrompt` piece, 1 point) | [KTRUI-61](https://linear.app/jhkelly-ktr/issue/KTRUI-61), [KTR5-4984](https://linear.app/jhkelly-ktr/issue/KTR5-4984) (both Related) | KTRUI-61 → KTR5-4984 |

Type labels differing from the original: KW2-3 and KTR4-88 are Add (KTR4-24 is Change); KTRL5-239, -240 and -242 are Verify (KTRL5-91 is Change). The KTRL5-236 to -238 pieces carry "Views and graphics" (KTR5-3794 has "Modeling and geometry").
