# Review of the InstallShield Express installer projects, 2026-12-15

Scope: `Kelly-Revit-v5\.build\Kelly-Tools-For-Revit V5.ise` with `installer\build-installers.sh` and the Windows Sandbox test; `Kelly-Revit-v4\.build\Kelly-Tools-For-Revit V4.ise` (report only); `Virtual-Construction-Data-Manager\installer\VirtualConstructionDataManager.ise` with `scripts\build-installer.sh`.

Method: read only. Nothing was built, installed or changed. Besides the project files and scripts I read what the last build left on disk: the InstallShield build log and build report in `.build\Kelly-Tools-For-Revit V5.build\Express\SingleImage`, the staged files in `installer\Staging`, and the text strings inside the built `.msi` files (component identifiers, template summary). Anything that depends on what `msiexec` or `IsCmdBld` does at run time is marked **to verify** with the test that settles it.

Not repeated here: the items listed as done or filed ([KTR5-5061](https://linear.app/jhkelly-ktr/issue/KTR5-5061), [VCDM-114](https://linear.app/jhkelly-ktr/issue/VCDM-114), [KTR5-4835](https://linear.app/jhkelly-ktr/issue/KTR5-4835), [KTR5-4834](https://linear.app/jhkelly-ktr/issue/KTR5-4834)) and the known v4 issues. Finding 8 concerns [KTR5-4834](https://linear.app/jhkelly-ktr/issue/KTR5-4834) only where the test as written cannot run.

Checked and found sound (no finding): the built v5 and Virtual Construction Data Manager packages are 64-bit (`x64;1033` in the package, although the project says `Intel;1033`); `RemoveExistingProducts` runs early (sequence 1501, before `InstallInitialize` 1502) in all three projects, so an upgrade removes the old build completely before installing; the v5 dialog flow goes from Welcome straight to the install with no folder or per-user choice; the dynamic links produce one component per file with identifiers that are the same in every build (compared across the 1302 and 1330 Detailer builds and the Lead Detailer build); a role's module DLLs have no dependencies missing from the host output; the staged `.addin` manifests point at `C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\<year>\Kelly.Revit.dll`, which is where the package installs.

## Ranked summary

| # | Category | Project | Finding | Effort | Status |
|---|---|---|---|---|---|
| 1 | Stronger | v5 (and v4, report only) | Every `IsCmdBld` run copies the built package into the shared OneDrive release folder | 1 | Confirmed in the build log |
| 2 | Stronger | v5 | The Third Party Detailer package ships the full `Project.csv` (2,686 projects with client, address, file paths) | 4 | Confirmed in staging; whether intended is the maintainer's decision |
| 3 | Better | v5, v4 (report only) | Uninstalling v5 leaves v4 disabled; installing v4 after v5 leaves both manifests active | 2 | Part confirmed in tables, part to verify |
| 4 | Better | v5, Virtual Construction Data Manager | Installing while Revit is open: Restart Manager is set to close and restart applications | 1 | To verify |
| 5 | Better | v5 | An upgrade replaces `V5\Data` with whatever was on the build machine; nothing checks that the data is current or matches `manifest.json` | 2 | Confirmed in script |
| 6 | Stronger | v5 | The build script does not check what it packaged (versions, role contents, stale files, the Third Party blanking) and keeps no record of a release | 2 | Confirmed in script and build report |
| 7 | Stronger | v5 | Two v5 components carry the same ComponentId as two v4 components | 1 | Confirmed in project and packages; effect to verify |
| 8 | Better | v5 | The Windows Sandbox test cannot start (its results folder does not exist) and gives no pass or fail | 2 | Folder confirmed missing; Sandbox behaviour to verify |
| 9 | Faster | v5 | 45% of the DLL bytes in each package are byte-identical copies across Revit years; the data is repeated in all four packages | 2 to 4 | Measured |
| 10 | Faster | v5 | Build time: four serial `IsCmdBld` runs, the test project and the Developer module built four times, the OneDrive copy | 2 | Confirmed in script; gain to verify |
| 11 | Better | Virtual Construction Data Manager | Welcome leads to a Custom Setup dialog with placeholder text and a changeable folder | 1 | Confirmed in tables |
| 12 | Stronger | v5, Virtual Construction Data Manager | The two build scripts duplicate the stamping and `IsCmdBld` logic | 2 | Confirmed |
| 13 | Stronger | v5 | Housekeeping that hides a risk: a stale WiX "ThirdParty" package and old output folders sit beside the real ones | 1 | Confirmed |
| 14 | Stronger | v4: report only | The v4 manifest link packages from the build machine's live Revit Addins folder | – | Confirmed in table |

## Findings

### 1. Every build publishes to the shared release folder (Stronger; v5, and v4: report only)

**Where.** `Kelly-Tools-For-Revit V5.ise`, table `ISRelease`, row `SingleImage`, column `MediaLocation`:

```
<row><td>SingleImage</td><td>Express</td>...<td>C:\Users\childebran\OneDrive - JH Kelly, LLC\VCS Department-Kelly Tools For Revit - Documents\Releases\Revit 2024-2026</td>...
```

The build log of the last run (`.build\Kelly-Tools-For-Revit V5.build\Express\SingleImage\LogFiles\12-15-2026 01-16-21 PM.txt`) shows it happening:

```
Distribution started on 15-Dec-2026, 13:16:37 PM
Copying files from '...\DiskImages\DISK1' --> 'C:\Users\childebran\OneDrive - JH Kelly, LLC\VCS Department-Kelly Tools For Revit - Documents\Releases\Revit 2024-2026'
Distribution completed.
```

The row was inherited from the v4 project (the same value is in `Kelly-Tools-For-Revit V4.ise` line 2532). The Virtual Construction Data Manager project has the default `MediaLocation` and does not distribute.

**What happens.** Each of the four role builds, including trial builds and `--role` test builds, lands in the team's synchronised release library the moment it is built: unsigned, untested, in a folder named "Revit 2024-2026" that holds the v4 releases, under InstallShield's own file name (`Kelly Tools For Revit 5 (Detailer) - 5.26.1215.1330.msi`), not the script's. Anyone with access to the library can install a build that was never meant to leave the build machine; the Lead Detailer and Content Creator packages, and the non-blanked `manifest.json`, go there too. The folder holds no v5 package now and was modified at 13:24, eight minutes after the last build, so they appear to have been removed by hand; the setting is still in the project.

**Fix.** In the v5 project set the `SingleImage` row's `MediaLocation` back to the default text `MediaLocation` (as in the `Debug` row and in the Virtual Construction Data Manager project), or in InstallShield clear "Copy to folder" / distribution for the release. Add one line to `build-installers.sh` that fails when the build copy still names a distribution folder: `! grep -q 'OneDrive' "$build_project"`. Publishing a release stays a deliberate copy from `installer/bin`.

**Effort** 1. **Risk** none to the package; the maintainer must copy releases by hand afterwards (which is the point).

**v4: report only.** The v4 project has the same row, so every v4 build also publishes itself.

### 2. The Third Party Detailer package ships the whole project list (Stronger; v5)

**Where.** `build-installers.sh` line 117 copies every data file for every role: `cp "$data_folder"/*.csv "$data_folder/manifest.json" "$staging/V5/Data/"`. Only `manifest.json` is treated for the Third Party role (lines 118 to 125). The staged `Project.csv` has 2,686 data rows and this header:

```
Address,Architect,BuildingName,ClientName,FabricationConfigurationId,FilePath,FileStore,GeneralContractor,Id,IsActive,IsBimLite,IssueDate,MarketSector,Name,NameAbbreviation,NameInternal,Number,NumberInternal,...
```

**What happens.** A contractor outside JH Kelly who installs the Third Party Detailer package receives, readable in `C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\Data\Project.csv`, every JH Kelly project with its client, architect, general contractor, address, internal number and name, and the `FilePath` and `FileStore` columns (internal server and share names, the very thing the `manifest.json` blanking was written to keep in). The blanking of the export origin protects seven manifest keys while the data beside it says more. Also in every package, the Third Party one included: `ARPCONTACT` is the maintainer's name and `ARPHELPTELEPHONE` a phone number (strings `ID_STRING3`, `ID_STRING4`), shown in Programs and Features.

**Fix.** Decide what a third party may see, then make the Third Party staging step produce it: either an export of its own from SQL Data Exporter (a Third Party profile that leaves out or filters `Project.csv`, `ProjectToSystem.csv` and any other internal file), passed with `--data`, or a filter step in the script that keeps only the allowed projects and blanks `FilePath`, `FileStore` and the internal columns. Either way `manifest.json` must carry the new `Rows` and `Sha256` of each changed file, because the data load checks them; an export profile does that for free, a script filter must recompute them. Until that is decided, do not hand the Third Party package to anyone outside. Set `ARPCONTACT` to a team mailbox or role.

**Effort** 4 (export profile and the add-in's tolerance of a short project list), 1 for the contact strings. **Risk** the add-in may expect every project row; to verify by loading a filtered data folder in Revit.

### 3. Switching between v4 and v5 with the packages leaves no add-in, or two (Better; v5, and v4: report only)

**Where.** v5 `MoveFile` table, eight rows such as

```
<row><td>DisableV4Manifest2024</td><td>ISX_DEFAULTCOMPONENT6</td><td>Kelly Tools For Revit 4.addin</td><td>KTR4AD~1.X|Kelly Tools For Revit 4.addin.x</td><td>_024</td><td>_024</td><td>1</td></row>
```

and nothing that reverses them; the v4 project's `MoveFile` and `RemoveFile` tables are empty.

**What happens.**

- *Uninstall v5 to go back to v4.* Windows Installer moves files only on install. After the uninstall the v4 manifests are still `.addin.x`, the v5 ones are gone, and Revit starts with no Kelly Tools For Revit at all. The README says so ("Uninstalling does not rename them back; reinstalling v4 makes it active again"), but the person uninstalling does not read the README.
- *Install or repair v4 while v5 is installed (v4: report only).* The v4 package puts `Kelly Tools For Revit 4.addin` back and does nothing about `Kelly Tools For Revit 5.addin`. Both are then active in 2024 to 2026, with the same AddInId, ribbon tabs and assembly names, which is the state `AddinInstall.Build.targets` exists to prevent. **To verify** what Revit shows (expected: a duplicate add-in error at startup and one version failing to load).
- *A `.addin.x` already present.* When `Kelly Tools For Revit 4.addin.x` exists from an earlier switch, the move has to overwrite it. **To verify** in the Sandbox test, which already sets this up for 2026: after step 1 there must be exactly one `Kelly Tools For Revit 4.addin.x` and no `Kelly Tools For Revit 4.addin` in 2026.

**Fix.** Within the constraints (v4 project frozen, no scripting host worth depending on):

1. Tell the person at the moment it matters: put the consequence in the v5 package's uninstall confirmation text (`ReadyToRemove` dialog string) and in the release notes: "Kelly Tools For Revit 4 stays disabled; repair it from Apps and Features to turn it back on."
2. Ship a small batch file with v5, `V5\Switch Kelly Tools For Revit Version.cmd` (plain `ren` commands per year, the same rule as `DisableOtherAddinManifests`), so support has one thing to point at for both directions, including "v4 installed after v5".
3. Add both cases to `Run-InstallTest.cmd` as snapshots (after the uninstall step; and a step that recreates `Kelly Tools For Revit 4.addin` while v5 is installed), so the behaviour is recorded per build.

**Effort** 2. **Risk** low; item 2 writes under `C:\ProgramData\Autodesk\Revit\Addins`, where the batch file needs the same rights the user already needs to switch by hand.

### 4. Installing while Revit is open (Better; v5 and Virtual Construction Data Manager)

**Where.** Both projects, `Property` table: `<row><td>RestartManagerOption</td><td>CloseRestart</td><td/></row>`; no `MSIRESTARTMANAGERCONTROL` row. v5 has no launch condition about Revit (`LaunchCondition` holds only the operating system row).

**What happens.** With Revit running, the add-in's DLLs in `V5\<year>` are loaded and locked. Because the old build is removed first, the upgrade has to delete locked files. **To verify**, on a machine with Revit open and a model with unsaved changes:

- with the wizard: whether the "files in use" dialog offers to close Revit, and what happens to the unsaved model when the user accepts;
- silent (`/qn`, how a deployment tool installs): expected exit code 3010 with the old DLLs staying until a restart and the new ones swapped in at boot, so Revit keeps running the old build with new data and a new manifest until the machine restarts.

Either outcome is a support call; the first can cost a user unsaved work.

**Fix.** Add `MSIRESTARTMANAGERCONTROL` = `DisableShutdown` to the v5 `Property` table (Restart Manager still detects the lock, but never closes Revit; the user gets Retry/Ignore) and say "Close Revit first" on the Welcome dialog text. For silent deployment, state in the release notes that exit code 3010 means "restart before using Revit". Virtual Construction Data Manager can keep `CloseRestart` (a WPF application that closes cleanly), but confirm it does not lose unsaved edits.

**Effort** 1. **Risk** low; changes only what the installer offers when files are locked.

### 5. An upgrade can put older data on a user's machine, and nothing checks the data that is packaged (Better; v5)

**Where.** `build-installers.sh` line 38: `data_folder='/c/Program Files/JH Kelly/Kelly Tools For Revit/V5/Data'`; lines 61 and 62 check only that `Configuration.csv` and `manifest.json` exist. The staged `manifest.json` carries `ExportedUtc`, and for each of the 24 files `Rows` and `Sha256`.

**What happens.**

- The default source is the build machine's own installed data folder, which is whatever the last install, test or export left there. A package built from it can carry data older than what users already have. The upgrade removes the old product (and its data files) first and then installs the package's copy, so users silently go back to the older data. Users also hold Modify on `V5\Data`, so a file changed there after install is likewise replaced or removed by the next upgrade or uninstall.
- Nothing compares the staged files with `manifest.json`. A data folder with one file replaced by hand, or a v4 data folder passed with `--data`, is packaged without complaint and fails only in Revit, on every user's machine, when the data load checks the hashes.

**Fix.** In the script, before staging: (1) verify each file named in `manifest.json` exists and its SHA-256 (`sha256sum`) equals the manifest's value, and stop otherwise; (2) print `ExportedUtc` and the manifest's schema version beside the version being built, and stop when the export is older than a set number of days unless `--allow-old-data` is passed; (3) for a release, require `--data` to be given explicitly (keep the Program Files default only with `--no-build` trial runs). In the README say plainly that an upgrade replaces `V5\Data`.

**Effort** 2. **Risk** none to the package.

### 6. The build script does not verify what it packaged (Stronger; v5)

Evidence and fixes, each a few lines of Bash:

- **Version mismatch goes unnoticed.** The build report of the last package says `ProductVersion="5.26.1215.1330"` while the file inside is `Version="5.26.1215.1302">Kelly.Revit.dll`. With `--no-build --version <v>` the package and the manifest's `<ProductVersion>` claim a version the DLLs are not. With `--no-build` alone only `Kelly.Revit.dll` for each year is checked to exist (line 94), so module DLLs from another build can be mixed in. *Fix:* after staging, read the file version of every `Kelly.Revit*.dll` (the Python helper already in the script) and stop unless all equal `$version`; allow `--version` with `--no-build` only when it equals that version.
- **Wildcard copy from a folder that is never cleaned.** Line 110: `cp "$(host_output "$year")"/*.dll`. A dependency removed from the project stays in `src/bin/Release/<year>/...` and keeps shipping. *Fix:* take the list from `Kelly.Revit.deps.json` where there is one, or delete the Release output before the build step, or compare the staged file list with a checked-in list per year and stop on a difference (this also makes an added dependency a visible, reviewed change).
- **Role contents are not asserted.** Nothing checks that the Detailer and Third Party Detailer packages hold no `Kelly.Revit.Trade.Manager.dll`, `Kelly.Revit.Trade.Contenter.dll` or `Kelly.Revit.Trade.Developer.dll`. *Fix:* after `IsCmdBld`, read the build report (`Express/SingleImage/Reports/*.xml`, plain XML with one `<File>` element per file) and stop unless its `Kelly.Revit.Trade.*` set equals the role's modules times four years, and unless the log ends with `0 error(s), 0 warning(s)`.
- **The Third Party check covers three of the seven blanked keys.** Line 122 blanks `Server|GeneralDatabase|ContentDatabase|ExportedBy|MachineName|Database|Source`; line 124 checks only `Server|ExportedBy|MachineName`. *Fix:* use the same key list in the check.
- **`--version` is not validated.** Windows Installer limits the fields to 255.255.65535 and ignores the fourth; a typo is stamped into the project as is. *Fix:* match `^5\.[0-9]{1,3}\.[0-9]{1,5}\.[0-9]{1,5}$` and the limits.
- **No record of a release.** Each run draws a new ProductCode (line 127) and it is kept nowhere, so later nobody can say which ProductCode a given `.msi` has (needed for `msiexec /x {code}` in a deployment tool) or whether a file was altered. *Fix:* write `installer/bin/Kelly Tools For Revit 5 <version>.release.txt` with, per role, the file name, ProductCode, SHA-256, the data's `ExportedUtc` and the commit.
- **Same-day order is not enforced** (by design, noted so it is a choice): because only three version fields are compared, an older build of the same day replaces a newer one without the downgrade message. The release record above is what tells them apart.

**Effort** 2 for all. **Risk** none to the package; the checks can stop a build that used to pass.

### 7. Two v5 components share their ComponentId with v4 (Stronger; v5)

**Where.** v5 `Component` table:

```
<row><td>ISX_DEFAULTCOMPONENT24</td><td>{0A49449E-B0A6-49A1-9E08-369944FD85AD}</td><td>V5</td>...
<row><td>ISX_DEFAULTCOMPONENT6</td><td>{D11E4A7E-164B-43FB-A8B0-16F30DF30139}</td><td>ADDINS</td>...
```

v4 `Component` table has the same two identifiers on its `ISX_DEFAULTCOMPONENT24` (directory `V4`) and `ISX_DEFAULTCOMPONENT6` (directory `ADDINS`). Both identifiers are in the built v5 packages and in the released `Kelly Tools For Revit 2024-2026 (Version 4) - 4.26.1215.1055.msi`. No other identifier is shared (the per-file components differ).

**What happens.** Windows Installer counts a component by its identifier across products, so with v4 and v5 side by side these two components each have two owners with different contents. Today both are nearly empty (directory key paths; the files hang on generated per-file components), so the visible effect is probably nil. But `ISX_DEFAULTCOMPONENT6` is the component every `MoveFile` and `RemoveFile` row in v5 hangs on, and anything later attached to either component that acts on uninstall (a `RemoveFile` row to tidy up, a registry value, a file in the root of `V5`) is skipped while the other major version is installed. **To verify:** with the v4 package installed, install and uninstall v5 with `/l*v` and read the log for these two components ("disallowing uninstallation of component ... since another client exists").

**Fix.** Give the two v5 components new identifiers in the v5 project (two GUIDs changed in the XML). Safe at any time because every v5 upgrade removes the old build first.

**Effort** 1. **Risk** low.

### 8. The Windows Sandbox test cannot start and does not judge its result (Better; v5)

**Where.** `InstallTest.wsb` maps `<HostFolder>C:\repo\jhkweb\Kelly-Revit-v5\installer\test\results</HostFolder>`. That folder does not exist: `installer\test` holds only `InstallTest.wsb` and `Run-InstallTest.cmd`, and `git ls-files installer/test` lists no `results/.gitkeep`, although `.gitignore` line 32 excepts one (`!installer/test/results/.gitkeep`).

**What happens.** **To verify** once Windows Sandbox is enabled: Sandbox refuses a configuration whose mapped host folder is missing, so the first run fails before the test begins. Beyond that, the test as written:

- records exit codes in `00-exit-codes.txt` but never compares them or the snapshots with what is expected, so a person has to read five listings to know whether it passed;
- runs `msiexec /i "C:\Kit\msi\"` when `installer\bin` holds only one Detailer build (`DET2` empty), which fails with a confusing code instead of saying "second build missing";
- does not record the permissions on `V5\Data` (the one security claim of the package: Users Modify there and nowhere else), nor the Third Party Detailer package, nor Content Creator;
- does not cover finding 3 (v4 manifest state after uninstall, v4 put back while v5 is installed) or a locked file (finding 4).

**Fix.** Commit `installer/test/results/.gitkeep`. In `Run-InstallTest.cmd`: stop with a clear message when a needed package is missing; add `icacls "%PF%\Kelly Tools For Revit\V5\Data"` and `icacls "%PF%\Kelly Tools For Revit\V5\2024"` to the snapshot; after each step assert with `if exist` / `if not exist` the handful of facts that matter (per year: `Kelly Tools For Revit 5.addin` present, `Kelly Tools For Revit 4.addin` absent and `.addin.x` present; after the switch to Lead Detailer `Kelly.Revit.Trade.Manager.dll` present; after a switch back to Detailer absent; after uninstall `V5\2024` gone and exactly zero matching entries under the Uninstall key) and write `PASS` or `FAIL <what>` lines to one `00-result.txt`; add a Third Party step that greps the installed `manifest.json` for a non-empty `"Server"`. A locked-file step is possible without Revit: hold a DLL open with `start /b cmd /c "pause < "...\Kelly.Revit.dll""`-style redirection before the upgrade and record the exit code.

**Effort** 2. **Risk** none.

### 9. Package size: the same bytes many times (Faster; v5)

**Measured in `installer\Staging` (Detailer):** 145 MB raw, 40 MB as a package. Of the 104.7 MB of DLLs, 47.5 MB are files byte-identical to a file of the same name in another year folder (25 files; for example `Telerik.Windows.Controls.dll`, 10.7 MB, is the same file in 2025, 2026 and 2027). The data folder is 45 MB raw (`Product.csv` 15.9 MB, `CustomDataUpdater.csv` and `FabricationPartCustomData.csv` 11.2 MB each) and is the same in all four role packages apart from one `manifest.json`. A leftover WiX build of 2026-12-14 in `installer\obj\Debug` is 16.6 MB; its content may not be the same, so treat it as a hint, not a comparison: WiX stores identical files once, InstallShield Express stores each copy.

**What it costs.** 160 MB for a release of four packages, a download and install of 40 MB where roughly half would do, and build time spent compressing the same files up to twelve times (three duplicate years times four roles).

**Fix, smallest first.**

1. **To verify:** the compression setting of the `SingleImage` release in InstallShield (Releases view, Build tab). If it is not the strongest setting offered, change it and compare the size of one role build. Effort 1.
2. `CustomDataUpdater.csv` and `FabricationPartCustomData.csv` differ by 6 bytes in size. **To verify** whether both are needed by the add-in or one is a renamed export of the other; if one is redundant, drop it from the export (a change to the data files, which also affects v4 if it reads the same export). Effort 2.
3. The structural answers are the redesign options at the end (data in its own package; one internal package with features).

**Risk** low for 1; 2 touches the data contract.

### 10. Build time (Faster; v5)

**Where.** `build-installers.sh` lines 87 to 91 build `Kelly.Revit.slnx` once per year; the solution includes `test/Tests.Revit/Core.Tests.csproj` and `modules/Trade.Developer`, neither of which ships. Lines 105 to 145 run `IsCmdBld` four times in sequence against one shared `installer/Staging` and one build copy; with 60 to 90 seconds each that is 4 to 6 of the 8 minutes. Each run also copies 40 MB to OneDrive (finding 1).

**Fix.**

1. Remove the distribution copy (finding 1).
2. Build only what ships: `dotnet build` the host project and the five shipping module projects (or a solution filter file `Kelly.Revit.Installer.slnf`) instead of the whole solution.
3. Run the four `IsCmdBld` builds side by side: give each role its own staging folder (`installer/Staging/<Role>/V5`, `.../Addins`) and its own build copy (`Kelly-Tools-For-Revit V5.<Role>.build.ise`), and let the stamping `sed` also rewrite the two `ISDynamicFile` source folders (`\installer\Staging\V5` to `\installer\Staging\<Role>\V5`); start the four as background jobs and `wait` on each, failing if any fails. **To verify:** that the InstallShield 2026 licence allows concurrent `IsCmdBld` processes, and the gain on this machine (compression is processor bound; expect well under four times).
4. Skip what did not change: the three internal roles differ by one or two small DLLs, so option A at the end removes two of the four runs altogether.

**Effort** 2. **Risk** low; item 3 changes the staging layout the README describes and the `.gitignore` entries.

### 11. Virtual Construction Data Manager: a Custom Setup dialog nobody needs (Better)

**Where.** `VirtualConstructionDataManager.ise`, `ControlEvent`: `<row><td>InstallWelcome</td><td>Next</td><td>NewDialog</td><td>CustomSetup</td><td>1</td><td>1</td></row>`; `Feature`: `<row><td>AlwaysInstall</td><td/><td>##DN_AlwaysInstall##</td><td>Enter the description for this feature here.</td>...`.

**What happens.** After Welcome the user gets a feature tree with one feature, "Always Install", described as "Enter the description for this feature here.", and a button to change the install folder. Nothing there is a real choice, and a changed folder moves the application away from where support and the build's own install step (`ApplicationInstallDirectory`) expect it.

**Fix.** Make the Welcome dialog's Next button end the dialog as the v5 project does (`<td>InstallWelcome</td><td>Next</td><td>EndDialog</td><td>Return</td><td>OutOfDiskSpace &lt;&gt; 1</td>`) or turn the Custom Setup dialog off in InstallShield's Dialogs view; give the feature a real description. The v4 project has the same placeholder description (v4: report only; its Welcome already skips the dialog).

**Effort** 1. **Risk** none.

### 12. Two scripts, one procedure (Stronger; v5 and Virtual Construction Data Manager)

**Where.** `build-installers.sh` lines 127 to 143 and `build-installer.sh` lines 19 and 39 to 53 are the same steps: draw a ProductCode, stamp rows with `sed`, check with `grep`, remove the build folder, run `IsCmdBld -r SingleImage -x`, find the package. The checks proposed in findings 1 and 6 (no distribution folder, log ends with zero errors and warnings, release record with ProductCode and SHA-256) would have to be written twice.

**Fix.** One sourced file in BuildConfigs, for example `BuildConfigs/installshield/build-installshield-package.sh` with a function taking the project, the output name and the properties to stamp; both scripts call it. BuildConfigs may not name the application, and this function would not.

**Effort** 2. **Risk** low; both scripts must be re-run once to confirm identical output.

### 13. Leftovers that could be mistaken for the real thing (Stronger; v5)

- `installer\obj\Debug\Kelly Tools For Revit 5 - ThirdParty 5.26.1214.1214.msi` (16.6 MB, built by the deleted WiX project) and the `KellyToolsForRevit.Installer.wixproj.*` files beside it. It has a release-looking name and a role name that no longer exists. Delete `installer\obj` apart from `Manifests`.
- `.build\Kelly-Tools-For-Revit` and `.build\Kelly-Tools-For-Revit_Develop` (InstallShield output folders of the project's earlier names) and the tracked `.build\Clearwater-steel2_Orig.jpg`, which no `Binary` row uses.
- README, "Upgrades and role switches": "The three roles share the project's UpgradeCode"; there are four.
- The root `Directory.Build.targets` still explains a `.wixproj` exception for `Kelly-Revit-v5\installer` (lines 12 and 17); the WiX project is gone.

**Effort** 1. **Risk** none.

### 14. v4: report only

Not in the list of known v4 issues:

- **The manifest link reads the build machine's live Addins folder.** `ISDynamicFile`: `<row><td>ISX_DEFAULTCOMPONENT6</td><td>C:\ProgramData\Autodesk\Revit\Addins</td><td>4</td><td>Kelly Tools For Revit 4.addin</td><td/><td>10</td></row>`. The package contains a year's manifest only if `Kelly Tools For Revit 4.addin` is active in that year on the build machine at build time. Build while v5 is active in a year (its v4 manifest is then `.addin.x`) and the v4 package ships without that year, with no warning. Check the build report for three `.addin` files before releasing a v4 build.
- **Distribution to OneDrive on every build** (finding 1).
- **No handling of the v5 manifest** (finding 3) and the **shared ComponentIds** (finding 7; fixed on the v5 side).
- **Placeholder feature description** "Enter the description for this feature here." (finding 11).

## Larger redesign options

**A. One internal package with a feature per module, plus the Third Party package.** Make Tools/Pipe/Duct the base feature and Manage and Content two optional features, each with its own dynamic link (`Staging/Modules/Manager/<year>`, `Staging/Modules/Contenter/<year>`); the role becomes a choice at install (`ADDLOCAL` on the command line for deployment, or the Setup Type dialog for people). Third Party stays its own package because it must not contain the internal modules or data at all.
*Gain:* two `IsCmdBld` runs instead of four, about half the release size, a role change through Change in Apps and Features without a new package, one thing to sign and test. *Cost:* Programs and Features no longer shows the role in the product name; anyone with install rights can pick any internal role (today that takes getting the other file, so this is not a real loss of control); the script's role matrix moves into the project's features; Express offers three setup types, so the dialog wording needs care. Effort 4.

**B. The data files in their own package.** A "Kelly Tools For Revit 5 Data" package (own UpgradeCode, installs only `V5\Data` and its permissions) and add-in packages without data.
*Gain:* add-in packages shrink by the data's share; data can be released on its own schedule without rebuilding or re-testing code; an add-in upgrade no longer touches data (finding 5); the Third Party data set (finding 2) becomes a second data package instead of a special case inside the build script. *Cost:* two installs for a new machine (a deployment tool handles that; a person may forget one); the add-in must give a clear message when data is missing or its schema version does not match; one more project and script to keep. Effort 4. This combines with A: three packages in total (internal add-in, Third Party add-in, data, plus a Third Party data variant).

**C. One copy of the shared dependencies for the Revit years on the same .NET.** Install the 25 identical files once (for example `V5\Shared\net8.0-windows`) and have the host resolve them from there.
*Gain:* about 47 MB less on disk and roughly a third less in the package. *Cost:* a change to how the add-in loads assemblies in every Revit year (resolve handler or load context), exactly the area where Revit add-ins conflict with each other and with Revit's own copies; it must be tested in each year; identical-today files stop being identical the day one year needs a different dependency version. The saving is real but the risk sits in the product, not the installer, so A and B are the better trades; listed for completeness.
