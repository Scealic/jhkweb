# Linear issue hygiene check, 2026-12-04

Rules: `BuildConfigs/LINEAR.md` and `.claude/LINEAR-KTR.md`. Scope: every Kelly team (21; Hasa skipped), every open issue plus issues closed or canceled on or after 2026-11-09. Stale means In Progress, In Review or Waiting with no update since before 2026-11-27.

## Summary

1,195 issues checked, 24 flagged. No estimate, size, type, function, feature, assignee, priority or retired-label gaps were found, so there are no mechanical fixes to apply.

| Team | Checked | stale | app-named |
|---|---:|---:|---:|
| KTR5 | 413 | 14 | – |
| KTRL5 | 196 | 1 | – |
| PSU | 122 | 6 | – |
| KD | 105 | – | – |
| KW3 | 67 | – | – |
| KTR4 | 57 | – | – |
| KTRUI | 38 | 1 | – |
| KWDSS | 37 | – | – |
| CDED | 36 | – | 1 |
| CDEC | 30 | – | – |
| SDE | 23 | – | 1 |
| KWD3 | 17 | – | – |
| VCDM | 15 | – | – |
| KWDJ | 9 | – | – |
| KWDC | 8 | – | – |
| KWDE | 7 | – | – |
| CDEB | 6 | – | – |
| KWDSL | 4 | – | – |
| KTRL4 | 3 | – | – |
| KW2 | 1 | – | – |
| KWD2 | 1 | – | – |
| **Total** | **1,195** | **22** | **2** |

The checker also raised KTR5-4110 as a cancel; verified as Duplicate with the Duplicate relation to KW3-56 set, so it is not a finding.

## Stale (listed for the maintainer; no automatic fix)

Each needs a comment saying what is done and what is left, a move to In Review, Done (with evidence) or back to Todo or Backlog.

- **KTR5**, last updated 2026-11-25: KTR5-4801, KTR5-4804, KTR5-4805, KTR5-4806, KTR5-4807, KTR5-4808, KTR5-4819, KTR5-4822, KTR5-4824, KTR5-4834, KTR5-4905, KTR5-4946, KTR5-4967. Last updated 2026-11-09: KTR5-4744.
- **KTRL5**: KTRL5-190 (In Progress, last updated 2026-11-18).
- **KTRUI**: KTRUI-56 (In Review, last updated 2026-11-25).
- **PSU**: PSU-41, PSU-42 (last updated 2026-11-25); PSU-43, PSU-45 (Waiting, last updated 2026-11-25); PSU-17, PSU-18 (last updated 2026-11-19).

## App-named (listed for the maintainer; no automatic fix)

- **CDED-15**: the description names the application as "KTRV5". Proposed: describe it as "the Revit add-in".
- **SDE-15**: the description gives the install path `C:\Program Files\JH Kelly\Kelly Tools For Revit\Data`. The path is literal; proposed: "the add-in's `Data` folder", or keep the path as an accepted exception.

## Applied

2026-12-04, on the maintainer's request: a dated status comment on each of the 22 stale issues (what is done, with commits, pushes and the installed build; what is left), one call at a time, all 22 returned. No state was changed. Summary of what they wait on:

- **Hand check in Revit** (fix or rename committed, pushed, in v5 build 5.26.1204.1141 installed for Revit 2024): KTR5-4744, KTR5-4801, KTR5-4804, KTR5-4805, KTR5-4806, KTR5-4807, KTR5-4808, KTR5-4819, KTR5-4822, KTR5-4824, KTR5-4905, KTR5-4946, KTR5-4967, KTRL5-190.
- **In-Revit test run**: KTRUI-56.
- **Windows Sandbox turned on by the maintainer**: KTR5-4834.
- **New CSV from Vladimir**: PSU-43, PSU-45.
- **Decision by the content team**: PSU-17 (remaining size rules), PSU-18 (column names).
- **Nothing recorded as done** (no commit, no comment): PSU-41, PSU-42. Moved to Backlog on the maintainer's decision, 2026-12-04, with a decision comment on each.

App-named, reworded 2026-12-04 on the maintainer's request (description patches only; both issues are Done and stay so):

- **CDED-15**: the quoted request naming "KTRV5" is now "use some of the XAML styles of the Revit add-in, so the user interfaces are uniform."
- **SDE-15**: the install path is now "the add-in's `Data` folder (under `C:\Program Files\JH Kelly`)".
