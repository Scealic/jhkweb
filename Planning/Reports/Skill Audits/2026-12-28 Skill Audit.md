# Skill Audit — 2026-12-28

Scope: the 36 skills in `C:\Users\childebran\.claude\skills`, plus `_shared/` (`linear-scope.md`, `package-chain.md`, `skill-framework.md`, `scripts/`). Inputs: this run's structure and cost reports, every `description:` line, the section headings, `_shared/skill-framework.md`, and the baseline `2026-12-10 Skill Audit.md`. Nothing was edited. Seven skills are new since the baseline: `ktr-datafile-usereport`, `linear-issue-hand-check`, `linear-issue-ship`, `linear-release-create`, `quality-assurance-review`, `release-notes` and `steve-austin`. All descriptions together are 10237 characters (about 2559 tokens), loaded in every session; the baseline had 8324. The structure report found nothing under names, descriptions and titles, size, model set in prose only, or names shared with installed skills (its sections 1 to 4 and 8 are empty). The largest SKILL.md files are `dotnet-architecture-analysis` 13252 bytes, `work-log` 12022 and `yagni` 10025; none is over 15000. The `synced/` folder (empty files, one uncommitted file) is kept by the app, not a skill; no action.

## Since the last audit

About 30 commits touch `skills/` since 2026-12-10 (`git -C C:/Users/childebran/.claude log --oneline --since=2026-12-10 -- skills`). The ones that matter here: `c47a70f` (merge of `linear-team-estimate-check` into `linear-issue-estimate-update`), `c42ba0b` and `b6880c2` (filing and writing rules in `_shared/linear-scope.md`), `266dded` (yagni scripts moved to `_shared/scripts/yagni/`), `840303f` (rename to `git-push-develop-branch`), `ca56d2f` (framework updated), `08145f9` (WPF skill added and tracked), `e3cb158` and `3ba4fc2` (descriptions narrowed), `f635775` (model lines). The baseline said "28 rows" but its table has 23; I counted the 23 plus 6 items from its recommendations.

| Baseline item | Status | Evidence |
|---|---|---|
| Broken reference in the docs-check mod | Done | Structure section 11 names only `kelly-develop-push`, in a past-statistics page template (`scheduled-tasks/claude-year-in-review-2026/trial-page-template.html:141`), not a call. |
| `repository-documentation-update` against installed `update-readmemd-files` | Done | No installed skill of that name in the current list. |
| Ribbon icons narrowed | Done | Unchanged. |
| `yagni` against `dotnet-dead-code-search` | Done | `yagni/SKILL.md:3` now ends "dead-code rounds set up in a project context use dotnet-dead-code-search". |
| `detox` phrases; estimate clause; information review against hygiene check | Done | Unchanged (`3ba4fc2`). |
| `repository-activity-report` against `work-log` | Done | `e3cb158`: the activity report owns chat answers. |
| Whole-word renames | Done | `840303f`; structure section 11 holds no live old name. |
| Framework "Name" suffix list | Done | `_shared/skill-framework.md:20` lists `-add`, `-suggest`, `-search`, `-analysis` and nouns. |
| `insert-changelog.pl` to `_shared/scripts` | Done | Still in `_shared/scripts/`. |
| Audit agent and `revit-ribbon-buttons` on Sonnet | Done | Both have `model: claude-sonnet-5-5`. |
| `work-log` and `dotnet-architecture-analysis` under 15000 | Done | 12022 and 13252 bytes. |
| `yagni`, `revit-ribbon-buttons`, `dotnet-test-coverage-check` over 10 KB | Done | 10025, 9631 and 7983 bytes. |
| Descriptions over 300 characters | Partial | Still 13 skills, but the longest fell from 386 to 332 (item 6). |
| Pack and repin in one place | Done | `_shared/package-chain.md`; `linear-issue-ship/SKILL.md:46-48` points to it. |
| Subagent brief repeated in four skills | Done | Skills point to `_shared/linear-scope.md` (Subagents). |
| "Write the proposal to the dated report" | Done | Only the one-line pointer remains (cost report section 5, 2 skills). |
| Same issue-description headings in two skills | Done | `_shared/linear-scope.md:23` "Issue descriptions". |
| `skill-audit` against `skill-creator` | Done | Unchanged. |
| `linear-team-estimate-check` says "audit" | Done | The skill no longer exists (`c47a70f`). |
| File-the-issues steps in four places | Partial | `_shared/linear-scope.md:38` "Filing issues" now exists, but the three reference files grew from 9602 to 9787 bytes (item 6). |
| Frontmatter keys outside the framework | Done | `_shared/skill-framework.md:46` allows `argument-hint` and `allowed-tools`. |
| "Project context" line optional | Done | `_shared/skill-framework.md:47`. |
| Merge `linear-team-estimate-check` into the hygiene check | Done | Merged into `linear-issue-estimate-update` instead (`c47a70f`). |
| `dotnet-wpf-production-readiness` model and commit | Done | `model: claude-sonnet-5-5`; tracked in `08145f9`. |
| Overlap edit for `detox` "declutter my sidebar" | Done | Phrase is gone from `detox/SKILL.md:3`. |
| `repository-archive` project text | Done | No project name left in the file. |
| `repository-archive` bold Model line | Done | Present. |
| `dotnet-dead-code-search` deletion subagents | Done | `:32` now says "they keep the session model". |
| `yagni` scripts to `_shared/scripts/` | Done | `dotnet-dead-code-search/SKILL.md:13,17,23` use `_shared/scripts/yagni/`. |
| `git-push-developbranch` rename | Done | `git-push-develop-branch`; scheduled tasks still call it by that name. |

