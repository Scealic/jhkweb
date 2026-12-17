# Kelly Tools For Revit v4: production readiness audit, 2026-12-10

Scope: Major Version 4 and the code it ships:
- Kelly-Windows-Data-v2 `0bcfdd9`;
- Kelly-Windows-v2 `56f0bdd`;
- Kelly-Revit-Logic-v4 `35ba4b7`;
- Kelly-Revit-v4 `679c2c4`;
- the Kelly.Windows.Data.Csv and .Json packages 1.26.1203.1258 it pins.

This is the `dotnet-wpf-production-readiness` audit. It is stricter than the release readiness check of the same day (`2026-12-10 Release Readiness Check.md`), which looked at regressions in the release build. Nothing in source was changed.

## Verdict: NOT READY

There are three blockers:

1. **Out-of-support runtime.** The Revit 2025 and 2026 builds target .NET 8, which went out of support on 2026-11-10.
2. **Unit test gate failure.** The two Revit layers have no tests at all, and Kelly-Windows-v2 has 107 members that fail the gate.
3. **Exposed secrets.** SMTP and file-server credentials are in Kelly-Windows-v2's git history on GitHub, and the Telerik licence key is committed in Kelly-Revit-v4.

**Context for the first two:**
- **The .NET 8 blocker is outside this code's control.** Revit 2025 and 2026 themselves still run on .NET 8: the installed `RevitAPI.runtimeconfig.json` in both says `8.0.0`. Autodesk is moving both to .NET 10.
- **The missing Revit-layer tests are a recorded decision.** The v4 Revit repositories' `AGENTS.md` overrides TDD for them, and v4 retires no later than 2027-01-30. Under this audit's rule the gate still fails.

## 1. Gate table

| Area | Status | Evidence |
|---|---|---|
| Build, all 12 configurations | PASS | `--no-incremental`, 0 errors: Data and Windows Net481/Net80/Net100; Logic and add-in 2024/2025/2026 |
| Warnings | PASS (Low) | Data and Windows 0. Logic 9 (8 × CS0419 ambiguous cref, 1 × CS0162). Add-in 6 distinct (Telerik TKL002/TKL004/TKL101, licence registered at run time) |
| Analyzers, nullable, warnings as errors | FAIL (Medium) | `AnalysisLevel 12` only. No `Nullable`, no `TreatWarningsAsErrors`. `NoWarn CS1591;MSB3052;CA1416;IDE0028;CA1418` without a reason (`Output.Build.props:8`, `OutputRevit.Build.props:11`, add-in `Revit.csproj:49`) |
| Tests | PASS | Data 163/163 and Windows 817/817 in Net481, Net80 and Net100. Run twice, no failures, no skips, no flaky tests |
| Coverage (Net80) | PARTIAL | Kelly.Windows.Data: 100% lines, 97% branches. Kelly.Windows: 83% lines, 83% branches, 14 classes at 0%. Revit layers: no tests, so no coverage |
| Unit test gate | **FAIL (Blocker)** | Section 3 |
| Supported runtimes | **FAIL (Blocker)** | Section 2, finding B1 |
| Vulnerable or deprecated packages | PASS | `dotnet list package --vulnerable/--deprecated --include-transitive`: none, for Logic and the add-in in 2024 and 2026 (this covers the lower Kelly packages transitively) |
| Secrets | **FAIL (Blocker)** | B3, B4 |
| SQL | PASS | No `SqlConnection`/`SqlCommand` in the four `src` trees. `NoSqlServer.Build.targets` guard passes on Logic and the add-in |
| Deserialization | PASS | No `TypeNameHandling`, `BinaryFormatter` or `XmlSerializer`. JSON is read through `StrictJsonReader` |
| Static analysis (CodeQL) | FAIL (Medium) | No workflow in any repository |
| MVVM separation | FAIL (Medium) | H6 |
| Threading | PASS | No `async void`, `.Result`, `.Wait()`, `GetAwaiter().GetResult()`, `Task.Run` or threads. Everything runs on the Revit thread |
| Unhandled exception handling | FAIL (High) | H1 to H4 |
| Logging | FAIL (Medium) | M1 |
| Data integrity | PASS (Low notes) | Data folder writes go through a temp file and a move. Manifest SHA-256 is checked on load. Schema version is not compared (L2) |
| CI and reproducible build | FAIL (High) | H7 |
| Code signing | FAIL (High) | H8 |
| Installer | NOT VERIFIED (High) | H9 |
| Version visible in app | PASS | About window shows the assembly version (`ApplicationAboutModel.cs:17`) |
| Telerik licence in Release | PASS, with a risk | Registered in `App.RegisterTelerikLicense`, no trial banner in the hands-on checks. The key expires about 2028 and is in source (B4) |
| DPI and accessibility | FAIL (Medium) | M5 |
| README: deploy, rollback, logs | FAIL (Low) | M6 |
| Revit host: transactions, updaters, events | PASS | `OperationService` disposes and rolls back. Updaters are unregistered in `Stop`. All 20 `+=` in `EventService` have their `-=` |
| Revit host: dependency isolation | NOT VERIFIED (High) | H5 |

