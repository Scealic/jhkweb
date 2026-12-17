# Placement rules: Virtual Construction Data Manager and its packages

The project part of the placement rules for a run on Virtual-Construction-Data-Manager and the Kelly packages it pins. The generic method (move record, finding, reviewing, compile probe, work packages) is in the skill's `references/placement-rules.md`; this file overrides it where they differ. The Revit add-in chain has its own project part, `../placement-rules.md`; its rules for Kelly-Windows-Data, Kelly-Windows and Kelly-Domain hold here too.

## The layers

Each Kelly layer is a NuGet package pinned by exact version in the layers above it, and may use only the layers below it. The format libraries are siblings: none references another.

| # | Layer name (move record) | Repository, project | What belongs there | May reference |
|---|---|---|---|---|
| 1 | Kelly-Windows-Data | Kelly-Windows-Data-v3, `src/Data.csproj` | The data core, with no file format or database of its own: data folder, manifest, hashes, records, reader and writer contracts, converters, caching, interfaces (`IRecord`, `ICache`). | BCL, Newtonsoft.Json (as today). Net481, Net80, Net100. |
| 1a | Kelly-Windows-Data-Csv, -Json, -SqlServer, -Sqlite, -Excel | the repository of the same name, `src/<Format>.csproj` | One format each: CSV (CsvHelper), JSON (Newtonsoft.Json), SQL Server (Dapper, Microsoft.Data.SqlClient), SQLite (Microsoft.Data.Sqlite), Excel workbooks (no package). Generic: no Kelly table, column or product meaning. | Kelly-Windows-Data (Excel references nothing). Net481, Net80, Net100; major version 1. |
| 2 | Kelly-Windows | Kelly-Windows-v3, `src/Logic.csproj` | Generic Windows and WPF helpers with no Kelly meaning: logging, files, text, measurements, prompts, WPF helpers, collections, hosting, workstation. | Kelly-Windows-Data (not the format libraries). |
| 3 | Kelly-Domain | Kelly-Domain, `src/Domain.csproj` | The Kelly business model: products, product codes (`Kelly.Domain.Identifiers.ProductCode`), fabrication, connectors, sizes, vocabulary. | Kelly-Windows, Kelly-Windows-Data, Newtonsoft.Json, CsvHelper. Not the SQL Server, SQLite, JSON or Excel libraries. |
| 4 | Data-Manager-Common | Virtual-Construction-Data-Manager, `src/VirtualConstructionDataManager.Common` (namespace `VirtualConstructionDataManager.*`, net10.0-windows) | What every tool shares: Data (settings, database targets, SQL Server access, snapshots), Services, Shell (`ITool`, `ILastCsvTool`, `DatabaseSession`), ProductList. No WPF type, no tool. | Everything below except the Csv, Json and Sqlite libraries; Dapper, Microsoft.Data.SqlClient, CommunityToolkit.Mvvm. |
| 4a | Data-Manager-ComponentEditor, -ItmProductImporter, -SqlDataExporter, -CategoryTypeLinker | Virtual-Construction-Data-Manager, `src/VirtualConstructionDataManager.<Tool>` (namespace `VirtualConstructionDataManager.<Tool>.*`, net10.0-windows) | One tool each: its models, data access, services and view models. Siblings: none references another. No WPF type. | Data-Manager-Common and what it references; ItmProductImporter also CsvHelper; SqlDataExporter also the Csv, Json and Sqlite libraries. |
| 5 | Data-Manager | Virtual-Construction-Data-Manager, `src/VirtualConstructionDataManager` (net10.0-windows) | Only the WPF app: `App`, `MainWindow`, views, resources, WPF implementations of Common's interfaces. | Common and every tool project. |

The lean split of 2026-12-03 (VCDM-86) replaced the single Core project with Common and one project per tool (Product Sizes was deleted on 2026-12-16, VCDM-115; Category Type Linker added 2026-12-14, CTL-1); `ProjectBoundaryTests` fails if a type leaves its project, a project references another tool or WPF, or a project other than SQL Data Exporter references the Csv, Json or Sqlite libraries. Code only one tool uses belongs in that tool's project, code two tools need in Common. Moving a type between these projects changes `ProjectBoundaryTests`' expected lists: put that in `requiredChanges`. `src/VirtualConstructionDataManager.ProductSizeUpdater` holds only `bin`/`obj` left from the rename to ITM Product Importer (PSU-125). The Data Manager is not a package: it builds with `dotnet build VirtualConstructionDataManager.slnx -c Debug` and tests with `dotnet test … -c Debug`, without a database.

## The user's rules

Hard rules; a move that breaks one is rejected.