Counts: 27 Done, 2 Partial, 0 Open (29 rows).

## Ranked recommendations

### 1. Broken references and skills that don't load

None. I checked each flag.
- `detox/SKILL.md:21,128` name `~/.claude/mods/switches.json`. Missing, but the text says a mod creates it. Not broken (same as the baseline).
- `detox/references/findings-schema.md`: the `example-skill` flag is a sample path in a JSON example. Not broken.
- `software-delivery-report/scripts/print_single_page_pdf.py:20` lists `C:\Program Files\Microsoft\Edge\Application\msedge.exe` as one of two candidate paths (lines 19-20); the script picks whichever exists. Not broken.
- `dotnet-dead-code-search/SKILL.md:13` reads `yagni/SKILL.md`. The file exists. See item 4.

### 2. Overlapping triggers

| Request | Both start | Owner | Exact edit |
|---|---|---|---|
| "I released build 5.26.1227" | `linear-release-create`, `release-notes` | `linear-release-create` for the Linear releases; `release-notes` only when notes are asked for | `release-notes/SKILL.md:3`: replace `"write the release note for the version I released"` with `"write the release notes for build <version>"`. Keep `"I released <application> today"` in `linear-release-create/SKILL.md:3`. |
| "review this application" | `quality-assurance-review`, `steve-austin`, installed `security-review` | `quality-assurance-review` for risks, edge cases, data loss; `steve-austin` only when asked by name or for "better, stronger, faster"; `security-review` for pending branch changes | `steve-austin/SKILL.md:3`: delete `(an application, a repository, a front end, a database, a document, a skill)`; about 90 characters. |
| "review my skills" | `skill-audit`, `steve-austin` | `skill-audit` | Same `steve-austin/SKILL.md:3` edit removes "a skill". |
| "finish KTR5-1234" / "close out finished issues" | `linear-issue-ship`, `linear-issue-done-check` | `linear-issue-ship` when the user names the issue; `linear-issue-done-check` to scan the open ones | `linear-issue-done-check/SKILL.md:3`: replace "or closing out finished issues" with "or marking finished open issues Done". |
| "is this ready to ship" | `dotnet-wpf-production-readiness`, `quality-assurance-review` | WPF skill for a WPF application | None. `quality-assurance-review/SKILL.md` already points to it. Watch only. |

Effect: four fewer wrong starts; about 100 characters saved.

### 3. Project text in skills