## 2. Findings

### Blockers

**B1. Revit 2025 and 2026 builds target .NET 8, out of support since 2026-11-10.**
- **Where:** `BuildConfigs/dotnet/.props/Revit.Build.props` (Net80 for 2025 and 2026).
- **Consequence:** the add-in gets no runtime security fixes. Microsoft's support policy ended .NET 8 support on 2026-11-10. Autodesk is moving Revit 2025 and 2026 to .NET 10 with no API change. Revit 2027 already runs on .NET 10, and v4 does not build for 2027.
- **Fix:** when Autodesk's .NET 10 update for each year ships, build the 2025 and 2026 add-in on `Net100`. Kelly.Windows.Data and Kelly.Windows already build and test there. Until then the risk sits with the host, not the add-in. Treat this as accepted risk, with an owner and a date, rather than ship-blocking.

**B2. Unit test gate fails.** See section 3.

**B3. SMTP and file-server credentials in Kelly-Windows-v2 git history.**
- **Where:**
  - commit `52e5d2d` ("Initial File Commit"): `EmailService.SetSmtpClientNew` with a `NetworkCredential` user name and password, and `src/Handlers/FileHandler.cs:39,41` with `_s1`/`_s2`, passed to `new NetworkCredential`;
  - commit `c5803aa` removed the `EmailService` credentials.
- **Consequence:** the remote is `github.com/jhkweb/Kelly-Windows-v2`. Anyone with read access can read live credentials, whatever the current source says. The current source is clean.
- **Fix:**
  - rotate both passwords now;
  - if the repository is or may become anything but private, rewrite the history (`git filter-repo`) and force-push, which is the maintainer's call;
  - run a full secret scanner (gitleaks) across all eighteen repositories, because this scan used eight patterns only.

**B4. Telerik licence key committed in source.**
- **Where:** `Kelly-Revit-v4/src/teleriklicense.cs:1` (`EvidenceAttribute`, a perpetual RCWPF JWT that expires about 2028). The file is tracked and not ignored. It was last changed in `0964ea6`.
- **Consequence:** the key can be reused if the repository leaks.
- **Fix:** generate the file at build time from a secret (environment variable or CI secret), git-ignore it, and rotate the key in the Telerik account.

### High

**H1. 130 of 155 `IExternalCommand.Execute` methods have no try/catch.**
- **Where:** for example `Documents/Commands/**/Arrange*Command.cs` and `WindowMockupCommand.cs:9`. `CoreCommand.InitializeCommand` (Logic `BaseClasses/CoreCommand.cs:29-45`) throws when no document is open.
- **Consequence:** any exception goes to Revit's generic error dialog and leaves no Kelly log entry.
- **Fix:** one template method in `CoreCommand` that catches, logs, sets `message` and returns `Result.Failed`.

