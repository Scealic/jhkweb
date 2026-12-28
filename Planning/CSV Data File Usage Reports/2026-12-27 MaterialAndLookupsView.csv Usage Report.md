# MaterialAndLookupsView.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** For parts whose component takes its material from the placed part, it turns the part's fabrication material and material group into the values the Material updater writes into JHK Material Description and JHK Material Type.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** 1 (Material)
- **Columns used:** 7 of 8
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A part whose material and group have no row makes the Material updater fail with an error instead of being skipped; a wrong row writes a wrong material description or type on the part.
- **Most important finding:** one part whose fabrication material is not in the file stops the Material updater for its whole batch, and in a manual update also the seven updaters after it.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/MaterialAndLookupsView.csv` |
| Size and rows | 6.3 KB, 117 rows, 8 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `Fabrication.Material`, joined to its material group and lookup tables |
| Record type | `MaterialAndLookupsViewRecord` in `Kelly-Domain/src/Products/MaterialAndLookupsViewRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.Materials` (`Kelly-Domain/src/Data/DataStore.cs:216`), and the store indexes the rows by `Name` and `MaterialGroupDotName`, keeping the first row of a pair (`Kelly-Domain/src/Data/DataStore.cs:48`).
2. No cache is built from it. `MaterialAndLookups.TryLoadFrom` copies a found row into a `MaterialAndLookups` model (`Kelly-Domain/src/Products/MaterialAndLookups.cs:28`).
3. The only lookup is `DataStore.FindMaterial` (`Kelly-Domain/src/Data/DataStore.cs:139`). It ignores case and trailing spaces, keeps leading spaces, and never matches a null (`Kelly-Windows-Data-v3/src/Services/RecordIndex.cs`).

## Where it is used

### 1. Material description and type of a part whose component defers to the part

When a part's component has the material type `[AlternateLookup]`, the Material updater reads the fabrication part's material name and group from the fabrication configuration and looks them up here (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/MaterialElementDataModel.cs:51`). JHK Material Description is the type abbreviation, code abbreviation, specification and grade joined, leaving out `-` (`Kelly-Domain/src/Products/MaterialDescriptionTools.cs:20`). JHK Material Type is the type description (`Kelly-Domain/src/Products/MaterialDescriptionTools.cs:41`). Other components take these values from `ComponentAndLookupsView.csv` and do not read this file.

When no row matches, the model keeps no values and `GetMaterialDescription` is still called with null (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/MaterialElementDataModel.cs:68`), which throws (`Kelly-Domain/src/Products/MaterialDescriptionTools.cs:20`). The updater reads all its parts before it writes any (`Kelly-Revit-Logic-v5/src/Updaters/ElementService.cs:136`). In the automatic run the failure is only logged (`Kelly-Revit-Logic-v5/src/Updaters/AutoUpdater.cs:74`). In a manual update the error is shown and the run ends (`Kelly-Revit-Logic-v5/src/Updaters/ManualUpdaterRunner.cs:67`), so the service, size, suspended support, weld, end preparation, detailing phase and layout discipline updaters do not run.

The updater is on by default and runs by itself when an element is added (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/MaterialAutoUpdaterConfiguration.cs:6`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Material updater | Host | JHK Material Description and JHK Material Type of an added fabrication part |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

## Columns

| Column | Used | For |
|---|---|---|
| `Id` | Copied only | - |
| `MaterialCodeDotNameAbbreviation` | Yes | Part of JHK Material Description |
| `MaterialGradeDotName` | Yes | Part of JHK Material Description |
| `MaterialGroupDotName` | Key | Matched to the part's material group |
| `MaterialSpecificationDotName` | Yes | Part of JHK Material Description |
| `MaterialTypeDotDescription` | Yes | The text of JHK Material Type |
| `MaterialTypeDotNameAbbreviation` | Yes | Part of JHK Material Description |
| `Name` | Key | Matched to the part's material name |

## What does not use it

- **Components with their own material type:** their description and type come from `ComponentAndLookupsView.csv` (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/MaterialElementDataModel.cs:38`).
- **The gauge of a sheet metal part:** the Schedule Gauge updater takes it from the component's schedule, or from the component's material type and `Gauge.csv` (`Kelly-Domain/src/Products/GaugeNameResolver.cs:54`), not from the part's material in this file.
- **Elements that are not fabrication parts:** the updater takes fabrication parts only (`Kelly-Revit-Logic-v5/src/Updaters/ElementServices/MaterialElementService.cs:8`).

## Data findings

- **A material without a row is not handled:** the installed `ComponentAndLookupsView.csv` has 568 components with the material type `[AlternateLookup]` (567 sheet metal, 1 piping). Any of their parts with a material and group outside these 117 rows causes the failure above. Which materials the fabrication configurations in use hold was not checked.
- **96 rows name no real material type:** their `MaterialTypeDotDescription` is `The Default Record` and their abbreviation is `-`. The code leaves out only `-`, so a matching part gets `The Default Record` as its JHK Material Type and, unless the row has a grade, an empty JHK Material Description.
- **The code never contributes:** `MaterialCodeDotNameAbbreviation` is `-` in every row.
- **The specification never contributes:** it is `-` in 116 rows and `[AlternateLookup]` in the other, and both are left out. A description from this file is therefore the type abbreviation and the grade.
- **No duplicate keys:** no material name and group appears twice.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