- `ktr-datafile-usereport/SKILL.md:3` names "Kelly Tools For Revit 5", and the structure report counts 18 lines that name a project term. Its name carries `ktr` (shorthand for the application) and runs `datafile` and `usereport` together. A project context file exists (`C:\repo\jhkweb\.claude\skill-context\ktr-datafile-usereport.md`, 2489 bytes). Edit: rename to `csv-data-file-usage-report`, change line 3 to "the application", move the 18 lines into the context file. Not scheduled, so no task to update. The rename also moves the context file and changes the name in `scripts/datafile_use.py`.
- `linear-release-create/SKILL.md:35` has the example `Kelly.Revit.Logic 4.26.1211.1104`. Edit: `<package name> <version>`; put the example in `skill-context/linear-release-create.md`.
- `linear-issue-ship/SKILL.md:68` names `LINEAR-KTR.md`. Edit: "the project's Linear rules for releases". Its description (`:3`) also has the example "ship KTR5-1234", which the structure script misses because it matches whole words only. Edit: "ship <issue key>".
- `session-archive`: false positive. The flagged text is recorded session data in `session-archive/state/verdicts.json`, not skill text. No edit.

Effect: three skills carry no project name; one rename.

### 4. Shared code inside one skill

`dotnet-dead-code-search/SKILL.md:13` tells the reader to use `yagni/SKILL.md` steps 1 to 3, and `:21` "As `yagni` step 3". The scripts moved to `_shared/scripts/yagni/` (Done), but the text did not. `yagni/SKILL.md` section "1. Target and scan" is 4026 bytes. Edit: move steps 1 to 3 to `_shared/dead-code-scan.md`; both skills point to it. Effect: `yagni/SKILL.md` drops from 10025 bytes to about 6000 (my estimate), and a rename of `yagni` can no longer break the other skill.

### 5. Models

- `quality-assurance-review/SKILL.md:1-5`: no `model:` line. The bold line at `:8` says "Opus" in prose only, so the skill runs on the session's model. Edit: add `model: claude-opus-5-5` after line 3.
- `release-notes/SKILL.md:1-5`: no `model:` line and no bold **Model:** line. Edit: add `model: claude-sonnet-5-5` and `**Model: Sonnet.** Scripts collect the changes; the writing follows a fixed format.` under the title at line 6.
- `steve-austin/SKILL.md:1-5`: no `model:` line and no bold line. The Fable subagent is set at `:28` (`model: "fable"`, on purpose). The session that checks the findings has no model. Edit: add `model: claude-sonnet-5-5` and a bold line saying the lead verifies by grep and the subagent is Fable by the user's request. Use `claude-opus-5-5` instead if you want Opus to verify.
- `linear-release-create/SKILL.md`: has `model:` but no bold **Model:** line. Edit: add `**Model: Sonnet.** Connector calls and a date match; no subagents.` after line 7.

- `skill-audit/scripts/structure.sh:79`: check 4 looks only for prose that says to run on Sonnet or Haiku, so it missed the three skills above. Edit: list every skill with no `model:` line.

The seven Opus skills (`database-normalize`, `dotnet-architecture-analysis`, `dotnet-dead-code-search`, `dotnet-member-naming`, `dotnet-solid-check`, `linear-issue-done-check`, `linear-issue-split-review`) match the framework table. The cost report's "no model" subagent lines are mentions or hand off to `_shared/linear-scope.md:13`, which sets `model: "sonnet"`; none needs an edit. Effect: the review skill runs on its stated model; two skills stop inheriting the session model.

### 6. Size and repeated text

Descriptions over 300 characters (13; baseline 13): `release-notes` 332, `dotnet-access-modifier-tightening` 330, `skill-audit` 330, `dotnet-architecture-analysis` 328, `yagni` 325, `linear-issue-estimate-update` 324, `repository-documentation-update` 323, `work-log` 322, `detox` 321, `steve-austin` 312, `dotnet-test-coverage-check` 310, `dotnet-dead-code-search` 301, `linear-issue-dependency-check` 301. Edits, each first:
- `release-notes/SKILL.md:3`: delete "(Added, Changed, Fixed, Deleted) "; 33 characters, to 299.
- `skill-audit/SKILL.md:3`: delete the list "(names, descriptions, sizes, models, stale paths, shared code inside one skill, overlapping triggers, project text, duplicates of installed skills)"; about 150 characters.
- `dotnet-access-modifier-tightening/SKILL.md:3`: delete "(public that could be internal or private, setters that could be private set) "; about 78.
- `yagni/SKILL.md:3`: delete "(types, functions, methods, properties, fields nothing uses) "; about 60.
- `steve-austin/SKILL.md:3`: see item 2; about 90.
- The other eight: cut 1 to 25 characters each (for example `work-log`: "(past days too) ").

