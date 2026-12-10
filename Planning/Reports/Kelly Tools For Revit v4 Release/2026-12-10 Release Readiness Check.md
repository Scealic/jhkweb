# Kelly Tools For Revit v4: release readiness check, 2026-12-10

Scope: Major Version 4 and its dependencies only:
- Kelly-Windows-Data-v2;
- Kelly-Windows-v2;
- Kelly-Revit-Logic-v4;
- Kelly-Revit-v4;
- the Csv and Json format library packages v4 pins.

Asked for by Chris: run a full analysis, and if every unit test passes and the analysis finds everything working, build, repin and install.

**Result:** the release build 26.1210.1339 is installed in Revit 2024, 2025 and 2026. The check found one regression, in the KTR4-122 speed-up, and it is fixed in that build. One item still needs a hands-on check in Revit (see the end).

## 1. Repositories and pins

| Repository | Branch | State before the build | Pins |
|---|---|---|---|
| Kelly-Windows-Data-v2 | develop | clean, pushed | none (bottom layer) |
| Kelly-Windows-v2 | develop | clean, pushed | Kelly.Windows.Data 2.26.1210.926 |
| Kelly-Revit-Logic-v4 | develop | clean, pushed | Kelly.Windows 2.26.1210.1138, Kelly.Windows.Data.Json 1.26.1203.1258 |
| Kelly-Revit-v4 | develop | pushed; Chris's two installer project files uncommitted (left alone) | Kelly.Revit.Logic 4.26.1210.1139, Kelly.Windows.Data.Csv 1.26.1203.1258 |

The format libraries are a special case:
- **The packages v4 uses:** Kelly.Windows.Data.Csv and Kelly.Windows.Data.Json 1.26.1203.1258. They were built from commits `407b510` (Csv) and `a1dc807` (Json), against Kelly.Windows.Data 2.26.1203.1257.
- **Why they aren't rebuilt:** both repositories' develop branches have since moved to the Major Version 3 core (Kelly.Windows.Data 3.x). A rebuild from develop would mix the two cores, so the packages stay as they are.
- **Install check:** the installed `Kelly.Windows.Data.Csv.dll` is 1.26.1203.1258, as expected.

## 2. Unit tests

| Repository | Net481 | Net80 | Net100 |
|---|---|---|---|
| Kelly-Windows-Data-v2 | 163 passed | 163 passed | 163 passed |
| Kelly-Windows-v2 | 817 passed | 817 passed | 817 passed |

- **No tests by design:** Kelly-Revit-Logic-v4 and Kelly-Revit-v4. Their `AGENTS.md` override the testing rule, because the code needs Revit. They are checked by building and by hands-on checks.
- **Not re-run:** the format libraries' tests, because their develop code is Major Version 3 and is not what v4 ships. The shipped packages are unchanged since the 12-10 release build, which passed every hands-on check.

### Do all the unit tests that could exist, exist?

No. A script looked for every member and type declared in `src` that no test names anywhere.

- **The counts are rough:** private fields and constants are included even when tests cover them through other members, so the real gap is smaller than the totals.
- **These gaps are not new:** none of the code changed in this release is among them.
- **Whether each member could be tested:** the "Can it have a test?" column groups the untested members by how easy that would be.

| Repository | Members | Not named in a test | Where the gaps are | Can it have a test? |
|---|---|---|---|---|
| Kelly-Windows-Data-v2 | 555 | 361 | 41 record types (`src/Records`): their column properties, about 330 of the 361 | Yes, cheaply: one reflection test per record that writes and reads every column. |
| | | | `DataFolderWriter` (`Dispose`, `ThrowIfCommitted`), `RecordMapper` (`Convert`, `MapRemaining`), `DataDirectory`, `DataManifest.Settings` | Yes: plain file and mapping logic. |
| Kelly-Windows-v2 | 704 | 246 | Pure logic: `DoubleExtensions.CeilingToFeetInchFraction`/`FloorToFeetInchFraction`, `ConstructionServices.RoundPartialInchDown`/`Up`, `FractionTools.GreatestCommonDenominator`, `StringExtensions.FixInch`/`StripAllButAlphaNumericSpacesHypenUnder`, `EnumExtensions` options, `ObjectExtensions.IsList`/`IsObservableCollection`, `ObjectDumper`, `FileServices` vetting, `CodeLocations`, the identifier patterns and operators | Yes. |
| | | | WPF and Windows: `WindowBehaviors`, `WindowExtensions`, `ProgressBarService` members, `BitmapExtensions`, `ImageServices`, `ClipboardTools` | Mostly yes, on an STA thread; the clipboard tests need a desktop session. |
| | | | Machine or network: `EmailService` (SMTP), `UserPrincipalExtensions` (Active Directory), `ScreenInfo` (monitor API), `NativeMethods` | Only behind a seam (an interface for SMTP or AD) or as argument checks. |
| | | | 50 types never named, mostly enums (`Nouns`, `Adjectives`, `CommandType`, ...) | Enums need only a values test, if any. |

The `dotnet-test-coverage-check` skill can file these gaps as issues (KWD2 and KW2) after one approval.

## 3. Builds and warnings

Every layer was built from scratch (`--no-incremental`) in every configuration. There are no errors.

