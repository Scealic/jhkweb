# ITM Product Importer: updating `dbo.Product.ManufacturerCode` from the CSV's ProductOrder — analysis

Analysed 2026-12-16, to restart the work of IPI-124 (Done 2026-12-13, commit `97d0486` in Virtual-Construction-Data-Manager) and add conditions that allow or block a manufacturer code update.

Note: the column is `dbo.Product.ManufacturerCode` (not `ManufactureCode`), `NVARCHAR(150)`.

## What is built today

| Step | Where | What it does |
|---|---|---|
| Read the CSV | `ProductList/ProductListParser.cs`, `ProductEntry.ProductOrder` | Reads `ProductOrder` raw for every row. |
| Read SQL | `Common/Data/Products/SqlProductReader.cs` | Reads `COALESCE(p.ManufacturerCode, '')` into `SqlProductEntry.ManufacturerCode`. |
| Plan | `Planning/ItmProductImporterPlanner.cs`, `NewManufacturerCode` | On a SQL Size Differs or SQL Size Matches row only: the rows' `ProductOrder`, trimmed, must be one value across copies, not blank, at most 150 characters, and differ **exactly (ordinal)** from the stored code. Then the product's `SizeChange` carries old and new code; a matching size gives a code-only change. |
| Show | `ItmProductImporterRow.ManufacturerCodeDiffers`, filter and summary line **SQL Manufacturer Code Differs**, grid and export columns CSV / SQL Manufacturer Code | The user sees both codes. |
| Choose | `ItmProductImporterPlan.ChangesFor` | Update All In SQL / Update Selection In SQL takes every product with a SQL Size Differs row **or** a code difference among the rows given. A product with a size finding keeps its code change, its size is written back as read. |
| Write | `Database/SqlProductSizeWriter.cs` | One transaction, 400 products per statement, `ManufacturerCode = COALESCE(NewCode, ManufacturerCode)`, only where size and code read still hold; any conflict rolls everything back. Logged by `LoggingProductSizeWriter`. Production allowed through `AppSettings.WriteRefusal`. |
| Add | `ItmProductImporterPlan.AdditionsFor`, `SqlProductAdder` | A No SQL Product row's product is inserted with its ProductOrder, `-` when blank. |

Decisions on record (IPI-124, Chris, 2026-12-13): "Every difference, user picks"; blank ProductOrder: "Leave SQL alone"; checked in the app: "Codes look right".

Downstream: neither Kelly Tools For Revit Major Version reads `ManufacturerCode`; SQL Data Exporter exports it, nothing reads it (`Planning/Databases/Field Usage/2026-12-09 Product Table Field Usage.md`). A wrong write harms the content database, not the add-in.

## The data

Development copy against the CSV last opened (IPI-124 comment, 2026-12-13):

| Comparison | Products |
|---|---|
| Already match | 110,161 |
| SQL empty or `-` | 21,703 |
| Differ only in spaces | 2,376 |
| Different value, across 432 components | 11,409 |
| Blank ProductOrder | 627 |

The different values go both ways: for component 211 the CSV is right (IPI-118), for 6799-087 the CSV is wrong ("CS Cap" for a reducing tee).

`data/ALL_VL_Cod_Source_From_ITM.csv` alone (148,093 rows, profiled 2026-12-16; the development copy's LocalDB would not start, so SQL wasn't re-read):