Effect: about 400 characters, about 100 tokens per session.

Skills not run in the last 60 days (cost report section 8): `dotnet-access-modifier-tightening`, `dotnet-member-naming`, `dotnet-solid-check`, `git-pullrequest-allrepos`, `linear-issue-add`, `repository-activity-report`; their descriptions total 1636 characters (about 409 tokens per session). Four others with no run are new (`ktr-datafile-usereport`, `linear-issue-hand-check`, `linear-issue-ship`, `release-notes`). Your call whether to retire any of the six.

Repeated procedures:

| Procedure | Written in | Where the one copy lives |
|---|---|---|
| File the issues | `dotnet-dead-code-search/SKILL.md:31`, `dotnet-test-coverage-check/references/issues.md` (2605 bytes), `dotnet-member-naming/references/file-issues-brief.md` (2764), `dotnet-architecture-analysis/references/linear-filing.md` (4418) | Generic steps stay in `_shared/linear-scope.md:38` "Filing issues". Cut each file to its own table of what it files. Field values stay in `C:\repo\jhkweb\.claude\skill-context\<skill>.md`. |
| Apply after approval | six skills | Done: `_shared/linear-scope.md:53`. |

SKILL.md sections of 2000 bytes or more: `repository-documentation-update` "Steps" 4176 and "Scripts in this folder" 2243 (the file is 8924 bytes, under 10 KB: leave); `work-log` "Gathering" 5563 (always read, so moving it saves nothing: leave); `yagni` 4026 (item 4). The rest are under 2700 and their files are under 10 KB: leave.

### 7. Names

1. `git-pullrequest-allrepos`: `pullrequest` is two words run together and `allrepos` is shorthand. Edit: rename to `git-pull-request-all-repositories`. No scheduled task names it (cost report section 1), so the folder, `name:` and the context file `skill-context/git-pullrequest-allrepos.md` change.
2. `ktr-datafile-usereport`: see item 3 (`ktr` is shorthand, `datafile` and `usereport` run together).
3. `steve-austin` has no domain and does not say what it does. The framework allows no prefix. Your call; the name is yours.
4. `linear-issue-hand-check` is fine.

## No change needed

- `database-normalize`: Opus fits; nothing to change.
- `detox`: path flags are false positives; description 321 (item 6).
- `dotnet-access-modifier-tightening`: description 330 only; no run in 60 days.
- `dotnet-architecture-analysis`: 13252 bytes with no splittable section; filing reference (item 6).
- `dotnet-dead-code-search`: item 4 and the filing text (item 6); description 301.
- `dotnet-member-naming`: filing reference only; no run in 60 days.
- `dotnet-solid-check`: fine; no run in 60 days.
- `dotnet-test-coverage-check`: filing reference and description 310 only.
- `dotnet-wpf-production-readiness`: follows the framework.
- `git-pullrequest-allrepos`: name only (item 7); no run in 60 days.
- `git-push-develop-branch`: fine.
- `ktr-datafile-usereport`: items 3 and 7.
- `linear-issue-add`: fine; no run in 60 days.
- `linear-issue-dependency-check`: description 301 only.
- `linear-issue-done-check`: description wording (item 2); Opus fits.
- `linear-issue-estimate-update`: description 324 only.
- `linear-issue-hand-check`: new, follows the framework.
- `linear-issue-hygiene-check`: fine.
- `linear-issue-information-review`: fine.
- `linear-issue-ship`: lines 3 and 68 (item 3).
- `linear-issue-split-review`: fine.
- `linear-project-hygiene-check`: fine.
- `linear-project-suggest`: fine.
- `linear-release-create`: items 2, 3 and 5.
- `quality-assurance-review`: item 5 (no `model:` line).
- `release-notes`: items 2, 5 and 6.
- `repository-activity-report`: fine; no run in 60 days.
- `repository-archive`: fine.
- `repository-documentation-update`: description 323 only.
- `revit-ribbon-buttons`: fine; Revit is the host platform.
- `session-archive`: fine; the project-term flag is a false positive (item 3).
- `skill-audit`: description 330 (item 6).
- `software-delivery-report`: fine.
- `steve-austin`: items 2, 5 and 6.
- `work-log`: size acceptable; description 322.
- `yagni`: items 4 and 6.
