# linear-release-create: Kelly facts

- Pipelines, one per major version, both scheduled and production, each generating release notes and rolling unfinished issues over on completion; stages Planned, In Progress (started), Released (completed), Canceled. Check the linked teams with `list_release_pipelines` and `includeTeams`. The Linear connector cannot create a pipeline.
  - "Kelly Tools For Revit 5" (slug `202607mmdd`): every Major Version 5 team (KTR5, KTRL5, KTRUI, KD, KW3, KWD3) and the format-library teams KWDC, KWDJ, KWDE, KWDSS, KWDSL. Its canceled releases include the first Major Version 4 copies, re-created in the Major Version 4 pipeline on 2026-12-14 (a release cannot change pipeline).
  - "Kelly Tools For Revit 4" (slug `kelly-tools-for-revit-4`, made 2026-12-14): KTR4, KTRL4, KW2, KWD2.
- Built packages: `C:\Repo\NugetPackages`, file names `<Package>.<configuration>.<version>.nupkg` (`Kelly.Windows.Net481.2.26.1211.1104.nupkg`, `Kelly.Revit.Logic.2026.4.26.1211.1104.nupkg`). The minutes drop a leading zero (`0926` → `926`). The add-in is not a package: its build version is in the user's words, the `.msi` in `C:\repo\jhkweb\archives` or the latest Changelog heading of Kelly-Revit-v<n>.
- Time zone: the version stamp `yy.MMdd.HHmm` is Pacific time.

## Teams and release names

| Major Version | Team | Release name | Version field |
|---|---|---|---|
| 4 | KTR4 (the add-in) | `<build>` (`4.26.1211.1104`) | `<build>` |
| 4 | KTRL4 | `Kelly.Revit.Logic <version>` | `Kelly.Revit.Logic <version>` (its number equals the build's) |
| 4 | KW2 | `Kelly.Windows <version>` | `<version>` (`2.26.…`) |
| 4 | KWD2 | `Kelly.Windows.Data <version>` | `<version>` |
| 5 | KTR5 (the add-in, and lower v5 layers when an issue names them) | `<build>` (`5.26.…`) | `<build>` |
| 5 | KTRUI | `Kelly.Revit.UI <version>` | `Kelly.Revit.UI <version>` |
| 5 | KTRL5 | `Kelly.Revit.Logic <version>` | `Kelly.Revit.Logic <version>` |
| 5 | KD | `Kelly.Domain <version>` | `<version>` (`1.26.…`) |
| 5 | KW3 | `Kelly.Windows <version>` | `<version>` (`3.26.…`) |
| 5 | KWD3 | `Kelly.Windows.Data <version>` | `<version>` |
| both | KWDC, KWDJ, KWDSL, KWDSS, KWDE | `Kelly.Windows.Data.<Format> <version>` | `Kelly.Windows.Data.<Format> <version>` |

- A format library team gets a release only when the build pins a newer version of its package than the previous build did (Kelly-Revit-v5 pins `Kelly.Windows.Data.Csv`; the v4 layers pin the format libraries through Kelly-Windows-Data-v2).
- Earlier releases (before 2026-12-11) were named by build alone (`26.10.16`, `4.26.1026.1106`); `4.26.1026.1106` holds KTR5 issues. The first per-team releases are those of v4 build 4.26.1211.1104.
- Name Kelly Tools For Revit only in the descriptions of KTR4 and KTR5 releases; a layer release names its package and repository.
- Major Version 5 releases are created ahead of the build, in the Planned stage, with `.nnnn` in place of the time stamp (`5.27.0115.nnnn`, `Kelly.Revit.Logic 5.27.0115.nnnn`, ...; Kelly.Windows and Kelly.Windows.Data carry the package name in the version too, since both are `3.…`), and hold every open and Done issue of their team that no Released release holds (`LINEAR-KTR.md`, Release). On build day, update each one (`save_release` with `id`) instead of creating another: set the real `name` and `version`, add the issues still missing, then mark it Released; the pipeline rolls the open issues over. Then create the next set of Planned releases.
