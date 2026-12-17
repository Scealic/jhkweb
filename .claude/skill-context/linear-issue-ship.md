# Ship Linear issues: jhkweb values

The project values for `~/.claude/skills/linear-issue-ship`. The layer chain, configurations, scripts, pins and versions are in `package-chain.md`; the teams in `linear-teams.md`. The rules themselves are in the jhkweb `.claude/CLAUDE.md`, `BuildConfigs/SHARED-AGENTS.md`, `BuildConfigs/LINEAR.md` and `.claude/LINEAR-KTR.md`.

## Repositories

The six Major Version 5 repositories of `package-chain.md`, the format libraries and Virtual-Construction-Data-Manager. Major Version 4 takes no work: an issue in KTR4, KTRL4, KW2 or KWD2 is reported and left alone.

## Busy check

```bash
tasklist | grep -iE "dotnet|MSBuild|Revit.exe|ricaun"
```

A `Revit.exe` or `ricaun.RevitTest.Console` this run did not start means Revit is held by another session. A build failing because `obj` files vanished is a collision: retry it.

## Tests

- Kelly-Windows-Data-v3, Kelly-Windows-v3, Kelly-Domain and the format libraries: `bash $P/kbuild.sh <layer> test` (all three configurations).
- In-Revit tests: `bash $P/revit-test.sh <test csproj> <filter> <log> -p:RevitTestKeepOpen=true`, Revit 2024. Never rename the `.addin` manifests by hand.

## Install

- Default year: 2024. Install with `dotnet build Kelly-Revit-v5/Kelly.Revit.slnx -c <year> -p:GeneratePackageOnBuild=false -p:InstallAddin=true`, Revit for that year closed.
- After an install, update the memory `v5-installed-2024.md` (version and years).

## Release notes

The Major Version 5 release notes doc, as the memory `update-ktr-release-notes.md` says: the main tab "Kelly Tools For Revit" for user-facing changes, and each changed repository's tab for version, head, packages and pins. Read the doc first: the user edits it too.

## Hand checks

An issue left In Review for a Revit hand check needs its click steps and expected result in the In Review comment: the `linear-issue-hand-check` skill builds the next checklist from those comments. Don't edit a checklist here.
