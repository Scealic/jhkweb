# Kelly Tools For Revit v4: hands-on release checks

2026-12-09. These are the checks only a person in Revit can make before the v4 production release. The automated checks already pass:
- 978 unit tests in Kelly-Windows-Data-v2 and Kelly-Windows-v2, in Net481, Net80 and Net100;
- builds of every v4 layer for 2024, 2025 and 2026;
- a header check of all 24 data files.

Unit tests cannot reach the Revit layers at all (Kelly-Revit-Logic-v4 and Kelly-Revit-v4 have no tests). So everything that touches Revit, a window or the install is below.

**Installed now (updated 2026-12-09 14:34):** all three years run v4, from Kelly-Revit-v4 `6e76045`: 4.26.1209.1433 in 2024 and 2025, 4.26.1209.1434 in 2026. The v5 manifest in 2024 is `.addin.x`.

**Where to look when something fails:** the log files in `C:\Projects\Revit\Application`, and Revit's journal in `%LOCALAPPDATA%\Autodesk\Revit\Autodesk Revit <year>\Journals`.

## 1. Startup and install (each year: 2024, 2025, 2026)

- [ ] Revit starts with no Kelly error dialog: no "Telerik License was not registered", no "Kelly Tools For Revit Data Error", no "required service did not start".
- [ ] The Kelly tabs are on the ribbon: Tools, Pipe, Duct, Content and Manage. Develop appears only for the developer account. Every button has its icon.
- [ ] The log has "Data loaded from C:\Program Files\JH Kelly\Kelly Tools For Revit\Data: 24 files exported 2026-12-04 …". A failed service still reports success at startup ([KTR4-114](https://linear.app/jhkelly-ktr/issue/KTR4-114)), so read the log rather than trusting a clean start.
- [ ] Only `Kelly Tools For Revit 4.addin` is active in `C:\ProgramData\Autodesk\Revit\Addins\<year>`; the v5 manifest is `.addin.x`.
- [ ] Open a project, then a second one: the auto updaters run in both, and Weld uses each project's own filter.
- [ ] Exit Revit with no "unrecoverable error". 2026 is the first time v4 runs on Revit 2026, and 2024 has had no v4 build run in it since November.

## 2. The seven release fixes (Revit 2025, then spot-check 2024 and 2026)

Each one is In Review in Linear. Close it as Done with a comment when it passes, or comment what happened. Five of seven passed on 2026-12-09; the two Kelly.Revit.Logic fixes are left.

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
- [ ] **[KTRL4-6](https://linear.app/jhkelly-ktr/issue/KTRL4-6) No crash from a floor plan.**
  - Do: in a workshared model with a loaded link, make a floor plan active, then click Linked Layout Point Export.
  - Expect: the window opens and Revit stays up.
- [ ] **[KTRL4-7](https://linear.app/jhkelly-ktr/issue/KTRL4-7) No crash at exit.**
  - Do: run Linked Layout Point Export, close it, then exit Revit.
  - Expect: Revit closes with no "An unrecoverable error has occurred".

## 3. Recent work still In Review

These tools changed between 2026-12-03 and 2026-12-09 and were never run by a person. One pass through each is enough.

- [ ] **Linked Layout Point Export**, read-only, for the model and its links ([KTR4-75](https://linear.app/jhkelly-ktr/issue/KTR4-75)).
  - The window opens with source groups expanded, and Sources is grouped as Host Project, Linked Projects and Linked Projects (Not JHK).
  - Filters work on every column, including Source.
  - The Problems column and tooltips make sense, and Is Valid and Not Valid agree with them.
  - The progress window shows during Export.
  - A cancelled Export keeps the selection. A locked CSV file gives a message.
  - Dialogs appear in front of the window.
- [ ] **Layout Point Export.**
  - Too Long and Invalid rows are left out of Export rather than blocking it.
  - The Problems column and highlighted recipe cells are shown.
  - IDs read correctly.
- [ ] **Layout Point Import.** Duplicate IDs are flagged, not renamed `_01`, `_02`.
- [ ] **Module Manager and Spool Manager.** The Select In View and Zoom To Selected box (the shared element control) selects and zooms to the rows chosen in the grid.

## 4. Smoke test per tab (Revit 2025)

Open each main tool once on a real project. Expect it to open, read data and close without an error. Note any tool that fails; don't fix it during the release.

- [ ] **Tools.**
  - General: About, Data Reload, Spool Sheet Open, and the Basic Tools button's Racker, Level Correct, Point To Pipe, Hanger Place, Disconnect, Rotate Move and Many Connect.
  - Container: Module Creator, Module Manage, Spool Creator, Spool Manager, Spool Clean By View.
  - Tag And Number: Suspended Support Manager, Penetration Tag Assign.
  - Layout: Layout Point Import, Layout Point Export, Linked Layout Point Export.
  - Updater: Auto Updater on and off, Manual Updater, Auto Updater State Report.
  - Assigner Visibility: Service, System and Detailing Package adopt, reset, auto-assign and view filters.
- [ ] **Pipe.** Valve Clearance Spheres, Olet Check, the Weld Location buttons.
- [ ] **Duct.** Duct Length Check, Duct Mirror Check, Duct Run Item Number Set, Duct Item Number Set and Reset.
- [ ] **Content.** Revision Setter, the fabrication custom data and product code reports, Fabrication Part Dimension Log.
- [ ] **Manage.** Document Information Manage, Project and Element Coordinate Reports, Unused Family Type Delete, Element Delete, Unused Shared Parameter Delete, Shared Parameter Bindings Report.

## Found and fixed during these checks

- [x] [KTR4-116](https://linear.app/jhkelly-ktr/issue/KTR4-116): on a family whose layout points have different prefixes, saved points were paired with the wrong live points, so they showed Was Moved and swapped names. Fixed in `edfe3df`, passed 2026-12-09. The v5 twin is [KTRL5-245](https://linear.app/jhkelly-ktr/issue/KTRL5-245).
- [x] [KTR4-118](https://linear.app/jhkelly-ktr/issue/KTR4-118): both Layout Point Exporters also work from a 3D view (asked for during the checks). `6e76045`, passed 2026-12-09. The v5 twin is [KTR5-5005](https://linear.app/jhkelly-ktr/issue/KTR5-5005).

## Known gaps that will ship

These are not release blockers, but users may meet them:
- [KTR4-114](https://linear.app/jhkelly-ktr/issue/KTR4-114): a failed startup service is not reported as a failure.
- [KTRL4-9](https://linear.app/jhkelly-ktr/issue/KTRL4-9): a failed 3D view creation shows a second error.
- The open Medium and Low Backlog issues in KTR4 and KTRL4.
