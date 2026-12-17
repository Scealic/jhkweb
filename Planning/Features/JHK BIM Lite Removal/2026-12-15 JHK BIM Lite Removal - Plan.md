# JHK BIM Lite removal (Major Version 5) - Plan

2026-12-15. Parent issue: [KTR5-5057](https://linear.app/jhkelly-ktr/issue/KTR5-5057). The question issue [KTR5-3937](https://linear.app/jhkelly-ktr/issue/KTR5-3937) is closed with the decision.

## Decisions (Chris Hildebran, 2026-12-15)

- Deprecate and delete all Major Version 5 code that relates to the project parameter "JHK BIM Lite" (shared parameter GUID `56f556d6-0b1d-4e7a-9dd7-b5eec954b11e`).
- Leave the SQL Server data alone. Chris marks the parameter's ExternalParameterDefinition row (Id 335) as not auto-loaded. No Major Version 5 code reads `IsAutoLoad` (Major Version 4 only copies it), so that flag changes nothing in the code.
- Purge the parameter from existing models through a retired parameter list kept in code, not a data flag. A person runs the purge from a Manage tab command; nothing runs on document open.
- SQL Data Exporter (`ProjectRecord.IsBimLite`) and the VCS General schema (`Project.IsBimLite` and three procedures) are out of scope. Major Version 4 still reads the `Project.csv` column.
- `ProjectRecord.IsBimLite` stays until the column leaves the export ([KD-161](https://linear.app/jhkelly-ktr/issue/KD-161)). The Major Version 5 CSV reader (`CsvDataFileReader`, Kelly-Windows-Data-Csv) throws on a column that has no record property, so removing the property first would stop v5 from loading its data.

## What exists today

| Place | Item | Fate |
|---|---|---|
| Kelly-Domain | `Names.DefinitionsInternal.Deprecated.JhkBimLite` | Delete ([KD-160](https://linear.app/jhkelly-ktr/issue/KD-160)) |
| Kelly-Domain | `ProjectRecord.IsBimLite` | Delete once the export drops the column ([KD-161](https://linear.app/jhkelly-ktr/issue/KD-161)) |
| Kelly-Domain | `ParameterDefinitionRules.GetDefinitionsToCheck` asks for every non-deprecated definition | Skip retired ones ([KD-159](https://linear.app/jhkelly-ktr/issue/KD-159)) |
| Kelly-Revit-Logic-v5 | `ProjectInformationWrapper` reads and writes the parameter | Delete ([KTRL5-286](https://linear.app/jhkelly-ktr/issue/KTRL5-286)) |
| Kelly-Revit-Logic-v5 | `TransactionName.ToggleBimLite` (unused) | Delete ([KTRL5-286](https://linear.app/jhkelly-ktr/issue/KTRL5-286)) |
| Kelly-Revit-v5 | No code; `docs/Specification.md` Q1 and an `.ai` report | Update ([KTR5-5058](https://linear.app/jhkelly-ktr/issue/KTR5-5058)) |
| Models | Parameter on Project Information, and on MEP Fabrication Hangers in some older models | Purge ([KTRL5-287](https://linear.app/jhkelly-ktr/issue/KTRL5-287), [KTR5-5058](https://linear.app/jhkelly-ktr/issue/KTR5-5058)) |
| Data (left alone) | ExternalParameterDefinition row 335; Terminology "BIM LITE" (Description Flag, Condition 5); `Project.csv` column `IsBimLite` | Stay |

No families, shared parameter files or test models in the repositories hold the parameter. Major Version 5 has no Description Flag code, so the Terminology term is not used.

## Order

```
KTRL5-286 (wrapper, transaction name)      KD-159 (retired list)
        |                                        |
KD-160 (name)                              KTRL5-287 (delete from document)
        \_____________________   _______________/
                              KTR5-5058 (Manage command, repin, docs)
```

1. [KTRL5-286](https://linear.app/jhkelly-ktr/issue/KTRL5-286) and [KD-159](https://linear.app/jhkelly-ktr/issue/KD-159) can start at once.
2. [KD-160](https://linear.app/jhkelly-ktr/issue/KD-160) after KTRL5-286, so Kelly-Revit-Logic-v5 still builds when the name goes. Pack Kelly-Domain and repin Kelly-Revit-Logic-v5.
3. [KTRL5-287](https://linear.app/jhkelly-ktr/issue/KTRL5-287) after KD-159. Pack Kelly-Revit-Logic-v5 and repin Kelly-Revit-UI.
4. [KTR5-5058](https://linear.app/jhkelly-ktr/issue/KTR5-5058) last: the Manage command, the Kelly-Revit-v5 repin and the docs. Then check it in Revit 2024 on a model that has the parameter.

Estimate: 8 points (1 + 1 + 1 + 2 + 2, and 1 for KD-161 later).

## Later, not filed

- After Major Version 4 retires (by 2027-01-30): drop `IsBimLite` from SQL Data Exporter and the VCS General `Project` table and procedures (no stored procedure deletions; keep the old names). That unblocks [KD-161](https://linear.app/jhkelly-ktr/issue/KD-161).
- `IsAutoLoad` is read by no code in either version. Whether Major Version 5 should honour it, which would change the missing-parameter report for 78 definitions, is a separate question.
