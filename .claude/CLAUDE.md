# jhkweb root

## Layout

`C:\repo\jhkweb` holds sibling repositories, each with its own git, `develop` and `main`; run git per repository with `git -C <repository>`. The root is also its own git repository (worked on `develop` since 2026-12-07, remote `origin` = `github.com/Scealic/jhkweb`, pushed with the sibling repositories by the `git-push-develop-branch` skill) that tracks only the working documents at this level: the glossary at the root (`UBIQUITOUS-LANGUAGE.md`), `Planning`, `RevitTestModels`, `Software Delivery Reports` (the weekly reports of the `software-delivery-report` skill, kept at the root by the maintainer's choice), `.claude` and the root `Directory.Build*.targets`. `Planning` holds working documents that span repositories, in seven groups: `Backlog` (Linear estimates, hygiene, splits, cycles), `Code Analysis` (layer moves, naming, SOLID, YAGNI, coverage, access modifiers), `Databases`, `Features` (one folder per tool or feature), `Reports`, `Specifications` and `Documentation`. Put a new document in the matching group, in a topic subfolder, never loose at the `Planning` or root level. Material that concerns one repository alone (code, SQL scripts, installer files) goes in that repository instead. Delete a report once it is applied and a newer one replaces it; git keeps the history. Its `.gitignore` lists every sibling repository folder: add a new repository's folder there when one is cloned here. A plain `git` command run at the root acts on this outer repository, not on any sibling.

The Major Version 5 repositories and folders have plain names; the Major Version 4 ones end in the repository's own major version (`-v2`, `-v4`). Kelly Tools For Revit (KTR) v5 is built from `Kelly-Windows-Data`, `Kelly-Windows`, `Kelly-Domain`, `Kelly-Revit-Logic`, `Kelly-Revit-UI` and `Kelly-Revit`; v4 from `Kelly-Windows-Data-v2`, `Kelly-Windows-v2`, `Kelly-Revit-Logic-v4` and `Kelly-Revit-v4`. Each is its own GitHub repository, worked on `develop`. The four v4 repositories are not checked out here: read v4 code on GitHub, or clone all four beside the others when a v4 fix needs them. Besides BuildConfigs they need two format libraries, Kelly-Windows-Data-Json (pinned by Kelly-Revit-Logic-v4) and Kelly-Windows-Data-Csv (pinned by Kelly-Revit-v4). The layer names in these instructions (Kelly-Revit, Kelly-Windows, …) mean the layer, in whichever of its repositories; as a folder or GitHub name they are the v5 repository. The old `main-v2`/`main-v4` branches of the v5 repositories are a read-only archive. When a develop→main pull request deletes the remote `develop`, the next push recreates it; set the local branch to track `origin/develop` again.

The layers (the stack and pinning are in `SHARED-AGENTS.md`, below):

- **Kelly-Windows-Data / Kelly-Windows / Kelly-Domain**: Revit-free code (data access, WPF/Windows helpers, domain types such as `DefinitionRegistry`, `ScopeType`).
- **Kelly-Revit-Logic**: Revit API logic (documents, views, elements, MEP, spools, updaters, purges, `OperationService` transactions).
- **Kelly-Revit-UI**: shared ribbon, command and MVVM framework, selection filters, availability base classes.
- **Kelly-Revit**: the add-in. `src/` is a host (`App.cs` startup, `EventService`, `RibbonService`); every ribbon tab is a module DLL under `modules/` (AllTrade, PipeTrade, DuctTrade, Contenter, Manager, Developer).
- **BuildConfigs**: shared MSBuild property files, imported by absolute path (`C:\Repo\jhkweb\BuildConfigs\dotnet\.props\*.props`) in v5, and in v4 through `$(KellyBuildConfigs)`, which each v4 repository's `Directory.Build.props` points at the BuildConfigs beside it. v4 projects share `Revit.Build.props` (Revit layers; Revit API from the `Nice3point.Revit.Api` packages, so no Revit install is needed to build) and `Framework.Build.props` (Windows layers), and keep package versions in each repository's `Directory.Packages.props` (central package management).
- **VCS-Database-General-Schema / VCS-Database-Content-Schema**: SQL Server schema projects (branches `develop` and `production`) for the databases that SQL Data Exporter, a tool of Virtual-Construction-Data-Manager (the standalone Kelly-Revit-Data-Exporter until 2026-11-25), exports to the CSV data files. Neither major version of the add-in reaches SQL Server; both read data files: Major Version 5 in `C:\JHK_REVIT\Add-ins\KTR\V5\Data` (mirrored by the JHK REVIT update script from `\\vcdetailing\Detailing\TEMPLATES\JHK_REVIT`, where the exporter writes; the mirror deletes files the share does not hold), Major Version 4 in `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data`.

## Claude Code configuration

Each repository has a checked-in `.claude/settings.json` (allows `dotnet build`/`test`/`restore`/`list`, read-only git commands and `tasklist`; denies new branches and pushes to `main`), and a git-ignored `.claude/settings.local.json` for personal entries. A change to these permissions goes into every repository's copy. Claude may install a v5 build when asked. Commands and `launch.json` that span repositories stay in this root `.claude`. Skills that span repositories live in the user's personal skills folder, `C:\Users\childebran\.claude\skills`; put a skill in a repository's `.claude/skills` only when it concerns that repository alone.

## Backlog

Each repository's backlog is its Linear team in the workspace "Virtual Construction" (`https://linear.app/jhkelly-ktr`); its `AGENTS.md` names the team. The rules shared by every team are in `BuildConfigs/LINEAR.md` (imported through `SHARED-AGENTS.md`, and by the two VCS schema repositories, which use KWDSS); BuildConfigs keeps no backlog. The KTR team rules are here, because only the root and the `Kelly-Revit*` repositories may name the application:

@LINEAR-KTR.md

## Agent rules

The rules shared by the Kelly .NET repositories (the v5 and v4 layer repositories, the format libraries and Virtual-Construction-Data-Manager), including the stack, building and in-Revit testing, live once in `BuildConfigs/SHARED-AGENTS.md`:

@../BuildConfigs/SHARED-AGENTS.md

Each of those repositories' `AGENTS.md` adds only that repository's rules and pitfalls (the v4 Revit repositories override TDD: they have no tests), and its `CLAUDE.md` imports both (`@../BuildConfigs/SHARED-AGENTS.md`, `@AGENTS.md`). BuildConfigs and the two VCS schema repositories have their own standalone `AGENTS.md`, imported by a `CLAUDE.md` of `@AGENTS.md`. Change a shared rule in `SHARED-AGENTS.md`, not in each repository.

## Building

Beyond the shared rules:

- `Kelly-Revit-Logic` and `Kelly-Revit` name their assembly `$(SolutionName)`. Building a project file outside its solution needs `-p:SolutionName=Kelly.Revit.Logic` (or `Kelly.Revit`); otherwise the assembly is built as `Revit.dll`, which fails to load inside Revit (`BadImageFormatException`). Kelly-Revit-UI defaults it.
- Package file names drop the leading zero of the minutes (`0932` → `.932`). To give every project of one release the same version, pass `-p:VersionCalculated=<v> -p:FileVersionCalculated=<v>`.
- **Building Kelly-Revit installs the add-in** (Program Files and the ProgramData `.addin` manifest) for that Revit year. To build or test without replacing the installed add-in, add `"-p:CustomAfterMicrosoftCommonTargets=C:\repo\jhkweb\Kelly-Revit\test\Tests.Revit\NoInstall.targets"`.
- Each major version installs to `C:\Program Files\JH Kelly\Kelly Tools For Revit\V<n>\<year>` and `C:\ProgramData\Autodesk\Revit\Addins\<year>\Kelly Tools For Revit <n>.addin` (BuildConfigs' `AddinInstall.Build.targets`). Only one version can load in a Revit year, so an install renames the other versions' manifests (and an unversioned `Kelly Tools For Revit.addin`) to `.addin.x`: the version installed last is active.
- The root `Directory.Build.targets` (not in any repository) stops builds in `Kelly-Revit` from installing and warns `KTR0004` instead. Pass `-p:InstallAddin=true` to install a v5 build on purpose. `Kelly-Revit-v4` builds install, when it is checked out.
- **Other Claude Code sessions often build and test here at the same time**, in the same checkout (no worktrees) and against the same Revit 2024. Before a build or an in-Revit run, check `tasklist | findstr /i "dotnet MSBuild Revit.exe ricaun"`. If another session is building the same repository or holds that Revit year, wait and retry; never end a process you did not start. A build that fails because `obj` files vanished mid-build is such a collision: retry it rather than chasing the error. A test run that reports 0 tests means the filter matched nothing, not that the tests passed.

```bash
dotnet build Kelly-Domain/Kelly.Domain.slnx -c Net80 -p:GeneratePackageOnBuild=false
dotnet build Kelly-Revit-Logic/Kelly.Revit.Logic.slnx -c 2026 -p:GeneratePackageOnBuild=false
```

## Testing

Beyond the shared rules. Two kinds of NUnit tests:

| Repository | Without Revit | Inside Revit |
|---|---|---|
| Kelly-Windows-Data | `tests/Data.Tests.csproj` | – |
| Kelly-Windows | `tests/Logic.Tests.csproj` | – |
| Kelly-Domain | `tests/Domain.Tests.csproj` | – |
| Kelly-Revit-Logic | – (every Logic test runs inside Revit) | `test/Revit.Logic.RevitTests` |
| Kelly-Revit-UI | `test/Revit.UI.Tests` | `test/Revit.UI.RevitTests` |
| Kelly-Revit | – | `test/Tests.Revit` |

```bash
dotnet test Kelly-Revit-Logic/test/Revit.Logic.RevitTests/Revit.Logic.RevitTests.csproj -c 2024 -p:SolutionName=Kelly.Revit.Logic -p:GeneratePackageOnBuild=false --filter "FullyQualifiedName~PurgeTests"
dotnet test Kelly-Revit-UI/test/Revit.UI.RevitTests/Revit.UI.RevitTests.csproj -c 2024 -p:GeneratePackageOnBuild=false
```

- The "without Revit" project (UI) cannot call the Revit API at run time (RevitAPI.dll is not copied); it covers pure logic, names and argument checks.
- The `*.RevitTests` projects use **ricaun.RevitTest.TestAdapter**: `dotnet test` starts the Revit version of the configuration, runs the tests on Revit's thread and closes Revit (`-p:RevitTestKeepOpen=true` keeps it open). A full Logic run takes about 30 minutes, so the Logic project sets `NUnit.Timeout` (assembly metadata, in minutes) to 45.
- The Markdown test log is written by a VSTest logger, `BuildConfigs/dotnet/TestLogger`, imported through `BuildConfigs/dotnet/.props/Test.Build.props`; under ricaun the tests can't log themselves. Logger errors go to `%LOCALAPPDATA%\Kelly Unit Test Logs\errors.txt`.
