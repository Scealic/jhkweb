# Major Version 5 over-fragmentation check, second pass, 2026-12-14

A second, deeper check of the six Major Version 5 layer repositories (Kelly-Windows-Data-v3, Kelly-Windows-v3, Kelly-Domain, Kelly-Revit-Logic-v5, Kelly-Revit-UI, Kelly-Revit-v5), made on Claude Fable 5.2 after the first report of the same day (`FRAGMENTATION-2026-12-14.md`). It re-verifies the first report, then looks for what its structural scan could not see: one rule or one workflow split across members, transactions and layers. No source, project or test file was changed, nothing was built and Revit was not started. The Linear issues filed and amended afterwards, on the maintainer's decision, are listed in section D.

## Method

1. Every finding and every "judged justified" item of the first report was opened in the code as it stands (Kelly-Revit-Logic-v5 at commit `25ab18a`, Kelly-Revit-v5 at commit `fd710322`, with another session's uncommitted edits in `DuctRunItemNumberSetCommand.cs` and `ViciousFileBasedSystemPipePlaceTools.cs`), and its callers were counted with a text search across the `src` and `modules` folders of all six repositories.
2. Eight read-only Sonnet subagents returned candidate lists: one for each of Kelly-Windows-Data-v3, Kelly-Windows-v3, Kelly-Domain and Kelly-Revit-UI, and two each for Kelly-Revit-Logic-v5 and Kelly-Revit-v5 (one for transactions and workflows, one for split rules and near-twin members).
3. Every candidate kept below was then opened by hand. Candidates that were not opened, or that are only repetition with no difference in behaviour, are listed at the end as not kept.
4. Left out on purpose: the one-type-per-file rule, code in the wrong layer, dead code, and culture or locale handling.

What "verified" means here: read in the source. No failure scenario below was run in Revit; each is derived from the code.

## Verdict

The first report is accurate about what it looked at: of its 30 separate claims, 20 hold, 8 hold in part, 1 does not hold and 1 is already fixed. Its weakness is its lens. Tiny types and forwarders are the cheap kind of fragmentation: they cost reading time. The kind that produces bugs is a rule stated more than once, and the first report found none of those. The clearest case sits inside its own finding 2: the "Assigner context descriptor" it proposes already exists (`AssignerContexts`, used by the dockable pane), and the ribbon commands state the same rules a second time, differently. Four of the 17 findings below come from that one duplication.

## A. The first report's findings, re-verified

| First report | Claim | Verdict | Evidence |
|---|---|---|---|
| 1 | About 151 push-button, 18 stacked-button, 9 split-button and 17 panel classes are data only | Holds | Counted: 151 `RibbonPushButton`, 18 `IRibbonStackedButton`, 9 `RibbonSplitButton`, 17 `RibbonPanelConfigurationBase`. `ApplicationAboutPushButton` assigns four properties and nothing else. |
| 2 | `Commands/Assigners` holds 136 files in a context-by-action grid | Holds, but the proposal is half built | 136 files, six contexts. The descriptor exists: `DockablePanes/Assigner/AssignerContexts.cs` and `AssignerContextDefinition` hold label, definition, value list, writer, clearer, new-value rule and filter for each context. The ribbon commands do not use it. See new finding 1. |
| 2 | Six `*ComboBoxEventHandler` classes each make one identical call | Holds in part | Five hold one identical member. `ServiceComboBoxEventHandler` has a second member with real logic, `OnServiceChangedSelectSystem` (about 35 lines). |
| 2 | `AssignerHideViewFilterCommand` and `AssignerIsolateViewFilterCommand` only fix `FilterOperation` | Holds | One overridden property each; six leaf commands derive from each. |
| 3 | 14 Auto updater configurations differ only in data | Holds | 15 configuration classes plus `AssignerSelectionAutoUpdaters` in the folder. `SizeAutoUpdaterConfiguration` is one constructor line. Four set `RunsInManualUpdate => false`. `DisplayNameOf` strips two suffixes. |
| 3 | `AssignerSelectionAutoUpdaters` builds four configurations only to read their Guids | Holds | Its `switch` ends in a catch-all `_ =>` arm that returns the Line Number Guid for any other `AssignerSelection`. |
| 4 | `AutoUpdaterService` forwards to `AutoUpdaterManager` | Holds | 12 members call `Manager.*`; no other production code references `AutoUpdaterManager`. |
| 4 | `ModuleItemizePolicy` wrapped by `ModuleItemizeRules` | Holds | One expression, one wrapper, one caller (`ModuleManageViewModel.cs:112`). |
| 4 | `ModuleCreatorPrefixOptions` plus forwarder | Holds | One expression (`isExisting \|\| !isNew`), one caller. |
| 4 | `ServiceSignatureTools`, `SystemSignatureTools` over `SignatureTools` | Holds in part | The two compose wrappers forward. The two classes also hold real, differing lookup rules (`FindSystem` is case-sensitive, `FindServiceIgnoreCase` is not). The fold is right, but it is a rule question, not only a tidy-up: see new finding 8. |
| 4 | `CacheRows` is a one-method class used by the cache constructors | Holds | One generic method; used in seven production files. |
| 4 | `KellyDirectories.cs:45-50`, two pure forwarders | Holds in part | The file has changed since: `GetOrCreateApplicationDataDirectory` now returns a fixed folder. `GetOrCreateApplicationLogsDirectory` still forwards. |
| 4 | `Spool.AssignComponentItemNumbers` and `AssignWeldItemNumbers` forward to `SpoolItemNumbering` | Does not hold | Each binds the spool's own filtered list (`NumberableComponents`, `NumberableWelds`) to a different numbering call. That choice is the member's meaning. Removing them moves the filter to the caller. |
| 4 | `AssignerRowOrderStore`, `AssignerAddedContextStore` forward to a `ProjectStringList` | Holds in part | `AssignerRowOrderStore` is two forwarders. `AssignerAddedContextStore` also holds `Restore` (about 20 lines of logic) and the shared `VendorId`. |
| 5 | `IColorPalette` has one implementer and no consumer | Holds | Only `DigitSuffixColorPalette` names it in production code; no test implements it. |
| 5 | `ISheetThreeDViewSettings` | Holds | One implementer, no other production reference. |
| 5 | `IViewportSettings` and two settings types | Holds | Two implementers, no consumer typed as the interface. |
| 5 | `IFractionDecimalSet` and three sets | Holds | Three implementers; no production consumer typed as the interface. |
| 6 | Kelly-Domain one-member static classes | Holds | Caller counts: `SpoolSheetNames` 1, `ProductTools` 1, `ColoredSignatureFilterRules` 3 lines, `SpoolValueSummary` 4 lines. |
| 6 | `PerimeterTools` | Holds in part | It has three members (`CirclePerimeter`, `EllipsePerimeter`, `RectanglePerimeter`), each with one caller. |
| 6 | Six Kelly-Revit-Logic-v5 one-member static classes | Holds in part | `BuiltInParameterExtensions.CreateFilterRule` has 17 call lines and should stay. `ObjectExtensions` is in Kelly-Windows-v3 and has three members. `FabricationDuctworkCollector` has two callers and is the one place the duct category is read for the checks, so it earns its place. `AssemblyTypeExtensions`, `GroupTypeIdTools` and `ProductCodeChecks` have one caller each. |
| 6 | `TaskDialogSimple`: six methods with one caller each | Holds in part | It has ten methods; six have one caller, four have two to four. |
| 6 | Six Kelly-Revit-v5 helper classes | Holds in part | One caller: `TitleBlockExtensions`. Two to four call lines: `CommonAutoAssignerTools` (3), `ManualUpdaterExtensions` (4), `ConnectorPickTools`, `DockablePaneToggler`, `ElementControlExtensions` (2 each). |
| 6 | Four document caches only pass constants | Holds | Each is one constructor passing five arguments. Keep as named concepts: `AssignerContexts` and the combo boxes construct them by name. |
| 7 | About 14 views repeat `ValidateRequirements` | Holds | Exactly 14 views hold `this.ThrowIfNotReady()`. |
| Side | Dead `switch` in `DocumentSavedEventHandler` | Already fixed | Removed in commit `25ab18a`; [KTRL5-267](https://linear.app/jhkelly-ktr/issue/KTRL5-267) is Done. |
| Side | `SpoolTools` and `LayoutPointTools` are large | Holds | Still about 1,100 and 830 lines. See section C for how to split them. |
| Justified | Command classes with only `Execute` | Holds | All 125 commands run through `CommandBase.RunCommand`. |
| Justified | Single-implementation interfaces with fakes or as extension points | Holds, with one addition | The ribbon and command marker interfaces were called justified as a group. Counted now: `IExternalCommandBase` (111 classes) and `IExternalCommandMvvm` (14) are never used as a type; `IRibbonStackedButton` (18), `IRibbonPullDownButton` and `IRibbonSplitButton` never; `IRibbonPushButton` (142) once, as a generic constraint. See new finding 17. |
| Justified | Five Kelly-Domain cache classes; Kelly-Windows-v3 package API; sampled private helpers; three feature folders | Holds | Nothing found against them. |

## B. New findings, most likely to cause a bug first

Sizes are points on the Exponential scale. Each finding names the consolidation, not a patch for the single symptom.

### 1. The Assigner rules are stated twice: once for the ribbon, once for the dockable pane (8 points, in slices)

- **Repositories:** Kelly-Revit-v5, Kelly-Revit-Logic-v5.
- **Files and members:** `modules/Trade.All/DockablePanes/Assigner/AssignerContexts.cs` (`Service`, `System`, `DetailingPackage`, `LineNumber`, `SpoolNumber`, `ModuleNumber`, `Write`, `RemoveService`, `AddToSpool`, `RemoveFromSpool`) against the ribbon commands under `modules/Trade.All/Commands/Assigners/<Context>Context/ValueAssign`, `ValueClear`, `ComboBoxAdopt` and `AssignerContextValueSetCommand.cs`.
- **Where the two copies differ today:**

  | Action | Ribbon command | Dockable pane |
  |---|---|---|
  | Service, Add To Selected | `new ServiceOfFabricationPartElementService(...)`, whose filter takes fabrication parts only | `new ServiceOfAnyElementService(...)` (fabrication parts and every other element) |
  | Service, Remove | `ResetSelectedValues(new JhkServiceDefinitionSet(), ...)`: clears fabrication parts too | `ResetSelectedValuesWithoutFabricationParts(...)`, with the remark that a fabrication part's service cannot be removed, "as the ribbon's Service Remove" |
  | Service, no value chosen | No check | Checked before the request is sent |
  | Spool Number, Add and Remove | `GetSpoolableElements` then `AddElementsToSpool`; result dropped, `Result.Succeeded` returned | `AddSelectionToSpool`; a `null` result gives a message |
  | Adopt | `AdoptSourceReader`: `GetDisplayText` | `AssignerRequestHandler.Adopt`: `ReadText` |
  | New value | `ContextValueAddDialog`: `HasContent()` only | `AssignerNewValueRule`: `LineNumber.TryParse`, `DetailingPackage.TryParse` |

- **Why it hurts:** by reading, selecting pipes or equipment and pressing the ribbon's Service Add writes nothing and returns Cancelled, because the writer's filter drops every element that is not a fabrication part; the pane writes the same selection. The ribbon's Service Remove blanks the service of fabrication parts, which the pane refuses with a message. A fix made in one copy leaves the other wrong, and the pane's own remark already describes a ribbon behaviour that the ribbon does not have.
- **Consolidation:** the ribbon commands take label, definition set, writer, clearer, transaction name and new-value rule from `AssignerContexts.Of(kind)`. Each ribbon command stays a sealed class (Revit needs the type), but its body becomes one call. Suggested slices: value set and value clear (4 points), adopt (2), new-value dialog (2).
- **Already filed:** this is the real content of [KTR5-5038](https://linear.app/jhkelly-ktr/issue/KTR5-5038); see section C.

### 2. One click, several operations, no transaction group (table; 1 to 4 points each)

Each row is one button press or one dialog confirmation that commits two or more operations independently. The user gets several undo entries, and a failure or cancel in a later step leaves the earlier step committed. None of these is enclosed in a `TransactionGroup` or a Group `OperationService`.

| Tool | Chain | What stays behind on a late failure | Points |
|---|---|---|---|
| Weld Location (five Pipe buttons) | `WeldLocationService.AssignWeldLocation` (`WeldLocationService.cs:40`) runs `SetWeldLocationByTerm` (operation "Weld Location Update") then `RefreshEndPreparation` (operation "Update End Preparation Data"); both return nothing and `AssignWeldLocation` returns `true` | Weld locations and Bill Of Material types written, end preparation of the straights stale; the command reports Succeeded | 2 |
| Layout Point Exporter | `LayoutPointExportViewModelBase.ExportToFile` (`:345`) calls `BeforeExport` first, which commits `LayoutPointTools.SaveToHostElements`; only then come `ConfirmLeftOut`, `ConfirmExportQuality` and the file dialog, each of which can return; then `ExportCandidatesAndMarkExported` is a second operation that writes the CSV file before its `Commit()` and never reads the commit result | Cancelling at a confirmation leaves every selected host already overwritten. A rolled-back commit leaves a CSV file on disk and no host stamped "Exported", and the method returns `true` | 4 |
| Layout Grid Point Place | `LayoutPointTools.PlaceGridPoints` (`:204`): `CreateAtCoordinates` (own operation), then `UpdateGridPointIntersections`, which in a workshared model first runs `GetOrCreateWorkset` and `SetDefaultVisibility` (one operation each) and then its own | New points without Description 2 or workset; up to four undo entries | 2 |
| Layout Point Import | `LayoutPointTools.PlaceImportCandidates` (`:286-294`) runs the same two workset operations before its own; the view model (`LayoutPointCsvImportViewModel.cs:201`) drops the returned `CommandResult` | Workset changes committed when the import is cancelled; `GetOrCreateWorkset` returns `null` when its operation fails and the next line dereferences it | 2 |
| Manual update (Document, View, Selection; Spool Manager) | `ManualUpdaterRunner` (`:42-59`) calls `service.ProcessElements(...)` once per configuration, each its own operation; the `bool` is dropped and one `catch` reports any exception | Configurations before the failing one committed, those after it never run, the command returns Succeeded; one undo entry per configuration | 2 |
| Stratus Detailing Package Views | `StratusViewTools.PrepareStratusSourceView` applies the view template in its own operation and returns the view whether or not it committed; `CreateOrUpdateDetailingPackageViews` is a second operation | Package views duplicated from a source view without its template | 1 |
| Delete Unused Family Elements | `UnusedFamilyDeleteCommand`: `DeleteUnusedEditableFamilies()` then `DeleteUnusedSharedParameterElements()`; both `TransactionStatus` results dropped, `Result.Succeeded` returned | Families deleted, shared parameter elements kept, success reported. The confirmation names only "Unused Family Elements" | 1 |

- **Repositories:** Kelly-Revit-Logic-v5 (the chains), Kelly-Revit-v5 (the callers).
- **Consolidation:** one Group operation per tool, opened by the Logic entry point (`OperationService.RunAsOneEdit` already exists for this), with the inner results checked. For the Layout Point Exporter the order also has to change: confirm first, save and stamp in one group, write the file last.
- Spool Create, Duct Run Item Number Set and the viewport rotation were fixed today and are not repeated here.

### 3. `OperationService` has two protocols, and the common one drops the commit result (8 points)

- **Repository:** Kelly-Revit-Logic-v5 (`src/Operations/OperationService.cs`), with callers in Kelly-Revit-v5.
- **Members:** `Run`, `Run<T>`, `RunWithProgress`, `RunAsOneEdit` return `false` when the commit did not hold. The hand-written sequence `Start()`, `if (IsStarted)`, `Commit()` returns nothing: `Commit` is `void` and records the outcome in `IsCommitted`.
- **Counts:** `Start()` is called at 46 sites in Kelly-Revit-Logic-v5 and 3 in Kelly-Revit-v5; `IsCommitted` appears on 6 lines in the whole of Kelly-Revit-Logic-v5, the class's own included, and on none in Kelly-Revit-v5. There are also 18 raw `new Transaction(...)` or `new SubTransaction(...)` sites in Kelly-Revit-Logic-v5 and 3 in Kelly-Revit-v5 whose `Commit()` status is not read.
- **Why it hurts:** a method written the long way returns `true` or a populated result after a commit that Revit's failure processing rolled back. Examples opened: `ItemNumberTools.WriteItemNumber`, `ItemNumberTools.RenumberSequentially`, `ElementServiceExtensions.ProcessSelectedElements` (it discards `RunAndCommit`'s result and returns `true` even when the operation could not start; its XML documentation says so), `LayoutPointTools.ExportCandidatesAndMarkExported`. `RunAsOneEdit` takes an `Action`, so the `bool` of the inner step is lost; `SpoolManagerViewModel` uses it at 11 sites and ignores its own result as well. The three `Run` forms also differ in what they do with an exception (rethrow, hand to a callback, report to the user), which the call site does not show.
- **Consolidation:** finish the parked `OperationService.Run` migration so that the long form disappears, and make `Commit` return the outcome for the few sites that must stay manual. Then let `RunAsOneEdit` take a `Func<bool>`.
- **Connected defect, 1 point:** `ConnectorTools.MoveAndConnect` (`ConnectorTools.cs:398`) commits in a `finally` block, so Many Connect keeps the element moved when `ConnectTo` throws or the connection check fails. `SpoolTools.InOperationForEachItem` and `InOperationForEachSpool` have the same shape and are safe today only because every caller wraps them in `RunAsOneEdit`.

### 4. "No value chosen in the combo box" is decided four ways (2 points)

- **Repositories:** Kelly-Revit-UI, Kelly-Revit-Logic-v5, Kelly-Revit-v5.
- **Members:** `ComboBoxItemTexts.ToChosenValue` (Kelly-Revit-UI `src/Ribbon/ComboBoxItemTexts.cs:13`: empty for the header or "Refresh List"); `ViewFilterVisibility.ApplyOrCreateViewFilter` and `ApplyViewFilter` (Kelly-Revit-Logic-v5 `src/Views/ViewFilterVisibility.cs:52` and `:118`: `FilterValue.StartsWith("Select")`); `AssignerContextValueSetCommand` (`selected == HeaderText`); `SpoolNumberAssignerValueSetCommand` and `SpoolNumberAssignerValueClearCommand` (`spoolNumber.HasContent()` on the raw text).
- **Counts:** the ribbon commands read the raw item text (`GetCurrentItemTextOf...`) at 19 sites and the cleaned value (`GetChosenValueOf...`) at 6. There is no cleaned reader for Spool Number or Module Number.
- **Why it hurts:** the header "Select Spool" has content, so the Spool Number commands look for a spool of that name and tell the user none was found. The prefix test rejects a real value that begins with "Select" and lets "Refresh List" through to become a view filter value. The header texts live in Kelly-Revit-UI and the prefix test in Kelly-Revit-Logic-v5, so renaming a header silently disables the check two repositories away.
- **Consolidation:** one chosen-value reader per context in `RibbonComboBoxSelections`, used by every command; `ViewFilterVisibility` receives a value or nothing and loses its prefix test.

### 5. The "next item number" rule is cut into four parts that two tools assemble differently (2 points)

- **Repositories:** Kelly-Domain, Kelly-Windows-v3, Kelly-Revit-Logic-v5, Kelly-Revit-v5.
- **Where each part lives:**
  - highest sequence plus one, with the comparison chosen by the caller: Kelly-Domain `ItemNumberFormat.NextSequence`;
  - reading the sequence from the stored text: Kelly-Revit-Logic-v5 `ItemNumber` constructor, through Kelly-Windows-v3 `TrailingIntegerOrZero`. `StartsWithLineNumber` is computed there and used only in `Equals`;
  - which elements count as already numbered: `ParameterValueQueries.GetItemNumbers` (line number and item number both filled) or `ItemNumberTools.GetAllItemNumbers` (every element of the category);
  - composing and writing: `ItemNumber.AssignNext` (`Compose`) or `ItemNumber.WriteSequence` (`ComposeOrClear`).
- **How the two tools differ:**

  | | Duct Item Number Set | Duct Run Item Number Set |
  |---|---|---|
  | Existing numbers | `GetAllItemNumbers` | `GetItemNumbers`, without the elements being renumbered |
  | Line numbers compared | `OrdinalIgnoreCase` | `Ordinal` |
  | The element's own old number | Counts: replacing "CHW-1-007" gives "CHW-1-008" | Does not count |
  | Missing line number | `LineNumber == string.Empty` | `HasContent()` through `GetPartIdsMissingLineNumber` |
  | Write | `WriteItemNumber` per pick, `bool` dropped, after the in-memory number has already advanced | One operation for the run |

- **Why it hurts:** lines "chw-1" and "CHW-1" share one sequence in one tool and have two in the other, so the same model can end with duplicate numbers. The XML documentation of `AssignNext` and `RenumberSequentially` each records that the other behaves differently, which is the sign of a rule nobody owns. The sequence is the trailing digits of any text, so a duct that the spool numbering gave "03" raises its line's next number to 4.
- **Consolidation:** one type in Kelly-Revit-Logic-v5 that owns "the item numbers of a category" (which elements count, how the sequence is read, the comparison, own-number exclusion) and hands out the next number; both commands use it.

### 6. Spool item numbers are read by two parsers and written by two writers (2 points)

- **Repositories:** Kelly-Domain, Kelly-Revit-Logic-v5.
- **Members:** `SpoolItem` constructor (`SpoolItem.cs:44`: `ParseItemNumberOrInvalid().Number`, a regular expression that reads "W03" as 3) against `ElementComponent` constructor (`ElementComponent.cs:36`: `SpoolItemNumberFormat.ParseNumberOrZero`, which reads "W03" and "-" as 0). `SpoolItem.WriteItemNumber` (`:307`) against `ElementComponent.WriteItemNumbers` (`:58`).
- **Why it hurts:** the same weld has item number 3 as a spool item and 0 as a Module Manager component. For a part marked do-not-number, `SpoolItem` writes "-" to both JHK Item Number and the fabrication part item number, while `ElementComponent` writes "-" to the first and the padded number to the second. `Spool.WriteItemNumbers` writes every spool item, but only the numberable ones are renumbered, so an item that was skipped is written back from whatever the parser made of its old text.
- **Consolidation:** one read and one write in Kelly-Domain's `SpoolItemNumberFormat` (parse to a small value type that knows "not numbered"), used by both classes. This sits beside [KTRL5-268](https://linear.app/jhkelly-ktr/issue/KTRL5-268).

### 7. Three "reset the selection's values" twins behave differently on the same input (2 points)

- **Repository:** Kelly-Revit-Logic-v5, `src/Documents/DocumentExtensions.cs:392-445`; callers in Kelly-Revit-v5.
- **Members:** `ResetSelectedValues` (one operation; commits an empty operation when nothing matches), `ResetSelectedValuesPerDefinition` (one operation per definition; throws `ArgumentException` when nothing matches; returns nothing), `ResetSelectedValuesWithoutFabricationParts` (one operation; returns `false` and a count when nothing is left).
- **Why it hurts:** the ribbon uses the first for Service and System and the second for Detailing Package, Line Number and Module Number, so the same button with nothing eligible selected is a silent empty undo entry in two contexts and an exception in three. The per-definition form also leaves some definitions reset and others not when one operation cannot start.
- **Consolidation:** one member that resets in one operation, starts nothing when the list is empty, takes an element filter for the fabrication part exclusion and returns what happened.

### 8. A signature is composed two ways and matched five ways (4 points)

- **Repositories:** Kelly-Windows-Data-v3, Kelly-Domain, with callers in Kelly-Revit-Logic-v5.
- **Composing:** `ColoredSignatureTools.ComposeRaw` (`name + " " + abbreviation`; used by `ServiceData.GetSignature` and `SystemData.GetSignature`) against `SignatureTools.ComposeNormalized` (empty when either part is blank, white space normalised; used for what is written to elements).
- **Matching:** `ColoredSignatureTools.IsEqual` (ordinal, case ignored, raw text); `SystemSignatureTools.FindSystem` (normalised, case-sensitive `==`); `DataStore.FindSystemBySignature` (`SqlMatch.Key`: upper-cased, trailing spaces removed); `ProjectSystemQueries.NameAndAbbreviationKey` (a hand copy of the SQL rule that also treats `null` as empty); `SystemSignatureTools.FindSystemOfServiceIgnoreCase`.
- **Why it hurts:** a name stored with two spaces is written to elements with one and looked up with two. `FindSystem` and `FindSystemOfServiceIgnoreCase` can return different systems for the same text. Changing `SqlMatch.Key` does not change `MatchServicesToSystems`. In the same file, `ProjectSystemQueries` removes duplicates with `systemDatas.Contains(new SystemData(...))`, but `SystemData` defines no equality, so that check can never find one.
- **Consolidation:** a signature value type in Kelly-Domain with one compose and one equality, used as the dictionary key everywhere; `NameAndAbbreviationKey` replaced by `RecordIndex.FirstBySqlKeys`.

### 9. Weld location codes are tested as literals in one place and by first letter in another (2 points)

- **Repository:** Kelly-Domain; callers in Kelly-Revit-Logic-v5.
- **Members:** `EndPreparationTools` (`"S" or "STK" or "FW"`, `"FFW" or "FTK"`, matched exactly) against `WeldLocationTools.GetBillOfMaterialType` (`StartsWith("S", OrdinalIgnoreCase)`); the `WeldLocation` enumeration carries no code.
- **Why it hurts:** a code "stk" is Shop for the Bill Of Material type and matches no end preparation branch, so the preparation is written empty. A sixth weld location has to be added in four expressions. The weld product range has the same split on a small scale: `ProductRangeRules.WeldNumber` (10) for integer comparisons and `WeldNumberText` ("10") for text comparisons, so "010" is a weld in one and not in the other.
- **Consolidation:** one table from `WeldLocation` to code, shop-or-field and preparation source; parse the stored text once.

### 10. Availability and command disagree on what a trapeze is (1 point)

- **Repositories:** Kelly-Revit-v5, Kelly-Revit-UI, Kelly-Revit-Logic-v5.
- **Members:** `IsTrapezeSelectedCommandEnabler.IsAvailable` uses `IsTopLevelTrapeze`; `TrapezeVerticalMemberExtendCommand` and `TrapezeVerticalMemberResetCommand` use `UiDocument.GetTrapezesFromSelection()`, a Kelly-Revit-UI forwarder to `GetValidTrapezesFromSelection`, which uses the stricter `IsValidSuspendedSupportTrapeze`.
- **Why it hurts:** with a trapeze that has no rod layout point selected, the buttons are enabled, and the two commands end without a message: Extend with `Result.Failed`, Reset with `Result.Cancelled`. The forwarder's name hides which test it applies.
- **Consolidation:** the availability class calls the same member as the commands; both commands return the same result with a message.

### 11. The valid-identifier rule guards two of the four ways to enter a Line Number or Detailing Package (2 points)

- **Repositories:** Kelly-Domain (the rule), Kelly-Revit-v5 (the entry points).
- **Members:** `LineNumber.TryParse` and `DetailingPackage.TryParse` are applied by `AssignerContexts` (pane) and `SpoolManagerViewModel` (`:555`, `:628`). They are not applied by `ContextValueAddDialog` (ribbon; `HasContent()` only) or by Spool Create (`SpoolNumber.CleanLineNumber` strips characters, and `Spool.WriteIdentificationParameters` writes any text).
- **Why it hurts:** "a" can be written as a line number through the ribbon and is then rejected as invalid by the pane and the Spool Manager.
- **Consolidation:** every entry point goes through the Kelly-Domain identifier type. The ribbon half falls out of finding 1.

### 12. One modal-dialog sequence, copied into four commands with gaps (2 points)

- **Repositories:** Kelly-Revit-UI (`src/Commands/MvvmDialog.cs`), Kelly-Revit-v5.
- **Members:** `MvvmDialog.Show` is used by nine commands. `LayoutPointCsvExportCommand`, `LinkedLayoutPointExportCommand`, `ViciousInstanceLevelAssignCommand` and `ViciousFileBasedSystemPipePlaceCommand` write the sequence out themselves.
- **Why it hurts:** the two Layout Point commands (the first opened by hand, the second and the two Vicious commands as the subagent reported them) wrap it in `catch (Exception e) { e.ReportToUser(); }` and then `return Result.Succeeded;` (`LayoutPointCsvExportCommand.cs:50-55`), so a failed view model or view reports success, the opposite of what the command-outcome fixes of [KTR5-5035](https://linear.app/jhkelly-ktr/issue/KTR5-5035) established elsewhere.
- **Consolidation:** all four call `MvvmDialog.Show` (it may need one hook for the "no layout plan views" precondition).

### 13. Commands run other commands (2 points)

- **Repository:** Kelly-Revit-v5.
- **Members:** `AutoUpdaterStateToggleCommand` calls `new AllAssignerResetCommand().Execute(...)`; `AllAssignerResetCommand` calls `Execute` on six selector reset commands; `ModuleNumberAssignerValueSetCommand` calls `new ModuleCreatorCommand().Execute(...)`.
- **Why it hurts:** each nested `Execute` runs the whole command pipeline again (initialise, catch, log, map the result), all six resets share one `ref` message, and the outer command can only see `Result`. The logic of Auto Updater State Toggle is spread over eight command classes.
- **Consolidation:** the shared work becomes a plain method (for the resets, a loop over `AssignerContexts.All`) that each command calls.

### 14. Length rounding and inch-fraction text exist in several versions (4 points)

- **Repository:** Kelly-Windows-v3 `src/Measurements`; callers in Kelly-Domain, Kelly-Revit-Logic-v5 and Kelly-Revit-UI.
- **Members:** fraction text is built by `DoubleExtensions.ToInchFraction`, `DoubleExtensions.ToEighthInchFraction` and `FeetInchTools.ConvertDecimalFeetToFractionalFormat`. Floors: `FeetInchTools.RoundPartialInchDown` adds `1e-9` before `Math.Floor`; `DoubleExtensions.FloorToNearest` and `FeetInchTools.RoundToDecimalPlaces` do not. Negative values: `FloorToInchSixteenths` and `FloorToFeetInchSixteenths` return "-"; `ToEighthInchFraction` and `ToInchFraction` have no guard and drop or misplace the sign.
- **Why it hurts:** two floors of the same quantity can disagree by one sixteenth when the value is a sixteenth to within floating-point error (a subagent traced this for the support elevation, rounded in Kelly-Domain `ElevationRounding` and displayed through `FloorToFeetInchSixteenths`; that chain was not opened by hand). `RoundToDecimalPlaces(6, RoundDirection.Up)` on the fabrication part length is written out twice (`FabricationDatabaseTools.cs:122`, `StraightHangerSpacing.cs:83`). `ElementExtensions.cs:315` formats `level.Elevation`, which Revit gives in feet, with `ToEighthInchFraction`, whose parameter is inches, and any level below zero reaches the unguarded branch; whether the feet are intended there was not established.
- **Consolidation:** one inch-fraction formatter (denominator and rounding direction as arguments, one tolerance, one rule for negatives); the others call it.

### 15. "No structure above" is a `double.MaxValue` that its callers read differently (1 point)

- **Repository:** Kelly-Revit-Logic-v5.
- **Members:** `CoordinateExtensions.DistanceToStructureAbove` returns `double.MaxValue` for no hit. `TrapezeVerticalMemberTools.cs:51` treats that as "no structure"; `SuspendedSupportElementService.cs:58` turns it into a distance of 0.
- **Why it hurts:** for one support with nothing above it, the updater writes a distance of 0, as if it touched the structure.
- **Consolidation:** return `double?` (or a `bool` with an `out` distance) and let the compiler make each caller decide.

### 16. The in-development switch for a ribbon button works from one add method only (1 point)

- **Repositories:** Kelly-Revit-UI, Kelly-Revit-v5.
- **Members:** `RibbonPushButton.IsShown` is honoured only by `RibbonPanelConfigurationBase.AddPushButton`. About 97 other add sites pass `new X().Create()` straight to the panel, stack, split button or pull-down.
- **Why it hurts:** `IsInDevelopment = true` hides a button only when its panel happens to add it the one honoured way (today: the two Duct quality checks). On any other button it does nothing, silently.
- **Consolidation:** the check moves into `Create()` or into every add path. This belongs with [KTRUI-68](https://linear.app/jhkelly-ktr/issue/KTRUI-68).

### 17. Structural items the first report missed (2 points)

- **Marker interfaces nothing consumes** (Kelly-Revit-UI, Kelly-Revit-v5): `IExternalCommandBase` on 111 commands and `IExternalCommandMvvm` on 14, never used as a type outside reflection tests; two commands without a view model carry the "Mvvm" marker. `IRibbonStackedButton`, `IRibbonPullDownButton`, `IRibbonSplitButton` never; `IRibbonPushButton` once.
- **A pass-through class** (Kelly-Revit-UI): the members of `UiDocumentScopeExtensions` that were opened (`GetSpoolableElements`, `GetTrapezesFromSelection`) are, and by the subagent's reading all ten are, `uiDocument.ToScopeSource().<the Kelly-Revit-Logic-v5 member>`.
- **Unused overloads on the command path** (Kelly-Revit-UI): all 125 commands call the `CommandWork` form of `CommandBase.RunCommand`; the `Action` and `Func<CommandResult>` forms have no caller, and a result is mapped `CommandResult` to `Result` to `CommandResult` to `Result` on the way out.
- **Parameter filter get-or-create in three places** (Kelly-Revit-Logic-v5): `DocumentExtensions.GetOrCreateParameterFilterElement` (keeps an existing filter's categories), `ViewExtensions` (`ResetFilterRulesAndCategories`) and `ViewFilterBuilder` (`SetCategories` only, throws when missing), with three different string comparisons.
- **Two identical view-type lists** (Kelly-Revit-Logic-v5): `IsTaggableView` and `IsViewFilterEligible` accept the same five view types; the Duct buttons that tag nothing are gated by the first.
- **One error category, three exception types** (Kelly-Windows-Data-v3 `DataDirectory`): a missing or unreadable file throws `DataFileLoadException`, a changed file or wrong row count `InvalidOperationException`, an unknown extension `NotSupportedException`. `DataFileLoader.cs:75` has to catch five types to cover "the data files could not be loaded".

## C. Already filed issues that should change

| Issue | Change | Why |
|---|---|---|
| [KTR5-5038](https://linear.app/jhkelly-ktr/issue/KTR5-5038) (Assigner context descriptor, 8) | Rewrite the goal: the descriptor exists (`AssignerContexts`, `AssignerContextDefinition`); the work is to make the ribbon commands use it. Treat it as a Fix, raise the priority from Low to High, and split it into the slices of new finding 1. | It is filed as a tidy-up. It is the cause of two wrong results (ribbon Service Add and Service Remove). |
| [KTR5-5039](https://linear.app/jhkelly-ktr/issue/KTR5-5039) (one generic combo box handler, 1) | Say five handlers are identical; `ServiceComboBoxEventHandler.OnServiceChangedSelectSystem` stays. | The sixth holds real logic. |
| [KTR5-5040](https://linear.app/jhkelly-ktr/issue/KTR5-5040) (Hide and Isolate intermediates, 1) | Make it a sub-issue of [KTR5-5038](https://linear.app/jhkelly-ktr/issue/KTR5-5038), or cancel it as superseded. | Once the commands read `AssignerContexts`, the intermediates go with them. |
| [KTR5-5041](https://linear.app/jhkelly-ktr/issue/KTR5-5041) (store forwarders, 1) | Narrow to `AssignerRowOrderStore`. | `AssignerAddedContextStore` holds `Restore` and the vendor id. |
| [KTR5-5042](https://linear.app/jhkelly-ktr/issue/KTR5-5042) (six Trade.All helper classes, 2) | Reduce to `TitleBlockExtensions`; estimate 1. | The other five have two to four call lines. |
| [KTRL5-264](https://linear.app/jhkelly-ktr/issue/KTRL5-264) (six one-member static classes, 2) | Remove `BuiltInParameterExtensions` (17 call lines), `FabricationDuctworkCollector` (the one place the duct category is read for the checks) and `ObjectExtensions` (in Kelly-Windows-v3, three members). Estimate 1. | Three of the six do not fit the finding. |
| [KTRL5-265](https://linear.app/jhkelly-ktr/issue/KTRL5-265) (pass-throughs, 2) | Remove the `Spool.AssignComponentItemNumbers` and `AssignWeldItemNumbers` part. Say `TaskDialogSimple` has ten methods, six with one caller. Name the one remaining `KellyDirectories` forwarder. | The `Spool` members are not forwarders; the other two descriptions are out of date. |
| [KTRL5-262](https://linear.app/jhkelly-ktr/issue/KTRL5-262) (Auto updater configurations as data, 4) | Add: the catch-all arm in `AssignerSelectionAutoUpdaters.AutoAdditionUpdaterGuidOf` must become an explicit failure, and the same catch-all exists in `RibbonSelections.RibbonValueOf` and `AllAssignerAdoptCommand.SettingsOf`. | A new selection value is silently treated as Line Number, System or Module Number. |
| [KTRL5-268](https://linear.app/jhkelly-ktr/issue/KTRL5-268) (split `SpoolTools`, 4) | State the cut: by rule, not by size. Spool membership (add and remove), spool naming, and item numbering each become one owner; new finding 6 is the item numbering part. | A split by line count would spread the rules further. |
| [KTRL5-269](https://linear.app/jhkelly-ktr/issue/KTRL5-269) (split `LayoutPointTools`, 4) | Do the transaction grouping of new finding 2 (export, grid place, import) first, or in the same change. | Moving the methods before grouping them makes the multi-operation chains harder to see. |
| [KD-155](https://linear.app/jhkelly-ktr/issue/KD-155) (signature one-method classes, 2) | Widen to new finding 8, or relate it to a new issue for it; estimate 4 if widened. | Folding the classes without deciding the one compose and one match rule keeps the five behaviours. |
| [KD-156](https://linear.app/jhkelly-ktr/issue/KD-156) (five spool and product one-member classes, 2) | Keep `SpoolValueSummary` (four call lines). | It is used from more than one place. |
| [KW3-97](https://linear.app/jhkelly-ktr/issue/KW3-97) (`PerimeterTools`, 1) | Name all three members, `EllipsePerimeter` included. | The class has three, each with one caller. |
| [KTRUI-68](https://linear.app/jhkelly-ktr/issue/KTRUI-68) (data-driven ribbon registration, 4) | Add two requirements: the in-development switch works for every button (new finding 16), and the marker interfaces go (new finding 17). | Both are decided by the same design. |
| [KTR5-5037](https://linear.app/jhkelly-ktr/issue/KTR5-5037), [KTRUI-69](https://linear.app/jhkelly-ktr/issue/KTRUI-69), [KTR5-5043](https://linear.app/jhkelly-ktr/issue/KTR5-5043), [KTRL5-263](https://linear.app/jhkelly-ktr/issue/KTRL5-263), [KTRL5-266](https://linear.app/jhkelly-ktr/issue/KTRL5-266), [KD-152](https://linear.app/jhkelly-ktr/issue/KD-152), [KD-153](https://linear.app/jhkelly-ktr/issue/KD-153), [KD-154](https://linear.app/jhkelly-ktr/issue/KD-154), [KD-157](https://linear.app/jhkelly-ktr/issue/KD-157) | No change. | Verified as filed. For [KTRL5-266](https://linear.app/jhkelly-ktr/issue/KTRL5-266) the recommendation is to keep the four classes and cancel. |

## D. Filed in Linear (2026-12-14)

The maintainer's decisions: file new findings 1 to 13 and apply every change of section C; then file findings 14 to 17 as well.

| New finding | Issue | Points | Note |
|---|---|---|---|
| 1 | [KTR5-5038](https://linear.app/jhkelly-ktr/issue/KTR5-5038) rewritten as the parent (Fix, priority High, no estimate of its own), with sub-issues [KTR5-5044](https://linear.app/jhkelly-ktr/issue/KTR5-5044) (value set and clear), [KTR5-5045](https://linear.app/jhkelly-ktr/issue/KTR5-5045) (adopt), [KTR5-5046](https://linear.app/jhkelly-ktr/issue/KTR5-5046) (new-value dialog) and the existing [KTR5-5040](https://linear.app/jhkelly-ktr/issue/KTR5-5040) | 4 + 2 + 2 + 1 | |
| 2, Weld Location | [KTRL5-270](https://linear.app/jhkelly-ktr/issue/KTRL5-270) | 2 | |
| 2, Layout Point Exporter | No new issue | | Already filed the day before as items 1 and 2 of [KTR5-5033](https://linear.app/jhkelly-ktr/issue/KTR5-5033); a comment adds the grouping and the order. |
| 2, Layout Grid Point Place and Layout Point Import | [KTRL5-271](https://linear.app/jhkelly-ktr/issue/KTRL5-271) | 4 | One issue for both rows; it blocks [KTRL5-269](https://linear.app/jhkelly-ktr/issue/KTRL5-269). |
| 2, Manual update | [KTRL5-272](https://linear.app/jhkelly-ktr/issue/KTRL5-272) | 2 | |
| 2, Stratus Detailing Package Views | [KTRL5-273](https://linear.app/jhkelly-ktr/issue/KTRL5-273) | 1 | |
| 2, Delete Unused Family Elements | [KTR5-5047](https://linear.app/jhkelly-ktr/issue/KTR5-5047) | 1 | |
| 3 | [KTRL5-274](https://linear.app/jhkelly-ktr/issue/KTRL5-274) | 2 | Only the part of `OperationService` itself. The migration of the long-form sites was already filed ([KTRL5-30](https://linear.app/jhkelly-ktr/issue/KTRL5-30), [KTRL5-31](https://linear.app/jhkelly-ktr/issue/KTRL5-31), [KTRL5-33](https://linear.app/jhkelly-ktr/issue/KTRL5-33), [KTRL5-35](https://linear.app/jhkelly-ktr/issue/KTRL5-35)), as were the ignored commit results ([KTRL5-249](https://linear.app/jhkelly-ktr/issue/KTRL5-249)) and `ConnectorTools.MoveAndConnect` (item 2 of [KTRL5-248](https://linear.app/jhkelly-ktr/issue/KTRL5-248), comment added). |
| 4 | [KTR5-5048](https://linear.app/jhkelly-ktr/issue/KTR5-5048) | 2 | |
| 5 | [KTRL5-275](https://linear.app/jhkelly-ktr/issue/KTRL5-275) | 2 | Related to [KTRL5-255](https://linear.app/jhkelly-ktr/issue/KTRL5-255). |
| 6 | [KTRL5-276](https://linear.app/jhkelly-ktr/issue/KTRL5-276) | 2 | |
| 7 | [KTRL5-277](https://linear.app/jhkelly-ktr/issue/KTRL5-277) | 2 | |
| 8 | [KD-155](https://linear.app/jhkelly-ktr/issue/KD-155) widened | 4 (was 2) | |
| 9 | [KD-158](https://linear.app/jhkelly-ktr/issue/KD-158) | 2 | |
| 10 | [KTR5-4793](https://linear.app/jhkelly-ktr/issue/KTR5-4793) (filed 2026-11-10) | 1 | [KTR5-5049](https://linear.app/jhkelly-ktr/issue/KTR5-5049) was filed for it and canceled as a duplicate on 2026-12-14; its forwarder detail is in a comment on the kept issue. |
| 11 | [KTR5-5050](https://linear.app/jhkelly-ktr/issue/KTR5-5050) (Spool Create) | 1 | The ribbon half is [KTR5-5046](https://linear.app/jhkelly-ktr/issue/KTR5-5046). |
| 12 | [KTR5-5051](https://linear.app/jhkelly-ktr/issue/KTR5-5051) | 2 | |
| 13 | [KTR5-5052](https://linear.app/jhkelly-ktr/issue/KTR5-5052) | 2 | |
| 14 | [KW3-98](https://linear.app/jhkelly-ktr/issue/KW3-98) | 4 | Fix, priority Medium. |
| 15 | [KTRL5-278](https://linear.app/jhkelly-ktr/issue/KTRL5-278) | 1 | Fix, priority High: the updater writes a distance of 0. |
| 16 | [KTRUI-70](https://linear.app/jhkelly-ktr/issue/KTRUI-70) | 1 | Also a requirement of [KTRUI-68](https://linear.app/jhkelly-ktr/issue/KTRUI-68); close it with that issue if that one is done first. |
| 17, unused `RunCommand` overloads and `UiDocumentScopeExtensions` | [KTRUI-71](https://linear.app/jhkelly-ktr/issue/KTRUI-71) | 1 | The marker interfaces stay with [KTRUI-68](https://linear.app/jhkelly-ktr/issue/KTRUI-68). |
| 17, parameter filter get-or-create and the two view-type lists | [KTRL5-279](https://linear.app/jhkelly-ktr/issue/KTRL5-279) | 2 | |
| 17, `DataDirectory` exception types | [KWD3-31](https://linear.app/jhkelly-ktr/issue/KWD3-31) | 1 | |

New issues: 22, 42 points. Section C applied to [KTR5-5038](https://linear.app/jhkelly-ktr/issue/KTR5-5038), [KTR5-5039](https://linear.app/jhkelly-ktr/issue/KTR5-5039), [KTR5-5040](https://linear.app/jhkelly-ktr/issue/KTR5-5040), [KTR5-5041](https://linear.app/jhkelly-ktr/issue/KTR5-5041), [KTR5-5042](https://linear.app/jhkelly-ktr/issue/KTR5-5042) (estimate 1), [KTRL5-262](https://linear.app/jhkelly-ktr/issue/KTRL5-262), [KTRL5-264](https://linear.app/jhkelly-ktr/issue/KTRL5-264) (estimate 1), [KTRL5-265](https://linear.app/jhkelly-ktr/issue/KTRL5-265), [KTRL5-268](https://linear.app/jhkelly-ktr/issue/KTRL5-268), [KTRL5-269](https://linear.app/jhkelly-ktr/issue/KTRL5-269), [KD-155](https://linear.app/jhkelly-ktr/issue/KD-155), [KD-156](https://linear.app/jhkelly-ktr/issue/KD-156), [KW3-97](https://linear.app/jhkelly-ktr/issue/KW3-97) and [KTRUI-68](https://linear.app/jhkelly-ktr/issue/KTRUI-68). [KTRL5-266](https://linear.app/jhkelly-ktr/issue/KTRL5-266) carries the recommendation to keep the four caches and cancel, as a comment; it was not cancelled.

## Candidates not kept

Reported by a subagent and either not opened by hand, or opened and found to be repetition without a difference in behaviour today. They are listed so that a later pass does not start from nothing.

- Kelly-Windows-Data-v3: `DataFolderWriter.Commit` is not all-or-nothing when a file move fails part way; `StageExistingFile` re-encodes a file it documents as unchanged; the "file name stays inside the folder" check is applied in `ReadManifest` only. No caller exists in the six repositories (the writer is used by SQL Data Exporter), so these belong to that tool's review.
- Kelly-Windows-v3: three "make unique" numbering rules (`MakeUnique`, `GetAvailablePath`, `WorksheetNameTools.BuildUnique`); five file-name cleaners; two log-append members with different time stamps; five ways to parse a number from text; `ThrowIfFewerThan` overloads with different checks.
- Kelly-Domain: "highest sequence plus one" written five times (`ItemNumberFormat`, `SpoolNumber`, `ModuleNumber`, `SupportTagNumbering`, `LayoutPointNumbering`); two signature-state rules with different case handling (`SupportSignature`, `LayoutPointSignature`); "JHK" prefix tested with two spellings and two comparisons in `DefinitionNames`; the export-view test differs between `ColorFilterRuleViewFilterTools` and `ViewFilterExtensions`; "Component Id is present" tested against `> 0` and against `-1`.
- Kelly-Revit-Logic-v5: spool sheet named "Sheet" on creation and "SHEET" on rename (`AssemblyInstanceExtensions.cs:25` and `:83`, opened; no reader of the name was traced); spool name casing rules in `SetSpoolNumber` and `RenameWithViews`; the fabrication category lists repeated in seven members; the `GetValue`, `SetValue`, `ReadText` and `WriteText` families; the family-document checks at the head of the document event handlers.
- Kelly-Revit-UI and Kelly-Revit-v5: pick-cancel handling written beside `SelectionPickTools`; initial scope decided by `CommandBase` and by `ScopeSource.GetInitialScope` under different rules; two external-event request queues; the scope-change hook copied into 12 view models; the six built-in Assigner contexts enumerated in about seven places; Custom Data Updater V1 and V2 as two buttons with different rules; `EventService` subscribing and unsubscribing from two hand-kept lists of 22 events; reports written to three different folders.

## Suggested order

1. New finding 1, value set and value clear slice: it removes two wrong results and gives [KTR5-5038](https://linear.app/jhkelly-ktr/issue/KTR5-5038) its real shape.
2. New findings 2 (Layout Point Exporter and Weld Location rows first), 4 and 5: user-visible, small, and each in one or two repositories.
3. New finding 3: large, mechanical, and it removes the cause of most dropped results; best done before [KTRL5-268](https://linear.app/jhkelly-ktr/issue/KTRL5-268) and [KTRL5-269](https://linear.app/jhkelly-ktr/issue/KTRL5-269).
4. New findings 6 to 13 as their areas are touched.
5. New findings 14 to 17 and the first report's tidy-ups last: they cost reading time, not correctness.

New findings total: about 60 points if every row and slice is filed (finding 1: 8; finding 2: 14; finding 3: 9; findings 4 to 17: 29, of which finding 11's ribbon half is also counted in finding 1).
