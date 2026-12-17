# Major Version 4 fixes: ranking for the last release (2026-12-15)

> **Closed 2026-12-15.** The eight Tier 1 fixes were made and are In Review in the KTR4 release "future Fix Release". The maintainer then canceled the other 27 issues: Major Version 4 works only issues created after 2026-12-15. Tiers 2 and 3 below are kept as a record only.

Kelly Tools For Revit Major Version 4 stops being distributed on 2027-01-15 and takes only fixes until then (the maintainer's decision, 2026-12-15). This ranks the 35 open Fix issues of KTR4 and KTRL4 (68 points) by their effect on the people using the add-in, using the priority rubric in `BuildConfigs/LINEAR.md`.

## Time available

- **Effort:** the v4 teams closed about 123 points from 2026-12-04 to 2026-12-15 (eight working days), so 68 points of effort is about a week of focused v4 work.
- **The real limit is checking in Revit.** The v4 Revit repositories have no tests, so each fix waits on a hand check before it can be closed, and the last release needs a build, an `.msi` and a final check before 2027-01-15.
- **Suggested dates:** Tier 1 committed by 2026-12-23. Tier 2 by 2027-01-06. Last v4 release built by 2027-01-08, leaving a week for checking and distribution. Anything not in by then stays in the last release as a known issue.

## Tier 1: wrong data written, or a tool broken for everyone (8 issues, 19 points)

| Rank | Issue | Points | Why it is here |
|---|---|---|---|
| 1 | [KTR4-133](https://linear.app/jhkelly-ktr/issue/KTR4-133) Document Opened resets "KTR - 3D" and syncs with central on every open | 2 | Hits every user on every open of a Kelly project; an unasked synchronize with central. |
| 2 | [KTR4-114](https://linear.app/jhkelly-ktr/issue/KTR4-114) Startup: a failed application service reports success and the later services never start | 2 | Half-started add-in with no error; every later failure looks unrelated. |
| 3 | [KTR4-32](https://linear.app/jhkelly-ktr/issue/KTR4-32) Layout Point Export saves hosts before the quality check and Save As | 4 | Cancelling still rewrites the hosts and, in v4, marks them exported: wrong data in the model. |
| 4 | [KTR4-42](https://linear.app/jhkelly-ktr/issue/KTR4-42) Suspended Support Manager: Override Size Set skips family supports | 2 | Clears the tag and signature of Trapeze and Pipe Hanger supports but writes no size. |
| 5 | [KTR4-43](https://linear.app/jhkelly-ktr/issue/KTR4-43) Suspended Support Manager: Tagging Set tags un-hosted hangers | 1 | Tags hangers the user asked to leave alone. |
| 6 | [KTR4-40](https://linear.app/jhkelly-ktr/issue/KTR4-40) Spool Manager: Welds tab Update buttons show Error Reading Object | 2 | The whole Welds tab writes nothing. |
| 7 | [KTR4-58](https://linear.app/jhkelly-ktr/issue/KTR4-58) Spool Creator: one Create is three Undo steps | 2 | One Ctrl+Z leaves the JHK Spool Number behind, and the next Create offers it again: duplicate spool numbers. |
| 8 | [KTR4-37](https://linear.app/jhkelly-ktr/issue/KTR4-37) Olet Check: Re-Connect and Select act on the wrong project | 4 | With two projects open, it acts on the active one, not the one checked. |

## Tier 2: a tool fails or misleads, with a workaround (12 issues, 22 points)

| Rank | Issue | Points | Why it is here |
|---|---|---|---|
| 9 | [KTR4-60](https://linear.app/jhkelly-ktr/issue/KTR4-60) Suspended Support Manager: Set Extensions on unattached hangers | 2 | Writes JHK Anchor Length and JHK Field Trim but extends no rod, and says nothing. |
| 10 | [KTR4-59](https://linear.app/jhkelly-ktr/issue/KTR4-59) Spool Manager: grids keep new values after a rolled-back edit | 2 | Shows values that were never written (borrowed elements); a rolled-back Create Spool Sheets is then skipped. |
| 11 | [KTR4-52](https://linear.app/jhkelly-ktr/issue/KTR4-52) Module Manager: grid shows unsaved item numbers as written | 2 | Same kind of false display after a failed Update. |
| 12 | [KTR4-51](https://linear.app/jhkelly-ktr/issue/KTR4-51) Module Creator: DEFAULT prefix offered in projects with no modules | 2 | Choosing it writes DEFAULT-MOD-002 as the first module. |
| 13 | [KTR4-38](https://linear.app/jhkelly-ktr/issue/KTR4-38) Point to Pipe: typed or pasted Point File path is ignored | 2 | In v4, OK without Browse throws a NullReferenceException; workaround: use Browse. |
| 14 | [KTR4-36](https://linear.app/jhkelly-ktr/issue/KTR4-36) Layout Point Import: missing point families cause a NullReferenceException | 2 | Crash on choosing a CSV file; workaround: load the families. |
| 15 | [KTR4-56](https://linear.app/jhkelly-ktr/issue/KTR4-56) Racker: will not open on Straights items with no level | 2 | Workaround: leave strut, HSS, channel and angle out of the selection. |
| 16 | [KTR4-33](https://linear.app/jhkelly-ktr/issue/KTR4-33) Layout Point Export: save with no valid points shows the exception prompt | 2 | Exception prompt instead of a quality message. |
| 17 | [KTR4-35](https://linear.app/jhkelly-ktr/issue/KTR4-35) Layout Point Export: will not open without hangers or points | 2 | In v4 it shows the exception prompt, then opens. |
| 18 | [KTR4-41](https://linear.app/jhkelly-ktr/issue/KTR4-41) Spool Manager: will not open without a "Spool - " title block | 2 | In v4 it shows an exception box, then opens. |
| 19 | [KTR4-47](https://linear.app/jhkelly-ktr/issue/KTR4-47) Level Correct: fails on a selection with a category-less element | 1 | Raw Revit error; workaround: select in the model, not the Project Browser. |
| 20 | [KTR4-48](https://linear.app/jhkelly-ktr/issue/KTR4-48) Level Correct: empty model selection shows a raw Revit error | 1 | Same code as KTR4-47; do the two together. |

## Tier 3: cosmetic or rare (12 issues, 16 points)

Do these only if Tiers 1 and 2 are in and checked; otherwise leave them as known issues.

| Rank | Issue | Points | Note |
|---|---|---|---|
| 21 | [KTR4-46](https://linear.app/jhkelly-ktr/issue/KTR4-46) Layout Point Export: quality dialog shows placeholder text | 1 | Still in the code (`LayoutPointExportViewModelBase.cs`, "Footer" and "[List Of Layout Points?]"). |
| 22 | [KTR4-44](https://linear.app/jhkelly-ktr/issue/KTR4-44) Layout Point Export: save clears the Revit selection | 2 | |
| 23 | [KTR4-57](https://linear.app/jhkelly-ktr/issue/KTR4-57) Spool Creator: line-number count matches prefixes too loosely | 2 | The count label only; the sequence itself is right. |
| 24 | [KTR4-50](https://linear.app/jhkelly-ktr/issue/KTR4-50) Module Creator: Last Module shows AB-MOD-5 without padding | 2 | Display only; the number written is padded. |
| 25 | [KTR4-53](https://linear.app/jhkelly-ktr/issue/KTR4-53) Olet Check: Select links keep a stale enabled state | 1 | |
| 26 | [KTR4-54](https://linear.app/jhkelly-ktr/issue/KTR4-54) Olet Check: dialog collects olets twice on open | 1 | Slow open on large views. |
| 27 | [KTR4-49](https://linear.app/jhkelly-ktr/issue/KTR4-49) Line Number selector: Add Context Value check box label | 1 | |
| 28 | [KTR4-61](https://linear.app/jhkelly-ktr/issue/KTR4-61) Suspended Support Manager: field trim stored in inches, not feet | 1 | Wrong only on screen, while the progress bar runs; the re-read corrects it. |
| 29 | [KTR4-55](https://linear.app/jhkelly-ktr/issue/KTR4-55) Racker: cancel ends as Failed instead of Cancelled | 1 | Journal only; nothing visible. |
| 30 | [KTRL4-9](https://linear.app/jhkelly-ktr/issue/KTRL4-9) `Create3DView`: a failure throws a second exception | 1 | Hides the first error; needs a Kelly-Revit-Logic-v4 package and repin. |
| 31 | [KTR4-62](https://linear.app/jhkelly-ktr/issue/KTR4-62) Windows Mockup: product-code list blank after scope change | 1 | Developer tab only. |
| 32 | [KTR4-39](https://linear.app/jhkelly-ktr/issue/KTR4-39) Point to Pipe: units boxes always start at Inches and Feet | 2 | Matters only for metric point files; the add-in is used in the US. |

## Check first: probably fixed already (2 issues, 3 points)

These were filed on 2026-11-03, before the Layout Point Export rework of 2026-12-09 and 2026-12-10. Confirm in the code (or with the `linear-issue-done-check` skill) before working them.

| Issue | Points | What the code shows now |
|---|---|---|
| [KTR4-34](https://linear.app/jhkelly-ktr/issue/KTR4-34) Layout Point Export: Exported and Not Valid filters cannot match | 2 | The filters now use `nameof(LayoutPointExportCandidate.IsValid)` and `"IsExported"` with no leading space. The selection label's count was not checked. |
| [KTR4-45](https://linear.app/jhkelly-ktr/issue/KTR4-45) Layout Point Export: export window stays always on top | 1 | Export now saves `Topmost` and calls `ToolWindowDialogTools.RestoreWindow` afterwards. |

## Decide: too big for the time left (1 issue, 8 points)

| Issue | Points | Note |
|---|---|---|
| [KTR4-107](https://linear.app/jhkelly-ktr/issue/KTR4-107) Tool windows: come back in front of Revit after their dialogs | 8 | Touches every tool window. The Layout Point Exporters, where it hurt most, already handle it. Leave as a known issue, or cancel, unless a user is blocked by it. |
