# Skill Audit — 2026-12-10

Scope: the 29 skills in `C:\Users\childebran\.claude\skills`, plus `_shared/` (`linear-scope.md`, `package-chain.md`, `skill-framework.md`, `scripts/`). Inputs: this run's structure and cost reports, every `description:` line, the section headings, `_shared/skill-framework.md`, and the baseline `2026-11-25 Skill Audit (third run).md`. Nothing was edited. Three skills are new since the baseline: `dotnet-wpf-production-readiness`, `linear-project-hygiene-check` and `repository-archive`. All descriptions together are 8324 characters (about 2081 tokens), loaded in every session; the baseline had 7690. The largest SKILL.md files are `dotnet-architecture-analysis` 13384 bytes, `work-log` 11595 and `yagni` 10096; none is over 15000.

## Since the last audit

Six commits touch `skills/` since 2026-11-25 (`git -C C:/Users/childebran/.claude log --oneline --since=2026-11-25 -- skills`): `beefb55`, `02e0871` (skill-audit report writing), `94408f9` (narrowed triggers), `5c0490b` (three skills trimmed under 10 KB), `3a0acb7` (subagent brief, proposal report and issue layout written once in `_shared/linear-scope.md`), `29da838` (label groups), and `f565dd8` (two new skills). `dotnet-wpf-production-readiness/` is untracked (`?? skills/dotnet-wpf-production-readiness/`).

| Baseline item | Status | Evidence |
|---|---|---|
| Broken reference in the docs-check mod | Done | Still clean; structure section 11 is empty. |
| `repository-documentation-update` against `update-readmemd-files` | Done | `94408f9`; description now says "the changelogs and READMEs of every repository". |
| Ribbon icons narrowed; "what a ribbon button does" dropped | Done | Unchanged. |
| `yagni` against `dotnet-dead-code-search` | Partial | "unreferenced members" is gone, but `yagni/SKILL.md:3` still says "or code only tests use". |
| `detox` "too many skills" dropped; estimate clause; information review against hygiene check | Done | Unchanged. |
| `repository-activity-report` against `work-log` | Open | Both descriptions unchanged. |
| Whole-word renames | Done | No old name in use (structure section 11 is empty). |
| Framework "Name" suffix list | Open | `_shared/skill-framework.md:20` still lists only `-check`, `-review`, `-update`, `-report`. |
| `insert-changelog.pl` to `_shared/scripts` | Done | Unchanged. |
| Audit agent and `revit-ribbon-buttons` on Sonnet | Done | Both have `model: claude-sonnet-5-5`. |
| `work-log` and `dotnet-architecture-analysis` under 15000 | Done | 11595 and 13384 bytes. |
| `yagni`, `revit-ribbon-buttons`, `dotnet-test-coverage-check` over 10 KB | Done | `5c0490b`: 10096, 9779, 8063 bytes; `references/` now holds `act-after-approval.md`, `large-batches.md`, `issues.md`. |
| Descriptions over 300 characters | Open | Still 13 skills (list in item 7). |
| Pack and repin in one place | Done | `_shared/package-chain.md`. |
| "Each subagent gets the team, its repository ..." in four skills | Done | `3a0acb7`; the four skills now point to `_shared/linear-scope.md` (Subagents). |
| "Write the proposal to the dated report" | Done | `linear-issue-estimate-update/SKILL.md:51` and `linear-issue-split-review/SKILL.md:63` are one-line pointers to `linear-scope.md`. |
| Same issue-description headings in two skills | Done | `_shared/linear-scope.md` "Issue descriptions"; `linear-issue-information-review/SKILL.md:66` uses it. |
| `skill-audit` against `skill-creator` | Done | `skill-audit/SKILL.md:3` starts "Audit a whole folder of Claude Code skills". |
| `linear-team-estimate-check` no longer says "audit" | Done | `linear-team-estimate-check/SKILL.md:3` says "check or verify". |
| File-the-issues steps in four places | Open | `dotnet-dead-code-search/SKILL.md:28-31`, `dotnet-test-coverage-check/references/issues.md` (2499 bytes), `dotnet-member-naming/references/file-issues-brief.md` (2674), `dotnet-architecture-analysis/references/linear-filing.md` (4429). |
| Frontmatter keys outside the framework | Open | `argument-hint` and `allowed-tools` in `repository-activity-report`, `repository-archive`; `argument-hint` in `linear-issue-add`; the framework is silent. |
| "Project context" line optional in the template | Open | `_shared/skill-framework.md:36` still shows it as fixed. Six skills have none: `database-normalize`, `detox`, `dotnet-access-modifier-tightening`, `repository-archive`, `session-archive`, `yagni`. |
| Merge `linear-team-estimate-check` into the hygiene check | Open | Both exist (4424 and 3421 bytes). Your call. |

