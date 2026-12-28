# Content check plan: JHK Product Range and JHK Long Description

2026-12-28, for KTRL5-79. **Status: proposed; nothing has been checked yet.**

## The question

Does every ITM file and every Revit family carry a correct product range and long description? Kelly Tools For Revit 5 no longer fills them in from the data files, so a gap in the content is now a gap in the model.

| Element | Product range | Long description |
|---|---|---|
| Fabrication part (ITM file) | Copied from the part (`FabricationPart.ProductDataRange`) into JHK Product Range | Nothing writes JHK Long Description. The part has its own value, `FabricationPart.ProductLongDescription`, which no code reads |
| Revit family | Only what the family carries | Only what the family carries |

What a gap causes:

- **Product range missing or wrong:** the element reads as 0. It is not spoolable, is not taken as a module component, gets no checkbox defaults, and is missed by the category filters. A weld that is not "10" is not treated as a weld.
- **Long description missing:** blank or fallback text in spools, valve data, weld and support progress, and weaker matching where it is part of a signature (suspended supports, geometry).

## What is already known

Measured 2026-12-28 from `ComponentAndLookupsView.csv` in `C:\JHK_REVIT\Add-ins\KTR\V5\Data` (10,307 components) and the file share. Only file names were compared; no ITM file or family was opened.

| Component kind | Components | Different files | Expected range is 0 |
|---|---:|---:|---:|
| ITM file with a product list | 7,154 | 7,118 | 6 |
| ITM file without a product list | 2,144 | 552 | 7 |
| Revit family | 710 | 705 | 0 |
| Fabrication ancillary (not an ITM file) | 218 | 214 | 0 |
| Placeholder ("-") | 81 | 1 | 81 |

1. **The expected product range is available.** `CategoryTypeDotProductRange` gives it per component, so the check can find wrong values as well as empty ones. The expected long description is `dbo.Component.LongDescription` in VCS Content. It is not in the CSV file.
2. **The ITM folders in the data are out of date.** They name `JHK Master Database 2022 (WIP)`, which is not on the share. Matched by the path after `Items`:

   | Data files' folder | ITM files in the data | Compared with | Found | Missing | On disk, not in the data |
   |---|---:|---|---:|---:|---:|
   | JHK Master Database 2022 (WIP) | 7,023 | JHK Master Database 2025 (WIP) | 6,731 | 292 | 707 |
   | JHK Master Database 2022 (WIP) | 7,023 | JHK Master Database 2022 | 4,488 | 2,535 | 1,383 |
   | JHK SM Database (WIP) | 643 | JHK SM Database 2025 (WIP) | 381 | 262 | 984 |
   | JHK SM Database (WIP) | 643 | JHK SM Database (WIP) | 222 | 421 | 1,810 |

   A missing file may be renamed, moved or deleted; the check has to say which. The published `JHK Master Database 2025` and `JHK SM Database 2025` were not compared.
3. **The families are not on the share.** Their path in the data is only "UNIFI", and none of the 705 names is under `\\vcdetailing\Detailing\Content`. Someone with access to UNIFI has to supply them.
4. **ITM values probably come from one place.** The view `vProductInformation_Core` in VCS Content gives a product range and description per product code, and the fabrication database has a product information file (`Database\prodinfo.map`). If the parts take both values from there, exporting that one database checks every product code without opening ITM files. **This is an inference; Vladimir or Stephen must confirm it.**

## Pass rules

| Value | Passes when | Reason |
|---|---|---|
| Product range | It is exactly the expected number as text, with no spaces or leading zeros | Filters compare text ("6"), while other code reads a number; "06" passes one and fails the other |
| Long description | It is not empty, "-" or a placeholder such as "[ElementLookup]" | The database uses "-" for no value |
| Long description, compared | It equals `Component.LongDescription`; a difference is a warning, not a failure | The text is a label, so wording that differs still works |
| Family parameter | JHK Product Range and JHK Long Description exist, are the Kelly shared parameters (same GUID), and have a value in **every type** | A parameter with the right name but another GUID is not found |

## Steps

### Step 0: Answers needed first

