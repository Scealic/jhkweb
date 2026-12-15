# Kelly Tools For Revit 4 — 4.26.1215.1055

Released 2026-12-15. Covers every change since the release of 2026-10-26 (4.26.1026.1106), for Revit 2024, 2025 and 2026.

## Added

### Linked Layout Point Export (new tool)
- New **Export Linked** button on the Layout panel, beside the Layout Point Exporter.
- Exports the layout points of the open model **and its loaded Revit links** to one CSV file, moved into the open model's coordinates.
- A Sources list to choose the models, grouped as Host Project, Linked Projects and Linked Projects (Not JHK); links that are not JHK projects are listed but cannot be ticked.
- The grid is grouped by source, a Source column names each point's model, and every column can be filtered.
- Select In View and Zoom To Selected work on linked elements too.
- A progress window shows each step of the export, including Revit's own progress while the background DWG is written.
- Writes nothing to any model: no Save, Reset or Update Coordinates, and no Exported stamp.

### Layout Point Export
- A progress window while exporting: writing the CSV, stamping the exported elements, exporting the background DWG, opening the folder.
- A **Problem** column says in plain words why a point cannot be exported, and the recipe cell that causes it is highlighted, with a tooltip.
- Every CSV column is checked before export: coordinates, Description (4 to 65 characters, no line breaks) and Layer (4 to 30 characters, no characters a DWG layer name cannot hold).

### Ribbon (all tabs)
- Ribbon icons follow Revit's dark theme and switch when the theme changes.
- 20 buttons that showed a placeholder image now have their own icon (manual updaters, Family Shared Parameter Report, the coordinate reports and the Developer tools).
- Reload Data has its own icon.

### About
- The About button reads **About V4**, so you can see which major version is loaded.

## Changed

### Layout Point Export
- Faster: switching View, Selection or Document scope, loading, filling the grid and Check All/None.
- Available in 3D views as well as floor and ceiling plans.
- Points with data that is too long or invalid no longer block the whole export: Export leaves them out, tells you how many and why, and asks before exporting the rest.
- Description 1 and Description 2 are required; Description 3 stays optional.
- Descriptions may be up to 65 characters (were 50).
- A layer name may contain spaces.
- Error cells use a softer red, and their tooltips show at once.
- Export's dialogs show in front of the window, and the window comes back to the front after Export.
- A layout point prefix may not contain a dash, so a full ID written into the prefix by Layout Point Import shows as invalid instead of producing a doubled ID.

### Layout Point Import
- Duplicate names are flagged in the grid instead of being renamed with `_01`, `_02`.

### Module Manager and Spool Manager
- Select In View and Zoom To Selected use the same Elements controls as the other tools.

### Ribbon (all tabs)
- Icons redrawn in the Major Version 5 style and JH Kelly colors; red is used only for delete, remove and purge tools.
- Large button labels wrap onto two lines automatically.
- Small icon-only buttons (the Assigner panel) show their icon without a "|" label.
- The Module Number and Spool Number auto-assign buttons show the power icon like the other Assigner contexts.

### Windows (all tools)
- Every window uses the JH Kelly brand colors.
- Checkboxes in grids are drawn as plain, readable checkboxes.

### Installation and data
- Installs to `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\<year>` with its own manifest, `Kelly Tools For Revit 4.addin`.
- Reads its data files from `Kelly Tools For Revit\V4\Data`.
- Only one major version loads in a Revit year: installing one turns the other off.

### Missing Shared Parameters dialog
- No longer says the list was copied to the clipboard (it never was); it now says "Send the list below by email to:".

## Fixed

### Layout Point Export
- Export To CSV wrote every column the grid showed (Saved, ElementId, Signatures, Ingredients), so Layout Point Import refused the file. It now writes the six layout point columns only.
- A description holding a comma was split into two columns.
- A Data Filter that hid some of an element's points dropped those points from the element on Save.
- Is Valid could be ticked while the Problem column showed a problem, and the Not Valid filter never matched any row.
- The Exported filter matched nothing.
- Cancelling the Save dialog still stamped the elements as exported and exported the background DWG.

### Layout Point Import
- Specify Level always failed.
- Cancelling the bad-header or no-data message kept reading the rejected file.

### Racker
- Text that is not a length was read as an elevation of 0, so Align moved elements to 0.
- An elevation of -1 was refused.
- Closing the Multiple Level Warning with Esc or the close button went on as if you had answered Yes.
- In Manual mode, the Bottom and Top align buttons replaced the typed elevation.

### Module Manager
- After setting the BOM type to Module, the grid kept showing the old BOM type.
- The Item Numbers Update button stayed disabled after the BOM type was set.

### Spool Manager
- When an edit failed, its partial changes were kept and the tool closed. The edit is now rolled back and an error message shows in front of the window.
- After a scope change, the Spool Items, Bill Of Materials and Welds grids kept showing the old spools.

### Suspended Support Manager
- An error when the distance to the structure above hit an edge in a linked model.

## Deleted

### Active Project
- The Active Project button and the Project Information Editor's Is Active box are removed. The Tools, Pipe and Duct tabs are always enabled.

### Layout Point Import
- The "Add Suffix To Duplicate Names" option is removed; duplicates are flagged instead.
