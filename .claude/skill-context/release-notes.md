# release-notes: jhkweb context

## Kelly Tools For Revit, Major Version 4

- Its four repositories are not checked out in `C:\repo\jhkweb`: read the Changelogs on GitHub (`jhkweb/<repository>`, branch `main`).
- Changelogs: `Kelly-Revit-v4/Changelog.md` (release builds have headings "Major Version 4 release build"); lower layers `Kelly-Revit-Logic-v4`, `Kelly-Windows-v2`, `Kelly-Windows-Data-v2` only for what reaches a tool.
- Linear teams: KTR4, KTRL4, KW2, KWD2. Type labels Add, Change, Fix, Delete; tool from the "4 - Feature" label (KTR4 only; layer issues name the tool in the title).
- KTR4-1 to KTR4-23 were bulk-closed on 2026-11-04 for work mostly shipped before 2026-10-26; check each against the Changelog.

## Kelly Tools For Revit, Major Version 5

- Changelog: `Kelly-Revit-v5/Changelog.md`; lower layers `Kelly-Revit-UI`, `Kelly-Revit-Logic-v5`, `Kelly-Domain`, `Kelly-Windows-v3`, `Kelly-Windows-Data-v3`.
- Linear teams: KTR5, KTRUI, KTRL5, KD, KW3, KWD3. Tool from the "5 - Feature" label. Each team's Linear release (pipeline "Kelly Tools For Revit 5") lists the issues of a build.
- The v5 Changelog has no release build headings: take the new build and the previous release from the KTR5 releases in that pipeline (the newest two marked Released), and the issues from each team's release.

## Both

- Audience: Revit users. No issue keys. Leave out bugs introduced and fixed within the range (maintainer's decision, 2026-12-15).
- Save to `Planning/Documentation/Release Notes/Kelly Tools For Revit <n> - <build> Release Notes.md`, with the `.docx` beside it (author "JH Kelly"), and commit both to the jhkweb root repository.
- Published page: SharePoint "Kelly Tools For Revit - Changelog", `https://jhkelly.sharepoint.com/sites/VCSBIM/SitePages/Kelly-Tools-Changelog.aspx` (newest release on top). The Microsoft 365 connector reads it (`sharepoint_search` "Kelly Tools Changelog", then `read_resource`) but cannot edit it; the maintainer pastes the notes in.
