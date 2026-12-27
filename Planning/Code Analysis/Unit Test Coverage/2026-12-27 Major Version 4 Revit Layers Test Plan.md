# Test plan: the two Revit repositories of Kelly Tools For Revit v4

Written 2026-12-27, for Kelly-Revit-Logic-v4 and Kelly-Revit-v4. This is a plan only: no test project exists and nothing in either repository was changed. The two Windows layers below them were backfilled the same day (Kelly-Windows-Data-v2 `0d481d4`, Kelly-Windows-v2 `56c018c`).

**Decision (2026-12-27, maintainer): no Revit tests.** The plan stays on file and no phase is carried out. Both repositories keep their "No tests in this repository" rule.

## Recommendation

Do phase 1 and the layout point part of phases 2 and 3, then stop. Do not aim for a test of every member.

- Major Version 4 stops being distributed on 2027-01-15, 19 days from now. A test only pays back if the code it covers changes before then.
- The code still due to change is the Linked Layout Point Exporter's "JHK Layout" link fix ([KTR4-134](https://linear.app/jhkelly-ktr/issue/KTR4-134), [KTRL4-10](https://linear.app/jhkelly-ktr/issue/KTRL4-10)).
- 2,930 methods and property accessors with code of their own need Revit running. At the 8.5 to 10.6 seconds a test takes in Major Version 5's suites, one test each would be a run of about 7 to 9 hours per Revit year.

## Decisions needed first

1. **Lift the "No tests in this repository" rule.** Both `AGENTS.md` files say not to create a test project or write tests. That override has to be changed in each repository where a phase is approved. The "Fixes only until 2027-01-15" rule also needs an exception for tests.
2. **How far to go:** phase 1 only, the recommended scope, or all of phases 1 to 4.
3. **Which Revit year:** Revit 2024 only is recommended, as in Major Version 5. Revit 2026 shows a startup dialog that stops an unattended run.

## What there is to test

Measured on the compiled Revit 2024 assemblies: a member "needs Revit" when it, or anything it calls in the two assemblies, uses a Revit API type. Such a member cannot run in an ordinary test. The counts are methods, constructors and property accessors, so they are higher than the member counts of the coverage scan. Simple automatic properties and compiler-generated code are left out.

| Repository | Needs Revit | Runs without Revit | Tests today |
|---|---|---|---|
| Kelly-Revit-Logic-v4 | 586 | 53 (very small: settings, constants, colors) | 0 |
| Kelly-Revit-v4 | 2,344 | 541, of which 328 in 131 types are not views, controls or settings | 0 |

So the Logic layer can only be tested inside Revit. The add-in holds a useful share of logic that needs no Revit.

### What Major Version 5's tests can supply

Many types have a Major Version 5 counterpart with a fixture, but the code has moved on, so fixtures are a starting point and not a copy. The table counts how many of the Major Version 4 type's member names appear in the Major Version 5 fixture.

| Type | Major Version 4 repository | Member names found in the fixture |
|---|---|---|
| `ParameterExtensions` | Kelly-Revit-Logic-v4 | 4 of 4 |
| `OperationService` | Kelly-Revit-Logic-v4 | 7 of 11 |
| `VerticalSupportMember` | Kelly-Revit-v4 | 12 of 22 |
| `ElementExtensions` | Kelly-Revit-Logic-v4 | 15 of 33 |
| `LinkedLayoutPointExportView` | Kelly-Revit-v4 | 11 of 25 |
| `FabricationPartExtensions` | Kelly-Revit-Logic-v4 | 21 of 70 |
| `ViewExtensions` | Kelly-Revit-Logic-v4 | 5 of 22 |
| `SpoolManagerViewModel` | Kelly-Revit-v4 | 8 of 40 |
| `DocumentExtensions` | Kelly-Revit-Logic-v4 | 4 of 63 |
| `ConnectorTools` | Kelly-Revit-v4 | 1 of 12 |
| `TaskDialogSimple` | Kelly-Revit-Logic-v4 | 0 of 25 |

## Phases

Test counts are estimates. Run times are those counts at Major Version 5's measured rate (82 Logic tests in 867 seconds, 29 add-in tests in 248 seconds, both in Revit 2024).

| Phase | Where | Tests | Run time | Recommended |
|---|---|---|---|---|
| 1. Logic that needs no Revit | Kelly-Revit-v4 | 80 to 120 | seconds | Yes |
| 2. Logic that writes to models | Kelly-Revit-Logic-v4, in Revit | about 70 | about 12 minutes | Layout point part only (about 25) |
| 3. Commands that write to models or files | Kelly-Revit-v4, in Revit | about 80 | about 11 minutes | Layout point part only (about 30) |
| 4. Command contracts | Kelly-Revit-v4, in Revit | a few, each over every command | a few minutes | No |
| Everything else | both | | | No |

### Phase 1: Kelly-Revit-v4 without Revit

New project `test/Revit.Tests`, modelled on Kelly-Revit-UI's `test/Revit.UI.Tests`.

**Start with a proof:** one test, on `LayoutPointExportRows`, in 2024, 2025 and 2026. The Revit API is not copied to the test folder, so a type that has a Revit base type or field fails to load even when the member under test is Revit-free. If the proof fails, the phase's types move to phase 3.

In order of value:

