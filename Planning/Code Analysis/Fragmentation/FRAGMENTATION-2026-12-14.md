# Major Version 5 over-fragmentation check, 2026-12-14

Read-only check of the six Major Version 5 layer repositories (Kelly-Windows-Data-v3, Kelly-Windows-v3, Kelly-Domain, Kelly-Revit-Logic-v5, Kelly-Revit-UI, Kelly-Revit-v5) for code split up more than it needs to be: types or methods that add no behaviour or meaning of their own. Major Version 4 was left out (retiring by 2027-01-30). No code was changed and no Linear issues were filed.

## Method

1. A Roslyn syntax scan of 1,250 source files (771 test files counted for test uses) flagged: classes and records with 0 or 1 members, methods that only forward their parameters to another call, interfaces with one implementation, folders of mostly tiny types, short non-public methods referenced once, and short public methods referenced once across all six repositories. References were matched by simple name, so the counts are approximate.
2. Three Sonnet subagents read the flagged code and its callers, one per group of layers, and judged each item real or justified (framework shape, test seam, package API, distinct concept, false positive). The two larger lists (single-caller helpers, single-use public methods) were sampled, not checked row by row.
3. Two findings were spot-checked by hand: `IColorPalette` is confirmed (no production code types a variable as it); `AssignerSelectionAutoUpdaters` was reported as test-only, but Kelly-Revit-v5 calls it from `AssignerSelectorResetCommand` and `AssignerAutoAssignOwnership`, so that row was corrected below.

## Scan totals

| Repository | Types | Tiny types (0-1 members) | Forwarding methods | Single-implementation interfaces | Short single-caller non-public methods | Short public methods with one caller |
|---|---|---|---|---|---|---|
| Kelly-Windows-Data-v3 | 19 | 1 | 2 | 2 | 3 | 1 |
| Kelly-Windows-v3 | 123 | 19 | 12 | 1 | 13 | 42 |
| Kelly-Domain | 276 | 43 | 8 | 4 | 5 | 91 |
| Kelly-Revit-Logic-v5 | 267 | 56 | 20 | 3 | 32 | 103 |
| Kelly-Revit-UI | 65 | 5 | 1 | 7 | 19 | 4 |
| Kelly-Revit-v5 | 512 | 293 | 27 | 0 | 88 | 28 |

Members per class, struct or record: 0: 9, 1: 409, 2: 156, 3: 127, 4: 88, 5: 69, 6: 55, 7: 34, 8: 27, 9: 12, 10 or more: 176. About 250 of the 409 one-member types are Kelly-Revit-v5 ribbon-button and command classes.

## Verdict

The scan's raw numbers overstate the problem. Most of the flagged small types and short methods are justified: Revit API shapes (`IExternalCommand`, `IUpdater`, failure preprocessors), test seams with fakes, public package API called from a higher layer, and named steps inside long view models. The real fragmentation sits in a few places, and two of them are large.

## Findings, largest first

### 1. Ribbon-button classes are pure data (Kelly-Revit-v5)

About 151 push-button classes (`RibbonPushButton` / `IRibbonPushButton`), 18 stacked-button, 9 split-button and 17 panel classes under `modules/`. Each push-button constructor only assigns `ImageName`, `Text`, `ToolTip`, `CommandType` and sometimes `AvailabilityClassType`. All behaviour is in Kelly-Revit-UI `src/Ribbon/RibbonPushButton.cs` `Create()`. Examples: `modules/Trade.All/Commands/About/ApplicationAboutPushButton.cs`, `Commands/Acquired/Arrange/AlignBottom/ArrangeAlignBottomPushButton.cs`.

- **Option:** a data-driven registration, such as a `[RibbonButton(...)]` attribute on the command class that the module scans, or one button-definition table per panel. That would remove about 150 to 190 files.
- **Care needed:** `ItemName` comes from `GetType().Name`, and `SetPowerIconsOfButton<T>` (`RibbonExtensions.cs:235`) finds buttons by type. Layout order, separators, stacks and the `IsInDevelopment` filter must be kept. The 8 "always available" classes in `RibbonItems/PushButtons/ExternalCommandAvailability` are required by Revit.
- **Size:** a design change in Kelly-Revit-UI and every module, not a mechanical cleanup. Medium confidence.

### 2. Assigner commands spread across a context-by-action grid (Kelly-Revit-v5)

`modules/Trade.All/Commands/Assigners` holds 136 files. It has six contexts (DetailingPackage, LineNumber, ModuleNumber, Service, SpoolNumber, System), and each context has about nine actions (AutoAssignToggle, ComboBox, ComboBoxAdopt, HideFilterAssign, IsolateFilterAssign, ValueAssign, SelectorReset, ValueClear, and so on). Each action has a 10-to-20-line command and a 16-line button that differ from their siblings only by constants. About 100 files express one idea.

