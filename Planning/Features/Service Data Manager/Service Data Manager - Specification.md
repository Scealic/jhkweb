# Service Data Manager: specification

Kelly Tools For Revit 5. Draft of 2026-12-28, for review. Nothing is built yet.

Source: the meeting notes in `Planning/KTR V5 - Service Data Manager.md` (requested by Adam) and the answers of 2026-12-28 marked **Decided** below.

## Goal

A lead detailer sets the color and activity code of each system and service for the project they are in. The values belong to that Revit project and no longer come from the central SQL Server data. Everyone working in the project gets them without doing anything beyond their normal synchronize.

## Decisions

| Question | Decided 2026-12-28 |
|---|---|
| Where the data is stored | Inside the Revit model |
| First values of a project without data | Every loaded fabrication service is added with no color and no activity code |
| A fabrication service removed from the project | Its entry is marked as removed and keeps its values |
| A color or activity code that is not set yet | Left blank; the tools never fall back to the CSV values |
| Which system a new service belongs to | Always the default system, "Generic System" (SYS); the lead detailer creates systems and moves services. The CSV files are not used |
| Which activity code goes to JHK Detailing Phase | The service's only; a blank one writes nothing |
| Who gets the window when a service is added | Only the person who loaded the service; others get a message after they synchronize |
| Who may edit | Anyone who has the Kelly Manage tab; no separate permission |
| How far to go now | This specification and the Linear issues; no code until it is reviewed |

### What storing it in the model settles

- **Synchronizing:** the data travels with the model through Synchronize with Central and Reload Latest, so no separate file has to be synced through Forma.
- **File locking:** there is no JSON or SQLite file to lock.
- **Notification:** other people have the new values after their next synchronize or Reload Latest. The add-in already receives both Revit events (`Kelly-Revit/src/Services/EventService.cs`), so it can compare the data before and after and tell them what changed.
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

- Lists the project's systems and their services, with name, abbreviation, color, activity code and state (complete, incomplete, removed).
- Name and abbreviation of a fabrication service are read from the model and can't be edited.
- The lead detailer can add a system, rename or delete one they added, and move a service to another system. The default system can't be renamed or deleted, and deleting a system moves its services to the default.
- Color is chosen with a color picker; activity code is typed.
- Incomplete entries are easy to find, and can be saved incomplete.
- A removed entry can be deleted by the user; nothing is deleted automatically.
- Save writes everything in one operation, so one Undo reverses it. Cancel writes nothing.

### Keeping the list in step with the model

The stored entries are compared with the loaded fabrication services, by name and abbreviation:

- a loaded service without an entry is added under the default system, "Generic System" (SYS), with no values;
- an entry whose service is no longer loaded is marked as removed;
- a removed entry whose service is loaded again becomes active with its earlier values.

The comparison alone writes nothing to the model. It is saved when a user presses Save, so opening a project never takes the data element away from someone else.

### When a service is added

The window opens by itself for the person who loaded the service, with the new services at the top. A person without the Kelly Manage tab gets a message instead. Everyone else gets one message about what changed after they synchronize. How the add-in learns that a service was loaded is not known yet: whether Revit raises `DocumentChanged` or `FabricationPartBrowserChanged` for it has to be tried in Revit first. If neither works, the comparison runs when the project is opened, synchronized or reloaded.

### Using the values

- The service updaters, the service and system view filters, and the Detailing Phase updater read the project's values instead of the CSV files.
- A value that is not set is left out, with no fallback to the CSV files:
  - no color: the service gets no new "Service - (signature)" material, and the service or system gets no view filter;
  - no activity code on the service: JHK Detailing Phase is not written;
  - the service name, abbreviation and signature are still written, because they come from the model.
- JHK Detailing Phase takes the activity code of the element's service. Today it takes the one of the element's system, so an element that has a system but no service no longer gets a detailing phase. A system's activity code is for information only.
- Values, materials and filters already in a model are not cleared because a project value is blank.
- On the day this ships, existing projects have no colors or activity codes of their own until a lead detailer enters them. The release notes must say so.
- Changing a color also updates an existing "Service - (signature)" material. Today an existing material keeps its old color.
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
      "ColorRed": null,
      "ColorGreen": null,
      "ColorBlue": null,
      "ActivityCode": null,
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

Three changes from the notes:

- **`null` for a value not set yet.** 0, 0, 0 is black, so zeros can't show that a color is missing.
- **`IsRemoved`**, for the decision above.
- **`Version`**, so a later version of the add-in can read older projects.

## Open questions

1. **Do systems keep a color and an activity code?** Both may be removed, leaving a system as a name and abbreviation that groups services. No tool reads the system's activity code after the decisions above, so removing it costs nothing. The system's color is still used by the fill and line color view filters for systems; without it, those two tools need another color source or have to go. Settle this before the data model is built, because the stored structure is hard to change once projects carry it.
2. **Do the System assigners offer the project's own systems?** The System list on the ribbon and in the Kelly Assigners pane is filled from `System.csv`, and a system without a row there is not written to an element. A system the lead detailer creates in this tool could therefore not be assigned, and its color would never show in a view. *Proposed:* fill the list from the project's systems and write those; this adds one more issue in Kelly-Revit-Logic. If system colors are removed, only the list and the assignment matter.

## Work, lowest layer first

| Issue | Piece | Repository | Points |
|---|---|---|---|
| [KD-168](https://linear.app/jhkelly-ktr/issue/KD-168) | Project system and service model: JSON text, and comparison with the loaded services | Kelly-Domain | 4 |
| [KTRL5-302](https://linear.app/jhkelly-ktr/issue/KTRL5-302) | Try which Revit event reports a loaded or removed fabrication service | Kelly-Revit-Logic | 1 |
| [KTRL5-303](https://linear.app/jhkelly-ktr/issue/KTRL5-303) | Read and write the data in the model | Kelly-Revit-Logic | 2 |
| [KTRL5-304](https://linear.app/jhkelly-ktr/issue/KTRL5-304) | Service updaters and Detailing Phase use the project's values; existing materials get the new color | Kelly-Revit-Logic | 4 |
| [KTRL5-305](https://linear.app/jhkelly-ktr/issue/KTRL5-305) | Service and system view filters use the project's values | Kelly-Revit-Logic | 2 |
| [KTR5-5084](https://linear.app/jhkelly-ktr/issue/KTR5-5084) | Window, command and General panel | Kelly-Revit | 4 |
| [KTR5-5085](https://linear.app/jhkelly-ktr/issue/KTR5-5085) | Open the window for a new service; tell others what changed after a synchronize | Kelly-Revit | 4 |

Total: 21 points. The parent issue is [KTR5-5083](https://linear.app/jhkelly-ktr/issue/KTR5-5083).
