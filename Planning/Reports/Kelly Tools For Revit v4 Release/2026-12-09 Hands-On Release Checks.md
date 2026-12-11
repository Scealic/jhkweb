# Kelly Tools For Revit v4: hands-on release checks

2026-12-09. These are the checks only a person in Revit can make before the v4 production release. The automated checks already pass:
- 978 unit tests in Kelly-Windows-Data-v2 and Kelly-Windows-v2, in Net481, Net80 and Net100;
- builds of every v4 layer for 2024, 2025 and 2026;
- a header check of all 24 data files.

Unit tests cannot reach the Revit layers at all (Kelly-Revit-Logic-v4 and Kelly-Revit-v4 have no tests). So everything that touches Revit, a window or the install is below.

**Installed now (updated 2026-12-11 11:04):** the third release build, 4.26.1211.1104, in 2024, 2025 and 2026 (Kelly-Revit-v4 `4ddc85f`), after the release readiness check (`2026-12-11 Release Readiness Check.md`). The whole Major Version 4 chain shares the version 26.1211.1104: Kelly.Windows.Data and Kelly.Windows 2.26.1211.1104, Kelly.Revit.Logic 4.26.1211.1104. Every check in this list passed on 4.26.1210.926; KTR4-122 to KTR4-124 and the brand colors came after it.

**Where to look when something fails:** the log files in `C:\Projects\Revit\Application`, and Revit's journal in `%LOCALAPPDATA%\Autodesk\Revit\Autodesk Revit <year>\Journals`.

## 1. Startup and install (each year: 2024, 2025, 2026)

