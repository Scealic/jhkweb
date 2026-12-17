# Hand-check queue: jhkweb values

The project values for `~/.claude/skills/linear-issue-hand-check`. The teams are in `linear-teams.md`; the closing rules in `BuildConfigs/LINEAR.md` and `.claude/LINEAR-KTR.md`.

## Teams

The Major Version 5 teams whose issues can wait on a check in Revit: KTR5, KTRL5 and KTRUI. Major Version 4 teams take no work and are skipped.

Besides In Review, KTR5 has a state "Testing" (type started) that also means waiting on a check: list both.

## Checklist folder

`C:\repo\jhkweb\Planning\Backlog\Hand Checks`, in the jhkweb root repository (commit by path on `develop`). Files are named `<yyyy-mm-dd> Hand Check Checklist.md`; the first one, `2026-12-13 KTR5 Hand Check Checklist.md`, predates the numbering and is the baseline for the first run.

## Installed builds

The memory `v5-installed-2024.md` names the build installed in each Revit year. Checks run in Revit 2024 unless the issue names another year.

## In-Revit test runs

Section 1 items run through `bash C:/repo/jhkweb/.claude/skill-context/scripts/revit-test.sh <test csproj> <filter> <log>` (it disables and restores the add-in manifests); the user may ask Claude to run them instead of running them by hand.

## Automated test homes

- Kelly-Revit-v5 `test/Tests.Revit`: commands, view models and module behaviour.
- Kelly-Revit-Logic-v5 `test/Revit.Logic.RevitTests`: model reads and writes.
- Kelly-Revit-UI `test/Revit.UI.RevitTests`: ribbon, availability and shared controls.
