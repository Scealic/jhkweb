# Deprecate the Size Updater in Kelly Tools For Revit 5: plan (2026-12-28)

**Goal:** Major Version 5 no longer writes any size parameter. Spool and valve code reads a fabrication part's size from Revit, families keep the JHK Size their content carries, and four CSV data files are no longer needed.

- **Scope:** Kelly Tools For Revit Major Version 5 only. Major Version 4 keeps its Size updater.
- **Basis:** read in the code on `develop` and in the installed data files. Nothing was run in Revit for the plan itself.
- **Status, 2026-12-28:** phase 1 is in the code (KD-167, KTRL5-301), not installed. Phases 2 to 6 have not started. "What the updater is" describes the updater before phase 1.
- **Not to be confused with** the Product Size Updater, now ITM Product Importer, a tool of Virtual Construction Data Manager. It is not affected.
- **Model to follow:** the Component and Product updaters, removed on 2026-11-06 (KTRL5-8, KTR5-4726).

## Decisions (Chris Hildebran, 2026-12-28)

| Question | Decision |
|---|---|
| What supplies the size on fabrication parts? | The readers use Revit's own size. Nothing writes JHK Size any more |
| What happens to JHK Size on families? | The family content carries it, as for JHK Product Range |
| What happens to the 16 run and branch parameters? | Retire them, without checking the content first |

## What the updater is

| Item | Value |
|---|---|
| Configuration | `SizeAutoUpdaterConfiguration`, on by default, runs when an element is added and in the three manual update commands |
| Service | `SizeElementService`, execution order 12 |
| Data model | `SizeElementDataModel` |
| Runs on | Every instance that carries **all 17** parameters of `SizeDefinitionSet`, families included |
| Writes | JHK Size, 4 JHK Shape parameters and 12 JHK Size Run/Branch parameters |
| Data files | `ComponentAndLookupsView`, `ConnectorMapping`, `ConnectorGrouping`, `SizeSymbol`, `Product` |

All of it is in Kelly-Revit-Logic. Kelly-Revit does not name the updater; it only runs the list. The updater is registered as optional, so models edited with it should open without a missing-updater warning.

## What depends on it

**JHK Size** has no other writer in Major Version 5. These read it:

| Reader | Use | Without a change |
|---|---|---|
| `SpoolItem.NominalSize`, `ElementComponent.NominalSize` (`GetNominalSize`) | Part of the key that gives spool and module item numbers; size columns in Spool Manager and Module Manager | Parts that differ only in size text, such as two reducers with the same large end, can share an item number |
| `SpoolItem.JhkSize`, `SpoolWeld.JhkSize` | Weld size column in Spool Manager | No size |
| `ValveData.JhkSize` | Valve Clearance Spheres | "No Size Exists" |

**The 16 run and branch parameters** have no reader in the code.

**Outside the code** and not checked: tags, schedules, view filters, view templates and family formulas that use any of the 17.

## Phases

Phase 1 stands alone and can ship first. Phases 2 to 5 must stay in order. Start every code change with a failing test.

### Phase 1. Retire the 16 run and branch parameters

1. **Kelly-Domain:** reduce `SizeDefinitionSet` to JHK Size, and add the 16 to `RetiredSharedParameters` (GUIDs in the appendix). Remove their names from `Names.DefinitionsInternal.Deprecated`.
2. **Kelly-Revit-Logic:** remove the 16 properties, `ReadRoundSize`, `ReadWidthHeightSize` and their writes from `SizeElementDataModel`. Keep the size text.
3. Pack, repin and release both changes together.

Watch for:

- **The filter needs every parameter in the set.** If a model loses one of the 16 while an older build is in use, that build stops writing JHK Size there, without a message. Do not run Purge Retired Parameters until every workstation has the new build.
- **The filter gets wider.** Elements that carry JHK Size but not all 16 others will now be updated too.
- **Purging deletes values.** Purge Retired Parameters will remove the 16 and what they hold from a model. Schedules or tags that use them lose that data. This follows from the decision not to check first.

This also settles item 3 of KTRL5-256 (old width, height and shape values kept).

### Phase 2. Choose the Revit size to read

Revit offers three candidates: `FabricationPart.Size`, `FabricationPart.ProductSizeDescription` and the calculated size (`RBS_CALCULATED_SIZE`). The geometry signature already uses the first.

