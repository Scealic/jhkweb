# Service Data Manager: specification

Kelly Tools For Revit 5. Draft of 2026-12-28, for review. Nothing is built yet.

Source: the meeting notes in `Planning/KTR V5 - Service Data Manager.md` (requested by Adam) and the answers of 2026-12-28 marked **Decided** below.

## Goal

A lead detailer sets the color and activity code of each service, and groups the services into systems, for the project they are in. The values belong to that Revit project and no longer come from the central SQL Server data. Everyone working in the project gets them without doing anything beyond their normal synchronize.

## Decisions

| Question | Decided 2026-12-28 |
|---|---|
| Where the data is stored | Inside the Revit model |
| First values of a project without data | Color and activity code filled in from `ServiceData.csv` when the Service Data Manager is first opened; they count after Save (decided 2026-12-31, was: start blank) |
| A service loaded later | Starts blank; `ServiceData.csv` is used on the first use only (decided 2026-12-31) |
| `ServiceData.csv` and `System.csv` | To be eliminated in the end (decided 2026-12-31) |
| A fabrication service removed from the project | Its entry is marked as removed and keeps its values |
| A color or activity code that is not set yet | Left blank; the tools never fall back to the CSV values |
| System on the first use | The one the service has in the CSV files, by its SystemId; "None -" counts as no system (decided 2026-12-31) |
| Which system a new service belongs to | After the first use, always the default system, "Generic System" (SYS); the lead detailer creates systems and moves services. The CSV files are not used |
| Color and activity code of a system | Removed; a system is only a name and abbreviation that groups services |
| Colors of the system view filters | Kept on `System.csv`, as today |
| Systems listed by the System assigners | The project's own systems; `System.csv` no longer fills the list |
| Which activity code goes to JHK Detailing Phase | The service's only; a blank one writes nothing |
| How a color is chosen | With a proper color picker that opens at the swatch |
| Window layout | As in the approved mockup, described under Window |
| Who gets the window when a service is added | Only the person who loaded the service; others get a message after they synchronize |
| Who may edit | Anyone who has the Kelly Manage tab; no separate permission |
| How far to go now | This specification and the Linear issues; no code until it is reviewed |

### What storing it in the model settles

- **Synchronizing:** the data travels with the model through Synchronize with Central and Reload Latest, so no separate file has to be synced through Forma.
- **File locking:** there is no JSON or SQLite file to lock.
- **Notification:** other people have the new values after their next synchronize or Reload Latest. The add-in already receives both Revit events (`Kelly-Revit/src/Services/EventService.cs`), so it can compare the data before and after and tell them what changed.
- **Two first saves:** the first save creates that element, so two people who both save before either synchronizes create two. Both sets are then combined: nothing is left out, and where values differ the older set's are kept and the window names the services to check. The next Save leaves one set.
- **One editor at a time:** in a workshared model the data is one element, so one person holds it until they synchronize. A second person is told who has it.

## How it works today

| Value | Comes from | Used for |
|---|---|---|
| Service color | `ServiceData.csv` | The "Service - (signature)" material and the service view filters |
| System color | `System.csv` | The system view filters |
| System activity code | `System.csv` | JHK Detailing Phase |
| Service activity code | `ServiceData.csv` | Nothing; no code reads it |
| Layout discipline and layout color | `ServiceData.csv` | The Layout Discipline updater |

The details are in the usage reports for both files in `Planning/CSV Data File Usage Reports`.

## Behavior

### Ribbon

Tab Kelly Manage, a new General panel, button "Service Data Manager". The tab has only the Manage and Parameter panels today.

### Window

The layout follows the mockup approved on 2026-12-28.

**Top bar**

- Filters All, Incomplete and Removed, each with its count.
- New system: a name, an abbreviation and Add. A blank or repeated one is refused with a message beside it.

**List**

- Services are grouped under their system, the default system first and marked "default". Other systems have Delete system, which moves their services to the default. A system the lead detailer added can also be renamed.
- One row per service: color swatch, name and abbreviation, activity code, System list, state, and a delete button on a removed service only.
- States: New, Incomplete, Complete and Removed. New services come first in their system.
- Name and abbreviation of a fabrication service are read from the model and can't be edited. The activity code is typed in the row, and choosing another system in the System list moves the service.
- A service without a color has a striped swatch, so it can't be taken for black.

**Color picker**

- Clicking a swatch opens the picker as a popup beside it, and the row is highlighted.
- At the top it shows 147 standard colors, one column per hue from light to dark, with two grays last (mockup approved 2026-12-31). White was left out, because it can't be seen on a white view or sheet. A dot marks the colors the project uses, and the line under them gives the color under the mouse and the services that have it. A double-click uses a color at once.
- Under "Other color" it has a color area with a hue slider; red, green, blue and hexadecimal fields; and the current and new color side by side. A color that is not in the list is allowed, and called not standard.
- The list is a text file in the module, `StandardServiceColors.txt`, taken once from the colors of `ServiceData.csv`. The picker does not read the CSV file.
- Use color sets the color and closes it. No color clears the color and closes it. Escape, the close button or a click elsewhere closes it without a change.
- When another service has the same color, or one that is very close to it, the bottom bar says which one; the color is still allowed.
- It is built with the Telerik color controls (`RadColorPicker`, `RadColorEditor`), which come with the Telerik version the add-in already uses. Colors have no transparency, because Revit's have none.

**Bottom bar**

- A message line, Cancel and Save. Save writes everything as one undo step, also with incomplete services. Cancel writes nothing.
- Nothing is deleted automatically.

### First use in a project