1. **Which databases are live for modelers:** `JHK Master Database 2025` or its `(WIP)` copy, and the same for sheet metal? The check must read what modelers get.
2. **Where do ITM parts get both values:** the product information database, the ITM file, or either? (Vladimir, Stephen)
3. **Who can export the 705 families from UNIFI,** or point to a folder that has them?

They were emailed on 2026-11-06; KTRL5-79 records no answer.

### Step 1: Check the source data (no Revit)

- Read VCS Content, read only: list ITM and family components whose range is 0 or whose long description is empty or "-".
- Start with the 13 ITM components that have range 0.
- **Result:** the expected value list, and the components whose expected value is itself wrong. Fix those first, or every later step compares against bad data.

### Step 2: Check the product information database (no Revit)

- Only if step 0 confirms it is the source. The content team exports the live database's product information to CSV.
- Compare it by product code with the list from step 1: missing codes, empty values, different values.
- **Result:** full coverage of product-listed ITM files, without opening them.

### Step 3: Confirm the ITM files in Revit 2024

- **Pilot first:** about 50 ITM files: welds, valves, straights, supports, and files without a product list. In a throwaway copy of a project on the live configuration, load each file, create the part, read `ProductDataRange`, `ProductLongDescription`, the product code and the component id (custom data 105), then roll back. Nothing is saved and no ITM file changes.
- The pilot shows whether step 2 matches what Revit returns, and how long a file takes.
- **If they match:** run Revit only on ITM files without a product list and on files step 2 can't explain.
- **If they don't:** run every live ITM file in batches, saving results after each batch so a stopped run can resume.
- Hangers need `CreateHanger`, and some files may not load. List these as **Not checked**, never as passed.

### Step 4: Check the families in Revit 2024

- **Pilot first:** about 20 families, covering supports (346 of the 710 components), fittings and valves.
- Open each family from a local copy, read both parameters for every type, and close without saving. `TypeBoundSharedParameterScanner` in Kelly-Revit-Logic already opens and reads families this way, but only those loaded in a project and only type parameters, so it is a pattern to follow, not a tool to run as it is.
- Record whether each parameter is a type or an instance parameter. An instance parameter's value in the family is only a default; a modeler can change it.
- A family saved in a newer Revit version than 2024 will not open; list it as **Not checked**.

### Step 5: Report and decide

One CSV row per ITM product code or family type: component id, file, kind, expected and found product range, expected and found long description, result, cause. A one-page summary counts each result by kind and lists the highest risks first:

1. welds (range 10) that are missing or wrong;
2. other elements with range 0 or a wrong range;
3. missing long descriptions;
4. long descriptions that differ;
5. files not checked, with the reason.

## Decisions the results lead to

| Finding | Suggested action |
|---|---|
| ITM long descriptions are filled in | Have the fabrication part data updater copy `ProductLongDescription` into JHK Long Description, as it does for the product range. A small change; new issue |
| ITM long descriptions have gaps | Content team fills the gaps first, then the same change |
| ITM product ranges have gaps | Content team fixes them; new and changed parts then pick the value up through the updater |
| A few families have gaps | Content team corrects those families |
| Many families have gaps | Decide between a bulk family correction and a new writer that looks the values up by JHK Component Id. The second only works if families carry a component id, so step 4 records that too |

Correcting content does not correct placed elements. Existing projects need Update Project for fabrication parts, and a family reload for families; reloading does not replace instance values.

## Size and order

| Step | Points | Waits on |
|---|---:|---|
| 0. Answers | 0 | Vladimir, Stephen |
| 1. Source data | 1 | – |
| 2. Product information export | 1 | Step 0 and an export |
| 3. ITM files in Revit | 4 | Step 0 |
| 4. Families in Revit | 4 | The family files |
| 5. Report and decisions | 1 | Steps 1 to 4 |

KTRL5-79 is estimated at 1 point, which fits asking the question but not this check. If the plan is approved, make steps 1 to 5 its sub-issues.

Step 1 can start now. Steps 3 and 4 need throwaway code that only reads; it should not become a ribbon command unless the check is to be repeated.

## Done when

- Every live ITM file and every family in the data is Passed, Failed or Not checked with a reason.
- Every failure has a cause and an owner.
- The decision on JHK Long Description for fabrication parts is recorded on KTRL5-79.