- [x] Revit starts with no Kelly error dialog: no "Telerik License was not registered", no "Kelly Tools For Revit Data Error", no "required service did not start".
- [x] The Kelly tabs are on the ribbon: Tools, Pipe, Duct, Content and Manage. Develop appears only for the developer account. Every button has its icon.
- [x] The log has "Data loaded from C:\Program Files\JH Kelly\Kelly Tools For Revit\Data: 24 files exported 2026-12-04 …". A failed service still reports success at startup ([KTR4-114](https://linear.app/jhkelly-ktr/issue/KTR4-114)), so read the log rather than trusting a clean start.
- [x] Only `Kelly Tools For Revit 4.addin` is active in `C:\ProgramData\Autodesk\Revit\Addins\<year>`; the v5 manifest is `.addin.x`.
- [x] Open a project, then a second one: the auto updaters run in both, and Weld uses each project's own filter.
- [x] Exit Revit with no "unrecoverable error". 2026 is the first time v4 runs on Revit 2026, and 2024 has had no v4 build run in it since November.

## 2. The seven release fixes (Revit 2025, then spot-check 2024 and 2026)

Each one is In Review in Linear. Close it as Done with a comment when it passes, or comment what happened. All seven passed on 2026-12-09.

- [x] **[KTR4-31](https://linear.app/jhkelly-ktr/issue/KTR4-31) Spool Manager rolls a failed edit back.** Passed 2026-12-09, after its error dialog was brought in front of the window (`38d9c67`).
  - Do: in a project with no spool schedule view template, select spools and run Create Spool Sheets.
  - Expect: a "… Failed" dialog with "Nothing was changed", Spool Manager stays open, and no new sheets or views appear and nothing is added to Undo.
  - Also check that a normal edit (Set Line Number, Update Item Numbers) still saves.
- [x] **[KTR4-29](https://linear.app/jhkelly-ktr/issue/KTR4-29) Layout Point Export keeps filtered-out points.** Passed 2026-12-09, after [KTR4-116](https://linear.app/jhkelly-ktr/issue/KTR4-116) was fixed (`edfe3df`); the first try found that saved points were paired with the wrong live points.
  - Do: take a host with three or more saved points, filter the grid so only one shows, select it and Save.
  - Expect: after the filter is cleared, the host still has every valid point with the same IDs. Repeat with Export.
- [x] **[KTR4-30](https://linear.app/jhkelly-ktr/issue/KTR4-30) Layout Point Import's Specify Level.** Passed 2026-12-09.
  - Do: Import with Specify Level? checked, once Relative To Level and once Relative To Site.
  - Expect: the points are placed and hosted on the chosen level.
- [x] **[KTR4-27](https://linear.app/jhkelly-ktr/issue/KTR4-27) Racker keeps the typed elevation.** Passed 2026-12-09.
  - Do: choose Manually, type an elevation, click Top then Bottom, then Align.
  - Expect: the elements move to the typed elevation, not to the first one in the element list.
- [x] **[KTR4-28](https://linear.app/jhkelly-ktr/issue/KTR4-28) Module Manage's Item Numbers button.** Passed 2026-12-09.
  - Do: select a module whose components have no BOM type, then set the BOM type to Module.
  - Expect: Item Numbers Update turns on without reselecting the module.
- [x] **[KTRL4-6](https://linear.app/jhkelly-ktr/issue/KTRL4-6) No crash from a floor plan.** Passed 2026-12-09.
  - Do: in a workshared model with a loaded link, make a floor plan active, then click Linked Layout Point Export.
  - Expect: the window opens and Revit stays up.
- [x] **[KTRL4-7](https://linear.app/jhkelly-ktr/issue/KTRL4-7) No crash at exit.** Passed 2026-12-09.
  - Do: run Linked Layout Point Export, close it, then exit Revit.
  - Expect: Revit closes with no "An unrecoverable error has occurred".

## 3. Recent work still In Review (21 KTR4 issues)

Each line is one Linear issue that waits on this check, so tell me which pass and I'll close them. The whole list takes one Revit 2025 session, about 30 minutes. Set it up first:
- a model with JHK layout point hosts, saved and unsaved, and at least one with a problem: an empty Description 2, or a layer longer than the limit;
- a JHK link placed twice, and one non-JHK link;
- a CSV file for Import with two rows named `LP-1`.

### 3a. Layout Point Export (Tools > Layout > Export)

- [x] [KTR4-98](https://linear.app/jhkelly-ktr/issue/KTR4-98), [KTR4-100](https://linear.app/jhkelly-ktr/issue/KTR4-100): IDs read correctly (already seen today). Save, reopen, no false Was Moved (already seen today). **Still to do:** export a CSV file, and see the Too Long and Invalid dialogs. Passed 2026-12-10.
- [x] [KTR4-103](https://linear.app/jhkelly-ktr/issue/KTR4-103): a point with a problem shows it in the Problems column, its recipe cells are red with a tooltip, and Recipe Columns ticks itself on. Passed 2026-12-10.
- [x] [KTR4-105](https://linear.app/jhkelly-ktr/issue/KTR4-105): select good and bad rows, then Export. A dialog lists the left-out rows and offers to export the rest. Dialogs are in front, the red is muted, and the window comes back in front after Export. Passed 2026-12-10.
- [x] [KTR4-86](https://linear.app/jhkelly-ktr/issue/KTR4-86): a point whose layer is invalid (for example `PIPE HANGER` before spaces were allowed, or a too-long one) is named in the dialog with its problem. Passed 2026-12-10.

### 3b. Linked Layout Point Export (Tools > Layout > Export Linked)

- [x] [KTR4-75](https://linear.app/jhkelly-ktr/issue/KTR4-75): Sources lists the host project, the JHK links and the non-JHK links (greyed, cannot be ticked). The Document, View and Selection scopes each fill the grid. The exported CSV matches what Layout Point Export writes for the same points. Nothing is saved or stamped on elements.
- [x] [KTR4-106](https://linear.app/jhkelly-ktr/issue/KTR4-106): the grid has four column groups, the source groups are expanded, and good rows are not red.
- [x] [KTR4-108](https://linear.app/jhkelly-ktr/issue/KTR4-108): a filter works on every column, Source included.
- [x] [KTR4-109](https://linear.app/jhkelly-ktr/issue/KTR4-109): a point with an empty Description 2 shows Is Valid false and appears under Not Valid.
- [x] [KTR4-110](https://linear.app/jhkelly-ktr/issue/KTR4-110): the problem tooltips read clearly, and the Discipline Color column has that header.
- [x] [KTR4-111](https://linear.app/jhkelly-ktr/issue/KTR4-111): in the Elements box, Select In View selects the rows' elements and Zoom To Selected zooms to them. A layer with spaces is valid.
- [x] [KTR4-94](https://linear.app/jhkelly-ktr/issue/KTR4-94): with a link placed twice and both ticked, selecting a row of the second placement zooms to the second placement.
- [x] [KTR4-96](https://linear.app/jhkelly-ktr/issue/KTR4-96): switching between the Document, View and Selection scopes on a large link takes no more than a second or two.
- [x] [KTR4-85](https://linear.app/jhkelly-ktr/issue/KTR4-85): Export shows a progress window with its phases.
- [x] [KTR4-93](https://linear.app/jhkelly-ktr/issue/KTR4-93): select rows, Export, then cancel the Save dialog. The selection stays and nothing reloads.
- [x] [KTR4-95](https://linear.app/jhkelly-ktr/issue/KTR4-95): export once, open the CSV file in Excel, then export to the same file. A dialog names the locked file, and no partial file is left.
- [x] [KTR4-97](https://linear.app/jhkelly-ktr/issue/KTR4-97): after one Export, a second Export's dialogs appear in front of the window.

### 3c. Layout Point Import (Tools > Layout > Import)

- [x] [KTR4-101](https://linear.app/jhkelly-ktr/issue/KTR4-101): import the CSV file with two `LP-1` rows. Both are kept and flagged as duplicates, not renamed `_01`, `_02`.
- [x] [KTR4-99](https://linear.app/jhkelly-ktr/issue/KTR4-99) (parent): closes when [KTR4-100](https://linear.app/jhkelly-ktr/issue/KTR4-100) and [KTR4-101](https://linear.app/jhkelly-ktr/issue/KTR4-101) pass.

### 3d. Module Manager, Spool Manager and the ribbon

- [x] [KTR4-112](https://linear.app/jhkelly-ktr/issue/KTR4-112): in Module Manager and in Spool Manager, Select In View and Zoom To Selected select and zoom to the rows chosen in the grid. Passed 2026-12-10.
- [x] [KTR4-115](https://linear.app/jhkelly-ktr/issue/KTR4-115): large ribbon buttons show their text on two lines (two-word texts always split); split button faces wrap; drop-down items stay on one line. Look in 2024 and 2026 as well. Passed 2026-12-10.

## 4. Smoke test per tab (Revit 2025): passed 2026-12-10 on 4.26.1210.913

Open each main tool once on a real project. Expect it to open, read data and close without an error. Note any tool that fails; don't fix it during the release.

- [x] **Tools.**
  - General: About, Data Reload, Spool Sheet Open, and the Basic Tools button's Racker, Level Correct, Point To Pipe, Hanger Place, Disconnect, Rotate Move and Many Connect.
  - Container: Module Creator, Module Manage, Spool Creator, Spool Manager, Spool Clean By View.
  - Tag And Number: Suspended Support Manager, Penetration Tag Assign.
  - Layout: Layout Point Import, Layout Point Export, Linked Layout Point Export.
  - Updater: Auto Updater on and off, Manual Updater, Auto Updater State Report.
  - Assigner Visibility: Service, System and Detailing Package adopt, reset, auto-assign and view filters.
- [x] **Pipe.** Valve Clearance Spheres, Olet Check, the Weld Location buttons.
- [x] **Duct.** Duct Length Check, Duct Mirror Check, Duct Run Item Number Set, Duct Item Number Set and Reset.
- [x] **Content.** Revision Setter, the fabrication custom data and product code reports, Fabrication Part Dimension Log.
- [x] **Manage.** Document Information Manage, Project and Element Coordinate Reports, Unused Family Type Delete, Element Delete, Unused Shared Parameter Delete, Shared Parameter Bindings Report.

## Found and fixed during these checks

- [x] [KTR4-116](https://linear.app/jhkelly-ktr/issue/KTR4-116): on a family whose layout points have different prefixes, saved points were paired with the wrong live points, so they showed Was Moved and swapped names. Fixed in `edfe3df`, passed 2026-12-09. The v5 twin is [KTRL5-245](https://linear.app/jhkelly-ktr/issue/KTRL5-245).
- [x] [KTR4-118](https://linear.app/jhkelly-ktr/issue/KTR4-118): both Layout Point Exporters also work from a 3D view (asked for during the checks). `6e76045`, passed 2026-12-09. The v5 twin is [KTR5-5005](https://linear.app/jhkelly-ktr/issue/KTR5-5005).
- [x] [KTR4-120](https://linear.app/jhkelly-ktr/issue/KTR4-120): in Spool Manager, a scope change left the Spool Items, Bill Of Materials and Welds tabs showing the old spools. Fixed in `0c1e879`; passed 2026-12-10. v5 twin [KTR5-5007](https://linear.app/jhkelly-ktr/issue/KTR5-5007), Backlog.
- [x] [KTR4-121](https://linear.app/jhkelly-ktr/issue/KTR4-121): checkbox cells in every grid were a pale grey box, hard to read; now drawn as a plain Windows checkbox. Fixed in `19d3981`; passed 2026-12-10. v5 twin [KTRUI-62](https://linear.app/jhkelly-ktr/issue/KTRUI-62), built, not installed.
- [x] [KTR4-119](https://linear.app/jhkelly-ktr/issue/KTR4-119): Linked Layout Point Export looked stuck on writing points while Revit wrote the background DWG; the progress window now shows the DWG phase. Fixed in `d828430`; passed 2026-12-10.
- [x] [KTR4-84](https://linear.app/jhkelly-ktr/issue/KTR4-84): the original Layout Point Export got the same progress window, and a cancelled Save dialog no longer stamps hosts. Fixed in `29fc3b5`; passed 2026-12-10.

## Known gaps that will ship

These are not release blockers, but users may meet them:
- [KTR4-114](https://linear.app/jhkelly-ktr/issue/KTR4-114): a failed startup service is not reported as a failure.
- [KTRL4-9](https://linear.app/jhkelly-ktr/issue/KTRL4-9): a failed 3D view creation shows a second error.
- The open Medium and Low Backlog issues in KTR4 and KTRL4.
