# VCS Content schema drift: deploy report of 2026-12-13

A deploy report lists what `sqlpackage /Action:Publish` *would* change in a database, without changing it. This one compares:

- **Source:** the committed VCS-Database-Content-Schema project at commit `2a9bad0` (`develop`), built from a clean copy. It does not include the uncommitted temporal change to `Component` and `Product` that another session is preparing.
- **Target:** `VCS Content Dev` on LocalDB, created on 2026-12-08 from production by `refresh-development-database.sh` (Virtual-Construction-Data-Manager). That script leaves out views, users, logins and permissions.

Since Dev is a copy of production, the report shows roughly **what the project holds that production does not**. The raw report is [VCS Content Schema Drift - Deploy Report 2026-12-13.xml](VCS%20Content%20Schema%20Drift%20-%20Deploy%20Report%202026-12-13.xml), made with users, logins, role memberships, permissions, files and filegroups left out, and `DropObjectsNotInSource=false`.

## Why it mattered

It was made before adding the write procedures of KWDSS-45 and KWDSS-46 to Dev (KWDSS-47). A publish of the project would have rebuilt `dbo.Component` and `dbo.Product` and made about 280 other changes, so instead only the ten new objects were created, from their own files. **The project must not be published to production as it stands.**

## What a publish would do

| Operation | Count | What |
|---|---|---|
| Table rebuild | 2 | `dbo.Component` and `dbo.Product`, with a DataMotion alert: every row is copied into a new table |
| Drop | 89 | 35 foreign keys, 53 default constraints and 1 check constraint, almost all to be created again after the rebuild |
| Create | 189 | See the next table |
| Alter | 3 | The descriptions (`MS_Description`) of the three `VCS_Update_Component_*_v20261124` procedures |
| Refresh | 5 | Procedures that read the rebuilt tables: the three `VCS_Update_Component_*_v20261124`, `USP_CustomDataUpdater_SelectAll_v20260811` and `USP_Table_Product_ReadAll` |

The creates:

| Object type | Count | Real change or fallout |
|---|---|---|
| Foreign keys | 35 | Fallout: the same 35 that are dropped, put back after the rebuild |
| Default constraints | 55 | Mostly fallout: Dev's defaults carry other (system-made) names. Two are new: `DF_Component_IsProductionReady` and `DF_Product_IsProductionReady` |
| Check constraints | 3 | `CK_Product_ProductIndexLessThan10000` replaces `CK_Product_ProductIndexLessThan1000`, which already holds the same 0 to 9999 rule under the old name. `CK_Product_Thickness_NonNegative` and `CK_Product_Weight_NonNegative` are new |
| Triggers | 4 | `Tr_Product_SetComponentIsProductionReady` is new (the project creates it disabled). The other three exist and are recreated with the tables |
| Indexes | 6 | New: `IX_Product_FabricationIdCalc`, and on `Component`: `IX_Component_CategoryId`, `IX_Component_ComponentModifierId`, `IX_Component_SubCategoryId`, `IX_Component_SubCatModAlphaId`, `IX_Component_SubCatModBravoId` |
| Views | 14 | Not drift: the refresh script leaves views out of Dev, so all of them show as new |
| Extended properties | 61 | Descriptions of columns, views, triggers and the new procedures that Dev lacks |
| Procedures and table types | 8 + 2 | The write procedures and types of KWDSS-45 and KWDSS-46, since created in Dev by hand |
| Permission | 1 | One permission statement |

## Why the two tables are rebuilt

The columns differ in a way that SQL Server can't apply in place:

| Table | Dev (production copy) | Project |
|---|---|---|
| `dbo.Product` | No `IsProductionReady`. `FabricationIdCalc` is computed, not persisted, and is the fourth column | Adds `IsProductionReady` before `UpdatedUtc`. `FabricationIdCalc` is persisted and is the last column |
| `dbo.Component` | No `IsProductionReady` | Adds `IsProductionReady` before `UpdatedUtc` |

These are project changes that production does not have yet: the persisted `FabricationIdCalc` (KWDSS-16), with its own script in `Scripts/2026-12-11 Product Information View Performance`, and the `IsProductionReady` columns, trigger and audit fields from commit `fc4afc0`.

## What it means

- **Production lags the project.** Rolling out these changes means the dated scripts in `Scripts/`, not a publish of the whole project. A publish would also rename constraints and rebuild both tables, with everything that copying every row involves for locks, triggers and history.
- **The temporal change will add more.** Making `Component` and `Product` system-versioned temporal tables changes the same two tables, so the next report should be made once that work is committed.
- **Before any publish:** bring the project's default constraint names in line with production's and run the column changes by script first. Otherwise every publish will want to rebuild the two tables.
- **Dev has no views.** Anything that checks views has to be run somewhere else or after creating the views by hand.

## How to make it again

From a clean copy of the committed tree (so work in progress is not included):

```bash
git -C VCS-Database-Content-Schema archive HEAD | tar -x -C <empty folder>
MSBuild.exe "<empty folder>/Project/Project.sqlproj" -t:Rebuild
MSYS_NO_PATHCONV=1 sqlpackage /Action:DeployReport /SourceFile:"<empty folder>\Project\bin\Debug\Project.dacpac" \
  "/TargetConnectionString:Server=(localdb)\MSSQLLocalDB;Database=VCS Content Dev;Integrated Security=true;TrustServerCertificate=true" \
  /OutputPath:"<output>.xml" "/p:ExcludeObjectTypes=Users;Logins;RoleMembership;Permissions;Filegroups;Files;DatabaseRoles;ServerRoleMembership;ServerRoles" /p:DropObjectsNotInSource=false
```

`MSBuild.exe` is the one under `C:\Program Files\Microsoft Visual Studio\18\Insiders\MSBuild\Current\Bin`; `sqlpackage` is the .NET global tool.