| Layer | Configurations | Warnings |
|---|---|---|
| Kelly.Windows.Data | Net481, Net80, Net100 | none |
| Kelly.Windows | Net481, Net80, Net100 | none |
| Kelly.Revit.Logic | 2024, 2025, 2026 | 8 × CS0419 (ambiguous `ArgumentNullException` cref), 1 × CS0162 (`FabricationPartExtensions.SetCustomData105ComponentId`, disabled on purpose with a `return`) |
| Kelly.Revit (add-in) | 2024, 2025, 2026 | Telerik TKL002, TKL004, TKL101 (no licence file at build time) |

- **The Telerik warnings are harmless:** the add-in registers its licence key when it starts (`App.RegisterTelerikLicense`, KTR4-102), and none of the hands-on screenshots shows a trial banner.
- **The Logic warnings are old:** they were there before this release.

## 4. Review of the changes since the first release build (26.1210.926)

| Repository | Commits | What changed |
|---|---|---|
| Kelly-Windows-v2 | `140691b` | `LayoutPoint.IsValid` renamed `IsWellFormed` (KW2-16) |
| Kelly-Revit-Logic-v4 | `2742649` | repin only |
| Kelly-Revit-v4 | `ee6e62f`, `4630fbf`, `62a6af1` | Layout Point Export: faster (KTR4-122); Is Valid follows the recipe (KTR4-123, KTR4-124) |

A separate reviewer read the diffs with no knowledge of the intended answers. The checks below were done by reading the code.

**One regression found, now fixed (KTR4-122):**
- **What went wrong:** since KTR4-122, a scope change filters the rows it already has instead of rebuilding them from Revit. Save To Element, Reset, Update Coordinates and Export write to the hosts, so after any of them the rows kept their old Is Saved, Is Exported and signature state until Reload.
- **Fix:** the first scope change after such a write rebuilds the rows, as every scope change did before. Other scope changes stay fast.
- **Where:** Kelly-Revit-v4 `eb2c74f`, in the release build. Not yet checked in Revit.

**Checked, nothing wrong:**
- **Scope sets:** they are rebuilt from the current view and selection, so they are never stale. An empty view or selection gives an empty set, and Document is not added twice.
- **Events:** the window's `PropertyChanged` handler is attached once, in both windows. The grid's filters survive the swap to a new list of rows.
- **Linked Layout Point Exporter:** it keeps its own scope logic and shares only the grid fill.
- **Shared coordinates:** the transform equals the old `ToSharedCoordinate`, is used only when shared coordinates are on, and is applied after the link transform.
- **Saved points:** they are looked up by host element ID, rebuilt on each load, and copied before matching.
- **Check All/None:** the flag is reset in a `finally` block, and no filtering runs before the checkboxes are wired up.
- **Save To Element:** `IsWellFormed` gives the same set of points as the old `IsValid`. No `LayoutPoint.IsValid` reference is left in `src`.

**Other scans of the diffs:** no `//` comments, TODOs, connection strings, passwords or `USP_` literals were added. The add-in's `NoSqlServer.Build.targets` guard passes on every build.

## 5. Open v4 issues (Linear: KTR4, KTRL4, KW2)

- **Urgent or High:** none open. All eight Urgent and nine High issues are Done.
- **In Review:** only KTR4-122 (the speed-up). Its hands-on check is below.
- **Backlog:** 62 Medium or Low issues, all with a workaround or none of them blocking. Most were accepted for the first release build. The Medium bugs most likely to be noticed are:
  - KTR4-32, KTR4-33, KTR4-34 and KTR4-35 (Layout Point Export edge cases);
  - KTR4-36 (Layout Point Import without point families);
  - KTR4-37 (Olet Check uses the wrong project);
  - KTR4-38 (Point to Pipe ignores a typed path);
  - KTR4-40 and KTR4-41 (Spool Manager);
  - KTR4-42 and KTR4-43 (Suspended Support Manager);
  - KTR4-114 (a failed startup service still reports success).

## 6. Release build 26.1210.1339

| Layer | Version | Commit |
|---|---|---|
| Kelly.Windows.Data | 2.26.1210.1339 (Net481, Net80, Net100) | Kelly-Windows-Data-v2 `0bcfdd9` |
| Kelly.Windows | 2.26.1210.1339, pins Kelly.Windows.Data 2.26.1210.1339 | Kelly-Windows-v2 `56f0bdd` |
| Kelly.Revit.Logic | 4.26.1210.1339 (2024, 2025, 2026), pins Kelly.Windows 2.26.1210.1339 | Kelly-Revit-Logic-v4 `35ba4b7` |
| Kelly.Revit (add-in) | 4.26.1210.1339, pins Kelly.Revit.Logic 4.26.1210.1339 | Kelly-Revit-v4 `679c2c4` |

- **Installed** in Revit 2024, 2025 and 2026, with Revit closed. Each year's `Kelly Tools For Revit 4.addin` manifest is active. The installed `Kelly.Revit.dll`, `Kelly.Revit.Logic.dll`, `Kelly.Windows.dll` and `Kelly.Windows.Data.dll` carry the 26.1210.1339 versions.
- **Tests:** the unit tests ran on the same code just before the build. Per the build-and-repin rule they were not run again on the packages.
- **Not pushed:** the commits above are on develop only.

## Still to check by hand

- **KTR4-122:** in Layout Point Export, change the scope and check that it is faster and shows the same rows. Then click Save To Element, change the scope, and check that Is Saved shows the new state.
