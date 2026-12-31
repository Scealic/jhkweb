# Virtual Construction Data Manager — 1.26.1231.718

Released 2026-12-31. Covers every change since the version of 2026-12-13 (1.26.1213.1113).

## Added

### SQL Data Exporter
- Choose the Revit add-in's major version, **Major Version 5** or **Major Version 4**, beside the format. The choice sets the output folder and the list of original exports, and is remembered. Browse… can still pick another folder.
- A new original export, FabricationPartCustomData, which Major Version 5 of the Revit add-in reads.
- **Replace the files with less data?** A CSV or JSON export asks before it replaces files when a column has lost its source, a file would have no rows, or a file would have more than 10 percent fewer rows. The default answer is No, which leaves the folder as it was.
- If someone changes products or components while an export runs, the export stops, replaces nothing and tells you to export again.
- Every export is written to the log: who exported, from where, to which folder, and the row count of each file.

### Category Type Linker and Parameter Category Linker (new tools)
- Two new tools show in the sidebar and on Home. In this version they are disabled for everyone except the application's maintainer.

## Changed

### ITM Product Importer
- **SQL Manufacturer Code Differs** is now two lines: **SQL Manufacturer Code To Fill** (the database has no code) and **SQL Manufacturer Code To Replace** (the database has a different code).
- An update writes one kind of data at a time, the one whose Data To Change line you choose: sizes, codes to fill or codes to replace. Updating sizes no longer changes manufacturer codes.
- The update button says what it will write: Update Sizes In SQL, Fill Manufacturer Codes In SQL or Replace Manufacturer Codes In SQL. It is disabled until you choose one of those lines.
- Replacing manufacturer codes asks first and shows how many products will change. The default answer is No.
- Placeholders in the CSV file's ProductOrder column (`-`, `0`, `NA`, `N/A` and `?`) are never written as manufacturer codes.
- A product added without a real manufacturer code gets a blank code.

### SQL Data Exporter
- The Major Version 5 files go to the shared folder `\\vcdetailing\Detailing\TEMPLATES\JHK_REVIT\Add-ins\KTR\V5\Data`. Revit users get them with their next JHK REVIT update. You need write access to that folder to export there.
- The Major Version 4 files go to `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data`.
- Project and CustomDataUpdater are offered for Major Version 4 only, because Major Version 5 does not read them.

### Component Editor
- The Component Editor is disabled in the sidebar and on Home for everyone except the application's maintainer. Before, everyone could open it but not use it.

### Log
- The log keeps a year of daily files instead of two weeks.

## Fixed

### SQL Data Exporter
- When a file in the output folder is open in another program, such as Excel, a CSV or JSON export names the file and leaves the whole folder as it was. Before, some files could already have been replaced.
- When the SQLite file is open in another program, the message names it and says to close it there.
- After a failed export, the message says correctly whether any files were changed.

### Main window
- The window cannot be closed while an export, an update or other work is running, so the work is not cut off. Signing out of Windows is held for the same reason.
- The Open buttons on Home are disabled while work is running.

## Deleted

### Product Sizes
- The Product Sizes tool is gone from the sidebar and Home.

### SQL Data Exporter
- EndPreparationsWelded is no longer exported, because the Revit add-in does not read it. A file from an earlier export stays in its folder until you delete it.
