# Linear Project Hygiene, 2026-12-04

Second run of the `linear-project-hygiene-check` skill. Scope: every project of the Kelly teams, archived ones included; `list_teams` shows no Hasa teams, so none were skipped. There are 207 projects: 43 open (26 Backlog, 1 Planned, 15 In Progress, 1 Waiting) and 164 closed. Eight Haiku subagents counted each project's issues with one `list_issues` call each.

Three projects have appeared since 2026-11-25: Layer Moves 2026-12-03 and the two Create New Layout Point Exporter Variant projects (v4 and v5). They raise four of the six flags below.

## Summary

| Flag | Projects | Proposed fix |
|---|---|---|
| lead | 0 to fix (8 archived, left as they are) | – |
| summary | 0 open (closed ones left as they are) | – |
| teams | 0 | – |
| status | 2 | Move to In Progress |
| finished | 1 | Move to Completed |
| empty | 0 | – |
| stale | 1 | Listed; ask |
| closed-open | 0 | – |
| single | 1 | Listed; keep |
| per-feature | 0 | – |
| name | 0 open | – |
| overdue | 0 (two target 2026-12-07) | – |
| overlap | 1 possible | Ask |

## Mechanical fixes

### status: Backlog project with a started issue → In Progress

| Project | Issues |
|---|---|
| [Create New Layout Point Exporter Variant To Handle Linked Projects](https://linear.app/jhkelly-ktr/project/create-new-layout-point-exporter-variant-to-handle-linked-projects-f030329b0442) (`P-KTR4-222`, v4) | 1, open and started |
| [Create New Layout Point Exporter Variant To Handle Linked Projects](https://linear.app/jhkelly-ktr/project/create-new-layout-point-exporter-variant-to-handle-linked-projects-b347fa505062) (`P-KTR5-223`, v5) | 2 (1 open, started) |

### finished: open project with every issue closed → Completed

| Project | Issues |
|---|---|
| [Layer Moves 2026-12-03](https://linear.app/jhkelly-ktr/project/layer-moves-2026-12-03-cdae0144e263) (`P-KWD3-221`, Planned) | 13, all closed |

## For a decision

### stale: In Progress, nothing started, no issue updated in 14 days

- [Auto Updater Configurations](https://linear.app/jhkelly-ktr/project/auto-updater-configurations-17174d36fef2) (`P-KTR5-160`): 4 issues, 3 open, none started; last issue update 2026-11-18. Proposed: move it back to Backlog until the configurations are taken up.

In Progress with nothing started, but updated recently, so not flagged: Unit Test Backfill (61 open, last update 2026-11-25), Dead Code Deletion (8 open, 2026-12-04) and Layer Moves 2026-11-06 (5 open, 2026-12-04).

### single: open project with one issue

- Create New Layout Point Exporter Variant To Handle Linked Projects (`P-KTR4-222`, v4): 1 issue. It is the v4 twin of `P-KTR5-223`, made on 2026-12-03 with a target date of 2026-12-07. Proposed: keep it; it is bounded work with a date, and more v4 issues may join it.

### overlap (possible)

- [Round 2 Helper Repoint](https://linear.app/jhkelly-ktr/project/round-2-helper-repoint-dce3ccc2e2b5) (`P-KW3-215`, Backlog, 5 open) and [Layer Moves 2026-11-04 Round 2](https://linear.app/jhkelly-ktr/project/layer-moves-2026-11-04-round-2-69c9c35f968c) (`P-KWD3-183`, In Progress, 11 open). The first repoints the layers to the helpers that round 2 moved down and deletes the old copies; the second still holds round 2's own moves, which include deleting old copies. Proposed: merge the repoint into the round 2 project, or keep them apart if the repoint is a separate final step.

The five Layer Moves projects (2026-11-04 Round 2, 2026-11-06, 2026-11-23, 2026-11-25, 2026-12-03) share one goal, but each one covers its own review, so they are not flagged.

## Left as they are

- **lead:** `P-KTR5-1` and `P-KTR5-3` to `P-KTR5-9` are still led by "Chris Hildebran (Outlook)". They are archived and Linear refuses changes to them (2026-11-25).
- **summary:** the closed projects without a summary (the old per-command projects, `General`, `Application Service`).
- **name:** the closed projects with old naming (`Tool - …`, `Support Tag Manager Command Old (41)`, `Stratus Package Quality Check View Creator?`).

## The 2026-11-25 report

| Item | State |
|---|---|
| status → In Progress (Dead Code Deletion, Unit Test Backfill) | Done (both still In Progress) |
| finished → Completed (Project Session (Service), Duct QA Mirror (Command)) | Done |
| summary (5 open projects) | Done |
| lead (4 of 12) | Done; the 8 archived ones can't be changed |
| per-feature (10 projects) | Done: no open per-feature project left |
| stale, single, overlap | Done: every project they named is closed |

## Applied

2026-12-04, approved by the maintainer ("Apply all"), one `save_project` call at a time; every result was checked.

- **status → In Progress (2):** `P-KTR4-222` and `P-KTR5-223` (Create New Layout Point Exporter Variant To Handle Linked Projects, v4 and v5). Done.
- **finished → Completed (1):** Layer Moves 2026-12-03 (`P-KWD3-221`). Done.
- **stale → Backlog (1):** Auto Updater Configurations (`P-KTR5-160`), the maintainer's decision ("Yes, to Backlog"). Done.
- **Not applied:** the single item (kept, as proposed) and the possible overlap: the maintainer decided to keep Round 2 Helper Repoint and Layer Moves 2026-11-04 Round 2 apart ("Keep them apart").

---
Projects checked 2026-12-04 with `linear-project-hygiene-check`.
