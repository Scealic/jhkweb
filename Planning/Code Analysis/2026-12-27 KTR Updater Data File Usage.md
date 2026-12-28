# Kelly Tools For Revit updaters and the CSV data files (2026-12-27)

Question: how do the auto updaters and manual updaters of Kelly Tools For Revit use the CSV data files, if at all?

Method: each updater was traced in the source on `develop`, from its configuration through its element service and data model to the `DataStore` lookup. Row counts and gaps come from the installed Major Version 5 files, exported 2026-12-15. Nothing was run in Revit.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 7edd528 |
| Kelly-Revit-Logic-v5 | 25299c4 |
| Kelly-Revit-v5 | 84fae5d0 |
| Kelly-Revit-v4 | cc1ac6e |

The use of the files by the whole add-in, not only the updaters, is in `2026-11-11 KTR5 Data File Usage.md`.

## Summary

| | Updaters | Look up values in CSV data | Do not |
|---|---:|---:|---:|
| Major Version 5, auto updaters | 16 | 10 | 6 |
| Major Version 5, manual update (reruns 11 of those) | 11 | 8 | 3 |
| Major Version 5, Fabrication Custom Data Updater V1 and V2 | 2 | 2 | 0 |
| Major Version 4, auto updaters | 21 | 13 | 8 |
| Major Version 4, manual update | 16 | 10 | 6 |
| Major Version 4, Fabrication Custom Data Updater V1 and V2 | 2 | 2 | 0 |

- **No updater opens a CSV file.** The files are read into memory at startup or by Reload Data, and the updaters search those lists. The manual update does not read the files again.
- **Major Version 5 auto updaters and manual update look up values in 12 files.** The two Fabrication Custom Data Updaters add 2 more.
- **Every updater except the Assigner pane's added contexts also needs the 2 parameter definition files**, `ExternalParameterDefinition.csv` and `GroupTypeId.csv`, which give the name and GUID of each JHK parameter it writes.
- **Five loaded files serve no updater:** `BuiltInCategoryBinding.csv`, `CategoryType.csv`, `Configuration.csv`, `ProjectToSystem.csv` and `Terminology.csv`. Other tools use them.
- **One bug and three data gaps** turned up; see Findings. The most serious: one part whose material is missing from `MaterialAndLookupsView.csv` stops the rest of a manual update.

## Major Version 5: auto updaters and manual update

The auto updaters run when elements are added or changed. The manual update (on the document, view or selection, and from Spool Manager) runs the same element services, in the order below.

"On" is the default state. The four assigner updaters are off until their Auto Assign button is switched on, and are left out of the manual update because they write the ribbon's or pane's current choice.

| Order | Updater | On | Manual | CSV files looked up | Writes |
|---:|---|---|---|---|---|
| 1 | Fabrication Part Data | Yes | Yes | None | Component id, product code, length, angle, pipe size, product range, all from the part itself |
| 7 | Default Values | Yes | Yes | `ProductRange.csv`, `ProductRangeParameterDefaults.csv` (yes/no parameters only) | Empty BOM type, field trim and JHK yes/no parameters |
| 8 | Schedule Gauge | Yes | Yes | `ComponentAndLookupsView.csv`, `Gauge.csv` | JHK schedule or gauge |
| 9 | Material | Yes | Yes | `ComponentAndLookupsView.csv`, `MaterialAndLookupsView.csv` | JHK material description and material type |
| 10 | System | No | No | `System.csv` | JHK system name, abbreviation, signature |
| 11 | Service Of Fabrication Part | Yes | Yes | `ServiceData.csv` | JHK service name, abbreviation, signature; JHK Navis System material |
| 11 | Service Of Non Fabrication Part | No | No | `ServiceData.csv` | The same, from the chosen service |
| 12 | Size | Yes | Yes | `ComponentAndLookupsView.csv`, `Product.csv`, `ConnectorMapping.csv`, `ConnectorGrouping.csv`, `SizeSymbol.csv` | JHK size, and the run and branch sizes and shapes |
| 13 | Suspended Support | Yes | Yes | None | Support elevation, below structure dimension |
| 14 | Weld | Yes | Yes | None | Weld location, tag prefix, weld type, from the part's custom data |
| 15 | End Preparation | Yes | Yes | `ConnectorPreparations.csv` | JHK End 1 and End 2 Preparation of straights |
| 16 | Detailing Phase | Yes | Yes | `System.csv` | JHK detailing phase |
| 17 | Layout Discipline | Yes | Yes | `ServiceData.csv` | Layout point discipline name and color |
| 100 | Detailing Package | No | No | None | The chosen detailing package |
| 100 | Line Number | No | No | None | The chosen line number |
| – | Assigner pane, added contexts (`AssignerAddedContextUpdater`) | Per row | No | None | The value typed in the pane, into the parameter of that name |