Counts: 20 Done, 1 Partial, 7 Open (28 rows).

## Ranked recommendations

### 1. Broken references and skills that don't load

No skill fails to load. I checked each flag in the structure report.

- `detox/SKILL.md:21` and `:128` name `~/.claude/mods/switches.json`. The file does not exist, but the text says a mod switch "sets it to false" there, so detox creates it on first use. Not broken.
- `detox/references/findings-schema.md:19-28`: the "skill `example-skill` does not exist" flag is a sample path inside a JSON example. Not broken.
- `dotnet-dead-code-search/SKILL.md:13,17,23` uses `yagni/` files. The file exists. See item 5.
- `?? dotnet-wpf-production-readiness/` is uncommitted. See item 2.

### 2. New skill departs from the framework: `dotnet-wpf-production-readiness`

Measured at `dotnet-wpf-production-readiness/SKILL.md:1-6`: no `model:` line, no bold **Model:** line, no "Project context" line, and the title is an unnumbered heading. With no `model:` it runs on the session's model, which is Opus in an Opus session. It is also untracked, so a reset loses it. Its 6808 bytes and 192-character description are fine.
Edit: add `model: claude-sonnet-5-5` after line 3 (reading code against a fixed checklist; the framework table puts that on Sonnet), add `**Model: Sonnet.** <one sentence>` under line 6, then `git -C C:/Users/childebran/.claude add skills/dotnet-wpf-production-readiness` and commit.
Effect: Sonnet price per run instead of the session model; the skill is under version control.

### 3. Overlapping triggers

| Request | Both start | Owner | Edit |
|---|---|---|---|
| "clean up my sessions", "declutter my sidebar" | `detox`, `session-archive` | `session-archive` | `detox/SKILL.md:3`: delete `"declutter my sidebar"`; keep "clean up my Claude". |
| "find dead code" in a layered .NET project | `yagni`, `dotnet-dead-code-search` | `dotnet-dead-code-search` when the project has a context file, else `yagni` | `yagni/SKILL.md:3`: delete "or code only tests use" (the other skill says "test-only"). |
| "audit Linear hygiene" | `linear-issue-hygiene-check`, `linear-project-hygiene-check` | the issue check unless projects are named | `linear-issue-hygiene-check/SKILL.md:3`: "Use to audit, lint or check Linear issue hygiene". |
| "what did I do yesterday" | `work-log`, `repository-activity-report` | `repository-activity-report` for a chat answer; `work-log` only when a log or summary file is wanted | `work-log/SKILL.md:3`: drop "to backfill a day"; say "write" not "from the commits" is already there. |
| "update the README" for one repository | `repository-documentation-update`, installed `update-readmemd-files` | `repository-documentation-update` only for changelog drift or many repositories | Already narrowed in `94408f9`; no further edit. |
| "is this ready to ship" | `dotnet-wpf-production-readiness`, installed `security-review`, `code-review` | the WPF skill for a WPF application | No edit; the description already says "production ready". Watch only. |

Effect: four fewer wrong starts; about 60 characters saved across descriptions.

### 4. Project text in skills