1. **Layout points:** `LayoutPointExportRows`, `LinkedLayoutPointCsvFile`, `LinkedLayoutPointSourceColumn`, `LinkedLayoutPointExportFailure`, `LinkedLayoutPointSelectionLine`, `DataFileHeaderSchemaSets`, and the recipe converters. Start from `LayoutPointExportRowsTests` in Kelly-Revit-v5.
2. **Data files:** `DataStore`, `DataFiles`, and the constructors of `Component`, `Product`, `ServiceData`, `SystemData`, `MaterialAndLookups` and the other data transfer objects. Only their Revit-free members.
3. **File writing:** `MinimalXlsxWriter`, `XlsxSheet`, `CommaSeparatedValueFileTools`. Fixtures exist in Kelly-Windows-v3.
4. **Pipe import:** `PcfData`, `Reader`, `StandardUnits`, `VicMaterial`, `VtfrSettingsRow`. A `PcfDataTests` exists in Kelly-Domain.
5. **Small helpers:** `ListTools`, `RibbonButtonText`, the type converters, `ServiceProvider`, `DimensionModel`, `SpoolBillOfMaterial`.

### Phase 2: Kelly-Revit-Logic-v4 in Revit

New project `test/Revit.Logic.RevitTests`, modelled on Kelly-Revit-Logic-v5's project of that name. It also takes the 53 Revit-free members; they are too few for a project of their own.

- **Layout point part:** `CoordinateExtensions`, `CoordinateConversionExtensions`, `RevitLinkInstanceExtensions`, `LoadedRevitLink`, `ProjectLocationComboBoxItem`. `CoordinateExtensions` has no Major Version 5 fixture of the same name, and an error there puts wrong positions in files.
- **The rest:** `OperationService` (start, stop, roll back and dispose of transactions), `ParameterExtensions`, `ExternalParameterDefinition`, `SharedParameterElementExtensions`, `ElementDataExtensions`, and the members of `DocumentExtensions` that delete or bind.

### Phase 3: Kelly-Revit-v4 in Revit

New project `test/Tests.Revit`, modelled on Kelly-Revit-v5's.

- **Layout point part:** `LayoutPointExportCandidateFactory`, `LinkedLayoutPointExportViewModel`, `LayoutPointExportViewModelBase`, `LayoutPointFromCommaSeparatedValueImportViewModel`, `LayoutPointTools`.
- **The rest:** `SpoolManagerViewModel`, `SpoolCreateViewModel`, `ModuleManageViewModel`, `ModuleCreatorViewModel`, `SuspendedSupport`, `VerticalSupportMember`, `AutoUpdaterService`, `EventService`, `FabricationCustomDataUpdaterCommandV2`, and the item number commands.

Fabrication parts need the Kelly test model in `RevitTestModels`. The tests open an isolated copy of it, never the model itself.

### Phase 4: command contracts

One fixture that checks every command, push button and availability class for its attributes, constructor and icon, from Kelly-Revit-v5's `AddInContractTests`. It catches a button that does nothing, but ribbon changes are not expected before 2027-01-15.

## Setting up the projects

- **Never install the add-in by testing it.** Every build of Kelly-Revit-v4 installs it and makes it the active version, and a test project that references the add-in builds it. Copy `NoInstall.targets` from Kelly-Revit-v5 into the test project and pass it in the project reference itself, so a run cannot forget it. Prove this first: the installed files and manifests must keep their dates after a test build.
- Leave the test projects out of the solution files, so a Visual Studio build of the add-in does not build them.
- Set `SolutionName` on the project reference (`Kelly.Revit` or `Kelly.Revit.Logic`); without it the assembly is built as `Revit.dll`, which Revit cannot load.
- Import BuildConfigs through `$(KellyBuildConfigs)`, not by an absolute path as the Major Version 5 projects do.
- In-Revit projects use NUnit 3.13.3 and `ricaun.RevitTest.TestAdapter` 1.11.1, with versions in `Directory.Packages.props`. Set `NUnit.Timeout` to 45 minutes. The phase 1 project is in the same repository as phase 3, so it uses the same NUnit version.
- Neither repository grants `InternalsVisibleTo`. Reach non-public members by reflection rather than change the source.
- An in-Revit run needs Revit 2024 closed, and the active Kelly Tools For Revit manifest renamed to `.addin.x` for the run and back afterwards. Only one session at a time can run tests in Revit 2024.
- Phase 3 pins Kelly.Revit.Logic as a package, so it tests the released Logic code and not the Logic source beside it.

## When a test finds a defect

A failing test on existing code is reported, and fixed only when it is a fix you want before 2027-01-15. Tests are not adjusted to pass on wrong behaviour. A test left failing is marked ignored with the reason.

## Done means

- Every approved test passes in Revit 2024, and phase 1 passes in 2024, 2025 and 2026.
- Each new fixture has been seen to fail against deliberately broken code.
- The `AGENTS.md`, `README.md` ("Running the tests") and `Changelog.md` of each changed repository are updated in the same commit.

## What this plan does not know

- Whether Kelly-Revit-v4's types load in an ordinary test without Revit. The phase 1 proof answers it.
- How well the Major Version 5 fixtures fit: the table above compares names, not behaviour.
- The Revit 2025 and 2026 builds were not measured; the counts are for 2024.