1. **Nothing here knows the Revit API.** The packages name no application: not the Data Manager, not the Revit add-in. "Moved from …" provenance goes in the Changelog, never in XML docs of a package.
2. **MVVM types stay in the Data Manager** (the user's rule for the add-in, 2026-11-06, applied here by analogy until the user says otherwise): views, windows, user controls with code-behind, view models, models a view or view model binds to or fills, `ICommand` implementations, converters and behaviours. View models and models stay in Data-Manager-Common, views in Data-Manager. Only the code inside them may leave, as members of non-MVVM types. The approved exception is the generic `ProgressView` in Kelly-Windows.
3. **Production safety stays in the application.** `AppSettings.WriteRefusal`, `AppSettings.ComponentEditorWriteRefusal`, the Development and Production targets, `DatabaseSwitchAccounts` and the startup on Development are the Data Manager's policy (`AGENTS.md`, "Overarching rule"); never move or weaken them. No connection string or server name goes into a package.
4. **SQL Data Exporter keeps only its own code** (the catalog, its record types, the tool). A move must not change an exported file: a column, a record property, a file name or the manifest. `FormatLibrariesTests` must stay green.
5. **Known exceptions:** `CsvProductListReader` uses CsvHelper directly until `Kelly.Windows.Data.Csv` reads Windows-1252 on .NET 10 (KWDC-5); do not propose moving it. Product Codes are read only with `Kelly.Domain.Identifiers.ProductCode` (PSU-111).
6. **One type per file, named after the type; namespace matches the folder.** No non-XML comments.
7. Every package compiles for Net481 (C# 12), Net80 and Net100.

## What "a more appropriate layer" means

The lowest layer whose concern fits and whose references can satisfy it:

| The code uses or encodes | Belongs in |
|---|---|
| WPF types, dialogs, application resources, `App` | Data-Manager; Kelly-Windows if it is a generic WPF helper with no Data Manager meaning |
| One Data Manager tool, view models, settings, database target policy, SQL naming VCS tables or procedures | Data-Manager-Common |
| A Kelly business concept (products, product codes, sizes, fabrication content, services, materials) with no database access | Kelly-Domain |
| A generic non-data helper (text, numbers, collections, files, logging, workstation) | Kelly-Windows |
| Generic SQL Server plumbing (connections, parameterised commands, transactions, conflict checks, LocalDB, snapshots) with no VCS table names | Kelly-Windows-Data-SqlServer |
| Generic reading or writing of one format (CSV, JSON, SQLite, Excel) | that format library |
| Format-agnostic data contracts, the data folder, manifest, records, converters | Kelly-Windows-Data |

Also look for code too low: Kelly meaning inside a package belongs in Kelly-Domain or the Data Manager (an upward move is valid only if nothing left in the source layer or below still uses it, and the Revit add-in chain also consumes these packages: grep Kelly-Revit-Logic-v5, Kelly-Revit-UI and Kelly-Revit-v5 too).

**Duplication** counts as a move: a Data Manager helper that re-implements something Kelly-Windows, Kelly-Domain or a format library already has, or the same code in two Data Manager tools. Only report duplication you have read.

### Views, view models and models

Presentation stays (bindable properties, `ObservableProperty`/`RelayCommand` wiring, UI state, opening dialogs through `IMessageService` and `IFileDialogService`, orchestration). Rules, parsing, formatting, calculations, matching, SQL and file access inside them move to the lowest layer that fits, test-first, with a guard test that the old copy is gone.

## What makes a move unsafe or needs extra work

- `internal` members that must become `public` across assemblies (`InternalsVisibleTo`);
- a public type moved out of a package is `### Breaking` in that package's Changelog, and every consumer (the Revit add-in chain included) is repointed by a source package;
- a package change reaches the Data Manager only after the package is packed and the Data Manager's `Directory.Packages.props` is repinned (Kelly-Domain also reaches the Revit chain through Kelly-Revit-Logic);
- XAML `x:Class` and `clr-namespace` references, resources and pack URIs;
- `appsettings.json` keys and anything persisted by name;
- name clashes in the target or in global usings;
- Net481 and C# 12 in the packages (the Data Manager is net10.0 only).

## Project details for the generic method

- `sourceRepo` and `targetRepo` are the layer names in the first column above; `sourcePath` is relative to the repository folder, for example `src/VirtualConstructionDataManager.Common/Data/SqlServerSnapshotReset.cs`.
- Consumers are grepped in every repository above and in the Revit chain (Kelly-Revit-Logic-v5, Kelly-Revit-UI, Kelly-Revit-v5), source and tests.
- Compile probe of a format library: its `Directory.Build.props` finds BuildConfigs by a relative path, so pass `-p:KellyBuildConfigs=C:/repo/jhkweb/BuildConfigs/dotnet/.props/` when building a copy in the scratchpad. Data-Manager targets are not probed.
- `check-rules.pl` takes this file's `project.json` as its argument; its section 3 counts every `ICommand` and view file as protected, so hits in the packages are real.