`repository-archive/SKILL.md:11` names `C:\repo\jhkweb` and `:17` names `Kelly-Domain_20261125.zip`. Edit: replace with "the folder that holds the repositories" and `<repository>_<yyyymmdd>.zip`. Effect: the skill carries no project name. It has no project context file, so none is needed. All other skills are clean (the project-name search found only these two lines).

### 5. Shared code inside one skill

`dotnet-dead-code-search/SKILL.md:13,17,23` runs `yagni/scripts/yagni.sh` and `yagni/scripts/refs.cs`. The framework says a script several skills use goes in `_shared/scripts/`. Edit: move both to `_shared/scripts/`, repoint `yagni/SKILL.md` and the three lines. Effect: one cross-skill file less; a rename of `yagni` can no longer break the dead-code skill. It works today, so this is low.

### 6. Models

Verified the cost report's "24 agent lines without a model": its list holds 23 lines marked **no model**, and 22 are not a gap.
- 17 lines in `linear-issue-done-check` (17, 19, 25, 51), `linear-issue-estimate-update` (21, 41), `linear-issue-information-review` (17, 33, 47), `linear-issue-split-review` (17, 37), `linear-issue-dependency-check` (21, 41) and `linear-issue-hygiene-check` (28, 38) hand subagent work to `_shared/linear-scope.md:13`, which sets `model: "sonnet"`.
- 5 lines only mention a subagent: `dotnet-architecture-analysis/SKILL.md:68` (the workflow sets models), `dotnet-solid-check/SKILL.md:30`, `dotnet-dead-code-search/SKILL.md:33` ("never a subagent"), `session-archive/SKILL.md:44`, `skill-audit/SKILL.md:27,31` (line 26 names Sonnet).
- One real gap: `dotnet-dead-code-search/SKILL.md:32` starts deletion subagents with no model. They write code, so inheriting Opus is allowed, but say so. Edit: append "(they write code, so they keep the session model)".

The seven Opus skills (`database-normalize`, `dotnet-architecture-analysis`, `dotnet-dead-code-search`, `dotnet-member-naming`, `dotnet-solid-check`, `linear-issue-done-check`, `linear-issue-split-review`) all match the framework table (design judgment, bulk verdicts); none needs a change. `repository-archive` (Haiku) lacks the bold **Model:** line the framework requires: add `**Model: Haiku.** One script zips the folders; no judgment.` after `repository-archive/SKILL.md:9`. No skill sets its model only in prose (structure section 4 is empty).

### 7. Size and repeated text

Descriptions over 300 characters (13, same as the baseline): `detox` 386, `repository-documentation-update` 355, `work-log` 353, `skill-audit` 351, `yagni` 348, `dotnet-architecture-analysis` 339, `dotnet-access-modifier-tightening` 335, `revit-ribbon-buttons` 317, `dotnet-test-coverage-check` 315, `dotnet-dead-code-search` 314, `database-normalize` 307, `linear-issue-information-review` 306, `linear-issue-dependency-check` 305. Edits, each first:
- `skill-audit/SKILL.md:3`: replace the list "names, descriptions, sizes, models, ... installed skills" by "structure and cost"; about 130 characters.
- `detox/SKILL.md:3`: delete `"my Claude is bloated"`, `"declutter my sidebar"` and "Changes nothing without a tick."; about 80 characters.
- `repository-documentation-update/SKILL.md:3`: delete "; one repository, a list or all"; about 30 characters.
- `yagni/SKILL.md:3`: delete "types, functions, methods, properties and fields"; about 50 characters.
Effect: about 300 characters, about 75 tokens per session.

SKILL.md size: nothing over 15000. `dotnet-architecture-analysis` (13384) and `work-log` (11595) are over 10 KB, but no section is 2000 bytes or more in the architecture skill, and `work-log` always reads its 5278-byte "Gathering" section, so moving it saves nothing per run. Leave both. `yagni` at 10096 is under 10240 bytes.

Repeated procedures, one copy each:

