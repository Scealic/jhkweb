# Context for the csv-data-file-usage-report skill

- **Settings file:** `C:/repo/jhkweb/.claude/skill-context/csv-data-file-usage-report/settings.json` (application name, data folder, repositories, store and accessor files, report folder). Change a path there, not in the skill.
- **Report folder:** `C:\repo\jhkweb\Planning\CSV Data File Usage Reports`. It belongs to the outer jhkweb repository, on `develop`.

## How the code reads the files

- `DataStore.Load` (Kelly-Domain) reads each record type in `DataStore.RecordTypes` once at startup, or on Reload Data, and checks it against `manifest.json` (SHA-256 and row count). A listed record type whose file is missing stops the load. Files for other record types are ignored.
- Code reaches the rows through `DataFiles.<List>`, `DataFiles.Store.<List>` or `DataFiles.Store.Find...`, or a `DataStore` passed in. `App.Caches` (Kelly-Revit-v5) registers the lists; a registration alone is not a use.
- Some files become model types through a `RecordCache<Record, Model>` (Product, Component, ServiceData, SystemData, Terminology, ExternalParameterDefinition, ProductRange).
- `ServiceData`, `SystemData` and `Component` are also type names: check which one a line means.
- `CustomDataUpdater.csv` and `FabricationPartCustomData.csv` hold nearly the same data. Major Version 5 loads the second, into a list still named `CustomDataUpdaters`.
- The source on `develop` can differ from the installed build. The report describes the source.

## Fixed wording

- **Load failure**, first sentence of "If the file were missing or wrong", for every loaded file: "A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start." (`DataFileLoader`, Kelly-Revit-Logic-v5). For a file that is not loaded, write: "Nothing in Major Version 5 would change."
- **Manual update row**, for an updater the manual update reruns: "Manual update (Update Project, Update Active View, Update Selection, Spool Manager)", module Trade.All. Check in the updater's configuration that it is one of them; the four assigner updaters are not.

- **Record type** of a file that is not loaded: "None in Major Version 5; `manifest.json` names `<Record>`".
- **Panes that count as one tool:** the Kelly Assigners pane.

## Cross-checks

- `Planning/Code Analysis/2026-11-11 KTR5 Data File Usage.md`: every file, in brief.
- `Planning/Code Analysis/2026-12-27 KTR Updater Data File Usage.md`: the updaters.
- `Planning/Code Analysis/Data File Deprecation/2026-12-27 Kelly Tools For Revit 5 Data File Deprecation Plan.md`: the plan to retire each file.