## How each lookup works, and what happens without a match

| Updater | Finds the row by | Columns used | No match |
|---|---|---|---|
| Default Values | JHK Product Range = `Number`, then `ProductRangeId` and `Parameter` | `Value` | Writes 0 (No) |
| Schedule Gauge | JHK Component Id = `Id`. When the schedule is `[AlternateLookup]`: material type and the part's thickness, to 6 decimals, in `Gauge.csv` | `MainScheduleDotName`, `MainScheduleDotNameAbbreviation`, `MaterialTypeDotId`; `Name` of the gauge | Writes nothing |
| Material | JHK Component Id = `Id`. When the material type is `[AlternateLookup]`: the part's material name and group in `MaterialAndLookupsView.csv` | Type name, abbreviation and description, code, specification and grade | No component: writes nothing. **No material: throws an exception** (finding 1) |
| Size | JHK Component Id = `Id`. With connector grouping 8, the product code in `Product.csv`; otherwise the connector mapping, grouping and trade | `ProductDotSize`; the four connector ids; `Order`, `Separator`, `PadSeparator`; `Position`, `Symbol` | No component or size symbols: writes nothing. No product: writes an empty size |
| System | Chosen signature = name and abbreviation | `Name`, `Abbreviation` | Writes nothing |
| Service (both) | Service signature = name and abbreviation | `Name`, `Abbreviation`, `ColorRed`, `ColorGreen`, `ColorBlue` (color of a new material) | **Clears** the four service parameters; an element with no service chosen is left alone |
| End Preparation | Connector name and group | `PreparationAbbreviation` | Writes no abbreviation; an end at a weld marked STK or FW still gets " (FW)" |
| Detailing Phase | JHK system name and abbreviation | `ActivityCode` | Writes nothing |
| Layout Discipline | JHK service name and abbreviation | `LayoutDiscipline`, `LayoutColorName` | Writes nothing |

End Preparation does not use the file for every end: a straight next to a weld marked FFW or FTK gets "SQ (FW)" plus the field trim, which is fixed in the code.

## Files needed by every updater, indirectly

| File | Role |
|---|---|
| `ExternalParameterDefinition.csv` | `DefinitionName` selects the elements an updater runs on, `DefinitionGuid` finds the parameter it reads or writes |
| `GroupTypeId.csv` | Needed to build each definition; no updater uses its value |

