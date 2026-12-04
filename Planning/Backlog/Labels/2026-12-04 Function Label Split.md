# Function label split: Tools, ribbon and UI (applied 2026-12-04)

The "Function" label **Tools, ribbon and UI** carried 482 issues (open and closed, every team), a quarter of the labelled backlog and nearly twice the next label. It mixed four kinds of work: ribbon buttons and commands, windows and controls, styles and accessibility, and tool bugs whose fix lies in the model or data rather than the user interface.

The maintainer approved the split in principle on 2026-12-04. This report lists every issue and the label it was given.

## Applied 2026-12-04

The maintainer approved the list on 2026-12-04 and it was applied the same day. The label was renamed to Ribbon and commands, the two new labels were created, and the seven missing descriptions were added (the Data and file I/O description needed a second save). The 401 issues were re-filed with one remove-and-add label call each, and none failed. Some first calls returned the old labels, and a second call fixed them. Afterwards Linear showed 250 issues on Windows and controls and 89 on Styles, themes and accessibility, and none of the 401 still had Ribbon and commands. The count left archived issues out, which missed 22 archived KTR5 issues under Ribbon and commands. They were sorted afterwards, on 2026-12-04. Two moved to Windows and controls: [KTR5-2161](https://linear.app/jhkelly-ktr/issue/KTR5-2161) (a crash while dragging the Assigner panel) and [KTR5-3686](https://linear.app/jhkelly-ktr/issue/KTR5-3686) (window Topmost). The other 20 keep Ribbon and commands. They cover ribbon buttons and tabs, availability, retired commands and the assigner combo boxes: KTR5-525, 868, 1509, 1512, 1622, 2170, 2364, 2426, 2601 to 2606, 2936, 3014, 4023, 4098, 4108 and 4111.

## Changes to the labels

| Action | Label | Description |
|---|---|---|
| Rename (from Tools, ribbon and UI) | **Ribbon and commands** | Ribbon tabs, panels and push buttons, their text, tooltips and icons, availability classes, assigner ribbon controls, and how a command starts, cancels and reports its result. |
| Add | **Windows and controls** | Windows, dialogs, panes and their view models: grids, the scope control, selection and zoom from a window, input checks, keyboard flow, and the windows of the desktop data tools. |
| Add | **Styles, themes and accessibility** | Shared style dictionaries, brand colors, light and dark themes, Windows High Contrast, text size, focus outlines and screen reader support. |

Renaming keeps the label's identifier, so the issues that stay under Ribbon and commands need no change; only the others are re-filed.

### Descriptions for the labels that have none

| Label | Proposed description |
|---|---|
| Versioning, build and install | Package and build versions, MSBuild properties, pinning between layers, the add-in installer and manifests. |
| Updaters and project information | Revit updaters and event handlers, and the information stored in a project (project parameters, extensible storage, saved settings). |
| Testing and documentation | Unit and in-Revit tests, test logs, hands-on checks, README, Changelog and XML documentation. |
| Data and file I/O | Reading and writing data: the CSV, JSON, Excel, SQLite and SQL Server libraries, data files, exports, reports and folders. |
| Code quality and cleanup | Renames, dead code, comments, warnings, culture and other clean-up with no change in behaviour. |
| Architecture and services | Layers and packages, services, dependency injection, transactions and operation results, threading and the Revit API context. |

## Rule for re-filing

Each issue goes under what its change touches. A tool bug stays a user interface issue only when the fix is in the window, view model or command. When the wrong value is written to the model or a file, the issue goes to the domain label (usually Modeling and geometry), even when the bug was reported from a window. Issues marked *(check)* are judgement calls worth a second look.

## Ribbon and commands (stays; label renamed): 81 issues

- [KTR4-15](https://linear.app/jhkelly-ktr/issue/KTR4-15) Create ribbon icons for buttons with the Scrum ImageName
- [KTR4-17](https://linear.app/jhkelly-ktr/issue/KTR4-17) Update the tooltip of every IExternalCommand
- [KTR4-55](https://linear.app/jhkelly-ktr/issue/KTR4-55) Racker: cancel ends as Failed instead of Cancelled
- [KTR4-48](https://linear.app/jhkelly-ktr/issue/KTR4-48) Level Correct: empty model selection shows a raw Revit error
- [KTR4-35](https://linear.app/jhkelly-ktr/issue/KTR4-35) Layout Point Export: tool will not open without hangers or points
- [KTR5-4009](https://linear.app/jhkelly-ktr/issue/KTR5-4009) Select Elements By Context: select everything with the current System, Service, Line Number…
- [KTR5-4824](https://linear.app/jhkelly-ktr/issue/KTR5-4824) Developer and Manager commands: rename purge, Forge Type Ids, report and field trim command types
- [KTR5-4807](https://linear.app/jhkelly-ktr/issue/KTR5-4807) Layout point windows, ribbon combo helpers and host renames
- [KTR5-4804](https://linear.app/jhkelly-ktr/issue/KTR5-4804) Assigners, updaters and view filters: one Auto-Set word and renames
- [KTR5-4641](https://linear.app/jhkelly-ktr/issue/KTR5-4641) Layout Point Export: tool will not open when the plan has no hangers
- [KTR5-4920](https://linear.app/jhkelly-ktr/issue/KTR5-4920) Transaction names: use the push button's `PushButtonText` name
- [KTR5-4919](https://linear.app/jhkelly-ktr/issue/KTR5-4919) Contenter, Pipe, Manager and Duct push buttons: take `Text` from `PushButtonText`
- [KTR5-4918](https://linear.app/jhkelly-ktr/issue/KTR5-4918) Trade.Developer push buttons: take `Text` from `PushButtonText`
- [KTR5-4917](https://linear.app/jhkelly-ktr/issue/KTR5-4917) Trade.All push buttons: take `Text` from `PushButtonText`
- [KTR5-4630](https://linear.app/jhkelly-ktr/issue/KTR5-4630) Take all push button names from a names property
- [KTR5-4945](https://linear.app/jhkelly-ktr/issue/KTR5-4945) Service Remove (ribbon) clears the service of selected fabrication parts
- [KTR5-4817](https://linear.app/jhkelly-ktr/issue/KTR5-4817) Trade.All assigners: rename adopt helper, availability classes, ribbon items
- [KTR5-4844](https://linear.app/jhkelly-ktr/issue/KTR5-4844) Ribbon icons: redraw all in the Assigners pane line style
- [KTR5-4847](https://linear.app/jhkelly-ktr/issue/KTR5-4847) Show in-development tools only on Developer installs; hide Duct Mirror Check
- [KTRUI-29](https://linear.app/jhkelly-ktr/issue/KTRUI-29) RibbonComboBox: adding a value that already exists makes the last item current
- [KTR5-4661](https://linear.app/jhkelly-ktr/issue/KTR5-4661) Racker: user cancel ends the command as Failed instead of Cancelled
- [KTR5-4067](https://linear.app/jhkelly-ktr/issue/KTR5-4067) Prevent the System Auto-Assigner turning on with the default value (duplicate)
- [KTR5-4065](https://linear.app/jhkelly-ktr/issue/KTR5-4065) Prevent the Line Number Auto-Assigner turning on with the default value (duplicate)
- [KTR5-4066](https://linear.app/jhkelly-ktr/issue/KTR5-4066) Prevent the Service Auto-Assigner turning on with the default value (duplicate)
- [KTR5-3806](https://linear.app/jhkelly-ktr/issue/KTR5-3806) Resetting the System context resets the Auto-Assign button
- [KTR5-3805](https://linear.app/jhkelly-ktr/issue/KTR5-3805) Resetting the Spool Number context resets the Auto-Assign button
- [KTR5-3801](https://linear.app/jhkelly-ktr/issue/KTR5-3801) Resetting the Detailing Package context resets the Auto-Assign button
- [KTR5-3802](https://linear.app/jhkelly-ktr/issue/KTR5-3802) Resetting the Line Number context resets the Auto-Assign button
- [KTR5-3803](https://linear.app/jhkelly-ktr/issue/KTR5-3803) Resetting the Module Number context resets the Auto-Assign button
- [KTR5-3804](https://linear.app/jhkelly-ktr/issue/KTR5-3804) Resetting the Service context resets the Auto-Assign button
- [KTR5-3709](https://linear.app/jhkelly-ktr/issue/KTR5-3709) Icons for the Reset Trapeze Vertical Support tool
- [KTR5-3708](https://linear.app/jhkelly-ktr/issue/KTR5-3708) Icons for the Extend Trapeze Vertical Support tool
- [KTR5-3780](https://linear.app/jhkelly-ktr/issue/KTR5-3780) Change the folder the Layout Directory Open button opens
- [KTR5-4038](https://linear.app/jhkelly-ktr/issue/KTR5-4038) Deprecate the "Open Selected Tools" command
- [KTR5-4064](https://linear.app/jhkelly-ktr/issue/KTR5-4064) Assigners: refuse to turn on an auto-assigner while its value is the default
- [KTR5-3938](https://linear.app/jhkelly-ktr/issue/KTR5-3938) Assigners: Inherit All copies a picked element's contexts into the assigners
- [KTR5-4853](https://linear.app/jhkelly-ktr/issue/KTR5-4853) Kelly Duct: Quality Check panel shows empty on installs other than Developer
- [KTR5-4777](https://linear.app/jhkelly-ktr/issue/KTR5-4777) Developer tools: Coordinate and Collector Testing always fail; Field Trim End swallows errors
- [KTR5-4851](https://linear.app/jhkelly-ktr/issue/KTR5-4851) Ribbon tooltips that no longer match the code
- [KTRUI-41](https://linear.app/jhkelly-ktr/issue/KTRUI-41) In-development push buttons: `IsInDevelopment` and a shared `AddPushButton`
- [KTR5-4826](https://linear.app/jhkelly-ktr/issue/KTR5-4826) Repin `Kelly.Revit.Logic`; the ribbon assigners pass their own values
- [KTR5-4830](https://linear.app/jhkelly-ktr/issue/KTR5-4830) Assigners pane: Auto-Assign toggle, one owner per context with the ribbon
- [KTR5-4773](https://linear.app/jhkelly-ktr/issue/KTR5-4773) Assigners: reset results ignored, mixed case rules, unused placeholder and panel
- [KTRUI-35](https://linear.app/jhkelly-ktr/issue/KTRUI-35) Ribbon helpers: rename `ResolveRibbonPanel`, `PushButtonText` members and more
- [KTR5-4794](https://linear.app/jhkelly-ktr/issue/KTR5-4794) Developer Lists: the Report pull-down is created empty
- [KTRUI-32](https://linear.app/jhkelly-ktr/issue/KTRUI-32) `ResolveRibbonPanel` looks on the Add-Ins tab, then creates the panel on the Kelly tab
- [KTRUI-30](https://linear.app/jhkelly-ktr/issue/KTRUI-30) `GetItemFromRibbonRowPanel` returns the first row panel instead of the button
- [KTR5-4795](https://linear.app/jhkelly-ktr/issue/KTR5-4795) Spool Number Add/Remove value: enabled with no selection
- [KTR5-4815](https://linear.app/jhkelly-ktr/issue/KTR5-4815) Hanger Place: Esc at the pick shows an error dialog (bare `catch`)
- [KTR5-4814](https://linear.app/jhkelly-ktr/issue/KTR5-4814) Auto Set stack order differs from the other stacks
- [KTR5-4790](https://linear.app/jhkelly-ktr/issue/KTR5-4790) Get Forge Type Ids button shows the text "Align Conduit Bottoms"
- [KTRUI-33](https://linear.app/jhkelly-ktr/issue/KTRUI-33) Ribbon: rename combo box members, `ToggleAutoAssignIcons`, `GetRibbonCombos`
- [KTR5-4802](https://linear.app/jhkelly-ktr/issue/KTR5-4802) Trapeze Extend split button is built with the text "Spool"
- [KTR5-4791](https://linear.app/jhkelly-ktr/issue/KTR5-4791) Remove value (Line Number, Detailing Package, Module Number): unhandled ArgumentException
- [KTR5-4744](https://linear.app/jhkelly-ktr/issue/KTR5-4744) Assigner adopt commands report Failed after adding a new value
- [KTR5-4789](https://linear.app/jhkelly-ktr/issue/KTR5-4789) Assigner reset commands: generic over the configuration
- [KTR5-4654](https://linear.app/jhkelly-ktr/issue/KTR5-4654) Level Correct: no model elements gives a raw "List must contain" error
- [KTR5-4024](https://linear.app/jhkelly-ktr/issue/KTR5-4024) Assigners: one button resets every assigner
- [KTR5-4748](https://linear.app/jhkelly-ktr/issue/KTR5-4748) Three commands never check their window is ready before showing it
- [KTR5-3921](https://linear.app/jhkelly-ktr/issue/KTR5-3921) Command availability class: active view must be a plan (Layout Point Export)
- [KTR5-3297](https://linear.app/jhkelly-ktr/issue/KTR5-3297) Ribbon push button needs a small image (16 px)
- [KTR5-4323](https://linear.app/jhkelly-ktr/issue/KTR5-4323) Accurate tooltips for each ribbon button
- [KTR5-4451](https://linear.app/jhkelly-ktr/issue/KTR5-4451) PushButton class for Custom Data Updater V2
- [KTR5-4452](https://linear.app/jhkelly-ktr/issue/KTR5-4452) Icons for the push button (Custom Data Updater V2)
- [KTR5-4459](https://linear.app/jhkelly-ktr/issue/KTR5-4459) Move the ribbon button to the Content tab
- [KTR5-4096](https://linear.app/jhkelly-ktr/issue/KTR5-4096) Rebuild ribbon tab, panel and tool permissions
- [KTR5-3699](https://linear.app/jhkelly-ktr/issue/KTR5-3699) Ribbon push button needs a large image (32 px)
- [KTR5-3700](https://linear.app/jhkelly-ktr/issue/KTR5-3700) Ribbon push button needs a small image (16 px)
- [KTR5-3707](https://linear.app/jhkelly-ktr/issue/KTR5-3707) Create and implement proper icons
- [KTR5-4527](https://linear.app/jhkelly-ktr/issue/KTR5-4527) Reload Data command (DataReloadCommand)
- [KTR5-4573](https://linear.app/jhkelly-ktr/issue/KTR5-4573) Rewrite the tooltip from what the command does
- [KTR5-4164](https://linear.app/jhkelly-ktr/issue/KTR5-4164) Basic tab visibility from a static list
- [KTR5-4566](https://linear.app/jhkelly-ktr/issue/KTR5-4566) Add the button label in Kelly-Revit-Logic and repin
- [KTR5-4572](https://linear.app/jhkelly-ktr/issue/KTR5-4572) Move Reload Data to the General panel
- [KTR5-4579](https://linear.app/jhkelly-ktr/issue/KTR5-4579) Confirm a successful reload to the user
- [KTR5-4567](https://linear.app/jhkelly-ktr/issue/KTR5-4567) Create DataReloadCommand and DataReloadPushButton
- [KTR5-4746](https://linear.app/jhkelly-ktr/issue/KTR5-4746) IsDocumentOfTypeFamily throws on a null uiApp
- [KTR5-4622](https://linear.app/jhkelly-ktr/issue/KTR5-4622) Create icons for the ribbon buttons still named Scrum
- [KTR5-4629](https://linear.app/jhkelly-ktr/issue/KTR5-4629) Move the Extend and Reset Trapeze Rods tools to the Supports panel
- [KTR5-4628](https://linear.app/jhkelly-ktr/issue/KTR5-4628) Rewrite the tooltip of every IExternalCommand from its code
- [KTRUI-4](https://linear.app/jhkelly-ktr/issue/KTRUI-4) Remove dead SQL-era PushButtonText fields

## Windows and controls (new label): 250 issues

### Kelly Tools For Revit 4

- [KTR4-76](https://linear.app/jhkelly-ktr/issue/KTR4-76) Linked Layout Point Export: own window built from plain WPF controls
- [KTR4-62](https://linear.app/jhkelly-ktr/issue/KTR4-62) Windows Mockup: product-code list blank after scope change
- [KTR4-64](https://linear.app/jhkelly-ktr/issue/KTR4-64) Module Manage: grid kept the old BOM type after setting Module
- [KTR4-52](https://linear.app/jhkelly-ktr/issue/KTR4-52) Module Manager: grid shows unsaved item numbers as written
- [KTR4-28](https://linear.app/jhkelly-ktr/issue/KTR4-28) Module Manage: Item Numbers button stays disabled after BOM type set
- [KTR4-49](https://linear.app/jhkelly-ktr/issue/KTR4-49) Line Number selector: Add Context Value check box label is wrong
- [KTR4-39](https://linear.app/jhkelly-ktr/issue/KTR4-39) Point to Pipe: units boxes always start at Inches and Feet
- [KTR4-38](https://linear.app/jhkelly-ktr/issue/KTR4-38) Point to Pipe: typed or pasted Point File path is ignored
- [KTR4-54](https://linear.app/jhkelly-ktr/issue/KTR4-54) Olet Check: dialog collects olets twice on open
- [KTR4-53](https://linear.app/jhkelly-ktr/issue/KTR4-53) Olet Check: Select links keep stale enabled state
- [KTR4-37](https://linear.app/jhkelly-ktr/issue/KTR4-37) Olet Check: Re-Connect and Select use the wrong project *(check)*
- [KTR4-63](https://linear.app/jhkelly-ktr/issue/KTR4-63) Racker: invalid elevation text became 0 and -1 was refused
- [KTR4-27](https://linear.app/jhkelly-ktr/issue/KTR4-27) Racker: Bottom/Top align buttons override typed elevation in Manual mode
- [KTR4-51](https://linear.app/jhkelly-ktr/issue/KTR4-51) Module Creator: DEFAULT prefix offered in projects with no modules
- [KTR4-50](https://linear.app/jhkelly-ktr/issue/KTR4-50) Module Creator: Last Module shows AB-MOD-5 without padding
- [KTR4-45](https://linear.app/jhkelly-ktr/issue/KTR4-45) Layout Point Export: export window stays always on top
- [KTR4-44](https://linear.app/jhkelly-ktr/issue/KTR4-44) Layout Point Export: save clears the Revit selection
- [KTR4-33](https://linear.app/jhkelly-ktr/issue/KTR4-33) Layout Point Export: save with no valid points shows exception prompt
- [KTR4-46](https://linear.app/jhkelly-ktr/issue/KTR4-46) Layout Point Export: quality dialog shows placeholder text
- [KTR4-34](https://linear.app/jhkelly-ktr/issue/KTR4-34) Layout Point Export: Exported and Not Valid filters cannot match
- [KTR4-59](https://linear.app/jhkelly-ktr/issue/KTR4-59) Spool Manager: grids keep new values after a rolled-back edit
- [KTR4-40](https://linear.app/jhkelly-ktr/issue/KTR4-40) Spool Manager: Welds tab Update buttons show Error Reading Object

### Kelly Tools For Revit 5 and its layers

- [KTR5-4973](https://linear.app/jhkelly-ktr/issue/KTR5-4973) Linked Layout Point Export: own window built from plain WPF controls
- [KTR5-4651](https://linear.app/jhkelly-ktr/issue/KTR5-4651) Layout Point Export: quality dialog shows placeholder text
- [KTR5-3932](https://linear.app/jhkelly-ktr/issue/KTR5-3932) Spool Creator V2: user interface
- [KTR5-4656](https://linear.app/jhkelly-ktr/issue/KTR5-4656) Module Creator: DEFAULT placeholder prefix shown in an empty project
- [KTR5-4898](https://linear.app/jhkelly-ktr/issue/KTR5-4898) Spool Creator: a selection with nothing spoolable shows two messages
- [KTR5-4797](https://linear.app/jhkelly-ktr/issue/KTR5-4797) Module Manager: remove the empty `SetSelectedComponents` command and its bindings
- [KTR5-3747](https://linear.app/jhkelly-ktr/issue/KTR5-3747) Spool Manager: warn detailers when any grid has an error row
- [KTR5-4811](https://linear.app/jhkelly-ktr/issue/KTR5-4811) Spool Manager and Module Manager: spools with invalid items are never highlighted
- [KTR5-4665](https://linear.app/jhkelly-ktr/issue/KTR5-4665) Spool Manager: grids keep new values after Revit rolls an edit back
- [KTR5-4658](https://linear.app/jhkelly-ktr/issue/KTR5-4658) Module Manager: Components grid shows item numbers that were not saved
- [KTR5-4657](https://linear.app/jhkelly-ktr/issue/KTR5-4657) Module Manager: Item Numbers Update button stays disabled after BOM update
- [KTRUI-31](https://linear.app/jhkelly-ktr/issue/KTRUI-31) `RebindAndSelect` throws for an empty list
- [KTR5-4650](https://linear.app/jhkelly-ktr/issue/KTR5-4650) Layout Point Export: export window stays always on top
- [KTR5-4649](https://linear.app/jhkelly-ktr/issue/KTR5-4649) Layout Point Export: save clears the Revit selection and empties the grid
- [KTR5-4640](https://linear.app/jhkelly-ktr/issue/KTR5-4640) Layout Point Export: Exported and Not Valid filters name missing members
- [KTR5-4639](https://linear.app/jhkelly-ktr/issue/KTR5-4639) Layout Point Export: Save with no valid point shows the exception prompt
- [KTR5-4624](https://linear.app/jhkelly-ktr/issue/KTR5-4624) Suspended Support Manager: show vertical members in a separate grid below
- [KTR5-4063](https://linear.app/jhkelly-ktr/issue/KTR5-4063) Suspended Support Manager: filter the grid by Element Id
- [KTR5-3279](https://linear.app/jhkelly-ktr/issue/KTR5-3279) Suspended Support Manager: row validation like the Module Manager's
- [KTR5-4867](https://linear.app/jhkelly-ktr/issue/KTR5-4867) Settings window: WPF/MVVM window for the user-editable settings
- [KTRUI-47](https://linear.app/jhkelly-ktr/issue/KTRUI-47) `ScopeControl`: expose the in-scope test so a grid can filter on it
- [KTR5-3281](https://linear.app/jhkelly-ktr/issue/KTR5-3281) Suspended Support Manager: use the shared Scope control
- [KTR5-3833](https://linear.app/jhkelly-ktr/issue/KTR5-3833) Scope control: filter the consuming grid instead of an intermediate list
- [KTR5-4922](https://linear.app/jhkelly-ktr/issue/KTR5-4922) Duct, Pipe, Contenter and Developer windows: add the scope control
- [KTR5-4921](https://linear.app/jhkelly-ktr/issue/KTR5-4921) Trade.All windows with an element list: add the scope control
- [KTR5-4916](https://linear.app/jhkelly-ktr/issue/KTR5-4916) Duct, Pipe and Developer windows: grids filter by scope
- [KTR5-4915](https://linear.app/jhkelly-ktr/issue/KTR5-4915) Spool, module, support and layout point windows: grids filter by scope
- [KTR5-4625](https://linear.app/jhkelly-ktr/issue/KTR5-4625) Implement the scope control in every window that doesn't have it yet
- [KTR5-4020](https://linear.app/jhkelly-ktr/issue/KTR5-4020) Element Select Zoom: remove EventToCommandBehavior from Zoom To Selection
- [KTR5-4019](https://linear.app/jhkelly-ktr/issue/KTR5-4019) Element Select Zoom: remove EventToCommandBehavior from Select In View
- [KTR5-4018](https://linear.app/jhkelly-ktr/issue/KTR5-4018) Element Select Zoom: Zoom To Selection check box raises Checked/Unchecked events
- [KTR5-4017](https://linear.app/jhkelly-ktr/issue/KTR5-4017) Element Select Zoom: Select In View check box raises Checked/Unchecked events
- [KTR5-4912](https://linear.app/jhkelly-ktr/issue/KTR5-4912) Vicious views: one Click command instead of stacked EventBindings
- [KTR5-4911](https://linear.app/jhkelly-ktr/issue/KTR5-4911) Layout point and support views: one Click command instead of stacked EventBindings
- [KTR5-4910](https://linear.app/jhkelly-ktr/issue/KTR5-4910) Spool and module views: one Click command instead of stacked EventBindings
- [KTR5-4322](https://linear.app/jhkelly-ktr/issue/KTR5-4322) XAML views: one command per Click instead of several EventBindings
- [KTR5-4644](https://linear.app/jhkelly-ktr/issue/KTR5-4644) Point to Pipe: a typed or pasted Point File path is ignored
- [KTR5-4906](https://linear.app/jhkelly-ktr/issue/KTR5-4906) Install size: replace RadFilePathPicker in two windows, drop Telerik FileDialogs
- [KTR5-4765](https://linear.app/jhkelly-ktr/issue/KTR5-4765) Footer dialogs: switch to UserPrompt once PromptRequest has FooterText
- [KTRUI-1](https://linear.app/jhkelly-ktr/issue/KTRUI-1) Review the Kelly-Revit-UI controls for improvements
- [KTR5-4810](https://linear.app/jhkelly-ktr/issue/KTR5-4810) Startup error and Missing Shared Parameters dialog: help contacts typed by hand
- [KTR5-4631](https://linear.app/jhkelly-ktr/issue/KTR5-4631) Racker: Bottom/Top align buttons overwrite the typed elevation in Manual mode
- [KTRUI-44](https://linear.app/jhkelly-ktr/issue/KTRUI-44) Drop the Telerik FileDialogs package and the RadFilePathPicker style
- [KTR5-4904](https://linear.app/jhkelly-ktr/issue/KTR5-4904) Racker: Esc aligns the elements instead of cancelling
- [KTR5-4643](https://linear.app/jhkelly-ktr/issue/KTR5-4643) Olet Check: Re-Connect and Select act on the wrong project with two open *(check)*
- [KTR5-4887](https://linear.app/jhkelly-ktr/issue/KTR5-4887) Duct Length and Duct Mirror Check: window keeps the first document after a switch
- [KTR5-3831](https://linear.app/jhkelly-ktr/issue/KTR5-3831) XAML: debounce EventToCommand calls
- [KTR5-3941](https://linear.app/jhkelly-ktr/issue/KTR5-3941) Spool Manager's Detailing Package combo box doesn't update
- [KTR5-3940](https://linear.app/jhkelly-ktr/issue/KTR5-3940) Spool Creator's Detailing Package combo box doesn't update
- [KTR5-2359](https://linear.app/jhkelly-ktr/issue/KTR5-2359) Anchor Depth column in the support tagger grid
- [KTR5-3748](https://linear.app/jhkelly-ktr/issue/KTR5-3748) Spool Manager dialog cannot be resized
- [KTR5-2989](https://linear.app/jhkelly-ktr/issue/KTR5-2989) Decide which views open as a dialog or a window
- [KTR5-4062](https://linear.app/jhkelly-ktr/issue/KTR5-4062) Show signature columns with a check box
- [KTR5-4060](https://linear.app/jhkelly-ktr/issue/KTR5-4060) Split grid into supports and vertical supports (duplicate)
- [KTR5-4048](https://linear.app/jhkelly-ktr/issue/KTR5-4048) "Spools Selected Count" label below the Suspended Support Manager's upper grid
- [KTR5-4049](https://linear.app/jhkelly-ktr/issue/KTR5-4049) Delete the Length Too Small validation from the Centerline Length column
- [KTR5-4050](https://linear.app/jhkelly-ktr/issue/KTR5-4050) Delete the Centerline Length column from the Suspended Support Tagger
- [KTR5-4051](https://linear.app/jhkelly-ktr/issue/KTR5-4051) Delete the Weight column from the Suspended Support Tagger
- [KTR5-4052](https://linear.app/jhkelly-ktr/issue/KTR5-4052) Delete the Note column from the Suspended Support Tagger
- [KTRUI-42](https://linear.app/jhkelly-ktr/issue/KTRUI-42) Dialogs have no owner window, and every window style is Topmost
- [KTR5-4894](https://linear.app/jhkelly-ktr/issue/KTR5-4894) Context value Add window: closing with X still adds the typed value
- [KTR5-4892](https://linear.app/jhkelly-ktr/issue/KTR5-4892) Spool Creator: Create closes the window even when the spool was not created
- [KTR5-4893](https://linear.app/jhkelly-ktr/issue/KTR5-4893) Vicious Instance Rotate Move: closing the window with X opens it again
- [KTR5-4745](https://linear.app/jhkelly-ktr/issue/KTR5-4745) Module Manager: the Show In View checkbox does nothing
- [KTRUI-27](https://linear.app/jhkelly-ktr/issue/KTRUI-27) Grids: one OR composite filter helper in RadGridViewExtensions
- [KTR5-4889](https://linear.app/jhkelly-ktr/issue/KTR5-4889) Assigners pane: the status line shows a tick before the action has run
- [KTRUI-40](https://linear.app/jhkelly-ktr/issue/KTRUI-40) Shared `SelectionExternalEventHandler`: select and zoom from modeless windows
- [KTRUI-39](https://linear.app/jhkelly-ktr/issue/KTRUI-39) `RevitUserPrompt.Show` throws after any prompt without a verification checkbox
- [KTR5-4743](https://linear.app/jhkelly-ktr/issue/KTR5-4743) Missing shared parameters dialog says the list was copied; it was not
- [KTR5-4769](https://linear.app/jhkelly-ktr/issue/KTR5-4769) Missing Shared Parameters dialog: nothing copies the list to the clipboard
- [KTR5-4768](https://linear.app/jhkelly-ktr/issue/KTR5-4768) Value Set: Line Number does not dispose its add-value view model
- [KTR5-4766](https://linear.app/jhkelly-ktr/issue/KTR5-4766) Vicious Rotate window: Close and Rotate throw on empty angle text
- [KTRUI-37](https://linear.app/jhkelly-ktr/issue/KTRUI-37) View model and command runner renames
- [KTRUI-36](https://linear.app/jhkelly-ktr/issue/KTRUI-36) Selection, scope and title block extension renames
- [KW3-43](https://linear.app/jhkelly-ktr/issue/KW3-43) Match result enum `MatchObjects` and the WPF value converters, `BoolAttribute`
- [KTR5-4660](https://linear.app/jhkelly-ktr/issue/KTR5-4660) Olet Check: opening the dialog checks the olets twice
- [KTR5-4812](https://linear.app/jhkelly-ktr/issue/KTR5-4812) Hanger Place options list binds `NameOld`, so hanger names show blank
- [KW3-41](https://linear.app/jhkelly-ktr/issue/KW3-41) `ToPoundFormatConverter` formats a missing weight differently from a real one
- [KTRUI-34](https://linear.app/jhkelly-ktr/issue/KTRUI-34) MVVM, selection and controls renames
- [KTR5-4177](https://linear.app/jhkelly-ktr/issue/KTR5-4177) About window: status lists of services, data files, commands and updaters
- [KTR5-4803](https://linear.app/jhkelly-ktr/issue/KTR5-4803) Vicious Instance Rotate Move: dialog forgets its position on a left or upper monitor
- [KTR5-4668](https://linear.app/jhkelly-ktr/issue/KTR5-4668) Windows Mockup: product-code list goes blank after a scope change
- [KTR5-4645](https://linear.app/jhkelly-ktr/issue/KTR5-4645) Point to Pipe: units boxes always start at Inches and Feet
- [KTR5-4043](https://linear.app/jhkelly-ktr/issue/KTR5-4043) Vicious Instance Rotate Move: window crops its controls
- [KTR5-4655](https://linear.app/jhkelly-ktr/issue/KTR5-4655) Line Number Selector: Add Context Value check box label is run together
- [KTR5-4659](https://linear.app/jhkelly-ktr/issue/KTR5-4659) Olet Check: Select links keep stale enabled state after a reload
- [KTR5-3951](https://linear.app/jhkelly-ktr/issue/KTR5-3951) WindowStartupLocation is CenterScreen for every window
- [KTR5-3991](https://linear.app/jhkelly-ktr/issue/KTR5-3991) Move the "Write Item Number to Each Spool Item" checkbox below "Item Number"
- [KTR5-3687](https://linear.app/jhkelly-ktr/issue/KTR5-3687) Progress bar for all processes started from a grid selection
- [KTR5-4130](https://linear.app/jhkelly-ktr/issue/KTR5-4130) Olet Check: report "Connected" instead of "Pass"
- [KTR5-4131](https://linear.app/jhkelly-ktr/issue/KTR5-4131) "Show Selected" wasn't enabling on item selection
- [KTR5-4176](https://linear.app/jhkelly-ktr/issue/KTR5-4176) Implement ScopeControl in all views with PropertyChanged (duplicate)
- [KTRUI-18](https://linear.app/jhkelly-ktr/issue/KTRUI-18) RevitUserPrompt ignores PromptRequest.AllowCancellation
- [KTR5-4673](https://linear.app/jhkelly-ktr/issue/KTR5-4673) Module Creator: Last Module shows AB-MOD-5 instead of AB-MOD-005
- [KTR5-4672](https://linear.app/jhkelly-ktr/issue/KTR5-4672) Spool Create empty-category message named the server connection
- [KTR5-4670](https://linear.app/jhkelly-ktr/issue/KTR5-4670) Racker: text that is not a length became an elevation of 0
- [KTR5-4669](https://linear.app/jhkelly-ktr/issue/KTR5-4669) Telerik licence dialog email domain was misspelt
- [KD-71](https://linear.app/jhkelly-ktr/issue/KD-71) `SupportContacts`: two names but only one email address *(check)*

#### ValidateRequirements in each view and view model

- [KTR5-3352](https://linear.app/jhkelly-ktr/issue/KTR5-3352), [KTR5-3345](https://linear.app/jhkelly-ktr/issue/KTR5-3345), [KTR5-3353](https://linear.app/jhkelly-ktr/issue/KTR5-3353), [KTR5-3350](https://linear.app/jhkelly-ktr/issue/KTR5-3350), [KTR5-3348](https://linear.app/jhkelly-ktr/issue/KTR5-3348), [KTR5-3328](https://linear.app/jhkelly-ktr/issue/KTR5-3328), [KTR5-3329](https://linear.app/jhkelly-ktr/issue/KTR5-3329), [KTR5-3346](https://linear.app/jhkelly-ktr/issue/KTR5-3346), [KTR5-3331](https://linear.app/jhkelly-ktr/issue/KTR5-3331), [KTR5-3330](https://linear.app/jhkelly-ktr/issue/KTR5-3330), [KTR5-3347](https://linear.app/jhkelly-ktr/issue/KTR5-3347), [KTR5-3336](https://linear.app/jhkelly-ktr/issue/KTR5-3336), [KTR5-3335](https://linear.app/jhkelly-ktr/issue/KTR5-3335), [KTR5-3349](https://linear.app/jhkelly-ktr/issue/KTR5-3349), [KTR5-3337](https://linear.app/jhkelly-ktr/issue/KTR5-3337), [KTR5-3340](https://linear.app/jhkelly-ktr/issue/KTR5-3340), [KTR5-3339](https://linear.app/jhkelly-ktr/issue/KTR5-3339), [KTR5-3338](https://linear.app/jhkelly-ktr/issue/KTR5-3338), [KTR5-3341](https://linear.app/jhkelly-ktr/issue/KTR5-3341), [KTR5-3343](https://linear.app/jhkelly-ktr/issue/KTR5-3343), [KTR5-3342](https://linear.app/jhkelly-ktr/issue/KTR5-3342), [KTR5-3344](https://linear.app/jhkelly-ktr/issue/KTR5-3344), [KTR5-3334](https://linear.app/jhkelly-ktr/issue/KTR5-3334), [KTR5-3351](https://linear.app/jhkelly-ktr/issue/KTR5-3351), [KTR5-3333](https://linear.app/jhkelly-ktr/issue/KTR5-3333), [KTR5-3332](https://linear.app/jhkelly-ktr/issue/KTR5-3332)

#### Assigners pane

- [KTR5-4085](https://linear.app/jhkelly-ktr/issue/KTR5-4085) Assigners: dockable assigner panel
- [KTR5-4873](https://linear.app/jhkelly-ktr/issue/KTR5-4873) Assigners panes: save the added contexts with the project and restore them
- [KTR5-4872](https://linear.app/jhkelly-ktr/issue/KTR5-4872) Assigners panes: Add Context button, parameter picker and a × on added rows
- [KTR5-4860](https://linear.app/jhkelly-ktr/issue/KTR5-4860) Assigners pane B: active row and action bar layout, a second pane for A/B testing
- [KTR5-4868](https://linear.app/jhkelly-ktr/issue/KTR5-4868) Assigners pane B: All active by default, per-row Auto-Assign and +
- [KTR5-4858](https://linear.app/jhkelly-ktr/issue/KTR5-4858) Assigners pane: Add All writes every context's value to the selection
- [KTR5-4859](https://linear.app/jhkelly-ktr/issue/KTR5-4859) Assigners pane: Remove All clears every context's value from the selection
- [KTR5-4877](https://linear.app/jhkelly-ktr/issue/KTR5-4877) Assigners pane A: delete its window code once pane B is settled
- [KTR5-4875](https://linear.app/jhkelly-ktr/issue/KTR5-4875) Assigners pane B: hover-reveal rows with Select, Assign and eye buttons
- [KTR5-4874](https://linear.app/jhkelly-ktr/issue/KTR5-4874) Assigners pane: Auto-Assign icon reads as a hook
- [KTR5-4856](https://linear.app/jhkelly-ktr/issue/KTR5-4856) Assigners pane: Hide All and Isolate All (canceled)
- [KTR5-4869](https://linear.app/jhkelly-ktr/issue/KTR5-4869) Assigners panes: Add Context button for a user-picked parameter
- [KTR5-4848](https://linear.app/jhkelly-ktr/issue/KTR5-4848) Assigners pane: Refresh on its own line at the bottom left
- [KTR5-4900](https://linear.app/jhkelly-ktr/issue/KTR5-4900) Assigners pane B: Adopt and Assign follow the selection
- [KTR5-4899](https://linear.app/jhkelly-ktr/issue/KTR5-4899) Assigners pane B: a divider line between built-in and added rows
- [KTR5-4882](https://linear.app/jhkelly-ktr/issue/KTR5-4882) Assigners pane B: drag rows to reorder contexts, order saved per project
- [KTR5-4885](https://linear.app/jhkelly-ktr/issue/KTR5-4885) Assigners pane B: select several contexts and run Adopt, Add, Remove, Reset
- [KTR5-4884](https://linear.app/jhkelly-ktr/issue/KTR5-4884) Assigners pane B: typed values commit on Enter or leaving the box
- [KTR5-4870](https://linear.app/jhkelly-ktr/issue/KTR5-4870) Assigners panes: a context definition for any user-picked parameter
- [KTR5-4871](https://linear.app/jhkelly-ktr/issue/KTR5-4871) Assigners panes: add and remove context rows at run time
- [KTR5-4843](https://linear.app/jhkelly-ktr/issue/KTR5-4843) Assigners pane: vector icons and more prominent row labels
- [KTR5-4850](https://linear.app/jhkelly-ktr/issue/KTR5-4850) Assigners pane: disable the pane unless a project document is active
- [KTR5-4849](https://linear.app/jhkelly-ktr/issue/KTR5-4849) Assigners pane: show the project name and number at the bottom
- [KTR5-4829](https://linear.app/jhkelly-ktr/issue/KTR5-4829) Assigners pane: Adopt, Add To Selected, Remove From Selected, Reset, Reset All
- [KTR5-4839](https://linear.app/jhkelly-ktr/issue/KTR5-4839) Assigners pane: Hide and Isolate view filter buttons on every row
- [KTR5-4852](https://linear.app/jhkelly-ktr/issue/KTR5-4852) Assigners pane: a row's Auto-Assign stays on after switching project
- [KTR5-4842](https://linear.app/jhkelly-ktr/issue/KTR5-4842) Assigners pane: floating window just large enough for its UI
- [KTR5-4838](https://linear.app/jhkelly-ktr/issue/KTR5-4838) Assigners pane: say when a typed value is not valid
- [KTR5-4840](https://linear.app/jhkelly-ktr/issue/KTR5-4840) Assigners pane: All buttons row-sized and under their columns
- [KTR5-4841](https://linear.app/jhkelly-ktr/issue/KTR5-4841) Assigners pane: value boxes 200 px wide
- [KTR5-4836](https://linear.app/jhkelly-ktr/issue/KTR5-4836) Assigners pane: more padding and one Auto-Assign All toggle
- [KTR5-4827](https://linear.app/jhkelly-ktr/issue/KTR5-4827) Assigners pane: MVVM rows, per-project choices and modeless Revit calls
- [KTR5-4828](https://linear.app/jhkelly-ktr/issue/KTR5-4828) Assigners pane: value lists load on project open, Refresh, Service picks System
- [KTR5-4831](https://linear.app/jhkelly-ktr/issue/KTR5-4831) Assigners pane: add a new value (Detailing Package, Line Number, Spool, Module)

### Desktop data tools (Virtual Construction Data Manager and its tools)

- [VCDM-84](https://linear.app/jhkelly-ktr/issue/VCDM-84) Switch to Production: the question hard-codes the server and database names
- [VCDM-80](https://linear.app/jhkelly-ktr/issue/VCDM-80) Sidebar: Development and Production database radio buttons
- [VCDM-81](https://linear.app/jhkelly-ktr/issue/VCDM-81) Sidebar database switch without restarting the application
- [PSU-114](https://linear.app/jhkelly-ktr/issue/PSU-114) Product Size Updater: show every summary line and group, zero counts included
- [PSU-69](https://linear.app/jhkelly-ktr/issue/PSU-69) Shell: per-tool keyboard shortcuts and a save check before leaving a tool
- [PSU-21](https://linear.app/jhkelly-ktr/issue/PSU-21) Tool shell: a left sidebar of tool buttons and a content area
- [PSU-70](https://linear.app/jhkelly-ktr/issue/PSU-70) Component Data Editor tool as a sidebar tool view
- [PSU-8](https://linear.app/jhkelly-ktr/issue/PSU-8) Window placement, app icon and per-monitor DPI manifest
- [PSU-84](https://linear.app/jhkelly-ktr/issue/PSU-84) Click a share chip to filter to the components that share the value
- [PSU-15](https://linear.app/jhkelly-ktr/issue/PSU-15) Preview the proposed changes in a grid
- [PSU-36](https://linear.app/jhkelly-ktr/issue/PSU-36) Size Update: keep the clicked column sort when filtering
- [PSU-92](https://linear.app/jhkelly-ktr/issue/PSU-92) Update SQL Server from a component group's header menu
- [PSU-93](https://linear.app/jhkelly-ktr/issue/PSU-93) Update Product In SQL Server from a row's context menu
- [PSU-98](https://linear.app/jhkelly-ktr/issue/PSU-98) List each step of the last SQL update and its time in the sidebar
- [PSU-99](https://linear.app/jhkelly-ktr/issue/PSU-99) Rebuild the view's layout
- [PSU-100](https://linear.app/jhkelly-ktr/issue/PSU-100) Write to SQL Server without the confirmation question
- [PSU-101](https://linear.app/jhkelly-ktr/issue/PSU-101) One update button that follows the grid selection
- [PSU-96](https://linear.app/jhkelly-ktr/issue/PSU-96) Progress bar under the grid for SQL updates
- [PSU-90](https://linear.app/jhkelly-ktr/issue/PSU-90) Group the grid's rows by component
- [PSU-105](https://linear.app/jhkelly-ktr/issue/PSU-105) Group the grid by component and ITM file
- [PSU-106](https://linear.app/jhkelly-ktr/issue/PSU-106) Always group the grid, remove the ITM file columns
- [PSU-77](https://linear.app/jhkelly-ktr/issue/PSU-77) Show the Product Sizes and Component Editor views disabled for now
- [PSU-39](https://linear.app/jhkelly-ktr/issue/PSU-39) Home page: the tools, the database and the last CSV file
- [PSU-38](https://linear.app/jhkelly-ktr/issue/PSU-38) Size Update: the Show box lists only filters with rows
- [PSU-34](https://linear.app/jhkelly-ktr/issue/PSU-34) Size Update: the summary list counts the Component Id search
- [PSU-33](https://linear.app/jhkelly-ktr/issue/PSU-33) Size Update: a Component Id filter that narrows the grid as you type
- [PSU-32](https://linear.app/jhkelly-ktr/issue/PSU-32) Size Update: show the database row each update writes
- [PSU-6](https://linear.app/jhkelly-ktr/issue/PSU-6) Open an Excel file through a Windows open-file dialog
- [SDE-19](https://linear.app/jhkelly-ktr/issue/SDE-19) Search box to filter SQL Data Exporter's table list
- [SDE-20](https://linear.app/jhkelly-ktr/issue/SDE-20) List columns: Database, Schema, Object Name and Object Kind
- [SDE-21](https://linear.app/jhkelly-ktr/issue/SDE-21) List column: exact row count of each table
- [SDE-26](https://linear.app/jhkelly-ktr/issue/SDE-26) Show progress within a large table, and cancel mid-table
- [SDE-27](https://linear.app/jhkelly-ktr/issue/SDE-27) Remember the last format, output folder and ticked tables
- [SDE-28](https://linear.app/jhkelly-ktr/issue/SDE-28) Show the installed data's export date and row counts
- [SDE-29](https://linear.app/jhkelly-ktr/issue/SDE-29) Open folder link after an export
- [SDE-30](https://linear.app/jhkelly-ktr/issue/SDE-30) Hide system tables toggle
- [CDED-4](https://linear.app/jhkelly-ktr/issue/CDED-4) Give the editor an app icon
- [CDEB-5](https://linear.app/jhkelly-ktr/issue/CDEB-5) Web editor: menu, Find, navigation, info bar, status bar and shortcuts
- [CDEB-6](https://linear.app/jhkelly-ktr/issue/CDEB-6) Web editor: lookup tabs, cascades, flags, derived fields
- [CDEB-7](https://linear.app/jhkelly-ktr/issue/CDEB-7) Web editor: products grid
- [CDEB-8](https://linear.app/jhkelly-ktr/issue/CDEB-8) Web editor: save on leaving, High Contrast and IIS publishing
- [CDED-27](https://linear.app/jhkelly-ktr/issue/CDED-27) Declare per-monitor DPI awareness
- [CDED-28](https://linear.app/jhkelly-ktr/issue/CDED-28) Remember the window's size and position
- [CDED-32](https://linear.app/jhkelly-ktr/issue/CDED-32) A product cell being edited is not saved by Ctrl+S, moving or closing
- [CDED-19](https://linear.app/jhkelly-ktr/issue/CDED-19) Moving between components greys out the form and drops focus
- [CDED-37](https://linear.app/jhkelly-ktr/issue/CDED-37) Keyboard focus is lost when a slow database call greys out the form
- [CDED-46](https://linear.app/jhkelly-ktr/issue/CDED-46) Show how to add a product in the products grid
- [CDED-45](https://linear.app/jhkelly-ktr/issue/CDED-45) Explain the share chips with a tooltip that shows sooner
- [CDED-41](https://linear.app/jhkelly-ktr/issue/CDED-41) Tidy wording, access keys, tooltips and small display gaps
- [CDED-39](https://linear.app/jhkelly-ktr/issue/CDED-39) A bad number in the products grid gives a red border with no message
- [CDED-35](https://linear.app/jhkelly-ktr/issue/CDED-35) Escape closes the editor from anywhere except a lookup box
- [CDED-34](https://linear.app/jhkelly-ktr/issue/CDED-34) Delete removes a product row without asking
- [CDED-33](https://linear.app/jhkelly-ktr/issue/CDED-33) At its minimum size the window hides Go, Clear and the Products grid
- [CDED-30](https://linear.app/jhkelly-ktr/issue/CDED-30) Non-blocking messages in an in-window info bar
- [CDED-29](https://linear.app/jhkelly-ktr/issue/CDED-29) Standard shortcuts Ctrl+N and F5
- [CDED-23](https://linear.app/jhkelly-ktr/issue/CDED-23) Layout: aligned labels, steady tab height, narrower lookups
- [CDED-22](https://linear.app/jhkelly-ktr/issue/CDED-22) Clearer save, unsaved and filter feedback
- [CDED-21](https://linear.app/jhkelly-ktr/issue/CDED-21) Keyboard flow: tab order, first focus, Ctrl+F
- [CDED-20](https://linear.app/jhkelly-ktr/issue/CDED-20) Escape in a lookup box can close the window
- [CDED-17](https://linear.app/jhkelly-ktr/issue/CDED-17) Type-to-filter through a filtered view
- [CDED-16](https://linear.app/jhkelly-ktr/issue/CDED-16) Lookup dropdowns don't virtualize
- [CDED-11](https://linear.app/jhkelly-ktr/issue/CDED-11) Lookup combo boxes filter as you type
- [CDEC-22](https://linear.app/jhkelly-ktr/issue/CDEC-22) Add inserts a component at once, with no confirmation
- [CDEC-21](https://linear.app/jhkelly-ktr/issue/CDEC-21) Check product rows before saving
- [CDEC-19](https://linear.app/jhkelly-ktr/issue/CDEC-19) Find box: go to a component id or search the text fields
- [CDEC-15](https://linear.app/jhkelly-ktr/issue/CDEC-15) Sort lookup lists once and skip refreshing unchanged cascades
- [CDEC-10](https://linear.app/jhkelly-ktr/issue/CDEC-10) A failed filter or list load leaves the position and list out of step
- [CDEC-8](https://linear.app/jhkelly-ktr/issue/CDEC-8) "Unsaved changes" stays on after a change is undone
- [CDEC-6](https://linear.app/jhkelly-ktr/issue/CDEC-6) Moving onto a component someone else deleted disables navigation
- [CDEC-5](https://linear.app/jhkelly-ktr/issue/CDEC-5) Edits made while a database call runs are dropped but stay on screen

## Styles, themes and accessibility (new label): 89 issues

- [KTR4-2](https://linear.app/jhkelly-ktr/issue/KTR4-2) Use the other JH Kelly brand colors beside Kelly Green
- [KTR4-26](https://linear.app/jhkelly-ktr/issue/KTR4-26) Decide the status colors (success, warning, danger)
- [KTR4-24](https://linear.app/jhkelly-ktr/issue/KTR4-24) Add the brand colors once as named colors and brushes
- [KTR4-25](https://linear.app/jhkelly-ktr/issue/KTR4-25) Replace the off-palette colors in the views and converters
- [KW3-54](https://linear.app/jhkelly-ktr/issue/KW3-54) Move the shared WPF style dictionaries to `Kelly.Windows`
- [KW3-60](https://linear.app/jhkelly-ktr/issue/KW3-60) `Kelly.Windows`: add the brand style dictionaries from Kelly-Revit-UI
- [KTRUI-52](https://linear.app/jhkelly-ktr/issue/KTRUI-52) Views: merge the `Kelly.Windows` style dictionaries and delete the copies
- [KTR5-4623](https://linear.app/jhkelly-ktr/issue/KTR5-4623) Ribbon icons: dark-mode set that follows Revit's UI theme
- [KTR5-4621](https://linear.app/jhkelly-ktr/issue/KTR5-4621) Light and dark mode for the Revit versions that have it
- [KTR5-3799](https://linear.app/jhkelly-ktr/issue/KTR5-3799) Light and dark mode icons (duplicate)
- [KTR5-4634](https://linear.app/jhkelly-ktr/issue/KTR5-4634) Decide the status colors beside the brand palette
- [KTR5-4633](https://linear.app/jhkelly-ktr/issue/KTR5-4633) Replace the off-palette colors in the views and panels
- [KTR5-4632](https://linear.app/jhkelly-ktr/issue/KTR5-4632) Add the brand colors once as named colors, brushes and resources
- [KTR5-4627](https://linear.app/jhkelly-ktr/issue/KTR5-4627) Use the other JH Kelly brand colors beside Kelly Green
- [PSU-83](https://linear.app/jhkelly-ktr/issue/PSU-83) Screen readers don't hear status messages; the info bar's close isn't reachable
- [PSU-7](https://linear.app/jhkelly-ktr/issue/PSU-7) Brand styles, Windows High Contrast and text size
- [PSU-73](https://linear.app/jhkelly-ktr/issue/PSU-73) Brand palette and shared styles in the shell and three views
- [PSU-74](https://linear.app/jhkelly-ktr/issue/PSU-74) Switch to Windows High Contrast colours while running
- [PSU-75](https://linear.app/jhkelly-ktr/issue/PSU-75) Follow the Windows text size setting
- [PSU-76](https://linear.app/jhkelly-ktr/issue/PSU-76) Visible keyboard focus, label targets and access keys
- [CDED-26](https://linear.app/jhkelly-ktr/issue/CDED-26) Support Windows High Contrast themes
- [CDED-40](https://linear.app/jhkelly-ktr/issue/CDED-40) Text is 8.25 pt and fixed heights ignore "Make text bigger"
- [CDED-42](https://linear.app/jhkelly-ktr/issue/CDED-42) Clean up the XAML: unused styles, repeated literals and copied blocks
- [CDED-38](https://linear.app/jhkelly-ktr/issue/CDED-38) Focus outlines too faint on buttons and missing on tabs and grid cells
- [CDED-25](https://linear.app/jhkelly-ktr/issue/CDED-25) Accessibility: labels tied to fields, access keys, readable hint contrast
- [CDED-24](https://linear.app/jhkelly-ktr/issue/CDED-24) Finish the look: brand tab and grid headers, tooltips, lighter footer
- [CDED-15](https://linear.app/jhkelly-ktr/issue/CDED-15) Restyle the editor window with the shared Kelly WPF styles

### Application-level styles in each view (KTR5)

- [KTR5-3205](https://linear.app/jhkelly-ktr/issue/KTR5-3205), [KTR5-3210](https://linear.app/jhkelly-ktr/issue/KTR5-3210), [KTR5-3212](https://linear.app/jhkelly-ktr/issue/KTR5-3212), [KTR5-3214](https://linear.app/jhkelly-ktr/issue/KTR5-3214), [KTR5-3211](https://linear.app/jhkelly-ktr/issue/KTR5-3211), [KTR5-3213](https://linear.app/jhkelly-ktr/issue/KTR5-3213), [KTR5-3215](https://linear.app/jhkelly-ktr/issue/KTR5-3215), [KTR5-3216](https://linear.app/jhkelly-ktr/issue/KTR5-3216), [KTR5-3193](https://linear.app/jhkelly-ktr/issue/KTR5-3193), [KTR5-3173](https://linear.app/jhkelly-ktr/issue/KTR5-3173)

### Control styles into `CommonStyles.xaml` and keyed styles (KTR5)

- [KTR5-3231](https://linear.app/jhkelly-ktr/issue/KTR5-3231), [KTR5-3232](https://linear.app/jhkelly-ktr/issue/KTR5-3232), [KTR5-3233](https://linear.app/jhkelly-ktr/issue/KTR5-3233), [KTR5-3234](https://linear.app/jhkelly-ktr/issue/KTR5-3234), [KTR5-3235](https://linear.app/jhkelly-ktr/issue/KTR5-3235), [KTR5-3236](https://linear.app/jhkelly-ktr/issue/KTR5-3236), [KTR5-3237](https://linear.app/jhkelly-ktr/issue/KTR5-3237), [KTR5-3238](https://linear.app/jhkelly-ktr/issue/KTR5-3238), [KTR5-3239](https://linear.app/jhkelly-ktr/issue/KTR5-3239), [KTR5-3240](https://linear.app/jhkelly-ktr/issue/KTR5-3240), [KTR5-3241](https://linear.app/jhkelly-ktr/issue/KTR5-3241), [KTR5-3242](https://linear.app/jhkelly-ktr/issue/KTR5-3242), [KTR5-3243](https://linear.app/jhkelly-ktr/issue/KTR5-3243), [KTR5-3244](https://linear.app/jhkelly-ktr/issue/KTR5-3244), [KTR5-3245](https://linear.app/jhkelly-ktr/issue/KTR5-3245), [KTR5-3246](https://linear.app/jhkelly-ktr/issue/KTR5-3246), [KTR5-3247](https://linear.app/jhkelly-ktr/issue/KTR5-3247), [KTR5-3248](https://linear.app/jhkelly-ktr/issue/KTR5-3248), [KTR5-3249](https://linear.app/jhkelly-ktr/issue/KTR5-3249), [KTR5-3250](https://linear.app/jhkelly-ktr/issue/KTR5-3250), [KTR5-3251](https://linear.app/jhkelly-ktr/issue/KTR5-3251), [KTR5-3252](https://linear.app/jhkelly-ktr/issue/KTR5-3252), [KTR5-3253](https://linear.app/jhkelly-ktr/issue/KTR5-3253), [KTR5-3254](https://linear.app/jhkelly-ktr/issue/KTR5-3254), [KTR5-3255](https://linear.app/jhkelly-ktr/issue/KTR5-3255), [KTR5-3256](https://linear.app/jhkelly-ktr/issue/KTR5-3256), [KTR5-3257](https://linear.app/jhkelly-ktr/issue/KTR5-3257), [KTR5-3258](https://linear.app/jhkelly-ktr/issue/KTR5-3258), [KTR5-3259](https://linear.app/jhkelly-ktr/issue/KTR5-3259), [KTR5-3260](https://linear.app/jhkelly-ktr/issue/KTR5-3260), [KTR5-3261](https://linear.app/jhkelly-ktr/issue/KTR5-3261), [KTR5-3262](https://linear.app/jhkelly-ktr/issue/KTR5-3262), [KTR5-3263](https://linear.app/jhkelly-ktr/issue/KTR5-3263), [KTR5-3264](https://linear.app/jhkelly-ktr/issue/KTR5-3264), [KTR5-3265](https://linear.app/jhkelly-ktr/issue/KTR5-3265), [KTR5-3266](https://linear.app/jhkelly-ktr/issue/KTR5-3266), [KTR5-3267](https://linear.app/jhkelly-ktr/issue/KTR5-3267), [KTR5-3268](https://linear.app/jhkelly-ktr/issue/KTR5-3268), [KTR5-3217](https://linear.app/jhkelly-ktr/issue/KTR5-3217), [KTR5-3218](https://linear.app/jhkelly-ktr/issue/KTR5-3218), [KTR5-3219](https://linear.app/jhkelly-ktr/issue/KTR5-3219), [KTR5-3220](https://linear.app/jhkelly-ktr/issue/KTR5-3220), [KTR5-3221](https://linear.app/jhkelly-ktr/issue/KTR5-3221), [KTR5-3222](https://linear.app/jhkelly-ktr/issue/KTR5-3222), [KTR5-3223](https://linear.app/jhkelly-ktr/issue/KTR5-3223), [KTR5-3224](https://linear.app/jhkelly-ktr/issue/KTR5-3224), [KTR5-3225](https://linear.app/jhkelly-ktr/issue/KTR5-3225), [KTR5-3226](https://linear.app/jhkelly-ktr/issue/KTR5-3226), [KTR5-3227](https://linear.app/jhkelly-ktr/issue/KTR5-3227), [KTR5-3228](https://linear.app/jhkelly-ktr/issue/KTR5-3228), [KTR5-3229](https://linear.app/jhkelly-ktr/issue/KTR5-3229), [KTR5-3230](https://linear.app/jhkelly-ktr/issue/KTR5-3230)

## Moved to another existing label: 62 issues

### To Modeling and geometry (the fix changes what is written to the model)

- [KTR4-61](https://linear.app/jhkelly-ktr/issue/KTR4-61) Suspended Support Manager: field trim stored in inches, not feet
- [KTR4-60](https://linear.app/jhkelly-ktr/issue/KTR4-60) Suspended Support Manager: Set Extensions on unattached hangers does nothing
- [KTR4-43](https://linear.app/jhkelly-ktr/issue/KTR4-43) Suspended Support Manager: Tagging Set tags un-hosted hangers
- [KTR4-42](https://linear.app/jhkelly-ktr/issue/KTR4-42) Suspended Support Manager: Override Size Set skips family supports
- [KTR4-56](https://linear.app/jhkelly-ktr/issue/KTR4-56) Racker: will not open on Straights items with no level *(check)*
- [KTR4-47](https://linear.app/jhkelly-ktr/issue/KTR4-47) Level Correct: fails on a selection with a category-less element
- [KTR4-57](https://linear.app/jhkelly-ktr/issue/KTR4-57) Spool Creator: line-number spool count matches name prefixes too loosely
- [KTR4-30](https://linear.app/jhkelly-ktr/issue/KTR4-30) Layout Point Import: Specify Level always fails
- [KTR4-16](https://linear.app/jhkelly-ktr/issue/KTR4-16) Allow descriptions longer than 50 characters in the Layout Point Exporter
- [KTR4-32](https://linear.app/jhkelly-ktr/issue/KTR4-32) Layout Point Export: Export saves hosts before quality check and dialog
- [KTR4-29](https://linear.app/jhkelly-ktr/issue/KTR4-29) Layout Point Export: Data Filter drops hidden saved points on save
- [KTR5-4970](https://linear.app/jhkelly-ktr/issue/KTR5-4970) Layout Point Export: a bad prefix shows as INVALID-n and the quality check never says why
- [KTR5-4876](https://linear.app/jhkelly-ktr/issue/KTR5-4876) Layout Point Export: report saved layout point names that are not IDs
- [KTR5-4796](https://linear.app/jhkelly-ktr/issue/KTR5-4796) Spool Manager: rename a spool and its members to a typed name
- [KTR5-4638](https://linear.app/jhkelly-ktr/issue/KTR5-4638) Layout Point Export: cancelling the check or Save As still rewrites hosts
- [KTR5-4881](https://linear.app/jhkelly-ktr/issue/KTR5-4881) Suspended Support Manager: supports with an incomplete signature all get the same tag
- [KTR5-4862](https://linear.app/jhkelly-ktr/issue/KTR5-4862) Suspended Support Manager: Set size not saved on trapeze and pipe hanger families
- [KTR5-4666](https://linear.app/jhkelly-ktr/issue/KTR5-4666) Suspended Support Manager: Set Extensions on unattached hangers extends no rod
- [KTR5-4648](https://linear.app/jhkelly-ktr/issue/KTR5-4648) Suspended Support Manager: Tagging Set tags un-hosted hangers when disallowed
- [KTR5-4647](https://linear.app/jhkelly-ktr/issue/KTR5-4647) Suspended Support Manager: Override Size Set clears tags without a size
- [KTR5-4663](https://linear.app/jhkelly-ktr/issue/KTR5-4663) Spool Creator: SPA and SPT categories do not parse as spool numbers
- [KTR5-4635](https://linear.app/jhkelly-ktr/issue/KTR5-4635) Layout Point Export: Data Filter drops hidden saved points on save
- [KTR5-3277](https://linear.app/jhkelly-ktr/issue/KTR5-3277) Suspended Support Manager: Match column shows true when nothing matches *(check)*
- [KTR5-4652](https://linear.app/jhkelly-ktr/issue/KTR5-4652) Layout Point Export: Danger and Caution quality counts never fire *(check)*
- [KTR5-4636](https://linear.app/jhkelly-ktr/issue/KTR5-4636) Layout Point Import: Specify Level always fails with an unhandled error
- [KTR5-4667](https://linear.app/jhkelly-ktr/issue/KTR5-4667) Suspended Support Manager: field trim stored in inches, not feet
- [KTR5-4662](https://linear.app/jhkelly-ktr/issue/KTR5-4662) Racker: will not open when a Straights item has no level *(check)*
- [KTR5-4653](https://linear.app/jhkelly-ktr/issue/KTR5-4653) Level Correct: an element with no category throws NullReferenceException
- [KTR5-4677](https://linear.app/jhkelly-ktr/issue/KTR5-4677) Spool Manager: Welds tab Update buttons write nothing
- [KTR5-4676](https://linear.app/jhkelly-ktr/issue/KTR5-4676) Layout Point Export: Invalid marker match is case-sensitive
- [KTR5-4675](https://linear.app/jhkelly-ktr/issue/KTR5-4675) Spool Creator: category count matches the segment anywhere in the name
- [KTR5-4674](https://linear.app/jhkelly-ktr/issue/KTR5-4674) Spool Creator: line number count includes longer line numbers

### To Architecture and services (transactions, Revit API context, documents)

- [KTR4-58](https://linear.app/jhkelly-ktr/issue/KTR4-58) Spool Creator: one Create is three separate Undo steps
- [KTR4-31](https://linear.app/jhkelly-ktr/issue/KTR4-31) Spool Manager: partial changes committed when an edit throws
- [KTR5-4664](https://linear.app/jhkelly-ktr/issue/KTR5-4664) Spool Creator: one Create is three Undo steps
- [KTR5-4637](https://linear.app/jhkelly-ktr/issue/KTR5-4637) Spool Manager: a failed edit commits partial changes and closes the tool
- [KTR5-4886](https://linear.app/jhkelly-ktr/issue/KTR5-4886) Duct Length, Duct Mirror and Olet Check: Reload and Scope call the Revit API outside an API context
- [KTR5-4891](https://linear.app/jhkelly-ktr/issue/KTR5-4891) Assigners pane: a request acts on whichever project is active when Revit runs it

### To Content and parameters (families, title blocks, content tools)

- [KTR4-36](https://linear.app/jhkelly-ktr/issue/KTR4-36) Layout Point Import: missing point families cause NullReferenceException
- [KTR4-41](https://linear.app/jhkelly-ktr/issue/KTR4-41) Spool Manager: will not open without a 'Spool - ' title block
- [KTR5-4646](https://linear.app/jhkelly-ktr/issue/KTR5-4646) Spool Manager: will not open without a Spool title block type
- [KTR5-4642](https://linear.app/jhkelly-ktr/issue/KTR5-4642) Layout Point Import: missing point families throw a NullReferenceException
- [PSU-79](https://linear.app/jhkelly-ktr/issue/PSU-79) Flag lookup values that no longer fit their parent
- [KTR5-4776](https://linear.app/jhkelly-ktr/issue/KTR5-4776) Contenter: V1 workshared message prints object names; Various Report casts hangers *(check)*
- [KTR5-4026](https://linear.app/jhkelly-ktr/issue/KTR5-4026) Developer: delete all family instances in a document *(check)*

### To Data and file I/O (files, reports, folders)

- [KTR4-65](https://linear.app/jhkelly-ktr/issue/KTR4-65) Layout Point Import: kept reading a rejected file
- [KTR5-4671](https://linear.app/jhkelly-ktr/issue/KTR5-4671) Layout Point Import read on after the user rejected the file
- [PSU-63](https://linear.app/jhkelly-ktr/issue/PSU-63) Size Update: after a write, a failed read again leaves the old plan
- [KTR5-4626](https://linear.app/jhkelly-ktr/issue/KTR5-4626) Order the User Domain Report (Developer tab) by EmployeeId
- [KTR5-4923](https://linear.app/jhkelly-ktr/issue/KTR5-4923) User Report: show domain group members ordered by EmployeeId
- [KTR5-3710](https://linear.app/jhkelly-ktr/issue/KTR5-3710) Deprecated the ability to export BOM, Fabrication Sheets and Raw data
- [KTR5-4813](https://linear.app/jhkelly-ktr/issue/KTR5-4813) Dimension Data Report with nothing selected writes empty logs and opens the folder
- [KTR5-4033](https://linear.app/jhkelly-ktr/issue/KTR5-4033) Tool to open the active document's folder under the projects root

### To Updaters and project information

- [KTR5-4890](https://linear.app/jhkelly-ktr/issue/KTR5-4890) Assigners pane: after Save As, added contexts and choices stop saving

### To Views and graphics

- [KTR5-4857](https://linear.app/jhkelly-ktr/issue/KTR5-4857) Assigners pane: one button to create a view filter from the current context values

### To Testing and documentation

- [KTR5-4928](https://linear.app/jhkelly-ktr/issue/KTR5-4928) In-Revit runs: complete Kelly-Revit suite and full Logic suite
- [KTR5-4927](https://linear.app/jhkelly-ktr/issue/KTR5-4927) Hands-on check: Duct QA Length and Duct QA Mirror on a Developer install
- [KTR5-4926](https://linear.app/jhkelly-ktr/issue/KTR5-4926) Hands-on check: renamed tools open with correct bindings and texts
- [KTR5-4925](https://linear.app/jhkelly-ktr/issue/KTR5-4925) Hands-on check: Support Manager, Spool, Layout Point and Racker fixes
- [KTR5-4924](https://linear.app/jhkelly-ktr/issue/KTR5-4924) Hands-on check: Assigners pane fixes of 2026-11-17
- [KTR5-4883](https://linear.app/jhkelly-ktr/issue/KTR5-4883) Hands-on check of every tool closed on 2026-11-17 without its hand check

### To Planning and requirements

- [PSU-81](https://linear.app/jhkelly-ktr/issue/PSU-81) Discuss adding a Delete Component command

## Not covered

- Data and file I/O (about 300 issues) could later split into databases and file formats; left as is.
- Modeling and geometry and Architecture and services are large but cohesive; the KTR feature labels already divide them by tool.
- The issues were sorted by title only. The *(check)* items are the ones where the description may point elsewhere.

## Check items reviewed (2026-12-04)

The nine *(check)* issues were read against their descriptions.

| Issue | Verdict | Why |
|---|---|---|
| [KTR4-37](https://linear.app/jhkelly-ktr/issue/KTR4-37), [KTR5-4643](https://linear.app/jhkelly-ktr/issue/KTR5-4643) | Keep Windows and controls | The fix makes the modeless dialog's external event handler act on the dialog's own document, as in [KTR5-4887](https://linear.app/jhkelly-ktr/issue/KTR5-4887). |
| [KD-71](https://linear.app/jhkelly-ktr/issue/KD-71) | Keep Windows and controls | `SupportContacts.Footer` is the help text of the error prompts; a borderline fit, but no other label is closer. |
| [KTR4-56](https://linear.app/jhkelly-ktr/issue/KTR4-56), [KTR5-4662](https://linear.app/jhkelly-ktr/issue/KTR5-4662) | **Moved to Windows and controls** (from Modeling and geometry) | The fix is in `ViciousInstanceElevationAssignViewModel`: skip or list the elements with no level instead of dereferencing them. |
| [KTR5-3277](https://linear.app/jhkelly-ktr/issue/KTR5-3277) | Keep Modeling and geometry | The Match column comes from the support signature comparison (related to [KTR5-4170](https://linear.app/jhkelly-ktr/issue/KTR5-4170)). |
| [KTR5-4652](https://linear.app/jhkelly-ktr/issue/KTR5-4652) | Keep Modeling and geometry | The cause is the stub `LayoutPointExportCandidate.QualityCheck` in Kelly-Revit-Logic. |
| [KTR5-4776](https://linear.app/jhkelly-ktr/issue/KTR5-4776) | Keep Content and parameters | Both bugs are in Contenter commands (Custom Data Updater V1 and the Various Report). |
| [KTR5-4026](https://linear.app/jhkelly-ktr/issue/KTR5-4026) | Keep Content and parameters | A Developer command that deletes family instances. |
