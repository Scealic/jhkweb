# Hand check checklist (2026-12-16)

These 58 open issues of Kelly Tools For Revit 5, Kelly Revit Logic 5 and Kelly Revit UI have their code committed and wait only on a check by hand. Each step comes from the issue's own comments. Report results by number: `/linear-issue-hand-check 1-4 pass, 7 fail: button greyed out, 12 skip`. An issue is marked Done when every item that names it has passed. A failed item gets your note as a comment and stays In Review.

Built from the 2026-12-13 checklist (41 items carried over) and Linear's In Review and Testing issues on 2026-12-16 (18 new issues).

## Before you start

- Revit 2024 has build **5.26.1216.1002** installed (2026-12-16 10:02). It holds every commit these checks cover, including the ones that said "not installed" or "not pushed".
- Revit 2025, 2026 and 2027 have build **5.26.1216.747** (items 58 and 59 only).
- Open a Kelly model with fabrication parts, layout points (including a bad prefix such as `C`, a `PEN4` prefix, an Invalid point and a layer with spaces), JH Kelly and other Revit links (one link placed twice), suspended supports, an insulated MEP pipe, and shared coordinates that differ from the internal origin.
- Have `C:\temp\Control Points.csv` ready for Layout Point Import.

## 1. In-Revit test runs (add-in disabled)

Run with `revit-test.sh` (it disables the add-in and restores it), Revit 2024 closed; or ask Claude to run them.

