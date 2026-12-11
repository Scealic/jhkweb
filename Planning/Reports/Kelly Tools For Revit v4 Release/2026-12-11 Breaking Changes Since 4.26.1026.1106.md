# Kelly Tools For Revit v4: breaking changes from 4.26.1026.1106 to 4.26.1211.1104

Asked for by Chris on 2026-12-11. This compares the code of the release users may have now (the last installer version, 4.26.1026.1106) with release build 4.26.1211.1104.

| Repository | 4.26.1026.1106 | 4.26.1211.1104 | Commits between |
|---|---|---|---|
| Kelly-Windows-Data-v2 | `a104fef` | `bed1a56` | 23 |
| Kelly-Windows-v2 | `fda499d` | `af3f8b0` | 44 |
| Kelly-Revit-Logic-v4 | `a43ea18` | `b96b327` | 47 |
| Kelly-Revit-v4 | `bb38f30` | `4ddc85f` | 130 |

**How this was checked:** three separate reviewers read the diffs, one per area. The findings marked as checked were confirmed against the code at both commits. Nothing was built or run for this comparison.

## Breaking: decide before shipping

1. **The Layout Point Export CSV now has a header row.**
   - **Old (4.26.1026.1106):** the Telerik grid wrote its headers, then `FileServices.StripLineFromFile(..., 0)` deleted line 0. Every file was data only.
   - **New:** `LayoutPointTools.WriteCsv` (Kelly-Revit-v4 `69c549f`) writes `Name,X (feet),Y (feet),Z (feet),Description,Layer` as the first line.
   - **Who breaks:** a field layout or total station import that expects a headerless file. It reads the header as a point, or rejects the file.
   - **Status:** checked. The add-in's own Layout Point Import needs the header.
   - **Decision (Chris, 2026-12-11):** keep the header. The programs that read the exported CSV accept it.
2. **The Active Project switch is gone.**
   - Removed: the Manage ▸ Manager "Active Project" button, the Is Active box in the Project Information Editor, and the `JHK Active Project` gate.
   - The Tools, Pipe and Duct tabs and the updaters now run in every project that has the `JHK Project Number` parameter, whatever the old flag says.
   - **Who notices:** users who switched a model off with the flag.
   - **Status:** checked. Mixed versions are safe, because the new code neither reads nor writes the old parameter.
3. **Layout Point Import no longer has "Add Suffix To Duplicate Names" (KTR4-101).** Duplicates are flagged and never renamed. The Changelog says the suffix never reached the model.

## Behaviour changes: tell users

- **Export leaves rows out (KTR4-105, KTR4-86).**
  - Rows that are Too Long or whose recipe is Invalid are skipped, after an "Export the other n?" prompt.
  - Description 1 and Description 2 are now required (KW2-11).
  - The CSV column rules are enforced before export: description 4 to 65 characters, layer 4 to 30 characters with no `< > / \ " : ; ? * | =`, and finite coordinates.
  - Points that exported before may now be refused.
- **The CSV's shape:**
  - always exactly the six columns above, in that order (the old file followed the grid's visible columns);
  - a field is quoted when it holds a comma, quote or line break (the old export stripped every quote);
  - invariant number format, UTF-8 without a byte order mark.
  
  The digit count of the coordinates wasn't compared.
- **Layout point IDs** are normalised: upper case, with no leading zeros ("lp-001" becomes "LP-1").
  - A prefix containing a dash ("CP-1") is now Invalid (KTR4-98).
  - The old saved suffix "LP-1_01" reads as "LP-1" (KTR4-100).
- **Save To Element** saves every well-formed point. A point with a recipe problem can still be saved; only Export needs a complete recipe (KTR4-124).
- **Tools that fail now undo their changes:** Spool Manager edits roll back on a failure instead of committing part of the change (KTR4-31).
- **Racker:**
  - an elevation it can't read no longer counts as 0;
  - a typed -1 is valid;
  - Cancel stops the command.
- **The add-in installs to new places:**
  - **Program files:** `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\<year>` (was `...\<year>`).
  - **Manifest:** `Kelly Tools For Revit 4.addin` (was `Kelly Tools For Revit.addin`).
  - **Upgrade:** the .msi keeps the UpgradeCode `{9327DC59-F636-424F-9478-26549DE6DAE6}`. Its Upgrade table removes any earlier version from 1.0.0.0 up, so an .msi install of 4.26.1026.1106 is removed first, along with its old files and manifests.
  - **Not covered:** a copy installed by hand (not by the .msi) is left in place, and Revit would load both.
  - **Not tested** on a machine yet.

## Checked: no break

- **Data files:**
  - Old data folders still load. The new `IsAssignerContext` column is optional (KTR4-79).
  - Columns are matched by name, so the new name-order writing (`4cde171`) doesn't matter to the add-in, which only reads.
  - The manifest checks are unchanged.
- **Layout points saved in models by the old release:**
  - same four parameters, the same `:` separator and the same `x,y,z` coordinates, so they read back unchanged;
  - the signature isn't stored in the model, so nothing is flagged as changed because of the version.
- **Model data:** shared parameters (names, GUIDs, types), Fabrication custom data and extensible storage are unchanged.
- **Updaters:** none were added, removed or renamed.
- **Add-in identity:** the AddInId (`321044f7-b0b3-4b1c-af18-e71a1925<year>`), manifest name, entry class and data folder are unchanged.
- **Settings files** for Module Creator and Spool Create: the same files and format.
- **Ribbon:** apart from Active Project, nothing was removed or moved.
  - Export Linked is new.
  - Both exporters now also work in 3D views.
  - Button texts wrap automatically.

## Not checked

- An .msi upgrade from 4.26.1026.1106 on a test machine.
- Whether the coordinates in the new CSV have the same number of digits as before.