1. Write a temporary developer report that lists, for each fabrication part in a model: component id, product code, connector grouping, JHK Size and the three candidates.
2. Run it on the Kelly test model and on at least one real piping and one real sheet metal project.
3. Pick the candidate that passes these checks:
   - It is filled in for all parts, welds and the 186 components sized by product included.
   - **Two parts with a different JHK Size also differ in the candidate**, when everything else in the numbering key is equal. Otherwise item numbers merge.
   - The text is readable in the grids. It need not match today's text, such as `6'' on 12''`.

**Stop here if no candidate passes.** Then the first decision needs another look: for example, keep `ConnectorSizeFormatter` and compute the size when it is read.

### Phase 3. Switch the readers

1. **Kelly-Revit-Logic:** add one method that returns an element's size text: the chosen Revit size for a fabrication part, JHK Size for anything else. Inch marks are written as two single quotes, as today.
2. Use it in `GetNominalSize`, `SpoolItem` and `ValveData`. `SpoolWeld` and `ElementComponent` follow.
3. Keep adding JHK Size 2 and JHK Size 3 in `NominalSizeFormatter`, unless phase 2 shows that a fabrication part's size then repeats them.
4. Correct the size tooltips in `SpoolManagerView.xaml`, which name JhkSize.

**Effect on users:** renumbering an existing spool can give other item numbers than before, because the size text takes part in the order. Spools that are not renumbered keep their numbers. Say so in the release notes.

### Phase 4. Prepare the Revit content

This is work in templates and families, not in code. It must be finished before phase 5 is released.

1. Point every tag, schedule and view filter that shows JHK Size on fabrication parts at Revit's own size.
2. List the families that have a JHK Component Id and no JHK Size of their own, and fill it in. The data has 710 family components. A family whose size varies by type or instance needs a formula or a value per type.
3. Decide who does this and by when.

### Phase 5. Remove the updater

1. **Kelly-Revit-Logic:** take `SizeAutoUpdaterConfiguration` out of `AutoUpdaterConfigurationSet` (15 become 14; the manual update goes from 11 to 10). Delete it with `SizeElementService`, `SizeElementDataModel` and `ConnectorWrapper`.
2. Make `ProductCode` a local variable in `ElementDataModel`; no data model reads it any more.
3. Update the tests that name these types: `AutoUpdaterConfigurationsTests`, `ManualUpdaterConfigurationSetTests`, `AutoUpdaterTests`, `ElementServicesTests`, `ElementDataModelsTests`, `ConnectorWrapperTests` and six fixtures under `Architecture`.
4. **Kelly-Revit:** update the three update command guides, `auto-update-state.md`, the manual testing checklist, `Specification.md` and the `.ai` report.
5. Build for Revit 2024 to 2027 and run the changed fixtures in Revit 2024.

**What stays in existing models:** JHK Size keeps its last value on parts already placed, including any `[Missing Data]`, and is no longer corrected. New fabrication parts have it empty. A tag still on JHK Size therefore shows old parts and not new ones, which is why phase 4 comes first.

### Phase 6. Clean up Kelly-Domain and the data files

1. Delete what only the updater used: `ConnectorSizeDataResolver`, `ConnectorSizeFormatter`, `ConnectorGrouping`, `ConnectorGroupingOrder`, `ConnectorMapping`, `SizeSymbol`, `SizeSymbolPosition`, `SizeDefinitionSet`, `ProductTools`, `Product`, `ProductCache` and `Component.IsSizedByProduct`. Confirm each with a use count first, also in Virtual-Construction-Data-Manager.
2. Check `DimensionModel` and `DimensionModelExtensions` in Kelly-Windows, which lose their only caller.
3. Remove the record types of `Product.csv`, `ConnectorGrouping.csv`, `ConnectorMapping.csv` and `SizeSymbol.csv` from `DataStore`, and the `ProductCache` registrations in `DataFileService` and `App.cs`.
4. Leave the files in the export until no older Major Version 5 build is installed: `DataStore.Load` stops when a file it expects is missing. The definitions in `ExportCatalog.cs` stay until Major Version 4 ends on 2027-01-15.

