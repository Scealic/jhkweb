# Linear estimates: 2026-12-16

Every Kelly team from `list_teams` (23 teams; Hasa is not listed), open issues only (triage, backlog, unstarted, started), on the Exponential scale (0, 1, 2, 4, 8, 16). Proposals by Sonnet estimators with the rubric in `.claude/skill-context/linear-issue-estimate-update.md`. Existing estimates are kept unless clearly wrong.

## Team estimate settings

Not checked this run: `LINEAR_API_KEY` is not set and no Claude in Chrome browser was connected. Every team passed all four checks (estimates used, Exponential, Allow zero estimates on, Count unestimated issues on) on 2026-11-06. The teams created since then (IPI, SDE, CTL, CDEA) have not been checked.

## Summary

| Team | Open | Newly estimated | Changed | Unchanged | Skipped parents | Points proposed | Text only |
|---|---|---|---|---|---|---|---|
| KTR5 | 351 | 0 | 0 | 322 | 29 (+3 split into other teams) | 0 | 0 |
| KTRL5 | 155 | 0 | 0 | 147 | 8 | 0 | 0 |
| KTRUI | 31 | 0 | 0 | 29 | 2 | 0 | 0 |
| KD | 69 | 0 | 0 | 67 | 2 | 0 | 0 |
| KW3 | 41 | 0 | 0 | 37 | 4 | 0 | 0 |
| KWD3 | 8 | 0 | 0 | 7 | 1 | 0 | 0 |
| KWDC | 3 | 0 | 0 | 3 | 0 | 0 | 0 |
| KWDJ | 5 | 0 | 0 | 5 | 0 | 0 | 0 |
| KWDSS | 31 | 0 | 0 | 30 | 1 | 0 | 0 |
| VCDM | 17 | 1 | 0 | 16 | 0 | 1 | 0 |
| IPI | 29 | 0 | 0 | 25 | 4 | 0 | 0 |
| SDE | 4 | 0 | 0 | 4 | 0 | 0 | 0 |
| CTL | 3 | 0 | 0 | 2 | 1 | 0 | 0 |
| CDED | 1 | 0 | 0 | 1 | 0 | 0 | 1 |
| CDEA | 3 | 0 | 0 | 3 | 0 | 0 | 3 |
| KTR4 | 7 | 0 | 0 | 7 | 0 | 0 | 0 |
| KWDE, KWDSL, CDEB, CDEC, KTRL4, KW2, KWD2 | 0 | – | – | – | – | – | – |
| **Total** | **758** | **1** | **0** | **705** | **52** | **1** | **4** |

## Changes to existing estimates

None.

## Proposed estimates

### VCDM

| Key | Title | Proposed | Confidence | Reason |
|---|---|---|---|---|
| [VCDM-91](https://linear.app/jhkelly-ktr/issue/VCDM-91) | Main Window: initial size from the Fibonacci sequence | 1 | medium | `MainWindow.xaml` sets Width and Height as constants; two values and the README note change; description empty |

## Parents that still carry their own estimate

These have open sub-issues, so Linear rolls the sub-issues up and the parent's own estimate double-counts. Clearing them is left to the maintainer.

| Key | Own estimate |
|---|---|
| [KTR5-4996](https://linear.app/jhkelly-ktr/issue/KTR5-4996) | 4 |
| [KTR5-3800](https://linear.app/jhkelly-ktr/issue/KTR5-3800) | 0 |
| [KW3-15](https://linear.app/jhkelly-ktr/issue/KW3-15) | 4 |
| [KW3-4](https://linear.app/jhkelly-ktr/issue/KW3-4) | 4 |
| [CTL-1](https://linear.app/jhkelly-ktr/issue/CTL-1) | 8 |

## Unestimated parents split into other teams

The sub-issues of these KTR5 issues are in other teams, so they are left unestimated: [KTR5-5057](https://linear.app/jhkelly-ktr/issue/KTR5-5057) (JHK BIM Lite removal, sub-issues in KD and KTRL5), [KTR5-4758](https://linear.app/jhkelly-ktr/issue/KTR5-4758) (KTRL5-104 to KTRL5-106), [KTR5-2461](https://linear.app/jhkelly-ktr/issue/KTR5-2461) (KRDE-14, now SDE-2, and KD-101). [KWD3-2](https://linear.app/jhkelly-ktr/issue/KWD3-2) may only be waiting to be closed: its sub-issues in its own team, KWDC and KWDJ are done.

## Low confidence and top of the scale

None.

## Limits

The estimators confirmed the existing estimates from titles and descriptions cut at about 500 characters. They opened code only for the unestimated issues.

## Applied 2026-12-16

VCDM: 1 estimate set (VCDM-91 = 1, confirmed with `get_issue`), 0 changed, 0 refused; 1 point. Every other team: nothing to set. The five parents with their own estimate were left as they are, by the maintainer's choice.