**H2. `App.OnStartup`, `App.OnShutdown` and the `App()` constructor are unguarded.**
- **Where:**
  - `OnStartup` (`App.cs:89-153`): the UI application lookup, `InstantiateApplicationServices` and `LogApplicationInformation` can throw out of it;
  - `OnShutdown` (`App.cs:77-87`): it calls `ServiceProvider.Stop`, which has no catch per service, so one failure skips the later services' unsubscribes and updater unregistering;
  - the constructor (`App.cs:20-26`): it creates and deletes log files with no guard.
- **Fix:**
  - wrap each one and log;
  - in `Stop`, catch per service;
  - fall back to no logging when the log folder fails.

**H3. No global exception handlers.**
- **Where:** there is no `DispatcherUnhandledException`, `AppDomain.UnhandledException` or `TaskScheduler.UnobservedTaskException` handler in any v4 `src`.
- **Fix:** attach the handlers while a Kelly window is open, and log what they catch.

**H4. `ExceptionExtensions.HandleIt` shows a modal dialog and never logs.**
- **Where:** `Kelly-Windows-v2/src/Extensions/ExceptionExtensions.cs:6-58` shows a `MessageBox` with the full stack trace and does not log. It is used at 62 call sites in the Revit layers.
- **Consequence:** handled errors leave no trace in the log. A per-element path such as `GetDefinition` can raise one dialog per element.
- **Fix:** log first, then show one dialog, rate-limited. Also split out the message builder so it can be tested (G1).

**H5. No assembly isolation inside Revit.**
- **Where:** Newtonsoft.Json, Serilog, CsvHelper, Telerik 2026.2.520, ExcelDataReader, ObjectsComparer and System.Management are loaded into Revit's process. There is no `AssemblyResolve` handler or `AssemblyLoadContext`.
- **Consequence:** whichever add-in loads first wins. A different Newtonsoft.Json or Serilog from Revit, Dynamo or another add-in gives `FileLoadException` or `MissingMethodException` at run time.
- **Not checked:** a smoke test beside the add-ins the users actually run.
- **Fix:** an `AssemblyResolve` handler pinned to the install folder (Net481), or an `AssemblyLoadContext` (Net80).

**H6. View models call dialogs and windows directly.** This finding is listed under MVVM in the gate table.
- **Dialogs:** 12 view model files call `TaskDialog` directly, for example:
  - `SpoolManagerViewModel.cs:489,533,588,632,707`;
  - `LayoutPointExportViewModelBase.cs:268,321`.
- **Windows:** several view models reach `Window`, `ParentOfType<Window>()` or `FindChildByType<RadGridView>`, for example:
  - `LayoutPointFromCommaSeparatedValueImportViewModel.cs:216,306,479`;
  - `SpoolManagerViewModel.cs:565,664,689`.
- **Code-behind:** 25 code-behind files hold 2,953 lines; the largest is `LayoutPointToCommaSeparatedValueFileExportView.xaml.cs` at 542 lines.
- **Fix:** an `IDialogService` and a view interface. These are also the seams the Revit-layer tests need.

**H7. No CI, and the build cannot be reproduced from a clean clone.**
- **What's missing:** no pipeline in any repository.
- **What ties the build to this machine:**
  - the build needs `C:\Repo\NugetPackages` (`Package.Build.props:15`);
  - the Kelly and Telerik feeds are only in the user's NuGet.Config;
  - BuildConfigs must sit beside each repository;
  - Office interop comes from a GAC `HintPath` (`Kelly-Revit-v4/src/Revit.csproj:74`), so building needs Office installed.
- **Consequence:** only one machine can produce a release, and no gate runs on a merge.
- **Fix:** a workflow with the feeds as secrets, and the Office interop from a package.

**H8. No code signing.**
- **Where:** no signtool, `SignAssembly`, certificate or `.pfx` in BuildConfigs, the repositories or the `.ise`.
- **Consequence:** "unknown publisher" prompts, no tamper evidence, and IT may block the add-in.
- **Fix:** sign the DLLs and the MSI.

**H9. Installer not verified.**
- **Version:** `Kelly-Revit-v4/.build/Kelly-Tools-For-Revit.ise` names ProductVersion 4.26.1026.1106, while the installed build is 4.26.1210.1339. The user has uncommitted changes to it, which this audit left alone.
- **What could not be confirmed:**
  - UpgradeCode and major upgrade;
  - silent install and uninstall;
  - launch conditions for .NET Framework 4.8.1 or .NET 8.
