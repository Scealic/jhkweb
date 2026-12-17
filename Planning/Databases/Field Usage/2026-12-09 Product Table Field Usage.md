# Product Table: Field Usage in Kelly Tools For Revit

Prepared 9 December 2026 for the VCS Department manager. Database: VCS Content (SQL Server). Data counts come from the data files exported on 4 December 2026.

**How the data reaches Revit.** Kelly Tools For Revit never connects to SQL Server. SQL Data Exporter (in Virtual Construction Data Manager) writes the database to data files, and the add-in reads those files when Revit starts. The Product table reaches the add-in by two routes:

1. **Product file** (`Product.csv`, from the procedure `USP_Table_Product_ReadAll`). One row per product, 179,876 rows.
2. **Custom Data Updater file** (`CustomDataUpdater.csv`, from the procedure `USP_CustomDataUpdater_SelectAll_v20260811`). One row per product, joined to its component. The "Update Custom Data (V2)" button (Content tab) writes these values into the fabrication part's custom data, in both versions.

**How a part in the model finds its product row.** Every fabrication part carries a product code (for example `33-001`: Component Id 33, product 1). The add-in copies it to the Revit parameter "JHK Product Code" and matches it against FabricationIdCalc.

**The two versions.** The add-in has two major versions, Major Version 4 (v4) and Major Version 5 (v5). v5 dropped several parameters that v4 writes, so a field can be used by v4 and not by v5. Unless a field says otherwise, the work is done by the **updaters**: the Tools tab "Update Selection", "Update Active View" and "Update Project" buttons, plus the automatic updater that runs when a part is placed ("Auto Update State").

## dbo.Product

| Use | Fields |
|---|---|
| Used by both versions | FabricationIdCalc, Size, UPCCode, HPHCode |
| Used by v4 only | Id, ComponentId, InstallationUnitRate, FabricationUnitRate |
| Exported, never read | ProductIndex, ManufacturerCode, LaborId, Weight, Thickness, PartCode |
| Not exported | EstimatingDataId, RowStartUtc, UpdatedBy |

UPCCode and HPHCode reach the add-in only through the Custom Data Updater route. Three columns carry the note "Do we need this?" (23 November 2023) in the database. The answer is no for LaborId, and yes for UPCCode and HPHCode.

### Id

- **Used by:** v4 only.
- **What it does:** v4's product updater writes it to "JHK Product Id". The parameter is in the deprecated group. It is written only when the part's product code starts with the part's Component Id. v5 loads the number but never writes it.
- **Data:** 179,876 products. The product file also has a separate "Id" column that is 0 on every row and is not used.

### ComponentId

- **Used by:** v4 directly. Both versions use it through the export.
- **What it does:**
  - v4 uses it to find a component's first product row, which supplies "JHK Product Id", "JHK CAHF" and "JHK CIPE" (see those fields). v5 loads it but never reads it.
  - In the Custom Data Updater export it joins each product to its component, so every custom data value is attached to the right product code.
- **Data:** filled on every row (7,939 components have products).

### ProductIndex

- **Used by:** neither version reads it.
- **What it does:** It is the second part of the product code (FabricationIdCalc), so it reaches the add-in only inside that code.
- **Data:** values up to 1,200.

### FabricationIdCalc

- **Used by:** both versions. This is the most important field.
- **What it does:**
  - **Product code:** It is the product code, a column computed from ComponentId and ProductIndex. The add-in matches the part's "JHK Product Code" against it to find the product row.
  - **Code check:** The add-in also checks that the code's first part equals the part's Component Id. When the two disagree, it leaves the catalog values blank.
  - **Custom data:** "Update Custom Data (V2)" uses it to match pipe parts to their row in the Custom Data Updater file.
- **Data:** unique on every row.
- **Note:** The database description suggests renaming it "ProductCode". The data files already call it product code.

### ManufacturerCode

- **Used by:** neither version.
- **What it does:** Exported but never read.
- **Data:** filled on 156,415 rows.

### LaborId

- **Used by:** neither version.
- **What it does:** Exported but never read.
- **Data:** 163,685 rows hold the default value 1.

### UPCCode

- **Used by:** both versions, through "Update Custom Data (V2)" only.
- **What it does:** It is written to the part's custom data 102. The product file also carries it, but the add-in does not read it there.
- **Data:** filled on 14,811 rows.

### HPHCode

- **Used by:** both versions, through "Update Custom Data (V2)" only.
- **What it does:** It is written to the part's custom data 101. The product file also carries it, but the add-in does not read it there.
- **Data:** filled on 36,334 rows.

### Size

- **Used by:** both versions.
- **What it does:** For components whose connector grouping is 8 ("sized by product"), the size updater writes this text to "JHK Size" instead of measuring the connectors. That applies to 186 components (18,310 products). When no product row matches the part's product code, "JHK Size" is left empty.
- **Data:** filled on 179,756 rows.

### Weight

- **Used by:** neither version.
- **What it does:** Exported but never read. v4's "JHK Total Weight" comes from the weight Revit calculates for the part, not from this field.
- **Data:** non-zero on 91,909 rows.

### Thickness

- **Used by:** neither version.
- **What it does:** Exported but never read. The gauge lookup uses the part's own thickness from Revit.
- **Data:** zero on every row except two, which hold the negative values -1 and -2.

### PartCode

- **Used by:** neither version.
- **What it does:** Exported but never read.
- **Data:** empty or "-" on every row.

### EstimatingDataId

- **Used by:** neither version. It is not exported.

### InstallationUnitRate

- **Used by:** v4 only.
- **What it does:** v4's product updater writes it to "JHK CIPE" (the database notes this mapping). v5 loads it but never writes it.
- **Data:** 0 on every row, so v4 writes 0 to every part.

### FabricationUnitRate

- **Used by:** v4 only.
- **What it does:** v4's product updater writes it to "JHK CAHF" (the database notes this mapping). v5 loads it but never writes it.
- **Data:** 0 on every row, so v4 writes 0 to every part.

### RowStartUtc

- **Used by:** neither version. It is not exported (change tracking only).
- **What it does:** when the row last changed, in UTC. Since 13 December 2026 the Product table is a temporal table: SQL Server sets this column on every insert and update, and keeps each earlier version of the row in `dbo.Product_History`. It replaced the `UpdatedUtc` column, which a trigger used to set. The column is hidden, so `SELECT *` does not return it; a query must name it. Earlier versions of a row are read with `FOR SYSTEM_TIME ALL`.

### UpdatedBy

- **Used by:** neither version. It is not exported (change tracking only).
- **What it does:** the login of whoever last changed the row. Its default fills it when a row is added, and Virtual Construction Data Manager and the write procedures set it on each update. No trigger sets it, so an edit made directly in SQL Server Management Studio or Navicat leaves the earlier name.
