# ExternalParameterDefinition.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It is the list of JHK shared parameters: it gives each parameter name the GUID by which the tools and updaters find that parameter on an element, and it says which parameters a project is checked for and which can be added to the Kelly Assigners pane.

## Summary

- **Tools that depend on it:** 38 (the Service, System, Detailing Package, Line Number, Module Number and Spool Number assigners, Adopt All, the Kelly Assigners pane, Bill of Material, Assign Non Shop BOM View Filters, Stratus Detailing Package Views, Spool Creator, Spool Manager, Module Creator, Module Manager, Spool Clean By View, Suspended Support Manager, Extend Trapeze Rods, Reset Trapeze Rods, Sleeve Tagger, Racker, Create Grid, Update Grid, Export (layout points), Import (layout points), Export Linked, Weld Location, Valve Clearance Spheres, Set Part Item Number, Set Run Item Number, Reset Item Number, Custom Data Report, Dimension Data Report, Product Code Check, Coordinate Testing, Select Field Trim End, Sandbox, Windows Mockup)
- **Updaters that depend on it:** 16 (Fabrication Part Data, Default Values, Schedule Gauge, Material, System, Service Of Fabrication Part, Service Of Non Fabrication Part, Size, Suspended Support, Weld, End Preparation, Detailing Phase, Layout Discipline, Detailing Package, Line Number, the Kelly Assigners pane's added contexts)
- **Columns used:** 9 of 26
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A missing or renamed row makes its name resolve to nothing, and the tools and updaters that need that parameter stop with an error. A wrong GUID finds no parameter on the element, so reads return the default value.
- **Most important finding:** the code asks for parameters by name, and only 125 of the 291 names appear in the source, so renaming one of those rows breaks its tools while the other 166 rows matter only to the missing parameter check and the Kelly Assigners pane.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/ExternalParameterDefinition.csv` |
| Size and rows | 75.7 KB, 291 rows, 26 columns |
| Exported | 2026-12-15 from the General database |
| Source query | `dbo.USP_ExternalParameterDefinition_SelectAll_v20261117` |
| Record type | `ExternalParameterDefinitionRecord` in `Kelly-Domain/src/Parameters/ExternalParameterDefinitionRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.ExternalParameterDefinitions` (`Kelly-Domain/src/Data/DataStore.cs:212`).
2. `ExternalParameterDefinitionCache` builds one `ExternalParameterDefinition` per row, adding its group from `GroupTypeId.csv` and its categories for the running Revit version from `BuiltInCategoryBinding.csv` (`Kelly-Domain/src/Caches/ExternalParameterDefinitionCache.cs:57`), and indexes them by `DefinitionName`, case ignored, first row wins.
3. `App.OnStartup` registers a by-name resolver with `DefinitionRegistry` (`Kelly-Revit-v5/src/App.cs:64`). The rest of the code asks `DefinitionRegistry.Resolve`, mostly through definition sets (`Kelly-Domain/src/Definitions/DefinitionSetBase.cs:16`). The project set-up services get the whole list (`Kelly-Revit-v5/src/Services/EventService.cs:22`).

## Where it is used

### 1. Assigners and view filters

The assigners resolve their parameter by name, filter the elements that carry it and read or write it by GUID; the view filters look up the project's shared parameter by GUID (`Kelly-Domain/src/Definitions/DefinitionSetBase.cs:16`, `Kelly-Revit-Logic-v5/src/Elements/ElementFilterTools.cs:340`). The view filters also require the name to match (`Kelly-Revit-Logic-v5/src/Documents/DocumentExtensions.cs:1588`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Service assigner: value set, clear, adopt, hide, isolate, fill and line color | Trade.All | The parameter read, written and filtered on |
| System assigner: value set, clear, adopt, hide, isolate, fill and line color | Trade.All | The same, for JHK System Signature |
| Detailing Package assigner: value set, clear, adopt, hide, isolate, line color | Trade.All | The same, for JHK Detailing Pkg |
| Line Number assigner: value set, clear, adopt, hide, isolate, line color | Trade.All | The same, for JHK Line Number |
| Module Number assigner: value set, clear, adopt, hide, isolate, line color | Trade.All | The same, for JHK Module Number |
| Spool Number assigner: value set, clear, adopt, hide, isolate, line color | Trade.All | The same, for JHK Spool Number |
| Adopt All | Trade.All | Which parameters are read from the adopted element |
| Kelly Assigners pane | Trade.All | The built-in rows, and which shared parameters can be added as contexts |
| Assign Non Shop BOM View Filters | Trade.All | The parameters the filters test |
| Stratus Detailing Package Views | Trade.All | The parameters the view filters test |

The pane offers a shared parameter as an added context when `IsAssignerContext` is true, it is not deprecated, its data type is NUMBER or TEXT and it is not one of the built-in rows (`Kelly-Domain/src/Parameters/ParameterDefinitionRules.cs:41`), and the project's parameter has the matching data type (`Kelly-Revit-Logic-v5/src/Parameters/SharedParameterElementExtensions.cs:211`). A NUMBER definition gets the number rule for a new value (`Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerContexts.cs:98`).

### 2. Spools, modules, bills of material and supports

These tools resolve their parameters through definition sets and read or write them by GUID (`Kelly-Revit-Logic-v5/src/Elements/ElementDataExtensions.cs:31`).

| Tool or updater | Module | What the file affects |
|---|---|---|
| Bill of Material: Shop, Field, Module | Trade.All | JHK BOM Type written to the selection |
| Spool Creator | Trade.All | The parameters of spoolable elements and the new spool's values |
| Spool Manager | Trade.All | The spool and item values shown and written |
| Module Creator | Trade.All | The module parameters written |
| Module Manager | Trade.All | The module values read and the BOM type written |
| Spool Clean By View | Trade.All | The spool parameters read and cleared |
| Suspended Support Manager | Trade.All | The support dimensions read and written, and the product range filter |
| Extend Trapeze Rods | Trade.All | The vertical member parameters read and written |
| Reset Trapeze Rods | Trade.All | The same, when resetting |
| Set Part Item Number | Trade.Duct | The item number read and written |
| Set Run Item Number | Trade.Duct | The item numbers read and written |
| Reset Item Number | Trade.Duct | The item number cleared |
| Weld Location: Shop, Shop Tack, Field, Field Fit, Field Fit Tack | Trade.Pipe | The weld location parameter written |

### 3. Layout points, penetrations and placement

The same name and GUID lookup, for the layout point, penetration tag and product range parameters.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Sleeve Tagger | Trade.All | The tag values written to penetrations |
| Racker | Trade.All | The product range filter that picks elements |
| Create Grid | Trade.All | The layout point values written |
| Update Grid | Trade.All | The layout point values updated |
| Export (layout points) | Trade.All | Which family instances are layout points and the values exported |
| Import (layout points) | Trade.All | The values written to placed points |
| Export Linked | Trade.All | The values read from linked points |

### 4. Reports, checks and developer tools

| Tool or updater | Module | What the file affects |
|---|---|---|
| Valve Clearance Spheres | Trade.Pipe | The product range filter that finds the valves |
| Custom Data Report | Trade.Contenter | The JHK values in the report |
| Dimension Data Report | Trade.Contenter | The JHK values read for the report |
| Product Code Check | Trade.Contenter | The JHK values compared |
| Coordinate Testing | Trade.Developer | The product range filter |
| Select Field Trim End | Trade.Developer | The field trim parameters read |
| Sandbox | Trade.Developer | The product range read |
| Windows Mockup | Trade.Developer | The product codes listed |

### 5. The updaters

Every updater writes parameters it resolves by name. The Fabrication Part Data, Default Values, Schedule Gauge, Material, Service Of Fabrication Part, Size, Suspended Support, Weld, End Preparation, Detailing Phase and Layout Discipline updaters also run in a manual update; the other four auto updaters are the assigner updaters.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Fabrication Part Data, Default Values, Schedule Gauge, Material updaters | Host | The parameters written to elements |
| System, Service Of Fabrication Part, Service Of Non Fabrication Part updaters | Host | The system and service parameters written |
| Size, Suspended Support, Weld, End Preparation updaters | Host | The size, support, weld and end preparation parameters written |
| Detailing Phase, Layout Discipline, Detailing Package, Line Number updaters | Host | The phase, discipline, package and line number parameters written |
| Kelly Assigners pane added contexts updater | Trade.All | The parameter the pane's value is written to |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

### 6. The missing shared parameter check

When a project is opened or created, the add-in takes the definitions that are not deprecated, not retired and bound to at least one category, and reports each whose GUID is not in the project (`Kelly-Revit-Logic-v5/src/Documents/DocumentExtensionsJhk.cs:104`, `Kelly-Domain/src/Parameters/ParameterDefinitionRules.cs:22`). With the installed data that is 211 definitions in Revit 2024 and 2025, and none in 2026 and 2027.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Project open and create | Host | Which parameters are reported as missing |

## Columns

| Column | Used | For |
|---|---|---|
| `DefaultValue` | No | - |
| `DefinitionDataCategory` | No | - |
| `DefinitionDataType` | Yes | Which definitions the pane offers, and the rule for a number |
| `DefinitionDescription` | No | - |
| `DefinitionGroup` | No | - |
| `DefinitionGuid` | Yes | Finds the parameter on an element and in the project; retired check |
| `DefinitionName` | Yes | The name the code asks for; element filters and messages |
| `DefinitionUserModifiable` | No | - |
| `DefinitionVisible` | No | - |
| `DocumentBindings` | Copied only | - |
| `ElementBindings` | No | - |
| `GroupInProperties` | No | - |
| `GroupName` | No | - |
| `GroupTypeId` | Key | Finds the row in `GroupTypeId.csv` |
| `Id` | Key | Finds the rows in `BuiltInCategoryBinding.csv` |
| `InternalNotes` | No | - |
| `IsAllowVaryBetweenGroupInstance` | No | - |
| `IsAssignerContext` | Yes | Which definitions the pane offers |
| `IsAutoLoad` | No | - |
| `IsDeleteFromExternalDefinition` | No | - |
| `IsDeprecated` | Yes | Leaves the definition out of the missing check and the pane |
| `IsForceDeleteFromDocument` | Copied only | - |
| `ParameterUnit` | No | - |
| `SortOrderPrimary` | Yes | The order in which the missing check looks |
| `SortOrderSecondary` | Yes | The order within the primary order |
| `StorageType` | No | - |

## What does not use it

- **The parameter names in the code:** `Names.DefinitionsInternal` is a fixed list in the code, not built from the file, so the two can drift apart.
- **Retired parameters:** the purge of retired parameters follows the list in `Kelly-Domain/src/Parameters/RetiredSharedParameters.cs`, not `IsForceDeleteFromDocument`.
- **Deleting all JH Kelly shared parameters:** it takes every shared parameter element whose name starts with `JHK ` (`Kelly-Revit-Logic-v5/src/Documents/DocumentExtensions.cs:1079`).
- **Creating and binding parameters:** no code creates a project parameter from this file or sets its categories; the revision stamp writes its own temporary definition file.
- **Create Product Range Schedules:** it finds the JHK Product Range field by name in the schedule, without this file.

## Data findings

- **Definitions the code never names:** 166 of 291 names are not written in the source, among them the `JHK ENG`, `JHK FAB`, `JHK EL` and `JHK QC` groups. They are only checked for in projects, and a few are offered as pane contexts.
- **Retired parameters are still listed:** all 7 retired definitions are rows. 5 are marked deprecated; `JHK BIM Lite` and `JHK Description Flag` are not. The missing check skips all 7 either way.
- **Sort orders have no visible effect:** the missing names are collected in a set and the message sorts them by name.
- **Columns that disagree and are not read:** `GroupInProperties` is `INVALID` for 39 rows whose `GroupTypeId` is Data.
- **Constant columns:** `DefinitionVisible` is true and `IsDeleteFromExternalDefinition` is false in every row.
- **Reload Data does not reach every tool:** definition sets held in `DefinitionSetCache` are built once per Revit session (`Kelly-Domain/src/Caches/DefinitionSetCache.cs:15`), so tools that use them keep the old names and GUIDs until Revit restarts.
- **No duplicate keys:** `Id`, `DefinitionName` and `DefinitionGuid` are unique.

## Method

Traced by text search and reading the source on `develop`, tests left out. The list of tools comes from a name-based call search from each command, so it was not read line by line. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