1. [x] [KTR5-4974](https://linear.app/jhkelly-ktr/issue/KTR5-4974) and [KTR5-4942](https://linear.app/jhkelly-ktr/issue/KTR5-4942): `ModuleCreatorViewModelTests` and `LowerLayerRulesTests` pass in Revit 2024. Passed 2026-12-16 (in-Revit run, Revit 2024).
2. [x] [KTR5-4986](https://linear.app/jhkelly-ktr/issue/KTR5-4986), [KTR5-4989](https://linear.app/jhkelly-ktr/issue/KTR5-4989): `LinkedLayoutPointExportViewModelTests` pass (including `ReloadAfterExport_NoExportUnderWay_DoesNothing`). Passed 2026-12-16 (in-Revit run, Revit 2024).
3. [x] [KTR5-4988](https://linear.app/jhkelly-ktr/issue/KTR5-4988): `LinkedLayoutPointCsvFileTests` and `LinkedLayoutPointExportFailureTests` pass. Passed 2026-12-16 (in-Revit run, Revit 2024).
4. [x] [KTR5-4987](https://linear.app/jhkelly-ktr/issue/KTR5-4987): the tests for a link placed twice pass (in the same Linked Layout Point Export fixtures). Passed 2026-12-16 (in-Revit run, Revit 2024).
5. [x] [KTR5-5044](https://linear.app/jhkelly-ktr/issue/KTR5-5044): the full Kelly-Revit-v5 in-Revit suite passes, `LowerLayerRulesTests` and `AssignerLowerLayerMovesTests` included (too large for a filter). Passed 2026-12-16 (in-Revit run, Revit 2024).
6. [x] [KTRUI-56](https://linear.app/jhkelly-ktr/issue/KTRUI-56): `SetPowerIconsOfItemTests` (4 tests) pass in `Revit.UI.RevitTests`, with the fixtures the view model change touched. Passed 2026-12-16 (in-Revit run, Revit 2024).

## 2. Assigners on the ribbon

7. [ ] [KTR5-5044](https://linear.app/jhkelly-ktr/issue/KTR5-5044): for each of the six contexts, choose a value and press Add To Selected, then Remove, on a selection. The results match the Assigner pane. With the header showing, or nothing selected, nothing is written.
8. [ ] [KTR5-4945](https://linear.app/jhkelly-ktr/issue/KTR5-4945) and [KTR5-5044](https://linear.app/jhkelly-ktr/issue/KTR5-5044): select non-fabrication elements and press Service Add To Selected: the service is written. Select a fabrication part with a service and press Service Remove: the service stays, and a Kelly Assigners prompt says a fabrication part's Service comes from the part.
9. [ ] [KTR5-4795](https://linear.app/jhkelly-ktr/issue/KTR5-4795): with nothing selected, the Spool Number Add To Selected and Remove buttons are greyed out; with an element selected they are enabled.
10. [ ] [KTR5-5048](https://linear.app/jhkelly-ktr/issue/KTR5-5048): choose Refresh List in a combo box and press Hide, then Isolate: the Selection Error prompt shows and no filter is made. Choose a value that begins with "Select" (a Detailing Package, for example) and press Hide and Isolate from the ribbon and from the Assigners pane: both make the view filter.
11. [ ] [KTR5-5046](https://linear.app/jhkelly-ktr/issue/KTR5-5046): with the Line Number combo box on its header, press Add To Selected, enter `a` and press Add: it is refused with the pane's message in a Kelly Assigners prompt, and nothing is added. Enter a valid Line Number in lower case: it is added in upper case.
12. [ ] [KTR5-5045](https://linear.app/jhkelly-ktr/issue/KTR5-5045): for each context, pick an element that has a value and press that context's Adopt: the combo box takes the value as the pane's Adopt does. Adopt All fills every context.

## 3. New project and installers

13. [ ] [KTR5-5066](https://linear.app/jhkelly-ktr/issue/KTR5-5066): start a New project from the Kelly template. Without closing it, the KTR - 3D view exists, a placed fabrication part gets its JHK Service Signature, and the Assigner combo boxes list the project's values.
14. [ ] [KTR5-5062](https://linear.app/jhkelly-ktr/issue/KTR5-5062) and [KTR5-5030](https://linear.app/jhkelly-ktr/issue/KTR5-5030): install the Third Party Detailer MSI 5.26.1215.1400 on a machine with no `V5\Data` folder. Programs and Features shows only the publisher JH Kelly (no contact name or phone). Revit 2024 starts with the Kelly ribbon and no data error, and the Assigner lists a project's systems.

## 4. Layout Point Export (original window)

15. [ ] [KTR5-4970](https://linear.app/jhkelly-ktr/issue/KTR5-4970): a point with a bad prefix such as `C` shows as `C-12`, not `INVALID-12`, and the red Problem column gives the reason.
16. [ ] [KTR5-4651](https://linear.app/jhkelly-ktr/issue/KTR5-4651): press Export with problem points. The quality dialog shows no "[List Of Layout Points?]" or "Footer", lists each problem with its point count, and Show details explains how a name is built.
17. [ ] [KTR5-4990](https://linear.app/jhkelly-ktr/issue/KTR5-4990): `PEN4` points are accepted with no Problem and export.
18. [ ] [KTR5-4980](https://linear.app/jhkelly-ktr/issue/KTR5-4980): a point whose layer fails validation shows the column problem in the Problem column, and the quality check blocks Export. Check the same in Linked Layout Point Export.
19. [ ] [KTR5-4993](https://linear.app/jhkelly-ktr/issue/KTR5-4993): an Invalid point's failing recipe cells are red (`#DC3545`) with white text and a tooltip naming the problem; Recipe Columns tick themselves when any row is Not Valid (also after Reload). Check the same in Linked Layout Point Export.
20. [ ] [KTR5-4978](https://linear.app/jhkelly-ktr/issue/KTR5-4978): after the Save dialog, the progress window shows "Writing the CSV file and stamping the exported hosts", then "Exporting the background DWG" when that box is ticked.
21. [ ] [KTR5-5032](https://linear.app/jhkelly-ktr/issue/KTR5-5032): untick Use Shared Coordinates, tick the DWG background and export. The CSV points line up with the DWG underlay.

## 5. Linked Layout Point Export (Export Linked on the Layout panel)

22. [ ] [KTR5-4971](https://linear.app/jhkelly-ktr/issue/KTR5-4971): Sources are grouped as JH Kelly projects and other projects, with names in full and the project name only. Scope View and Selection work, Select reaches linked points, and an Export matches the original Layout Point Export. In a plan open on screen, View scope uses the crop box and view range.
23. [ ] [KTR5-4996](https://linear.app/jhkelly-ktr/issue/KTR5-4996): the grid has the column groups Layout Point (Name, X, Y, Z, Description, Layer), Data Quality (Problem, Is Valid, Is Too Long) and Layout Point Recipe, with Source after the select column. The host project starts ticked in Sources, unticking it leaves its points out, and no rows are red.
24. [ ] [KTR5-4998](https://linear.app/jhkelly-ktr/issue/KTR5-4998): the filter works on every column, Source included.
25. [ ] [KTR5-4999](https://linear.app/jhkelly-ktr/issue/KTR5-4999): Is Valid matches the recipe's problems, the Not Valid filter works, and an empty layer prefix or discipline color is not marked.
26. [ ] [KTR5-5001](https://linear.app/jhkelly-ktr/issue/KTR5-5001): Select In View and Zoom To Selected work from the Elements box, and a layer with spaces is accepted.
27. [ ] [KTR5-4987](https://linear.app/jhkelly-ktr/issue/KTR5-4987): with a link placed twice, points of the second placement select and zoom to that placement, and Source shows the source name.
28. [ ] [KTR5-4989](https://linear.app/jhkelly-ktr/issue/KTR5-4989): with a large link, changing the scope and ticking Sources respond quickly.
29. [ ] [KTR5-4986](https://linear.app/jhkelly-ktr/issue/KTR5-4986): select points, click Export, cancel the quality dialog, then cancel the Save dialog. The grid and the selection are kept.
30. [ ] [KTR5-4988](https://linear.app/jhkelly-ktr/issue/KTR5-4988): export to a CSV file that is open in Excel. A dialog names the file and what to do, no partial file is left, and the progress ends.
31. [ ] [KTR5-4979](https://linear.app/jhkelly-ktr/issue/KTR5-4979): the progress window shows Writing the CSV file, Exporting the background DWG (only when ticked), Opening the folder and Reloading the layout points.
32. [ ] [KTR5-4992](https://linear.app/jhkelly-ktr/issue/KTR5-4992): change the project location, close the window, exit Revit. Revit closes with no crash.

## 6. Layout Point Import and Point To Pipe

33. [ ] [KTR5-4905](https://linear.app/jhkelly-ktr/issue/KTR5-4905): load `C:\temp\Control Points.csv`. Rows load as `MP-25672` and so on, show `CP-25672` after clicking Control, and Import places them.
34. [ ] [KTR5-4906](https://linear.app/jhkelly-ktr/issue/KTR5-4906): in Layout Point Import, Point To Pipe and a window with a grid, the path box and the file button work, with no error about `Telerik.Windows.Controls.FileDialogs.dll` or `Telerik.Windows.Controls.Navigation.dll`.

## 7. Tool windows, dialogs and styles

35. [ ] [KTR5-4997](https://linear.app/jhkelly-ktr/issue/KTR5-4997): open Vicious Level, Point To Pipe, Rotate Move, the hanger options, Context Value Add, both layout point exporters and the Assigner context picker, and trigger their dialogs. Each window stays in front of Revit and comes back as it was after the dialog, after switching programs, after minimize and restore, and on a second monitor.
36. [ ] [KTR5-4942](https://linear.app/jhkelly-ktr/issue/KTR5-4942): Spool Sheet Open (Tile Views), Delete Unused View Filters, Duct Item Number Set (Replace Item Number) and Field Trim End Mark show the same Yes/No question as before.
37. [ ] [KTRUI-62](https://linear.app/jhkelly-ktr/issue/KTRUI-62): in a tool window grid with checkbox columns, checked and unchecked cells outside edit mode show an ordinary, readable checkbox (white box, dark border, dark tick).
38. [ ] [KTRUI-52](https://linear.app/jhkelly-ktr/issue/KTRUI-52): open a few tool windows and menus: they look the same as before the style dictionaries were merged.

## 8. Assigners panes

39. [ ] [KTR5-4950](https://linear.app/jhkelly-ktr/issue/KTR5-4950): by eye, in both panes: the accent dot, the caret, the remove-row button, the invalid-value border and line, and the row label colors.
40. [ ] [KTR5-4885](https://linear.app/jhkelly-ktr/issue/KTR5-4885): Ctrl+click Line Number and Detailing Package, then use the Selected (2) row's Assign with elements selected.
41. [ ] [KTR5-4744](https://linear.app/jhkelly-ktr/issue/KTR5-4744): adopt a value not yet in the combo box. It is added, becomes current, and no Failed message appears.
42. [ ] [KTR5-4804](https://linear.app/jhkelly-ktr/issue/KTR5-4804): the auto-assign toggle icons swap on toggle and on reset.

## 9. Delete, purge and command outcomes

43. [ ] [KTR5-5034](https://linear.app/jhkelly-ktr/issue/KTR5-5034): run Delete By Id (an element id on the clipboard), Purge Family Materials, Extensible Storage Delete By Vendor Id and Update Custom Data V1, once answering No and once Yes. Each confirmation names what it acts on (Delete By Id: id, name, category, No as default; Update Custom Data V1: the part count). No changes nothing; Yes acts. Purge Family Materials in a project says it needs a family document.
44. [ ] [KTR5-5035](https://linear.app/jhkelly-ktr/issue/KTR5-5035): Rotate one viewport: one undo step, crop region unchanged. Spool Create from a selection: the new spool has its name and data, and one Undo removes it. Place Field Trim End Marker on a straight with no field trim, answer Yes: the "delete markers" prompt follows.

## 10. Spool, module and support managers

45. [ ] [KTR5-5002](https://linear.app/jhkelly-ktr/issue/KTR5-5002): in Module Manager and Spool Manager, Select In View and Zoom To Selected from the Elements box select from that window's own grid; clearing Zoom To Selected selects the rows again without zooming.
46. [ ] [KTR5-4819](https://linear.app/jhkelly-ktr/issue/KTR5-4819) and [KTR5-4805](https://linear.app/jhkelly-ktr/issue/KTR5-4805): Spool Manager, Module Manager, Suspended Support Manager, Module Creator and Spool Create open with no binding errors, and their renamed buttons still work.
47. [ ] [KTR5-4862](https://linear.app/jhkelly-ktr/issue/KTR5-4862): set a size on a trapeze row, close and reopen the Suspended Support Manager; the size stays.
48. [ ] [KTR5-4881](https://linear.app/jhkelly-ktr/issue/KTR5-4881): Tagging Set skips a support with a blank JHK Long Description; with Allow Un-Hosted Hangers on, two hangers with no host size and different rods get different tags.
49. [ ] [KTR5-4624](https://linear.app/jhkelly-ktr/issue/KTR5-4624): the Suspended Support Manager shows two grids with a splitter. The lower grid follows the selection (several supports list all their members with a Support Tag column) and refreshes after a Set.

## 11. Other tools

50. [ ] [KTR5-4801](https://linear.app/jhkelly-ktr/issue/KTR5-4801): Vicious Fabrication Hanger Place: pick a straight and close the options window with X, then with Esc: no hangers are placed. Press OK on a third run: hangers are placed.
51. [ ] [KTR5-4946](https://linear.app/jhkelly-ktr/issue/KTR5-4946): Hanger Place on a straight whose service's hanger buttons are not numbered in list order places the hanger you chose.
52. [ ] [KTRL5-190](https://linear.app/jhkelly-ktr/issue/KTRL5-190): Vicious Straights Racker with Top alignment on an insulated MEP pipe. With "Adjust For Insulation?" checked, the outside of the insulation lands at the elevation; unchecked, the pipe's own top does.
53. [ ] [KTR5-4967](https://linear.app/jhkelly-ktr/issue/KTR5-4967): the Proposed Custom Data Values report fills the 108 JhkGauge column (the component's schedule abbreviation, "(from the part's thickness)" or "(no component)").
54. [ ] [KTR5-4822](https://linear.app/jhkelly-ktr/issue/KTR5-4822) and [KTR5-4806](https://linear.app/jhkelly-ktr/issue/KTR5-4806): Point To Pipe, the hanger options, Vicious Level, Racker, Rotate Move, Arrange, the schedule exports and About open and run with no binding errors.
55. [ ] [KTR5-4807](https://linear.app/jhkelly-ktr/issue/KTR5-4807): the layout point windows and the ribbon combo boxes work after the renames.
56. [ ] [KTR5-4808](https://linear.app/jhkelly-ktr/issue/KTR5-4808): the renamed Contenter, Developer, Duct, Manager and Pipe commands run, with the dialog titles "Replace Item Number?" and "Valve Clearance Spheres Issue".
57. [ ] [KTR5-4824](https://linear.app/jhkelly-ktr/issue/KTR5-4824): the renamed Developer and Manager commands run: Placed Family Delete, Built In Parameter Group Ids Copy, the To Csv reports, Family Category Material Clear and Field Trim End Mark.

## 12. Revit 2026 and 2027

58. [ ] [KTR5-5024](https://linear.app/jhkelly-ktr/issue/KTR5-5024): in Revit 2026, add a Kelly shared parameter to a project: it binds to its categories (not an empty set).
59. [ ] [KTR5-5023](https://linear.app/jhkelly-ktr/issue/KTR5-5023): Revit 2027 opens with the Kelly ribbon loaded, and the in-Revit suites pass in 2027 (`Revit.Logic.RevitTests`, `Revit.UI.RevitTests`, `Tests.Revit`).

## Needs a newer build

None: every commit is older than the installed builds.

## Left out

- [KTR5-5060](https://linear.app/jhkelly-ktr/issue/KTR5-5060): the role MSI install test is tracked in [KTR5-4834](https://linear.app/jhkelly-ktr/issue/KTR5-4834) and needs Windows Sandbox, which is not turned on.
- [KTR5-5026](https://linear.app/jhkelly-ktr/issue/KTR5-5026): waits on [KWDSS-51](https://linear.app/jhkelly-ktr/issue/KWDSS-51) on production and a Data Manager export of `FabricationPartCustomData.csv`, then an install.
- [KTR5-4870](https://linear.app/jhkelly-ktr/issue/KTR5-4870): carried in the 2026-12-13 checklist, now back In Progress.

## Could become automated tests

Proposals only; nothing is filed. With one earlier checklist, no check has repeated three times yet; these only read model state.

| Check | Test project | Estimate |
|---|---|---|
| Item 13, a New project is set up at the next Idling (the Idling path has no test) | Kelly-Revit-v5 `test/Tests.Revit` | 2 |
| Item 58, every Kelly shared parameter binds to categories in the running Revit year | Kelly-Revit-Logic-v5 `test/Revit.Logic.RevitTests` | 2 |
| Item 53, the report's JhkGauge column is filled for parts with and without a component | Kelly-Revit-v5 `test/Tests.Revit` | 1 |
