# Kelly Tools For Revit v4: rerelease checklist

2026-12-15. This rerelease follows the release 4.26.1211.1104 of Friday 2026-12-11 (`2026-12-11 Release Readiness Check.md`). It adds the dark-mode ribbon icons ([KTR4-128](https://linear.app/jhkelly-ktr/issue/KTR4-128)), the power icon on the Module and Spool auto-assign buttons ([KTR4-129](https://linear.app/jhkelly-ktr/issue/KTR4-129)), icon-only Assigner buttons without the "|" text ([KTR4-130](https://linear.app/jhkelly-ktr/issue/KTR4-130), [KTR4-131](https://linear.app/jhkelly-ktr/issue/KTR4-131)), answers Adam Fuller's release feedback on the Kelly Tools tab icons ([KTR4-127](https://linear.app/jhkelly-ktr/issue/KTR4-127)), and keeps the data folder move of 2026-12-13 ([KTR4-126](https://linear.app/jhkelly-ktr/issue/KTR4-126)), as Chris decided on 2026-12-15.

**Linear release:** [4.26.1215.1200](https://linear.app/jhkelly-ktr/pipeline/kelly-tools-for-revit-4/release/42612151200-3f21149e8c62) in the pipeline "Kelly Tools For Revit 4" (Planned), holding KTR4-126 to KTR4-131. It has no layer package releases, because no package is rebuilt. If the build gets another version, rename the release to match on build day.

Adam's screenshot of the Kelly Tools tab shows Revit in its dark theme, with the icons near-invisible on the dark ribbon. So the dark-mode set of KTR4-128 is expected to answer KTR4-127 too; individual icons are redrawn only if Adam still names particular buttons on the rerelease build.

## What changes, and what does not

| Repository | Since Friday's release commit | Rebuild? |
|---|---|---|
| Kelly-Windows-Data-v2 (`bed1a56`) | `Quick-Backlog.md` deleted | No: package 2.26.1211.1104 stays |
| Kelly-Windows-v2 (`af3f8b0`) | `Quick-Backlog.md` deleted | No: package 2.26.1211.1104 stays |
| Kelly-Revit-Logic-v4 (`b96b327`) | `Quick-Backlog.md` deleted | No: package 4.26.1211.1104 stays |
| Kelly-Windows-Data-Csv, Kelly-Windows-Data-Json | Test commits on the Major Version 3 core | No: v4 pins Csv and Json 1.26.1203.1258 |
| Kelly-Revit-v4 (`4ddc85f`) | Installer for 4.26.1211.1104; [KTR4-126](https://linear.app/jhkelly-ktr/issue/KTR4-126) data in `V4\Data` and an installer that installs only the `V4` folder; [KTR4-128](https://linear.app/jhkelly-ktr/issue/KTR4-128) dark icons (`2aa038b`); [KTR4-129](https://linear.app/jhkelly-ktr/issue/KTR4-129) Module and Spool power icon (`20dc966`); [KTR4-130](https://linear.app/jhkelly-ktr/issue/KTR4-130) and [KTR4-131](https://linear.app/jhkelly-ktr/issue/KTR4-131) icon-only Assigner buttons (`1c2c87b`, `91150a4`); all pushed | **Yes, the only one** |

So the rerelease is a build of Kelly-Revit-v4 alone, still pinned to Kelly.Revit.Logic 4.26.1211.1104 and Kelly.Windows.Data.Csv 1.26.1203.1258. Nothing is reverted and no other repository is touched.

## 1. Before the build

- [x] [KTR4-128](https://linear.app/jhkelly-ktr/issue/KTR4-128) to [KTR4-131](https://linear.app/jhkelly-ktr/issue/KTR4-131) committed and pushed on Kelly-Revit-v4 `develop` (latest `91150a4`); each built in 2024, 2025 and 2026, and checked by hand in Revit 2025 on 2026-12-15.
- [ ] Kelly-Revit-v4 is clean and on `develop` (`git -C Kelly-Revit-v4 status`).
- [ ] `Directory.Packages.props` still pins Kelly.Revit.Logic 4.26.1211.1104 and Kelly.Windows.Data.Csv 1.26.1203.1258.
- [ ] Only Kelly-Revit-v4 has commits since Friday that touch `src` (the table above). Check again with `git -C <repository> diff --stat <release commit> HEAD -- src` in each v4 repository.

## 2. Data in the new folder

[KTR4-126](https://linear.app/jhkelly-ktr/issue/KTR4-126) makes the add-in read `C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data`. On 2026-12-15 this machine had no `V4` folder at all, so a build with this change finds no data.

- [x] SQL Data Exporter, Major Version choice 4, exports to `Kelly Tools For Revit\V4\Data` (on Chris's machine, 2026-12-15).
- [x] The folder holds the 24 data files and the manifest (Chris's machine, 2026-12-15).
- [ ] Every user machine gets `V4\Data` too: from the installer (section 4), or from an export. The old shared `Kelly Tools For Revit\Data` folder is no longer read.

## 3. Build and install for 2024, 2025 and 2026

- [ ] Revit 2024, 2025 and 2026 closed.
- [ ] Build Kelly-Revit-v4 in each year from scratch (`--no-incremental`, `-c 2024`, `-c 2025`, `-c 2026`), with one shared version: `-p:VersionCalculated=<v> -p:FileVersionCalculated=<v>`. The build installs into `Kelly Tools For Revit\V4\<year>` and makes `Kelly Tools For Revit 4.addin` the active manifest.
- [ ] No build errors; warnings no more than at Friday's release (Telerik TKL002, TKL004, TKL101).
- [ ] The installed `Kelly.Revit.dll` carries the new version in each year; `Kelly.Revit.Logic.dll` is still 4.26.1211.1104 and `Kelly.Windows.Data.Csv.dll` is still 1.26.1203.1258.
- [ ] Changelog heading stamped with the build version; the hands-on checks file names the build.

## 4. Installer (.msi)

The InstallShield project changed after Friday ([KTR4-126](https://linear.app/jhkelly-ktr/issue/KTR4-126)) and has not been built since.

- [ ] Open `.build/Kelly-Tools-For-Revit V4.ise` in InstallShield Express.
- [ ] Product version set to the build version. A higher version than 4.26.1211.1104 lets the new .msi upgrade Friday's install.
- [ ] The dynamic link takes `Kelly Tools For Revit\V4` (the year folders and `V4\Data`), and the manifest link takes `Kelly Tools For Revit 4.addin` from each year's `Addins` folder.
- [ ] Build the .msi; copy it to `archives` beside the 4.26.1211.1104 .msi.
- [ ] Install it on a test machine that has Friday's release:
  - [ ] it upgrades rather than installing a second copy (one entry in Apps and features);
  - [ ] it installs `V4\2024`, `V4\2025`, `V4\2026` and `V4\Data`, and leaves `V5` alone;
  - [ ] Friday's files in the old place (`Kelly Tools For Revit\<year>` and `Kelly Tools For Revit\Data`) are removed or no longer used, and the active manifest points into `V4\<year>`.

## 5. Hands-on checks in Revit

The full list from Friday (`2026-12-09 Hands-On Release Checks.md`) passed on the same lower-layer packages, so only what changed is checked again.

- [ ] **Startup, each year:** no Kelly error dialog. The log has "Data loaded from C:\Program Files\JH Kelly\Kelly Tools For Revit\V4\Data: 24 files …" (read the log; a failed service still reports success at startup, [KTR4-114](https://linear.app/jhkelly-ktr/issue/KTR4-114)).
- [ ] **Light theme:** every Kelly button shows its normal icon, as on Friday.
- [ ] **Dark theme** (View, User Interface, Theme: Dark): every Kelly button shows its light dark-mode icon. Grey reads as off-white, green as light green, red as coral.
- [ ] **Theme switch while Revit is open:** switching dark to light and back swaps every Kelly icon at once, with no restart.
- [ ] **Power buttons** (the on/off icons of the auto tools): turn one off and on in dark theme; it keeps the dark-mode look.
- [ ] **16-pixel icons:** buttons in stacks and pull-downs are readable in dark theme too.
- [ ] **Assigner panel:** the Module and Spool auto-assign buttons show the power icon, greyed out; the small icon-only buttons show their icon with no "|" after it.
- [ ] Reload Data reads `V4\Data`.
- [ ] Exit Revit with no unrecoverable error, in each year.

## 6. Linear and wrap-up

- [ ] [KTR4-126](https://linear.app/jhkelly-ktr/issue/KTR4-126) closed as Done with the build version and the checks that passed. [KTR4-128](https://linear.app/jhkelly-ktr/issue/KTR4-128) to [KTR4-131](https://linear.app/jhkelly-ktr/issue/KTR4-131) are already Done (checked in Revit 2025 on 2026-12-15); add the build version to them in a comment.
- [ ] **Adam Fuller** looks at the Kelly Tools tab on the rerelease build, in his dark theme. When he is satisfied, close [KTR4-127](https://linear.app/jhkelly-ktr/issue/KTR4-127) as Done; if he names buttons that are still hard to read, redraw those under KTR4-127 before the release goes out.
- [ ] The release notes for the v4 app tab and the repository tab updated.
- [ ] Kelly-Revit-v4's build commit (Changelog stamped, installer) committed; pushed by Chris.
