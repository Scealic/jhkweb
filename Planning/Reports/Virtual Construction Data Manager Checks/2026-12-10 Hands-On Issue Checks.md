# Virtual Construction Data Manager: hands-on issue checks

2026-12-10. These are the issues for Virtual Construction Data Manager (Linear teams VCDM, PSU and SDE) in the view "In Progress or more" that wait on something the code can't settle. Every commit named here is on `develop` and pushed. No issue below has a recorded check in the running app yet.

Tick a box when the check passes, and tell Claude which ones passed: it closes each issue as Done with a comment naming the commit. When a check fails, note what happened beside it.

## 1. Ready: one check in the app closes the issue

- [x] **[SDE-26](https://linear.app/jhkelly-ktr/issue/SDE-26) Progress within a large table, and cancel mid-table** (`44ffa6b`)
  - Do: in SQL Data Exporter, export a large table (CSV, SQLite or Excel).
  - Expect: the row count moves within the table, and Cancel stops the export mid-table.
- [ ] **[SDE-27](https://linear.app/jhkelly-ktr/issue/SDE-27) Remember the last format, output folder and ticked tables** (`0c3e439`)
  - Do: pick a format and folder other than the defaults, tick some tables, export, then close and restart the app.
  - Expect: the same format, folder and ticked tables are back.
    - The additional table is ticked was not still ticked on re-start.
    - 2026-12-10: ticks were saved only on Export. Now every change is saved (commit `ad8f3b0`). Check again: rebuild, tick an extra table **without** exporting, restart, and see it still ticked.
- [x] **[SDE-28](https://linear.app/jhkelly-ktr/issue/SDE-28) Show the installed data's export date and row counts** (`3394692`)
  - Do: open SQL Data Exporter.
  - Expect: a line shows the export date of the data in `C:\Program Files\JH Kelly\Kelly Tools For Revit\Data` and the original exports' row counts.
    - No export data is shown in the grid
    - 2026-12-10: works as designed. The export date is the single line above the grid, and the original exports' Rows come from `manifest.json`. Closed as Done.
- [x] **[PSU-21](https://linear.app/jhkelly-ktr/issue/PSU-21) Tool shell: left sidebar and content area** (`495295b`, `043918e`)
  - Do: start the app against the real database.
  - Expect: a left sidebar of tool buttons; clicking one shows that tool in the content area.
- [x] **[PSU-22](https://linear.app/jhkelly-ktr/issue/PSU-22) Product size sync in its own tool, Product Sizes** (`495295b`)
  - Do: in Product Sizes, open a real workbook and write the Corrected sheet from the tool bar.
  - Expect: the workbook opens and the Corrected sheet is written.
- [x] **[VCDM-77](https://linear.app/jhkelly-ktr/issue/VCDM-77) Install to Program Files on every build and run from there** (`759969e`, `e11b453`, `9498a4d`)
  - Do: rebuild, then start the Installed launch profile.
  - Expect: the build copies the app to Program Files with no `VCDM0001` warning, and the app starts from there. Until now it was only tried with a trial folder.
- [x] **[PSU-103](https://linear.app/jhkelly-ktr/issue/PSU-103) Switch between the development copy and production** (`e94a3fd`, `0e0e836`)
  - Do: with appsettings `Target` set to Production, start the app and make one Product Size Updater write.
  - Expect: Home says PRODUCTION, and the write lands in VCS Content. Only you make this check: it writes to production.

## 2. Blocked: something has to change before the check

- [x] **[PSU-70](https://linear.app/jhkelly-ktr/issue/PSU-70) Component Editor as a sidebar tool view** (`9789f08`)
  - First: the Component Editor view is greyed out by [PSU-77](https://linear.app/jhkelly-ktr/issue/PSU-77) (Done 2026-11-23); turn it back on.
  - Do: make a save fail, then switch tools; close with unsaved changes; size the window to 1000 × 500.
  - Expect: the sidebar highlight goes back to the editor after the failed save ([PSU-69](https://linear.app/jhkelly-ktr/issue/PSU-69)), you are asked about the unsaved changes, and the layout fits.
- [x] **[PSU-83](https://linear.app/jhkelly-ktr/issue/PSU-83) Screen readers hear status messages; info bar close reachable**
  - First: the Component Editor view must be on (see PSU-70).
  - Do: with Narrator on, search for "zzz", then save a component; tab to the info bar's close button.
  - Expect: Narrator reads the no-results message and "Saved component N", and the close button is reachable by keyboard.
- [x] **[PSU-84](https://linear.app/jhkelly-ktr/issue/PSU-84) Click a share chip to filter**
  - First: the Component Editor view must be on (see PSU-70).
  - Do: click a share chip on a component.
  - Expect: the list filters to the components that share that value.
- [x] **[PSU-94](https://linear.app/jhkelly-ktr/issue/PSU-94) Database not ready: plain message, Try again reconnects** (`5dfc89d`)
  - First: stop LocalDB (`sqllocaldb stop`) before starting the app, to force the failure.
  - Do: start the app, read the message, start LocalDB again, click Try again.
  - Expect: a plain message, and Try again connects without restarting the app.

## 3. Not ready: work or answers still to come

- [ ] **[VCDM-85](https://linear.app/jhkelly-ktr/issue/VCDM-85) "Database not ready" at every start from Explorer** (`4a824ea`, `c9d1d26`): the dialog now shows the reason. Start the installed app from Explorer, note the Reason line here, and the cause can then be fixed.
  - Reason line:
- [ ] **[PSU-71](https://linear.app/jhkelly-ktr/issue/PSU-71) Retire the standalone Component Data Editor**: archive the Component-Data-Editor GitHub repository and the CDED, CDEB and CDEC teams, and cancel CDED-4.
- [ ] **[PSU-17](https://linear.app/jhkelly-ktr/issue/PSU-17) Standardise size syntax** (`f546859`): agree the remaining size rules with Vladimir (separator, mixed numbers, missing marks, decimals, spaces); then `SizeSyntax.Standardize` is extended.
- [ ] **[PSU-24](https://linear.app/jhkelly-ktr/issue/PSU-24) Find the product sizes that need correcting** (`f7cbe9d`): Vladimir confirms the provisional rules, you look at the window, and you decide whether Update database holds back flagged rows.
- [ ] **[PSU-18](https://linear.app/jhkelly-ktr/issue/PSU-18) Write the corrected data to a new worksheet** (`a4deb19`, `d32a800`): the content team settles the sheet name and columns; then check that Excel opens the file without a repair prompt.
- [ ] **[PSU-43](https://linear.app/jhkelly-ktr/issue/PSU-43) Duplicate CSV Product Code, 644 rows**: Vladimir corrects the data and sends a new CSV.
- [ ] **[PSU-45](https://linear.app/jhkelly-ktr/issue/PSU-45) Bad CSV Index or Quantity, 15 rows**: Vladimir fixes the data and sends a new CSV.
