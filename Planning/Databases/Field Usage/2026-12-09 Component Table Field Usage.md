# Component Table: Field Usage in Kelly Tools For Revit

Prepared 9 December 2026 for the VCS Department manager. Database: VCS Content (SQL Server). Data counts come from the data files exported on 4 December 2026.

**How the data reaches Revit.** Kelly Tools For Revit never connects to SQL Server. SQL Data Exporter (in Virtual Construction Data Manager) writes the database to data files, and the add-in reads those files when Revit starts. The Component table reaches the add-in by two routes:

1. **Component catalog file** (`ComponentAndLookupsView.csv`, from the view `vProd_ComponentsAndLookups`). One row per component. For every lookup column (BusinessId, CategoryId and so on) the add-in receives the **name** of the lookup row, not its number.
2. **Custom Data Updater file** (`CustomDataUpdater.csv`, from the procedure `USP_CustomDataUpdater_SelectAll_v20260811`). One row per product. The "Update Custom Data (V2)" button (Content tab) writes these values into the fabrication part's custom data, in both versions.

**How a part in the model finds its component row.** Every fabrication part made from the JHK database carries its Component Id in custom data 105. The add-in copies it to the Revit parameter "JHK Component Id", then looks the row up by that number.

**The two versions.** The add-in has two major versions, Major Version 4 (v4) and Major Version 5 (v5). v5 dropped several parameters that v4 writes, so a field can be used by v4 and not by v5. Unless a field says otherwise, the work is done by the **updaters**: the Tools tab "Update Selection", "Update Active View" and "Update Project" buttons, plus the automatic updater that runs when a part is placed ("Auto Update State").

## dbo.Component

| Use | Fields |
|---|---|
| Used by both versions | Id, ConnectorMappingId, ConnectorGroupingId, TradeId, CategoryTypeId, CategoryId, MainScheduleId, MaterialTypeId, MaterialCodeId, MaterialSpecificationId, MaterialGradeId, BusinessModelId |
| Used by v4 only | SubCategoryId, SubCategoryModifierAlphaId, SubCategoryModifierBravoId, ConnectionTypeId, MainClassId, MainClassModifierId, ReducingClassId, ReducingClassModifierId, ReducingScheduleId, FinishId, ComponentModifierId, BusinessId |
| Used only to filter the export | FileName |
| Exported, never read | FilePath, FileNameModifierId, CatalogGroupId, ComponentGroupId, FileTypeId, IsBoughtOut, FabricationPattern, FabricationPatternOptionsTypeId, IsProjectSpecific, MaterialGroupId |
| Not exported | FullPathDeprecated, LongDescription, ShortDescription, MaterialConfigurationId, RowStartUtc, UpdatedBy |

"Used by both versions" counts the Custom Data Updater route. BusinessModelId and CategoryId reach v5 only that way. CategoryTypeId reaches v5 only that way, and its ProductRange value does not reach v5 at all.

### Id

- **Used by:** both versions. This is the most important field.
- **What it does:** It identifies the component. A part's "JHK Component Id" (taken from custom data 105) is matched against this number to find the part's catalog row, and every other component value in this report is reached through it. Product codes start with this number. The add-in checks that a part's product code and its Component Id agree. When they disagree, it leaves the catalog values blank.
- **Custom Data Updater:** Exported as custom data 105. "Update Custom Data (V2)" uses it to match duct parts to their row, and it is the key for the tag prefix (100), weld type (103) and support type (110) values from the linked tables `ComponentTag`, `ComponentWeldType` and `ComponentSupportType`.
- **Data:** 10,272 components.

### FilePath

- **Used by:** neither version.
- **What it does:** Exported in the component catalog file but never read.
- **Data:** filled on every row. The value is set by the table's trigger.

### FileName

- **Used by:** neither version reads it.
- **What it does:** The export uses it as a filter. Components whose file name ends in `.rfa` (Revit families, 690 rows) are left out of the Custom Data Updater file, so those families never receive custom data.
- **Data:** filled on every row. The value is set by the table's trigger.

### FullPathDeprecated

- **Used by:** neither version. It is not exported.

### LongDescription

- **Used by:** neither version. It is not exported.
- **Note:** v4 writes a "JHK Long Description" parameter, but it builds the text itself from the lookup names (category, sub-category, modifiers, connection type, class, schedule, material, finish, model). The database computes its own long description with a trigger. The two can differ.

