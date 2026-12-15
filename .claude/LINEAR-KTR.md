# Linear: Kelly Tools For Revit rules

The rules shared by every Linear team are in `BuildConfigs/LINEAR.md`. This file adds what concerns the Kelly Tools For Revit (KTR) teams. It sits at the jhkweb root because the lower layers, BuildConfigs and the schema repositories may not name the application, while their issues may still belong to a KTR team.

## Teams

- The workspace is "Virtual Construction", `https://linear.app/jhkelly-ktr`; old `linear.app/jhkelly` links redirect.
- Kelly Tools For Revit 5 (KTR5) ← Kelly-Revit-v5, with Kelly Revit Logic 5 (KTRL5) ← Kelly-Revit-Logic-v5 and Kelly Revit UI (KTRUI) ← Kelly-Revit-UI.
- Kelly Tools For Revit 4 (KTR4) ← Kelly-Revit-v4, with Kelly Revit Logic 4 (KTRL4) ← Kelly-Revit-Logic-v4.
- The full map of every Kelly team to its repository is in `C:\repo\jhkweb\.claude\skill-context\linear-teams.md`. Re-check with `list_teams`: teams are added and re-parented.

## Rules

- **Major Version 4 is fixes-only until it stops being distributed on 2027-01-15.** In KTR4, KTRL4, KW2 and KWD2, file only Fix issues (the Fix type label), changes the data files force on Major Version 4, and build or install breaks. Cancel any other open issue in those teams with the reason "Major Version 4 is fixes-only until it stops being distributed on 2027-01-15". An issue found in Major Version 5 is not twinned into a Major Version 4 team unless it is such a fix there.
  *Why:* the maintainer's decision (2026-12-15): Major Version 5 replaces Major Version 4, so no new features or internal work go into it.
- **Major Version 4 works only issues created after 2026-12-15.** Every open issue in KTR4, KTRL4, KW2 and KWD2 created on or before 2026-12-15, except the eight fixes in the KTR4 release "future Fix Release", was canceled that day with the reason "Major Version 4 takes no further work on issues created on or before 2026-12-15". Never reopen or work one of them; a problem found again gets a new issue, which must still be a fix.
  *Why:* the maintainer's decision (2026-12-15): the old backlog ends with those eight fixes; anything further must be newly reported.
- Items that cover a whole major version go to that version's add-in team (KTR4 or KTR5), whichever layer turned them up.
- KTR5 and KTR4 issues get a label from their version's feature group, "5 - Feature" or "4 - Feature" (the command, control, cache, handler or service), and from its module group:
  - "5 - Module": Trade.All, Trade.Pipe, Trade.Duct, Trade.Contenter, Trade.Manager, Trade.Developer, Host (the module DLLs);
  - "4 - Module": Tools, Pipe, Duct, Content, Manage, Develop, Host (Major Version 4 is one DLL, so its ribbon tabs stand in for modules).

  Never create a per-tool project; a feature is a label. Work across the whole add-in or many tools (architecture, tests, build and install, colors, settings, dead code) gets the feature label "Add-In Wide" and the module of each part it touches, Host when none. A feature label is named after the ribbon button's text or the type's purpose, and its description names the command class or type, so it can be matched to the code; give a new one both. A tool in both versions has the same feature label name in both teams. KTR4 has feature labels only for the tools its issues have needed so far (added 2026-12-03); add one when an issue needs it.
- The issues of the layer teams (KTRL5, KTRUI, KTRL4) carry no feature or module label; their title names the tool or type.
- An issue found in one major version that also holds in the other is filed in both versions' teams, the two linked as Related, each saying where in its own code.
- Issue templates that name the application are scoped to the KTR* teams, never to the workspace.
- Name Kelly Tools For Revit or KTR only in the issues of the KTR* teams; issues in the other Kelly teams describe the code without naming the application.
- Say "Major Version 5" or "v5", never "Generation".
- **Release**: every issue of a Major Version 5 team (KTR5, KTRL5, KTRUI, KD, KW3, KWD3), open or closed, belongs to its team's next release in the pipeline "Kelly Tools For Revit 5": the release still Planned or In Progress, named for the build (`5.27.0115.nnnn`) or the team's package (`Kelly.Revit.Logic 5.27.0115.nnnn`). Add an issue to it when it is created, or when it is closed if it has none; leave an issue that is already in a Released release where it is. Canceled and duplicate issues get no release. On build day the `linear-release-create` skill renames each release to its real version, adds anything still missing and marks it Released; the pipeline then rolls the unfinished issues over to the next release.
  *Why:* the maintainer's decision (2026-12-13): every Major Version 5 issue, past and future, open and closed, sits in the release that ships it, so each release shows its full scope from the day it is planned.
