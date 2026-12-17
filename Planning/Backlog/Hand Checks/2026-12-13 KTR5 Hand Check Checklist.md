# KTR5 hand check checklist (2026-12-13)

These 41 open Kelly Tools For Revit 5 issues have their code committed and wait only on a check in Revit. The is-done check of 2026-12-13 found them; each step below comes from the issue's own comments. When a check passes, mark the issue Done in Linear with a comment naming the check. When it fails, comment what you saw and leave the issue In Review.

## Before you start

- [ ] Revit 2024 has build **5.26.1213.957** installed (installed 2026-12-13). It was built from `develop` after every commit these checks cover, so the issues that say "not installed" are covered by it too.
- [ ] Open a Kelly model with fabrication parts, layout points (including a bad prefix such as `C`, a `PEN4` prefix, an Invalid point and a layer with spaces), JH Kelly and other Revit links (one link placed twice), and suspended supports.
- [ ] Have `C:\temp\Control Points.csv` ready for Layout Point Import.

## 1. In-Revit test runs (add-in disabled)

Run these first, with the active `.addin` manifest renamed to `.addin.x` and Revit 2024 closed (see the `Kelly-Revit-v5` README, "Running the tests"). Rename the manifest back before the hands-on checks.

- [ ] [KTR5-4974](https://linear.app/jhkelly-ktr/issue/KTR5-4974) and [KTR5-4942](https://linear.app/jhkelly-ktr/issue/KTR5-4942): `ModuleCreatorViewModelTests` and `LowerLayerRulesTests` pass in Revit 2024.
- [ ] [KTR5-4986](https://linear.app/jhkelly-ktr/issue/KTR5-4986), [KTR5-4989](https://linear.app/jhkelly-ktr/issue/KTR5-4989): `LinkedLayoutPointExportViewModelTests` pass (including `ReloadAfterExport_NoExportUnderWay_DoesNothing`).
- [ ] [KTR5-4988](https://linear.app/jhkelly-ktr/issue/KTR5-4988): `LinkedLayoutPointCsvFileTests` and `LinkedLayoutPointExportFailureTests` pass.
- [ ] [KTR5-4987](https://linear.app/jhkelly-ktr/issue/KTR5-4987): the tests for a link placed twice pass (in the same Linked Layout Point Export fixtures).

## 2. Layout Point Export (original window)

- [ ] [KTR5-4970](https://linear.app/jhkelly-ktr/issue/KTR5-4970): a point with a bad prefix such as `C` shows as `C-12`, not `INVALID-12`, and the red Problem column gives the reason.
- [ ] [KTR5-4651](https://linear.app/jhkelly-ktr/issue/KTR5-4651): press Export with problem points. The quality dialog shows no "[List Of Layout Points?]" or "Footer", lists each problem with its point count, and Show details explains how a name is built.
- [ ] [KTR5-4990](https://linear.app/jhkelly-ktr/issue/KTR5-4990): `PEN4` points are accepted with no Problem and export.
- [ ] [KTR5-4980](https://linear.app/jhkelly-ktr/issue/KTR5-4980): a point whose layer fails validation shows the column problem in the Problem column, and the quality check blocks Export. Check the same in Linked Layout Point Export.
- [ ] [KTR5-4993](https://linear.app/jhkelly-ktr/issue/KTR5-4993): an Invalid point's failing recipe cells are red (`#DC3545`) with white text and a tooltip naming the problem; Recipe Columns tick themselves when any row is Not Valid (also after Reload). Check the same in Linked Layout Point Export.
- [ ] [KTR5-4978](https://linear.app/jhkelly-ktr/issue/KTR5-4978): after the Save dialog, the progress window shows "Writing the CSV file and stamping the exported hosts", then "Exporting the background DWG" when that box is ticked.

## 3. Linked Layout Point Export (Export Linked on the Layout panel)

- [ ] [KTR5-4971](https://linear.app/jhkelly-ktr/issue/KTR5-4971): Sources are grouped as JH Kelly projects and other projects, with names in full and the project name only. Scope View and Selection work, Select reaches linked points, and an Export matches the original Layout Point Export. In a plan open on screen, View scope uses the crop box and view range.
- [ ] [KTR5-4996](https://linear.app/jhkelly-ktr/issue/KTR5-4996): the grid has the column groups Layout Point (Name, X, Y, Z, Description, Layer), Data Quality (Problem, Is Valid, Is Too Long) and Layout Point Recipe, with Source after the select column. The host project starts ticked in Sources, unticking it leaves its points out, and no rows are red.
- [ ] [KTR5-4998](https://linear.app/jhkelly-ktr/issue/KTR5-4998): the filter works on every column, Source included.
- [ ] [KTR5-4999](https://linear.app/jhkelly-ktr/issue/KTR5-4999): Is Valid matches the recipe's problems, the Not Valid filter works, and an empty layer prefix or discipline color is not marked.
- [ ] [KTR5-5001](https://linear.app/jhkelly-ktr/issue/KTR5-5001): Select In View and Zoom To Selected work from the Elements box, and a layer with spaces is accepted.
- [ ] [KTR5-4987](https://linear.app/jhkelly-ktr/issue/KTR5-4987): with a link placed twice, points of the second placement select and zoom to that placement, and Source shows the source name.
- [ ] [KTR5-4989](https://linear.app/jhkelly-ktr/issue/KTR5-4989): with a large link, changing the scope and ticking Sources respond quickly.
- [ ] [KTR5-4986](https://linear.app/jhkelly-ktr/issue/KTR5-4986): select points, click Export, cancel the quality dialog, then cancel the Save dialog. The grid and the selection are kept.
- [ ] [KTR5-4988](https://linear.app/jhkelly-ktr/issue/KTR5-4988): export to a CSV file that is open in Excel. A dialog names the file and what to do, no partial file is left, and the progress ends.
- [ ] [KTR5-4979](https://linear.app/jhkelly-ktr/issue/KTR5-4979): the progress window shows Writing the CSV file, Exporting the background DWG (only when ticked), Opening the folder and Reloading the layout points.
- [ ] [KTR5-4992](https://linear.app/jhkelly-ktr/issue/KTR5-4992): change the project location, close the window, exit Revit. Revit closes with no crash.

## 4. Layout Point Import and Point To Pipe

- [ ] [KTR5-4905](https://linear.app/jhkelly-ktr/issue/KTR5-4905): load `C:\temp\Control Points.csv`. Rows load as `MP-25672` and so on, show `CP-25672` after clicking Control, and Import places them.
- [ ] [KTR5-4906](https://linear.app/jhkelly-ktr/issue/KTR5-4906): in Layout Point Import, Point To Pipe and a window with a grid, the path box and the file button work, with no error about `Telerik.Windows.Controls.FileDialogs.dll` or `Telerik.Windows.Controls.Navigation.dll`.

## 5. Tool windows and dialogs

- [ ] [KTR5-4997](https://linear.app/jhkelly-ktr/issue/KTR5-4997): open Vicious Level, Point To Pipe, Rotate Move, the hanger options, Context Value Add, both layout point exporters and the Assigner context picker, and trigger their dialogs. Each window stays in front of Revit and comes back as it was after the dialog, after switching programs, after minimize and restore, and on a second monitor.
- [ ] [KTR5-4942](https://linear.app/jhkelly-ktr/issue/KTR5-4942): Spool Sheet Open (Tile Views), Delete Unused View Filters, Duct Item Number Set (Replace Item Number) and Field Trim End Mark show the same Yes/No question as before.

## 6. Assigners panes

- [ ] [KTR5-4950](https://linear.app/jhkelly-ktr/issue/KTR5-4950): by eye, in both panes: the accent dot, the caret, the remove-row button, the invalid-value border and line, and the row label colors.
- [ ] [KTR5-4885](https://linear.app/jhkelly-ktr/issue/KTR5-4885): Ctrl+click Line Number and Detailing Package, then use the Selected (2) row's Assign with elements selected.
- [ ] [KTR5-4870](https://linear.app/jhkelly-ktr/issue/KTR5-4870): through Add Context, pick a real JHK shared parameter; check its value list, Adopt, Add To, Remove From, and Hide, Isolate and Show.
- [ ] [KTR5-4744](https://linear.app/jhkelly-ktr/issue/KTR5-4744): adopt a value not yet in the combo box. It is added, becomes current, and no Failed message appears.
- [ ] [KTR5-4804](https://linear.app/jhkelly-ktr/issue/KTR5-4804): the auto-assign toggle icons swap on toggle and on reset.

## 7. Spool, module and support managers

- [ ] [KTR5-5002](https://linear.app/jhkelly-ktr/issue/KTR5-5002): in Module Manager and Spool Manager, Select In View and Zoom To Selected from the Elements box select from that window's own grid; clearing Zoom To Selected selects the rows again without zooming.
- [ ] [KTR5-4819](https://linear.app/jhkelly-ktr/issue/KTR5-4819) and [KTR5-4805](https://linear.app/jhkelly-ktr/issue/KTR5-4805): Spool Manager, Module Manager, Suspended Support Manager, Module Creator and Spool Create open with no binding errors, and their renamed buttons still work.
- [ ] [KTR5-4862](https://linear.app/jhkelly-ktr/issue/KTR5-4862): Set a size on a trapeze row, close and reopen the Suspended Support Manager; the size stays.
- [ ] [KTR5-4881](https://linear.app/jhkelly-ktr/issue/KTR5-4881): Tagging Set skips a support with a blank JHK Long Description; with Allow Un-Hosted Hangers on, two hangers with no host size and different rods get different tags.
- [ ] [KTR5-4624](https://linear.app/jhkelly-ktr/issue/KTR5-4624): the Suspended Support Manager shows two grids with a splitter. The lower grid follows the selection (several supports list all their members with a Support Tag column) and refreshes after a Set.

## 8. Other tools

- [ ] [KTR5-4801](https://linear.app/jhkelly-ktr/issue/KTR5-4801): Vicious Fabrication Hanger Place: pick a straight and close the options window with X, then with Esc: no hangers are placed. Press OK on a third run: hangers are placed.
- [ ] [KTR5-4946](https://linear.app/jhkelly-ktr/issue/KTR5-4946): Hanger Place on a straight whose service's hanger buttons are not numbered in list order places the hanger you chose.
- [ ] [KTR5-4967](https://linear.app/jhkelly-ktr/issue/KTR5-4967): the Proposed Custom Data Values report fills the 108 JhkGauge column (the component's schedule abbreviation, "(from the part's thickness)" or "(no component)").
- [ ] [KTR5-4822](https://linear.app/jhkelly-ktr/issue/KTR5-4822) and [KTR5-4806](https://linear.app/jhkelly-ktr/issue/KTR5-4806): Point To Pipe, the hanger options, Vicious Level, Racker, Rotate Move, Arrange, the schedule exports and About open and run with no binding errors.
- [ ] [KTR5-4807](https://linear.app/jhkelly-ktr/issue/KTR5-4807): the layout point windows and the ribbon combo boxes work after the renames.
- [ ] [KTR5-4808](https://linear.app/jhkelly-ktr/issue/KTR5-4808): the renamed Contenter, Developer, Duct, Manager and Pipe commands run, with the dialog titles "Replace Item Number?" and "Valve Clearance Spheres Issue".
- [ ] [KTR5-4824](https://linear.app/jhkelly-ktr/issue/KTR5-4824): the renamed Developer and Manager commands run: Placed Family Delete, Built In Parameter Group Ids Copy, the To Csv reports, Family Category Material Clear and Field Trim End Mark.