### ShortDescription

- **Used by:** neither version. It is not exported.
- **Note:** As with LongDescription, v4 builds its own "JHK Short Description" from the category, sub-category and component modifier names.

### ConnectorMappingId

- **Used by:** both versions.
- **What it does:** It says which of the part's connectors are the run, second run, branch and second branch. The size updater measures those connectors to fill "JHK Size" and the run and branch diameter, width, height and shape parameters.
- **Data:** filled on every row (18 distinct mappings).

### ConnectorGroupingId

- **Used by:** both versions.
- **What it does:** It says how the run and branch sizes are joined into the "JHK Size" text (order and separator, for example `6''x1''`). The value **8** means "sized by product": "JHK Size" is then taken from the Product table's Size field instead of from the connectors. 186 components (18,310 products) use 8.
- **Data:** filled on every row (6 distinct groupings).

### TradeId

- **Used by:** both versions.
- **What it does:** It selects the trade's size symbols (inch marks, separators) used to write "JHK Size". v4 also writes the trade name to "JHK Trade Name"; v5 does not.
- **Data:** Piping 9,113, Sheetmetal 780, All Trades 184, others few.

### CategoryTypeId

- **Used by:** both versions.
- **What it does:**
  - v4 writes the category type name (Fittings, Straights, Valves …) to "JHK Category Type". The value "Straights" also keeps the sub-category modifiers out of the long description.
  - v4 writes the category type's ProductRange number to "JHK Product Range". v5 takes the product range from the fabrication part itself.
  - Both versions write the category type name to custom data 112 through "Update Custom Data (V2)".
- **Data:** filled on 10,178 rows (22 types).

### CategoryId

- **Used by:** both versions.
- **What it does:**
  - v4 writes the category name (Elbow, Flange …) to "JHK Part Category" and starts the long and short descriptions with it.
  - Both versions write it to custom data 117 through "Update Custom Data (V2)".
  - v5 also loads it into its component catalog, but nothing reads it there.
- **Data:** filled on 10,175 rows (390 categories).

### SubCategoryId

- **Used by:** v4 only.
- **What it does:** Its name (90, 45 …) goes into "JHK Long Description" and "JHK Short Description".
- **Data:** filled on 4,274 rows.

### SubCategoryModifierAlphaId

- **Used by:** v4 only.
- **What it does:** Its name (LR, Reducing …) goes into "JHK Short Description". It also goes into "JHK Long Description", except on straights.
- **Data:** filled on 2,282 rows.

### SubCategoryModifierBravoId

- **Used by:** v4 only.
- **What it does:** The same as SubCategoryModifierAlphaId.
- **Data:** filled on 1,211 rows.

### ConnectionTypeId

- **Used by:** v4 only.
- **What it does:** Its name (FL, FPT …) goes into "JHK Long Description".
- **Data:** filled on 6,252 rows.

### MainClassId

- **Used by:** v4 only.
- **What it does:** Its name (CL150, CL300 …) goes into "JHK Class Description" and "JHK Long Description".
- **Data:** filled on 3,153 rows.

### MainClassModifierId

- **Used by:** v4 only.
- **What it does:** Its abbreviation (RF, FF) goes into "JHK Class Description" and "JHK Long Description". The full name (Raised Face) is exported but not read.
- **Data:** filled on 1,171 rows.

### ReducingClassId

- **Used by:** v4 only.
- **What it does:** Its name goes into "JHK Class Description" and "JHK Long Description".
- **Data:** filled on 1 row.

### ReducingClassModifierId

- **Used by:** v4 only.
- **What it does:** Its name goes into "JHK Long Description".
- **Data:** filled on 1 row.

### MainScheduleId

- **Used by:** both versions.
- **What it does:**
  - The schedule's abbreviation (SCH 40, SCH 80 …) is written to "JHK Schedule Or Gauge". In "Update Custom Data (V2)" it also becomes the gauge, custom data 108. v4 puts it in "JHK Long Description" too.
  - When the schedule's name is the marker "[AlternateLookup]", the add-in looks the gauge up instead. It uses the component's material type and the part's own thickness, which is how sheet metal gets its gauge.
- **Data:** filled on 2,516 rows.

### ReducingScheduleId