- **Option:** a context descriptor (definition name, header, selection, combo box factory) would let each action be written once. Revit still needs one concrete command class per button, but the bodies would shrink to a line.
- **Smaller wins inside it:**
  - The six `*ComboBoxEventHandler` static classes (for example `LineNumberContext/ComboBox/LineNumberComboBoxEventHandler.cs:6`) each make one identical call. One generic handler would replace them. High confidence.
  - `AssignerHideViewFilterCommand` and `AssignerIsolateViewFilterCommand` are abstract intermediates that only fix `FilterOperation`. Medium confidence.
- **Overlap:** finding 1 overlaps here, since half the files are the buttons.

### 3. Auto updater configurations that differ only in data (Kelly-Revit-Logic-v5)

`src/Updaters/Configurations/Auto/` holds 14 sealed subclasses, for example `SizeAutoUpdaterConfiguration`, whose only code is a constructor passing an enabled flag, a change type and a Guid to the base class. Four of them also set `RunsInManualUpdate => false`. The display name is parsed from the type name with two different suffix conventions (`AutoUpdaterConfiguration.cs:58`, `DisplayNameOf`).

- **Option:** one `AutoUpdaterConfiguration<T>` built with a display name, an enabled flag, a change type, a Guid and the manual-update flag, with `AutoUpdaterConfigurationSet.Create()` listing the instances.
- **What still needs its own class:** only `ServiceOfFabricationPartAutoUpdaterConfiguration` and `WeldAutoUpdaterConfiguration` carry real logic.
- **Blocker:** `GetUpdater<T>()` and `IsEnabled<T>()` key on the type, so they would move to a Guid-keyed lookup.
- **Knock-on:** `AssignerSelectionAutoUpdaters.cs:4` builds four configurations only to read their Guids. Kelly-Revit-v5 calls it, so it stays, but it would become a lookup on the configuration set.
- **Confidence:** high that the subclasses can become data; medium for the lookup rework.

### 4. Pass-through layers

| Location | What | Suggested consolidation | Confidence |
|---|---|---|---|
| Kelly-Revit-Logic-v5 `src/Updaters/AutoUpdaterService.cs:43-168` over `AutoUpdaterManager.cs` | Nine members only call `Manager.*` with the same arguments; nothing else references the manager. | Merge the manager into the service (keep `IAutoUpdaterControl`, which has a test fake). | Medium |
| Kelly-Domain `src/Spools/ModuleItemizePolicy.cs`, Kelly-Revit-Logic-v5 `src/Spools/ModuleItemizeRules.cs:12` | A one-expression policy wrapped by a one-method rules class that only converts arguments. | Keep one of the two. | Medium |
| Kelly-Domain `src/Spools/ModuleCreatorPrefixOptions.cs`, Kelly-Revit-v5 `ModuleCreatorSettings.IsExistingPrefixOptionSelected` | The same pattern: a one-expression method plus a forwarder. | Inline into `ModuleCreatorSettings`. | Medium |
| Kelly-Domain `src/Signatures/ServiceSignatureTools.cs:11`, `SystemSignatureTools.cs:11`, `SignatureTools.cs:4` | Two public wrappers over one internal one-method class. | One public `ComposeNormalized` on `ColoredSignatureTools`. | Medium |
| Kelly-Domain `src/Caches/CacheRows.cs:4` | A one-method internal class used only by the five cache constructors. | Move it onto `RecordCache` as a protected static. Keep the five cache classes: higher layers construct them by name. | Medium |
| Kelly-Revit-Logic-v5 `src/Common/KellyDirectories.cs:45-50` | Two pure forwarders. | Inline them, or keep one. | Medium |
| Kelly-Revit-Logic-v5 `src/Spools/Spool.cs:392, 398` | `AssignComponentItemNumbers` and `AssignWeldItemNumbers` forward to `SpoolItemNumbering`. | Keep one entry point. | Medium |
| Kelly-Revit-v5 `DockablePanes/Assigner/AssignerRowOrderStore.cs`, `AssignerAddedContextStore.cs` | `Read` and `Write` forward to a `ProjectStringList`. | Let the callers use the list. | Medium |

### 5. Interfaces with one implementation and no seam

| Location | What | Suggested consolidation | Confidence |
|---|---|---|---|
| Kelly-Domain `src/Parameters/FilterRules/IColorPalette.cs:4` | A 12-member interface; its one implementer is `DigitSuffixColorPalette`; no production code types a variable as it (checked by hand). | Drop the interface. | High |
| Kelly-Domain `src/Views/ISheetThreeDViewSettings.cs:4` | One implementation; its one consumer, `Spool`, creates the concrete type directly. | Drop the interface. | High |
| Kelly-Domain `src/Views/IViewportSettings.cs` and the two spool viewport settings types | Each type returns one constant name. | Turn them into constants on one spool sheet view settings type. | Medium |
| Kelly-Domain `src/Supports/IFractionDecimalSet.cs` and `AnchorFractionDecimalSet`, `FieldTrimFractionDecimalSet`, `VerticalSupportSizeSet` | Three hard-coded `InchLength` lists, all used in one Kelly-Revit-v5 view model; only a test uses the interface. | One static type with three methods. | Medium |