| Procedure | Written in | Where the one copy lives |
|---|---|---|
| File the issues (one issue per type or repository, fields, labels, assignee, comment with evidence) | `dotnet-dead-code-search/SKILL.md:28-31`, `dotnet-test-coverage-check/references/issues.md`, `dotnet-member-naming/references/file-issues-brief.md`, `dotnet-architecture-analysis/references/linear-filing.md` (9602 bytes in the three reference files) | Generic steps in `_shared/linear-filing.md`; each skill keeps only its own table of what it files. Field values stay in `C:\repo\jhkweb\.claude\skill-context\<skill>.md`. |
| "Apply, after approval" with one `save_issue` call at a time | headings in `linear-issue-estimate-update:60`, `linear-issue-information-review:64`, `linear-issue-split-review:76`, `linear-issue-hygiene-check:36`, `linear-project-hygiene-check:51`, `linear-issue-dependency-check:66` | Add a sentence to `_shared/linear-scope.md` ("Applying"): approval first, writes one at a time, report keys. Each skill keeps its own fields. |

Effect: the four filing texts shrink by roughly the shared steps; a rule change is made once. Estimated gain is moderate; it is the one repeated block the cost report's repeated-line check cannot see.

### 8. Names

1. Add `-add`, `-suggest`, `-audit`, `-analysis`, `-tightening`, `-search`, `-naming` and noun names to `_shared/skill-framework.md:20`; no rename. Eleven skills carry a suffix the list does not name.
2. In `_shared/skill-framework.md`, say `argument-hint` and `allowed-tools` are allowed frontmatter keys (three skills use them), and mark the "Project context" line at `:36` as optional.
3. `git-push-developbranch`: `developbranch` is two words run together (structure report section 1). The baseline kept it as your chosen name. Two scheduled tasks name it (`end-of-day-commit-and-push`, `end-of-day-commit-and-push-2`), so a rename to `git-push-develop-branch` must change both. Your call.
4. Merge `linear-team-estimate-check` into the hygiene check: your call, unchanged.

## No change needed

- `database-normalize`: Opus fits; description 307 (item 7).
- `detox`: path flags are false positives; description 386 and the sidebar phrase (items 3, 7).
- `dotnet-access-modifier-tightening`: description 335 only.
- `dotnet-architecture-analysis`: 13384 bytes, no splittable section; the "no model" line at 68 is a false positive; filing reference in item 7.
- `dotnet-dead-code-search`: items 5, 6 and the filing text (item 7); description 314.
- `dotnet-member-naming`: filing reference only (item 7).
- `dotnet-solid-check`: fine; the line 30 flag is a false positive.
- `dotnet-test-coverage-check`: filing reference and description 315 only.
- `dotnet-wpf-production-readiness`: see item 2 (model, title, commit).
- `git-push-developbranch`: name is your decision (item 8.3).
- `linear-issue-add`: fine.
- `linear-issue-dependency-check`: description 305 only.
- `linear-issue-done-check`: Opus fits; the "no model" lines are false positives.
- `linear-issue-estimate-update`: fine.
- `linear-issue-hygiene-check`: item 3 (one word in the description).
- `linear-issue-information-review`: description 306 only.
- `linear-issue-split-review`: fine.
- `linear-project-hygiene-check`: new, follows the framework (model, title, project context, 5059 bytes).
- `linear-project-suggest`: fine.
- `linear-team-estimate-check`: fine; merge stays your call.
- `repository-activity-report`: trigger overlap with `work-log` only (item 3).
- `repository-archive`: items 4 and 6 (project text, bold model line).
- `repository-documentation-update`: description 355 only.
- `revit-ribbon-buttons`: Revit is the host platform; description 317 only.
- `session-archive`: fine; owns session clean-up (item 3).
- `skill-audit`: description 351 (item 7).
- `software-delivery-report`: fine.
- `work-log`: size is acceptable (item 7); description 353.
- `yagni`: items 3 and 7.