A project uses the tool for the first time when no service is saved in it. The window then opens with the color and activity code of each loaded service filled in from the first row of `ServiceData.csv` with the same name and abbreviation. A message says how many services were filled in and asks to check and save them. Each filled-in service is put under its system from `System.csv`, found by the SystemId of its row; the systems are added to the project. A service whose system is "None -" stays under the default system. Nothing is written before Save, and a service without a row stays blank.

The fill-in is a class of its own, `ServiceDataFirstValues`, so it can be deleted with the file.

### Keeping the list in step with the model

The stored entries are compared with the loaded fabrication services, by name and abbreviation:

- a loaded service without an entry is added under the default system, "Generic System" (SYS), with no values;
- an entry whose service is no longer loaded is marked as removed;
- a removed entry whose service is loaded again becomes active with its earlier values.

The comparison alone writes nothing to the model. It is saved when a user presses Save, so opening a project never takes the data element away from someone else.

### When a service is added

The window opens by itself for the person who loaded the service, with the new services at the top. A person without the Kelly Manage tab gets a message instead. Everyone else gets one message about what changed after they synchronize. How the add-in learns that a service was loaded is not known yet: whether Revit raises `DocumentChanged` or `FabricationPartBrowserChanged` for it has to be tried in Revit first. If neither works, the comparison runs when the project is opened, synchronized or reloaded.

### Using the values

- The service updaters, the service view filters, and the Detailing Phase updater read the project's values instead of the CSV files.
- A value that is not set is left out, with no fallback to the CSV files:
  - no color: the service gets no new "Service - (signature)" material, and it gets no view filter;
  - no activity code on the service: JHK Detailing Phase is not written;
  - the service name, abbreviation and signature are still written, because they come from the model.
- JHK Detailing Phase takes the activity code of the element's service. Today it takes the one of the element's system, so an element that has a system but no service no longer gets a detailing phase.
- Values, materials and filters already in a model are not cleared because a project value is blank.
- On the day this ships, existing projects have no colors or activity codes of their own until a lead detailer opens the Service Data Manager and saves. The release notes must say so.
- Changing a color also updates an existing "Service - (signature)" material. Today an existing material keeps its old color.
- The System list on the ribbon and in the Kelly Assigners pane holds the project's own systems, and always "Generic System" (SYS). The chosen system is written to the element from the project's data, and choosing a service selects the system it is grouped under. The lists are filled again when the systems change.
- An existing project lists only "Generic System" until the lead detailer adds its systems. System values already on elements are left as they are. The release notes must say so.
- Fill Color For System Signature and Line Color For System Signature keep the colors in `System.csv`. A system that is only in the project's data gets no filter.
- Layout discipline and layout color stay in `ServiceData.csv`. The notes don't mention them, and the Layout Discipline updater needs them.

## Data

The structure from the notes, held as JSON text in extensible storage, the way `ProjectStringList` (`Kelly-Revit-Logic/src/Documents/ProjectStringList.cs`) keeps the Kelly Assigners pane's lists.

```json
{
  "Version": 1,
  "Systems": [
    {
      "Name": "Generic System",
      "Abbreviation": "SYS",
      "Services": [
        {
          "Name": "Acid Waste",
          "Abbreviation": "AW",
          "ColorRed": null,
          "ColorGreen": null,
          "ColorBlue": null,
          "ActivityCode": null,
          "IsRemoved": false
        }
      ]
    }
  ]
}
```

Four changes from the notes:

- **`null` for a value not set yet.** 0, 0, 0 is black, so zeros can't show that a color is missing.
- **`IsRemoved`**, for the decision above.
- **No color or activity code on a system**, for the decision above.
- **`Version`**, so a later version of the add-in can read older projects.

## What still reads the two CSV files

Both files are to be eliminated. After this work these still read them:

| File | Read by |
|---|---|
| `ServiceData.csv` | The first use of the Service Data Manager; the Layout Discipline updater (layout discipline and layout color) |
| `System.csv` | The first use of the Service Data Manager; the two system color view filters; the System assigners until [KTRL5-306](https://linear.app/jhkelly-ktr/issue/KTRL5-306) is done |

## Still to find out

No design question is open. One thing has to be tried in Revit: which event reports a loaded or removed fabrication service (see "When a service is added").

## Work, lowest layer first

| Issue | Piece | Repository | Points |
|---|---|---|---|
| [KD-168](https://linear.app/jhkelly-ktr/issue/KD-168) | Project system and service model: JSON text, and comparison with the loaded services | Kelly-Domain | 4 |
| [KTRL5-302](https://linear.app/jhkelly-ktr/issue/KTRL5-302) | Try which Revit event reports a loaded or removed fabrication service | Kelly-Revit-Logic | 1 |
| [KTRL5-303](https://linear.app/jhkelly-ktr/issue/KTRL5-303) | Read and write the data in the model | Kelly-Revit-Logic | 2 |
| [KTRL5-304](https://linear.app/jhkelly-ktr/issue/KTRL5-304) | Service updaters and Detailing Phase use the project's values; existing materials get the new color | Kelly-Revit-Logic | 4 |
| [KTRL5-305](https://linear.app/jhkelly-ktr/issue/KTRL5-305) | Service view filters use the project's colors | Kelly-Revit-Logic | 2 |
| [KTRL5-306](https://linear.app/jhkelly-ktr/issue/KTRL5-306) | System assigners list and write the project's own systems | Kelly-Revit-Logic, with its callers in Kelly-Revit | 4 |
| [KTR5-5084](https://linear.app/jhkelly-ktr/issue/KTR5-5084) | Window, command and General panel | Kelly-Revit | 4 |
| [KTR5-5085](https://linear.app/jhkelly-ktr/issue/KTR5-5085) | Open the window for a new service; tell others what changed after a synchronize | Kelly-Revit | 4 |

Total: 25 points. The parent issue is [KTR5-5083](https://linear.app/jhkelly-ktr/issue/KTR5-5083).