- **Today's install path:** releases are installed by the MSBuild targets (`AddinInstall.Build.targets`), not by the installer.
- **Fix:** make the MSI the single release route, and test `msiexec /i /qn`, upgrade over the previous version, and `/x`.

### Medium

**M1. Logs go to a hard-coded, machine-wide `C:\Projects\Revit\Application`.**
- **Where:** `Kelly-Revit-Logic-v4/src/Extensions/PathExtensions.cs:254,260`.
- **Consequence:** the logs of every user on a machine mix. The add-in needs write rights at `C:\`.
- **What's logged:** startup writes the product version (good) and also the machine and user names.
- **Fix:** `%LOCALAPPDATA%\JH Kelly\Kelly Tools For Revit\Logs`.

**M2. The Telerik JWT is shown in a dialog on licence failure.**
- **Where:** `App.cs:131-142`. The dialog asks the user to screenshot it to an email address that is misspelled ("JHELLY").
- **Fix:** show only `IsValid` and `Type`, and log the rest.

**M3. Empty catches swallow parse errors.**
- **Where:** `ViciousFileBasedSystemPipePlaceTools.cs:402,427` (`catch { }`).
- **Consequence:** a bad unit value silently places a point at 0.
- **Not read:** 14 other one-line `catch` sites.
- **Fix:** `double.TryParse`, and report the row.

**M4. Long synchronous exports with no cancellation.**
- **Where:** for example the `ViewScheduleToXlsx*` commands and `FamilySharedParameterReportCommand.cs:30`. Progress is shown only at startup.

**M5. Accessibility and DPI.**
- **Accessibility:** none of the 33 XAML files has `AutomationProperties`. 14 set keyboard properties.
- **DPI:** there is no DPI setting; the add-in inherits Revit's DPI context.
- **Not checked:** layout at 150 to 200% and on mixed-DPI monitors.

**M6. The READMEs miss deployment, rollback and log location.**
- **What's there:** none of the four READMEs has an uninstall or rollback section. The add-in's Installer section is 8 lines.
- **Fix:** add Deployment, Rollback (`.addin.x` rename) and Troubleshooting (log path) sections.

**M7. Stray files in Kelly-Windows-v2.**
- **Where:** `SqlQuery_1.sql` (a stored procedure script) and `Kelly.Core.Tests.zip` are tracked at the repository root.
- **Fix:** review and delete.

### Low

- **L1. A personal identity check in the release build:** `App.cs:99`, `IsDeveloperExecuting` compares the Revit user name to a hard-coded value.
- **L2. No schema version comparison:** `DataManifest.CurrentSchemaVersion = 1`, but the loader never rejects a newer schema. The SHA-256 check and missing columns are the only guard.
- **L3. Settings files written in place:** `StandardUnits.cs:72` and the PointToPipe settings are not written through a temp file and a move, so a crash can truncate them.
- **L4. Non-XML comments:** they remain in Kelly-Windows-v2 `src` (`ExceptionExtensions`, `FileServices`, `WindowBehaviors`, `ObjectExtensions`) and in some tests, against `SHARED-AGENTS.md`.
- **L5. Dead code:** `EmailService` is `file`-scoped, `[Obsolete]`, unreachable and hard-codes mailbox addresses. Delete it.

## 3. Unit test gate

**Method:**
- **Name matching:** a declaration parser listed every type and member. A member counts as tested when its name appears in a test method of a file that also names its type.
- **Branch heuristic:** a member is marked PARTIAL when it has 3 or more branches and its test cases number half its branches or fewer.
- **Read by hand:** about 120 rows, by reading the test and the source.
- **Not read:** the other 385 non-exempt rows rest on name matching, so EXECUTED ONLY is under-counted.
- **Not listed:** enum values (339), which are exempt.

The full table, 1,351 rows, is in `2026-12-10 Production Readiness Unit Test Gate.csv`, beside this file. No `[ExcludeFromCodeCoverage]` is used anywhere.

| Repository | Tested | Partial | Executed only | Missing | Exempt | Gate |
|---|---|---|---|---|---|---|
| Kelly-Windows-Data-v2 | 43 | 1 | 0 | 0 | 529 (475 record columns covered by the reflection tests in `RecordTests`) | FAIL (1: `DataFolderWriter.Replace`) |
| Kelly-Windows-v2 | 354 | 36 | 4 | 67 | 317 | FAIL (107) |
| Kelly-Revit-Logic-v4 | 0 | 0 | 0 | about 619 members of 110 types | – | FAIL, no test project |
| Kelly-Revit-v4 | 0 | 0 | 0 | about 2,391 members of 822 types | – | FAIL, no test project |

### Top gaps: Kelly-Windows-v2 and Kelly-Windows-Data-v2

| # | Type | Member | Status | Suggested test cases |
|---|---|---|---|---|
| G1 | `ExceptionExtensions` | `HandleIt`, `SimulateIt` | MISSING | Seam: split a pure `BuildErrorDetails(Exception)` from the dialog, with an injected presenter. Cases: type, message, inner exception, null inner |
| G2 | `ArgumentExtensions` | `Validate` (6 overloads) | PARTIAL | Every invalid branch is blocked by G1's dialog. With the presenter seam: null, empty, below minimum count, throw and no throw |
| G3 | `FileServices` | `SetVettedFullPath`, `VetDirectoryPath`, `OpenFile` | PARTIAL or MISSING | Seam: a message presenter and a process starter. Cases: empty path, empty name, path over 255 characters, directory creation fails |
| G4 | `DoubleExtensions` | `CeilingToFeetInchFraction`, `FloorToFeetInchFraction` | MISSING | Exact value, 11.99" carrying to 1', 0, negative, denominators 16, 1 and 0 |
| G5 | `ConstructionServices` | `RoundPartialInchDown`, `RoundPartialInchUp`, `CleanFraction`, `ConvertDecimalFeetToFractionalFormat` | PARTIAL | The `roundToNearest <= 0` guard, an exact multiple, the 1e-9 edge, stray characters, and the conversion's 24 branches (10 cases today) |
| G6 | `ProgressBarService` | `LoopEnd`, `LoopSkipped`, `ProcessComplete`, `Dispose`, `Render`, the time members (11) | MISSING | Seam: an injected clock and an `IProgressView`. Cases include `CompletedItems == 0` (division) |
| G7 | `WindowExtensions` | `HeightCheck`, `Move`, `GetEffectiveSize`, `GetEffectiveHeight` | PARTIAL or MISSING | Extract the working-area math. Cases: three positions, height 0, window taller than the screen, unknown enum value |
| G8 | `WindowBehaviors` | 4 members | MISSING | A pure `Recenter` and an STA test. Cases: first layout pass, maximized, `SizeToContent.Manual` |
| G9 | `DetailingPackage`, `LineNumber`, `ModuleNumber`, `ProductCode`, `SpoolNumber` | `==`, `!=`, `GetHashCode`, `ToString` (20) | MISSING | Equal, unequal, null on either side, hash equal for equal values, format |
| G10 | `ClipboardTools` | 7 members | MISSING | An `IClipboard` seam, or an STA round trip. Cases: text, list, format absent |
| G11 | `UserPrincipalExtensions` | `GetManager`, `IsInGroup`, `GetTitle`, `GetDirectoryEntry` | MISSING | Seam: an `IDirectoryLookup` over Active Directory |
| G12 | `CodeLocations` | `GetClassAndMethod`, `GetClassMethodAndCaller`, `GetFullCodePath` | MISSING | Call from a test and assert on the names |
| G13 | `VisualTreeExtensions` | `FindChild` | MISSING | STA visual tree: null parent, direct child, nested child, no match |
| G14 | `BitmapExtensions`, `ImageServices` | `SaveToJpeg`, `BitmapToBitmapSource` | MISSING | Temp file, JPEG header, overwrite, size kept |
| G15 | `StringExtensions` | `StripAllButAlphaNumericSpacesHypenUnder`, `FixInch`, `ToLogDevelopment` | MISSING | Characters kept and removed, empty, null. For `ToLogDevelopment`, make the folder a parameter |
| G16 | `LoggerServices`, `StringBuilderExtensions` | `OpenFile`, `DeleteOldLogFiles`, `Write` (open-file branch) | MISSING or PARTIAL | A process starter seam, and a temp folder with old and new files |
| G17 | `ObjectExtensions` | `IsList`, `IsObservableCollection`, `WriteToLog` | PARTIAL | Array, `List<T>`, `ObservableCollection<T>`, a non-collection, null |
| G18 | `FractionTools` | `GreatestCommonDenominator` | MISSING | It is `[Obsolete]`: delete it, or test it against `GreatestCommonDivisor` |
| G19 | `EnumCacheKey` | `Equals(object)`, `GetHashCode` | EXECUTED ONLY | Equal keys, different keys, null, another type |
| G20 | `DataFolderWriter` (Kelly-Windows-Data-v2) | `Replace` | PARTIAL | Target absent, target present, the move fails |

### Revit layers: the cheapest first tests

No test project exists, so every member is MISSING.

**Types that could be tested today without Revit:**
- `RibbonButtonText`;
- `LayoutPointExportRows`;
- `MinimalXlsxWriter`;
- `PcfReaderController.PcfData`;
- `LayoutPointExportProgress`;
- `VicMaterial`.

**Types that need one seam each:**
- `DataStore` (build it from a temp `DataDirectory`);
- `CommaSeparatedValueFileTools.IsHeaderSchemaCorrect` (split the `TaskDialog` out);
- `StandardUnits` (pass the path in);
- `LinkedLayoutPointSourceNameConverter`.

**What it takes:** a `Kelly-Revit-v4` "without Revit" test project and `InternalsVisibleTo`. Given the retirement date (2027-01-30), the maintainer may prefer to accept this gap for v4 and record it, rather than build the project.

## 4. Not checked, and how to check it

| Item | How |
|---|---|
| XAML binding errors at run time | Open each window in Revit with WPF trace output on (`PresentationTraceSources`), or read Revit's debug output |
| 14 one-line `catch` sites, and whether the 25 guarded commands wrap the whole `Execute` | Read each one |
| Dependency conflicts in Revit | Load v4 beside Dynamo and the users' other add-ins, and run the most-used commands in each year |
| Installer upgrade, silent install and uninstall, and launch conditions | Build the MSI, then on a clean VM: `msiexec /i /qn`, upgrade over 4.26.1210.926, `msiexec /x` |
| Standard user | Install and run under a non-admin account (log folder at `C:\Projects`, settings writes) |
| DPI 100 to 200% and mixed-DPI monitors | Open the main windows at each scale |
| Full secret history | Run gitleaks over every repository's full history |
| Whether the GitHub repositories are private | GitHub settings, maintainer |
| Format libraries (Csv, Json) at the pinned commits | Their develop branches are Major Version 3 now. Test at commits `407b510` and `a1dc807` |
| Branch coverage of the Revit layers | Needs in-Revit tests, which don't exist |
| Coverage of the Windows layers in Net481 and Net100 | Measured on Net80 only, with `-p:DebugType=portable` (the shared props set `DebugType None`, so a default run instruments nothing) |

Sources for the runtime dates:
- [.NET and .NET Core Support Policy](https://dotnet.microsoft.com/en-US/platform/support/policy/dotnet-core);
- [.NET 8 and .NET 9 end of support](https://devblogs.microsoft.com/dotnet/dotnet-8-9-end-of-support/);
- [Autodesk: Revit 2025/2026 migration to .NET 10](https://blog.autodesk.io/call-for-preview-testing-revit-2026-2025-migration-net-10/);
- [Migrating Revit to .NET 10](https://help.autodesk.com/cloudhelp/2027/ENU/Revit-WhatsNew/files/GUID-8D7A4715-EAF8-4BD1-BE78-061F900D0BCE.htm).