| ProductOrder | Rows |
|---|---|
| blank | 627 |
| `-` (the column's "none") | 2,285 |
| `0` | 573 |
| `NA` / `N/A` | 51 |
| `?` | 29 |
| looks like an Excel date (`3-Jan`) | 7 |
| equal to the row's ProductName (the size, not a code) | 231 |
| the same value on more than one product of one component | 787 values |
| longer than 150 characters, double quote, copies disagreeing | 0 |

## Gaps found

1. **Placeholders overwrite real codes.** Only a blank ProductOrder is left alone. `-`, `0`, `NA`, `N/A` and `?` (about 2,940 rows) are planned as new codes, so a product that holds a real code in SQL would have it replaced by a placeholder.
2. **Filling and replacing are one bucket.** Filling an empty or `-` code (about 21,700, low risk) and replacing a different real code (about 11,400, where the CSV is sometimes wrong) share one filter, one summary line and one Update.
3. **Codes ride along with sizes.** Update writes the code of every chosen product: a user who means to fix sizes also writes the codes of those rows, with no way to leave them out except deselecting the row.
4. **Spaces count as a difference.** The compare is ordinal against the stored code untrimmed, so a stored code with a trailing space is "different" from the same trimmed CSV value (part of the 2,376).
5. **Suspect CSV values pass.** A ProductOrder that equals the size, looks like an Excel date, or repeats across products of one component is planned like any other.
6. **Rows that are planned no code are silent.** Copies, SQL Index Differs, problem rows and placeholders give no code and no reason in the Note, so the user can't tell "matches" from "not considered".
7. **No guard per component.** Known-bad components (6799-087) can only be avoided by deselecting rows each run.

## Conditions decided (Chris, 2026-12-16) and built (IPI-131, commit `b6755c0`)

| Question | Decision | Built as |
|---|---|---|
| Placeholder ProductOrder (`-`, `0`, `NA`, `N/A`, `?`) | "Treat as blank" | `ManufacturerCodeRules.IsPlaceholder`: no code planned; a product added from one gets `-`. |
| Fill an empty code against replace a real one | "Fill freely, replace opt-in" | `ManufacturerCodeChange` Fill / Replace; filters and summary lines SQL Manufacturer Code To Fill and To Replace. |
| Codes written with sizes | "Sidebar check box, off" | Include Manufacturer Codes (fills) and Replace Existing Codes (replacements), both off at start; `ChangesFor` takes `ManufacturerCodeWrites`. |
| Spaces only | (follows from the analysis) | A stored code equal to the ProductOrder once both are trimmed is no difference. |
| Suspect values (equal to the size, Excel date, repeated in a component) | Deferred: "This question will still need to be asked later." | Listed in `2026-12-16 Manufacturer Code Suspect ProductOrder Rows.csv` (5,047 rows: 4,809 repeated within a component, 231 equal to the size, 7 Excel dates; a row can have more than one reason). |

## Redesign after trying it in the app (Chris, 2026-12-16; IPI-133 and KWDSS-59)

The check boxes made no sense with SQL Manufacturer Code To Fill shown (19,315 rows to fill, 0 products to update). Chris: "distinct stored procedures should be implemented for each of the 'Data To Change' scenarios and any new ones that come forward", and "remember to NOT hide any of the data scenarios if their count is zero."

| Question | Decision | Built as |
|---|---|---|
| Procedures | "Three, each guards itself" | `USP_Product_UpdateSizeWhereUnchanged` (sizes, codes NULL), new `USP_Product_FillManufacturerCodeWhereEmpty` and `USP_Product_ReplaceManufacturerCodeWhereUnchanged` with `dbo.ProductManufacturerCodeChangeTableType` (schema `ee438eb`). |
| What the Update button writes | "Follows the filter" | `ProductWrite`, `ItmProductImporterFilterWrites.WriteOf`; the check boxes are deleted (application `02ef65a`). |
| Replacing real codes | "Yes/No with the count" | A Yes/No question, No by default, before Replace Manufacturer Codes In SQL. |
| Zero counts | "NOT hide any of the data scenarios" | Every Data To Change line stays in the summary at zero, with a test. |
| Same ProductOrder on several products of one component | Stephen Donahay: "ok to update SQL Server" | No change: these were never held back (IPI-132 comment). Still open: values equal to the size, and Excel dates. |

Before the new build writes anywhere, `Scripts/2026-12-16 Manufacturer Code Procedures/1 - Create the manufacturer code procedures.sql` must run in that database (Chris's step); script 2 checks them on VCS Content Dev.
