# ServiceData.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It gives each service its color, layout discipline and layout color, and it decides which services can be written to the JHK Service parameters and colored in a view.

## Summary

- **Tools that depend on it:** 5 (Service assigner on the ribbon, the Kelly Assigners pane, Fill Color For Service Signature, Line Color For Service Signature, Stratus Detailing Package Views)
- **Updaters that depend on it:** 3 (Service Of Fabrication Part, Service Of Non Fabrication Part, Layout Discipline)
- **Columns used:** 7 of 13
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A service with no matching row makes the service updaters empty JHK Service Name, Abbreviation and Signature and clear JHK Navis System on the element, leaves the layout point discipline values as they are, and gets no view filter.
- **Most important finding:** two rows carry a space after the abbreviation (ids 26 and 27, the condenser water services CWR and CWS), so no element matches them, and the service updaters empty the service values of a fabrication part on either service.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ServiceData.csv` |
| Size and rows | 67.4 KB, 723 rows, 13 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.USP_ServiceData_SelectAll_v20241010` |
| Record type | `ServiceDataRecord` in `Kelly-Domain/src/Projects/ServiceDataRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStore.ServiceRecords` (`Kelly-Domain/src/Data/DataStore.cs:221`).
2. `ServiceCache` turns each row into a `ServiceData` model (`Kelly-Domain/src/Caches/ServiceCache.cs:9`, built at `Kelly-Revit-Logic-v5/src/Caches/DataFileService.cs:74`). The values are copied as they are, spaces included (`Kelly-Domain/src/Projects/ServiceData.cs:6`).
3. The rest of the code uses `DataFiles.Services` or `DataFiles.FindServicesBySignatures` (`Kelly-Domain/src/Data/DataFiles.cs:32` and `:60`). Both match the signature, "Name Abbreviation", ignoring case but not spaces, and the first row in file order wins (`Kelly-Domain/src/Signatures/ServiceSignatureTools.cs:37`, `Kelly-Domain/src/Signatures/ColoredSignatureLookup.cs:31`).

## Where it is used

### 1. The service written to an element

`ServiceElementWriter` takes a fabrication part's own service name and abbreviation, or the chosen service for any other element, and looks it up in the file (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/ServiceElementWriter.cs:47`). On a match it writes JHK Service Name, Abbreviation and Signature from the row, and sets JHK Navis System to the material "Service - (signature)", creating it in the row's color when the model has none (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/ServiceElementWriter.cs:56`).

With no match it writes empty text to the three parameters and no material (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/ServiceElementWriter.cs:66`). A non-fabrication element is left as it is only while no service is chosen.

The Service Of Fabrication Part updater is on by default and runs when a part is added or its JHK Service Signature changes. The Service Of Non Fabrication Part updater is off until Service Auto Assign is switched on.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Service Of Fabrication Part updater | Host | The service values and material of a fabrication part |
| Service Of Non Fabrication Part updater | Host | The chosen service written to an added non-fabrication element |
| Service assigner (ribbon): add to selected | Trade.All | The service values and material of the selected elements |
| Kelly Assigners pane, Service | Trade.All | The same as the ribbon; both use the same writers |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the Service Of Fabrication Part updater on existing elements |

### 2. Layout point discipline

The Layout Discipline updater matches an element's JHK Service Name and Abbreviation and writes the row's `LayoutColorName` to the layout point discipline color and `LayoutDiscipline` to the discipline name (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/LayoutDisciplineElementDataModel.cs:19`). With no match it writes nothing, so old values stay. It is on by default and runs when an element is added or changed.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Layout Discipline updater | Host | The layout point discipline name and color |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

### 3. View filters by service

Each tool finds the service signatures of the elements in a view and adds one view filter for each that has a row, in the row's color (`Kelly-Revit-Logic-v5/src/Views/SignatureViewFilterTools.cs:58` and `:66`, `Kelly-Revit-Logic-v5/src/Views/ViewFilterExtensions.cs:109`). Signatures without a row get no filter. When none matches, the tool shows a prompt instead.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Fill Color For Service Signature | Trade.All | Which services get a filter, and its fill color |
| Line Color For Service Signature | Trade.All | Which services get a filter, and its line color |
| Stratus Detailing Package Views | Trade.All | The service line color filters of each package view (`Kelly-Revit-Logic-v5/src/Views/StratusViewTools.cs:71`) |

## Columns

| Column | Used | For |
|---|---|---|
| `Abbreviation` | Yes | With `Name`, the signature that is matched; written to JHK Service Abbreviation |
| `ActivityCode` | No | - |
| `ColorAutoCad` | Copied only | - |
| `ColorBlue` | Yes | The material and view filter color |
| `ColorGreen` | Yes | The material and view filter color |
| `ColorRed` | Yes | The material and view filter color |
| `Discipline` | No | - |
| `DisciplineSubName` | No | - |
| `Id` | Copied only | - |
| `LayoutColorName` | Yes | The layout point discipline color |
| `LayoutDiscipline` | Yes | The layout point discipline name |
| `Name` | Yes | With `Abbreviation`, the signature that is matched; written to JHK Service Name |
| `SystemId` | No | - |

## What does not use it

- **The Service list on the ribbon and in the pane:** it comes from the fabrication services loaded in the model (`Kelly-Revit-Logic-v5/src/Caches/ServiceDocumentCache.cs:22`), not from this file. A service can be listed and still have no row here.
- **`System.csv`:** a separate list of systems with its own colors and activity codes. The code matches services to systems on name and abbreviation, not on `SystemId`.
- **Layout Point Export and Suspended Support:** they read the layout point discipline parameters from the element (`Kelly-Revit-Logic-v5/src/LayoutPoints/LayoutPointRecipeIngredients.cs:49`, `Kelly-Revit-Logic-v5/src/Supports/SuspendedSupport.cs:303`), not the file. A change here reaches them only after the Layout Discipline updater has run.

## Data findings

- **Two rows can never match:** ids 26 and 27 hold `CWR` and `CWS` with a trailing space. The element side is trimmed (`Kelly-Revit-Logic-v5/src/Parameters/ParameterValueExtensions.cs:90`), the row is not, and the comparison is exact apart from case. No other row holds the same name and abbreviation. `System.csv` has both without the space.
- **Twelve signatures on two rows:** the first row wins. For 8 of them the rows differ in layout discipline or layout color, for example Natural Gas NG (Natural Gas, Yellow before Process Piping, Blue) and Compressed Air CA. For 5 the color differs, including Process Water WP, which differs in color only.
- **An existing material keeps its color:** the updaters create "Service - (signature)" only when the model has no material of that name, so a color changed in the file does not reach a model that already has it. The view filter tools use the new color.
- **Systems are missing for 32 service signatures:** `System.csv` has no row with the same name and abbreviation, so choosing one of them selects no system.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