- **Used by:** v4 only.
- **What it does:** Its name goes into "JHK Long Description".
- **Data:** filled on 1 row.

### MaterialConfigurationId

- **Used by:** neither version.
- **What it does:** The view `vProd_ComponentsAndLookups` does not include it, so the export reports it as missing and every row reads 0. The add-in has a place for it but never reads it.

### MaterialTypeId

- **Used by:** both versions.
- **What it does:**
  - **Material:** The material type's abbreviation (CS, SS …) starts "JHK Material Description". Its description (Carbon Steel …) is written to "JHK Material Type", and to custom data 115 through "Update Custom Data (V2)".
  - **Alternate lookup:** When the material type's name is "[AlternateLookup]", the add-in ignores the component's material and uses the part's actual fabrication material.
  - **Gauge:** The material type number, with the part's thickness, finds the gauge (see MainScheduleId).
- **Data:** filled on every row, but 2,223 rows still point at the default record.

### MaterialCodeId

- **Used by:** both versions.
- **What it does:** The code's abbreviation (ASTM, AWWA …) goes into "JHK Material Description". v4 also puts it in "JHK Long Description". The full name (American Society for Testing and Materials) is exported but not read.
- **Data:** filled on 6,039 rows.

### MaterialSpecificationId

- **Used by:** both versions.
- **What it does:** Its name (A105, A536 …) goes into "JHK Material Description". v4 also puts it in "JHK Long Description".
- **Data:** filled on 6,068 rows.

### MaterialGradeId

- **Used by:** both versions.
- **What it does:** Its name (C12200, GR 65-45-12 …) goes into "JHK Material Description". v4 also puts it in "JHK Long Description".
- **Data:** filled on 4,282 rows.

### FinishId

- **Used by:** v4 only.
- **What it does:** Its name (Black, Galv …) is written to "JHK Finish" and goes into "JHK Long Description".
- **Data:** filled on 743 rows.

### ComponentModifierId

- **Used by:** v4 only.
- **What it does:** Its name (API 602, E-GSKT …) goes into "JHK Long Description" and "JHK Short Description".
- **Data:** filled on 882 rows.

### FileNameModifierId

- **Used by:** neither version.
- **What it does:** Exported but never read. The database uses it to build FileName.

### BusinessId

- **Used by:** v4 only.
- **What it does:** The business name (Nibco …) is written to "JHK Manufacturer".
- **Data:** filled on 6,033 rows.

### CatalogGroupId

- **Used by:** neither version.
- **What it does:** Exported but never read.

### BusinessModelId

- **Used by:** both versions.
- **What it does:** The model name (Series 761 …) is written to custom data 116 (model number) through "Update Custom Data (V2)". v4 also puts it in "JHK Long Description".
- **Data:** filled on 4,977 rows.

### ComponentGroupId

- **Used by:** neither version.
- **What it does:** Exported but never read.

### FileTypeId

- **Used by:** neither version.
- **What it does:** Exported but never read.

### IsBoughtOut

- **Used by:** neither version.
- **What it does:** Exported but never read.

### FabricationPattern

- **Used by:** neither version.
- **What it does:** Exported (pattern number and name) but never read.

### FabricationPatternOptionsTypeId

- **Used by:** neither version.
- **What it does:** Exported but never read.

### IsProjectSpecific

- **Used by:** neither version.
- **What it does:** Exported but never read.

### MaterialGroupId

- **Used by:** neither version.
- **What it does:** Exported but never read.
- **Data:** every row reads "-". The add-in's material groups come from a different table, `Fabrication.MaterialGroup`.

### RowStartUtc

- **Used by:** neither version. It is not exported (change tracking only).
- **What it does:** when the row last changed, in UTC. Since 13 December 2026 the Component table is a temporal table: SQL Server sets this column on every insert and update, and keeps each earlier version of the row in `dbo.Component_History`. It replaced the `UpdatedUtc` column, which a trigger used to set. The column is hidden, so `SELECT *` does not return it; a query must name it. Earlier versions of a row are read with `FOR SYSTEM_TIME ALL`.

### UpdatedBy

- **Used by:** neither version. It is not exported (change tracking only).
- **What it does:** the login of whoever last changed the row. Its default fills it when a row is added, and Virtual Construction Data Manager and the write procedures set it on each update. No trigger sets it, so an edit made directly in SQL Server Management Studio or Navicat leaves the earlier name.
