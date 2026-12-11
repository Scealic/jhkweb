# Kelly Tools For Revit v4: release readiness check, 2026-12-11

Scope: Major Version 4 and its dependencies only:
- Kelly-Windows-Data-v2;
- Kelly-Windows-v2;
- Kelly-Revit-Logic-v4;
- Kelly-Revit-v4;
- the Csv and Json format library packages v4 pins.

Asked for by Chris: run a full analysis, and if every unit test passes and the analysis finds everything working, build, repin and install. This check replaces the one from 2026-12-10, which led to build 26.1210.1339.

**Result:** every check passed. The release build 26.1211.1104 is installed in Revit 2024, 2025 and 2026.

## 1. What changed since build 26.1210.1339

Only the brand color work, which was installed as test build 4.26.1211.851 earlier today:

| Repository | Commits | Issues |
|---|---|---|
| Kelly-Windows-v2 | `bf66a51`: the JH Kelly UI tokens (`BrandColors`, `StatusColors`, `Themes/Tokens.xaml`); the color sets and converters now use them | KW2-3, KW2-4 |
| Kelly-Revit-Logic-v4 | `0afb64a`: repin only | |
| Kelly-Revit-v4 | `8284192`, `159b934`, `ee55571`, `b90e826`: every view on the tokens, and ribbon icons recolored (103 files) | KTR4-88, KTR4-89, KTR4-125 |
| Kelly-Windows-Data-v2 | nothing | |

- **Format libraries:** they stay pinned at 1.26.1203.1258, built from commits `407b510` (Csv) and `a1dc807` (Json). Their develop branches target the Major Version 3 core, so they are not rebuilt for v4.
- **Repository state:** every v4 repository was on develop and in step with origin, except Kelly-Revit-v4, which was 3 commits ahead.
- **Left alone (not part of this work):**
  - a deleted `Quick-Backlog.md`, uncommitted, in all four repositories;
  - Chris's two installer files in Kelly-Revit-v4.

## 2. Unit tests

| Repository | Net481 | Net80 | Net100 |
|---|---|---|---|
| Kelly-Windows-Data-v2 | 163 passed | 163 passed | 163 passed |
| Kelly-Windows-v2 | 890 passed | 890 passed | 890 passed |

- **No failures or skipped tests.** Kelly-Windows-v2 has 73 more tests than yesterday, all for the color tokens.
- **No tests by design:** Kelly-Revit-Logic-v4 and Kelly-Revit-v4. They need Revit, so their `AGENTS.md` override the testing rule.

### Do all the unit tests that could exist, exist?

No. The member scan of 2026-12-10 found:
- **Kelly-Windows-Data-v2:** 361 of 555 members not named in any test. About 330 of them are record columns, which one reflection test per record could cover.
- **Kelly-Windows-v2:** 246 of 704 members not named in any test. Most are testable logic. A few need an STA thread, and SMTP and Active Directory need a seam first.

The token work added tests for its own members. The older gaps are unchanged and none of them is in code changed for this release. The `dotnet-test-coverage-check` skill can file them as issues.

## 3. Builds and warnings

Every layer was built from scratch (`--no-incremental`) in every configuration. There are no errors.

| Layer | Configurations | Warnings |
|---|---|---|
| Kelly.Windows.Data | Net481, Net80, Net100 | none |
| Kelly.Windows | Net481, Net80, Net100 | none |
| Kelly.Revit.Logic | 2024, 2025, 2026 | 8 × CS0419 (ambiguous cref), 1 × CS0162 (`SetCustomData105ComponentId`, disabled on purpose); both were there before |
| Kelly.Revit (add-in) | 2024, 2025, 2026 | Telerik TKL002, TKL004, TKL101 at build time only; the licence key is registered at startup (KTR4-102) |

## 4. Review of the brand color changes

A separate reviewer read the diffs. Nothing was built or run for this review. It found no material problems.

**Checked, nothing wrong:**
- **Resource keys:** all 21 brush keys the views use are defined in `Themes/Tokens.xaml`, which has no duplicate keys.
- **Removed keys:** the two removed header brushes (`HeaderBackgroundBrush`, `HeaderForegroundBrush`) are not referenced anywhere.
- **Reachability:** every view merges `Styles.xaml` or `Controls.xaml`, and both merge the tokens. Nothing relies on App-level resources, which Revit doesn't have.
- **Pack URI:** `pack://application:,,,/Kelly.Windows;component/Themes/Tokens.xaml` matches the assembly name, and the package DLL contains `themes/tokens.baml`.
- **`Application.Current`:** the changes add no reads of it.
- **Converters:** good, caution and bad keep their meaning, and the transparent fallback is kept.
- **Ribbon icons:** the images were edited in place at the same paths, and the project files are unchanged.

**Visual notes, for Chris to judge in Revit:**
- The check column fills (Good, Caution, Danger) are now pale tints instead of bright green, yellow and red. Grid states may be harder to tell apart at a glance. This is the intended brand look.
- The default window background was Yellow and is now the background token. This is probably a fix.

**Other scans:** no `//` comments, TODOs, connection strings, passwords or `USP_` literals were added.

## 5. Open v4 issues (Linear: KTR4, KTRL4, KW2)

- **In Progress or In Review:** none. KTR4-122 is Done (correct behaviour confirmed by Chris; its speed-up was never timed, and KTR5-5008 will time the v5 twin).
- **Urgent or High:** none open.
- **Closed since the last build:** KW2-3, KW2-4, KTR4-2, KTR4-24, KTR4-25, KTR4-26, KTR4-88, KTR4-89, KTR4-125.
- **Backlog:** the Medium and Low issues listed on 2026-12-10, minus the color issues now closed. None blocks the release.

## 6. Release build 26.1211.1104

| Layer | Version | Commit |
|---|---|---|
| Kelly.Windows.Data | 2.26.1211.1104 (Net481, Net80, Net100) | Kelly-Windows-Data-v2 `bed1a56` |
| Kelly.Windows | 2.26.1211.1104, pins Kelly.Windows.Data 2.26.1211.1104 | Kelly-Windows-v2 `af3f8b0` |
| Kelly.Revit.Logic | 4.26.1211.1104 (2024, 2025, 2026), pins Kelly.Windows 2.26.1211.1104 | Kelly-Revit-Logic-v4 `b96b327` |
| Kelly.Revit (add-in) | 4.26.1211.1104, pins Kelly.Revit.Logic 4.26.1211.1104 | Kelly-Revit-v4 `4ddc85f` |

- **Installed** in Revit 2024, 2025 and 2026, with Revit closed.
  - Each year's `Kelly Tools For Revit 4.addin` manifest is active.
  - The installed `Kelly.Revit.dll`, `Kelly.Revit.Logic.dll`, `Kelly.Windows.dll` and `Kelly.Windows.Data.dll` carry 26.1211.1104.
  - `Kelly.Windows.Data.Csv.dll` is 1.26.1203.1258, as expected.
- **Tests:** the unit tests ran on the same code just before the build. Per the build-and-repin rule they were not run again on the packages.
- **Not pushed.**

## Still to check by hand

- **Brand colors:** open a few tool windows in Revit (Layout Point Export, Spool Manager, a check dialog) and check that each opens and the check columns are readable. A missing resource would show up as an error when its window opens.