`BuiltInCategoryBinding.csv` is not one of them. Neither major version binds a parameter to a category from it. Its one use is the check for missing shared parameters when a project opens, which looks only for definitions with at least one category. The installed file has rows for Revit 2021 to 2025 only, so in Revit 2026 and 2027 that check reports nothing missing ([KTR5-5024](https://linear.app/jhkelly-ktr/issue/KTR5-5024), In Review). The updaters are not affected.

## Major Version 5: Fabrication Custom Data Updaters

These two Contenter commands are updaters by name only: a person starts them, and they write the custom data of every fabrication part in the document, not JHK parameters.

| Command | CSV files | Finds the row by | Writes |
|---|---|---|---|
| Updater V1 | `ItemCustomDataPivotedOnComponentId.csv` (7,960 rows) | Component id from custom data 105 | `Value` into each custom data `InternalIndex`, except 105 |
| Updater V2 | `FabricationPartCustomData.csv` (166,058 rows), `ComponentAndLookupsView.csv`, `Gauge.csv` | Product code; in a ducting configuration, component id | Custom data 100 to 103, 108, 110, 112, 115, 116 and 117 |

V2 works out the gauge (108) from the component and `Gauge.csv`, the way the Schedule Gauge updater does. It does not use the file's own `CustomData108JhkGauge` column. A part without a match is skipped and listed in a report.

## Major Version 4: differences

Major Version 4 is fixes-only until 2027-01-15; this section is for reference.

| Major Version 4 updater | CSV files looked up |
|---|---|
| Component (auto and manual; not in Major Version 5) | `ComponentAndLookupsView.csv` |
| Product (auto and manual; not in Major Version 5) | `Product.csv` |
| Checkbox Default | `ProductRange.csv`, `ProductRangeParameterDefaults.csv` |
| Service (auto only; runs when JHK Service Signature changes) | `ServiceData.csv` |
| Schedule Gauge, Material, System, both service updaters, Size, End Preparation, Detailing Phase, Layout Discipline | The same as Major Version 5 |
| BOM Type Default, Field Trim Default, Content Identity, Fabrication Part Instances, Suspended Support, Weld, Detailing Package, Line Number | None |
| Fabrication Custom Data Updater V1 | `ItemCustomDataPivotedOnComponentId.csv` |
| Fabrication Custom Data Updater V2 | `CustomDataUpdater.csv`, `ComponentAndLookupsView.csv`, `Gauge.csv` |

- The Component updater writes JHK Product Range from the CSV data. Major Version 5 copies it from the fabrication part.
- Gauges are matched on the exact thickness, not to 6 decimals.
- Detailing Phase stops at the first element whose system is not found and leaves the rest of that batch. Major Version 5 goes on to the next element.

## Findings

1. **Material updater throws when a material is missing** (Major Version 5, not filed). For the 568 components whose material type is `[AlternateLookup]`, a part whose material name and group are not among the 117 rows of `MaterialAndLookupsView.csv` leaves the values null, and `MaterialDescriptionTools.GetMaterialDescription` then fails on them. All parts are read before any is written, so:
   - auto updater: no part of that batch gets its material; the failure is only logged;
   - manual update: the run ends with an error, and the seven updaters after Material (service, size, supports, welds, end preparation, detailing phase, layout discipline) do not run.

   Found by reading the code, not reproduced in Revit. Major Version 4 has the same code path.
2. **223 sheet metal components can never get a gauge** (not filed). Of the 325 components with an `[AlternateLookup]` schedule, 218 also have an `[AlternateLookup]` material type and 5 are Carbon. `Gauge.csv` has no rows for either type, and the updater uses the component's material type, not the part's own material. The Schedule Gauge updater writes nothing for them, and the Custom Data Updater V2 skips them with a gauge error.
3. **291 components never get a JHK Size** (not filed). Their trades, All Trades (184), Structural (106) and `[AlternateLookup]` (1), have no rows in `SizeSymbol.csv`. This may be intended for some of them.
4. **Duplicate signatures: the first row in the file wins** (not filed). 12 service signatures appear twice in `ServiceData.csv`. For 8 of them the rows differ in layout discipline or layout color, for example Natural Gas NG and Compressed Air CA; Process Water WP differs in color only. In `System.csv`, 8 signatures appear twice, and 3 differ in activity code: Compressed Air CA, Non-Potable Water NPW and Natural Gas NG. For those, the Layout Discipline and Detailing Phase values depend on the row order of the export.
5. **Custom Data Updater V2 skips ambiguous ducting components** (by design). It looks up ducting parts by component id only, and 146 of the 725 sheet metal components in the file have more than one row.
6. **Slow lookups** ([KD-162](https://linear.app/jhkelly-ktr/issue/KD-162), Backlog). Schedule Gauge, Material and Size each search the 10,282 components from the top for every element, and Size searches the 181,430 products for components sized by product.

Related open issues: [KTRL5-91](https://linear.app/jhkelly-ktr/issue/KTRL5-91) (review all updaters and their dependencies) and [KTRL5-240](https://linear.app/jhkelly-ktr/issue/KTRL5-240) (which updater writes what another reads).