### 6. One-member static classes with a single caller

These are candidates to move beside the single caller, or into the existing class of the same subject. Each one is a medium-confidence finding:

- **Kelly-Domain:**
  - `ColoredSignatureLists`, `ColoredSignatureLookup` and `ColoredSignatureFilterRules` go into `ColoredSignatureTools`.
  - `SpoolSheetNames` (one constant) and `SpoolValueSummary` go into existing spool types.
  - `ProductTools.GetSizeByProductCode` goes onto `Product`.
- **Kelly-Windows-v3:** `PerimeterTools.CirclePerimeter` and `RectanglePerimeter` are one-line formulas, each used once.
- **Kelly-Revit-Logic-v5:** `AssemblyTypeExtensions`, `ObjectExtensions`, `GroupTypeIdTools`, `BuiltInParameterExtensions`, `FabricationDuctworkCollector` and `ProductCodeChecks`.
  - `Arrangement/ReferenceExtensions.ElementIdsOf` has no production caller; it belongs to the dead-code check.
- **Kelly-Revit-Logic-v5 `src/Common/TaskDialogSimple.cs`:** six methods, each showing a fixed string through `UserPrompt`, each with one caller.
- **Kelly-Revit-v5:**
  - `CommonAutoAssignerTools`, `ConnectorPickTools` and `DockablePaneToggler`.
  - `ElementControlExtensions`, `TitleBlockExtensions` and `ManualUpdaterExtensions`.
- **Kelly-Revit-Logic-v5 `src/Caches`:** the four document caches (`SpoolNumberDocumentCache`, `LineNumberDocumentCache`, `ModuleNumberDocumentCache`, `DetailingPackageDocumentCache`) only pass constants to their base class. One static factory could replace them, but they may be worth keeping as named concepts. This is a judgement call.

### 7. Repetition rather than fragmentation

- About 14 Kelly-Revit-v5 views repeat the same `ValidateRequirements` body (`this.ThrowIfNotReady()`) and `IsConstructed`. Examples are `Commands/Spools/SpoolCreate/SpoolCreateView.xaml.cs:26` and `Commands/About/ApplicationAboutView.xaml.cs:22`. A shared window base in Kelly-Revit-UI would remove about 28 members. The view classes themselves stay in Kelly-Revit-v5.

## Side findings (not fragmentation)

- Kelly-Revit-Logic-v5 `src/Documents/DocumentSavedEventHandler.cs`: its `switch` on `args.Status` has `Succeeded`, `Failed` and `Cancelled` branches that only `break`. This is dead code.
- The opposite problem: Kelly-Revit-Logic-v5 `src/Spools/SpoolTools.cs` and `src/LayoutPoints/LayoutPointTools.cs` (about 640 lines) are large static classes that mix many concerns.
- Kelly-Domain `Names.cs` holds `Names`, `DefinitionsInternal` and `Worksets` in one file, which breaks the one-type-per-file rule.

## Judged justified (not to act on)

- Command classes with only `Execute` (the `IExternalCommand` shape), and one-property command subclasses that Revit needs as distinct types with `[Transaction]`.
- Single-implementation interfaces that have test fakes or serve as extension points for a higher layer:
  - Kelly-Windows-Data-v3, Kelly-Windows-v3 and Kelly-Domain: `ICache`, `IDataFileReader`, `IUserPrompt`, `ISpoolItem` and `IDefinitionSet`.
  - Kelly-Revit-Logic-v5: `IAutoUpdaterControl`.
  - Kelly-Revit-UI: `IDocumentRequests`, `ICheckWindowViewModel` and the ribbon interfaces.
- The five Kelly-Domain cache classes: higher layers construct them by name.
- Single-purpose public Kelly-Windows-v3 extension and tool classes (`StringExtensions`, `DoubleExtensions`, `FloatingWindowFit`, `VisualTreeExtensions`, and others): package API, even with one caller today.
- The sampled single-caller private helpers: named steps of long commands and view models.
- Feature folders that looked fragmented but are fine: `Commands/ManyConnect`, `Commands/Layout/LayoutPointImport` and `Commands/Spools/SpoolManager` are distinct concepts.

## Suggested order

1. Quick, mechanical (one layer each, small):
   - Drop `IColorPalette` and `ISheetThreeDViewSettings`.
   - Replace the six combo box event handlers with one generic handler.
   - Remove the dead `DocumentSavedEventHandler` switch.
   - Fold the Kelly-Domain signature and spool one-member classes.
2. Medium:
   - Turn the Auto updater configurations into data.
   - Merge `AutoUpdaterManager` into `AutoUpdaterService`.
   - Add a shared window base for `ValidateRequirements`.
3. Design changes, to be decided first:
   - A data-driven ribbon registration (finding 1).
   - An Assigner context descriptor (finding 2). These two belong together.

Each one-member class that moves layers or is deleted takes its test file with it (TDD and member-test rules), and cross-layer changes go bottom-up with pack and repin.