**Gain:** `Product.csv` is 17.9 MB as installed, the largest file loaded at startup.

## Effect on other plans and issues

| Item | Effect |
|---|---|
| Kelly Tools For Revit 5 Data File Deprecation Plan (2026-12-27) | `SizeSymbol`, `ConnectorGrouping`, `ConnectorMapping` and `Product` change to route A, remove. The connector mapping and grouping no longer need to go into the ITM files and families. Do not start its steps for these four files |
| KTRL5-256 | Item 3 is settled by phase 1 |
| KD-114 | No longer needed after phase 6 |
| KD-162 | The product index is no longer needed; the component index still is, for the Material and Schedule Gauge updaters |
| KTRL5-262 | One configuration fewer. Either order works |

## Proposed Linear issues

Only the two of phase 1 are filed: 2 is KD-167 and 3 is KTRL5-301.

| # | Team | Issue | Phase | Points | Waits on |
|---|---|---|---|---|---|
| 1 | KTR5 | Deprecate the Size updater (parent) | all | from sub-issues | |
| 2 | KD | Retire the 16 run and branch size parameters | 1 | 1 | |
| 3 | KTRL5 | Size updater: write JHK Size only | 1 | 2 | 2 |
| 4 | KTRL5 | Report comparing JHK Size with Revit's sizes | 2 | 2 | |
| 5 | KTRL5 | Spool and valve code: read Revit's size on fabrication parts | 3 | 2 | 4 |
| 6 | KTR5 | Templates and families: replace JHK Size on fabrication parts, fill it in on families | 4 | 4 | 4 |
| 7 | KTRL5 | Delete the Size updater | 5 | 2 | 3, 5, 6 |
| 8 | KD | Delete the size types and four data file record types | 6 | 4 | 7 |
| 9 | KTR5 | Repin, guides, checklist and release notes | 5, 6 | 2 | 7, 8 |

The points are a first estimate.

## Check in Revit before release

- Place a pipe, a reducer, an olet, a rectangular duct, a hanger and a valve family. No updater error; JHK Size stays empty on the fabrication parts and keeps the family's value on the valve.
- Number a spool that holds two reducers with the same large end and different small ends. They get different item numbers.
- Spool Manager and Module Manager show a size for every part and weld.
- Valve Clearance Spheres shows the valve size.
- Update Selection, Update Active View and Update Project finish without errors.
- A model last edited with the old build opens without a missing-updater warning.

## Appendix: the 16 parameters to retire

| Parameter | GUID |
|---|---|
| JHK Shape Run | `424db65f-83f4-447b-8b50-4255f1125c75` |
| JHK Shape Run 2 | `eed41efd-365d-45d7-8254-8c2b8927c9a7` |
| JHK Shape Branch | `6cf663d4-c36d-48a2-bf43-b1d3807fe276` |
| JHK Shape Branch 2 | `3e7d95b8-29e0-43bd-be40-3c9ac969cfe3` |
| JHK Size Run Diameter | `b6132978-a3c9-4502-9bf7-cf0f340c411e` |
| JHK Size Run Width | `eb4d184a-86bb-4042-aa4e-a6eddcbbd2dd` |
| JHK Size Run Height | `5af59c94-a4e0-47f5-9839-2a96c2f10821` |
| JHK Size Run 2 Diameter | `cc0b1eaa-c63a-4ad0-87a0-8b4b22da18ef` |
| JHK Size Run 2 Width | `383b6a26-de02-453f-8a2a-5ad536a06c26` |
| JHK Size Run 2 Height | `7d482477-5164-4f0a-a0b2-bc7f99bd5fa0` |
| JHK Size Branch Diameter | `b893c890-eff9-4f9b-9e6f-d989f87867b8` |
| JHK Size Branch Width | `e5b29745-2a87-4c4a-8bbc-f21c802199b1` |
| JHK Size Branch Height | `901043c9-1333-4e50-bdf6-d2272e39e2ca` |
| JHK Size Branch 2 Diameter | `187b8d7c-38a6-41b6-8d42-4b764348f619` |
| JHK Size Branch 2 Width | `25be1622-a9b1-496e-8a65-f87b53e937cb` |
| JHK Size Branch 2 Height | `b24e23ab-2494-4215-8dc2-c8d4f41fa523` |
