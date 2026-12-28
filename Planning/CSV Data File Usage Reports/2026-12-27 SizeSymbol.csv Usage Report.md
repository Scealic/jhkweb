# SizeSymbol.csv: use in Kelly Tools For Revit 5 (2026-12-27)

**Verdict: Used.** It gives each trade the symbol that joins the dimensions of a size (the `x` of a width by height) and the symbol that ends a connector size by shape (round, rectangular or oval), which the Size updater writes into JHK Size.

## Summary

- **Tools that depend on it:** None
- **Updaters that depend on it:** 1 (Size)
- **Columns used:** 3 of 7
- **If the file were missing or wrong:** A missing file, or one that does not match `manifest.json`, stops the whole data load with the "Kelly Tools For Revit Data Error" prompt, and at startup the add-in then does not start. A trade with no rows gets no JHK Size and no run or branch sizes or shapes, without a message. A trade with rows but no size separator, or no suffix for a connector's shape, makes the Size updater fail with an error.
- **Most important finding:** 291 components in the All Trades, Structural and `[AlternateLookup]` trades never get a JHK Size from the Size updater, because the file has no rows for those trades.

## The file

| Fact | Value |
|---|---|
| Installed file | `C:/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data/SizeSymbol.csv` |
| Size and rows | 1.0 KB, 20 rows, 7 columns |
| Exported | 2026-12-15 from the Content database |
| Source query | `dbo.SizeSymbol` |
| Record type | `SizeSymbolRecord` in `Kelly-Domain/src/Products/SizeSymbolRecord.cs` |

## How it is loaded

1. `DataStore.Load` reads it into `DataStoreRecords.SizeSymbols` (`Kelly-Domain/src/Data/DataStore.cs:222`), and the store indexes the rows by `TradeId` (`Kelly-Domain/src/Data/DataStore.cs:51`).
2. `ConnectorSizeDataResolver.GetSizeSymbols` turns a trade's rows into `SizeSymbol` models, once per trade in a batch (`Kelly-Domain/src/Connectors/ConnectorSizeDataResolver.cs:61`). `Position` is read as a `SizeSymbolPosition` name; a name it does not know becomes `Invalid`, which nothing matches (`Kelly-Domain/src/Products/SizeSymbol.cs:11`).
3. The rest of the code uses `DataStore.FindSizeSymbols`, which matches on `TradeId` and returns the rows in file order (`Kelly-Domain/src/Data/DataStore.cs:155`). Within a trade, the first row of a `Position` wins.

## Where it is used

### 1. The JHK Size text of a part

The Size updater takes the symbols of the component's trade (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:92`). For each mapped connector, the dimensions are joined with the `SizeSeparator` symbol and followed by the `DiameterSuffix`, `RectangularSuffix` or `OvalSuffix` symbol of its shape (`Kelly-Domain/src/Connectors/ConnectorSizeFormatter.cs:108`, called from `Kelly-Revit-Logic-v5/src/Connectors/ConnectorWrapper.cs:131`). The same separator also joins Run to Run 2 and Branch to Branch 2 (`Kelly-Domain/src/Connectors/ConnectorSizeFormatter.cs:85`).

When the trade has no rows, the updater stops before it reads the connectors (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:94`). Nothing is then written, so a size already on the part stays.

The updater is on by default and runs by itself when an element is added (`Kelly-Revit-Logic-v5/src/Updaters/Configurations/Auto/SizeAutoUpdaterConfiguration.cs:6`). The tools below run it again on existing elements, together with the other manual updaters.

| Tool or updater | Module | What the file affects |
|---|---|---|
| Size updater | Host | JHK Size of an added part |
| Manual update (Update Project, Update Active View, Update Selection, Spool Manager) | Trade.All | Reruns the updater on existing elements |

## Columns

| Column | Used | For |
|---|---|---|
| `Description` | Copied only | - |
| `Id` | Copied only | - |
| `Name` | Copied only | - |
| `Notes` | Copied only | - |
| `Position` | Key | Picks the separator row and the suffix row for the connector's shape |
| `Symbol` | Yes | The text put between the dimensions and after them |
| `TradeId` | Key | Finds the rows of the component's trade |

## What does not use it

- **The inch and foot marks in a size:** they come from the conversion of each dimension to fractional inches (`Kelly-Windows-v3/src/Measurements/DimensionModelExtensions.cs`), not from the `UnitSuffix` rows.
- **The text between the run and branch sizes:** it is the separator of `ConnectorGrouping.csv`, as is the order of run and branch.
- **Components sized by product** (connector grouping 8, 186 piping components): JHK Size comes from the product list (`Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/SizeElementDataModel.cs:80`).
- **The `x` in penetration tag sizes:** it is written in the code (`Kelly-Domain/src/Identifiers/PenetrationTagFormat.cs:34`).

## Data findings

- **No rows for trades 5, 6 and 7:** the installed `ComponentAndLookupsView.csv` has 291 components in these trades (All Trades 184, Structural 106, `[AlternateLookup]` 1), all with mapped connectors and none sized by product. The Size updater writes no JHK Size, run or branch size, or shape for them.
- **The `UnitSuffix` rows are never used:** 4 rows, one per trade, holding two apostrophes. No code asks for that position, so changing them has no effect.
- **The trade 3 rows are never used:** no component in the installed data has trade 3, so its 5 rows are never looked up.
- **Trades 1, 2 and 3 hold the same symbols:** an `x` separator and blank diameter, rectangular and oval suffixes. Only sheet metal (trade 4) differs, with `Ø` for round and `Ꝋ` for oval.
- **Blank symbols are intended values as far as the code goes:** 10 of 20 `Symbol` values are blank (the rectangular suffix of every trade, and the diameter and oval suffixes of trades 1 to 3). A blank suffix adds nothing to the size; removing the row instead would make the updater fail.
- **Constant columns:** `Description` and `Notes` are `-` in every row.

## Method

Traced by text search and reading the source on `develop`, tests left out. Nothing was run in Revit. Data facts come from the installed file.

| Repository | Commit read |
|---|---|
| Kelly-Domain | 428e4f5 |
| Kelly-Revit-Logic-v5 | 7e936f8 |
| Kelly-Revit-UI | 6fb7889 |
| Kelly-Revit-v5 | aeeb5f30 |
