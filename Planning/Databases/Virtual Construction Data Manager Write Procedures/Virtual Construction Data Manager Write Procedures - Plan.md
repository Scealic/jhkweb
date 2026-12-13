# Virtual-Construction-Data-Manager writes through stored procedures: plan

Written 2026-12-13, from the code on `develop` of Virtual-Construction-Data-Manager and VCS-Database-Content-Schema. Agreed 2026-12-13; filed as KWDSS-45, KWDSS-46, KWDSS-47, IPI-128, VCDM-109 and KWDSS-48.

## Why, and what it buys

Virtual-Construction-Data-Manager writes the VCS Content database with inline, parameterized SQL through Dapper. That is safe from SQL injection and performs the same as a procedure. A move to stored procedures pays off for one reason: **permissions**. Once every write goes through a procedure, the application's users can be given `EXECUTE` alone and lose direct `INSERT`, `UPDATE` and `DELETE` on the tables.

Today the users who run the application write with their own Windows logins. The Content schema's `Security` folder gives `JHKELLY\Detailing`, `JHKELLY\CDeaton` and `JHKELLY\TLee` the role `db_datawriter`, so they can change any table directly, with or without the application. `JHKELLY\Detailing` is already in `db_executor`. Without step 5 below (removing `db_datawriter`), the move only relocates the SQL and adds a two-repository deployment to every change.

## What writes today

Eight statements, in two tools. SQL Data Exporter and Product Sizes only read.

| Tool | Statement | Where | What it does |
|---|---|---|---|---|
| Component Editor | Insert component | `SqlComponentRepository.InsertAsync` | `INSERT INTO dbo.Component DEFAULT VALUES`, returns `SCOPE_IDENTITY()` |
| Component Editor | Update component | `SqlComponentWriter.UpdateComponentSql` | Sets the 27 editable columns (`ComponentColumns.Editable`) where all 27 still hold the loaded values; returns the rows written |
| Component Editor | Delete product | `SqlComponentWriter.DeleteProductSql` | Deletes where the row still holds the loaded values; returns 1 when deleted or already gone |
| Component Editor | Insert product | `SqlComponentWriter.InsertProductSql` | Writes `-` for an empty manufacturer code or size, an empty string for a null UPC or HPH code |
| Component Editor | Update product | `SqlComponentWriter.UpdateProductSql` | Same defaults; writes where the row still holds the loaded values; returns the rows written |
| Component Editor | Read product indexes | `SqlComponentWriter.ProductIndexesSql` | Read inside the save's transaction, to park moved products on free indexes |
| ITM Product Importer | Add products | `SqlProductAdder.ChunkStatement` | Up to 500 products per statement as a `VALUES` list; inserts where the component and index are free; returns what it added |
| ITM Product Importer | Update product sizes | `SqlProductSizeWriter.ChunkStatement` | Up to 400 changes per statement; sets the size (and the manufacturer code where the change has one) where the old values still hold; returns the ids changed |

`ComponentWriterBase` keeps the transaction and the order of a save: update the component, delete products, park moved products on free indexes (`Kelly.Domain.Products.ProductIndexRules.FreeIndexes`), update, insert. The triggers `Tr_Product_UpdatedBy`, `Tr_Component_UpdatedBy` and `Trig_Component_SetDerivedFieldsOnInsertAndUpdate` stamp and derive fields after each write.

## Design

1. **One procedure per statement, not one procedure per save.** The C# code keeps the transaction, the order of a save, the index parking and the conflict messages; each procedure joins the caller's transaction. Moving the parking into T-SQL would copy `ProductIndexRules` from Kelly-Domain into SQL (a DRY breach) and make the conflict messages harder to build.
2. **Names** follow the Content schema's README, `USP_<Table or View>_<Action>`:

   | Procedure | Replaces |
   |---|---|
   | `USP_Component_Insert` | Insert component |
   | `USP_Component_UpdateWhereUnchanged` | Update component (54 parameters: the 27 new values and the 27 loaded values) |
   | `USP_Product_Insert` | Insert product |
   | `USP_Product_UpdateWhereUnchanged` | Update product |
   | `USP_Product_DeleteWhereUnchanged` | Delete product |
   | `USP_Product_SelectIndexesWhereComponentIdEqualsParameter` | Read product indexes |
   | `USP_Product_InsertWhereMissing` | Add products |
   | `USP_Product_UpdateSizeWhereUnchanged` | Update product sizes |

3. **Table-valued parameters for the two bulk writes.** The user-defined table types `dbo.ProductAdditionTableType` (ComponentId, ProductIndex, Size, ManufacturerCode) and `dbo.ProductSizeChangeTableType` (Id, OldSize, NewSize, OldCode, NewCode) replace the `VALUES` lists, so the 2,100-parameter limit no longer sets the chunk size. Keep chunks (of about 1,000) only so the progress bar still moves.
4. **The defaults move into the procedures**: `-` for an empty manufacturer code or size, an empty string for a null UPC or HPH code. The C# code no longer knows them.
5. **The results stay the same**: each procedure returns the same count or list of ids as the statement it replaces, so the conflict checks in `ComponentWriterBase`, `SqlProductAdder` and `SqlProductSizeWriter` don't change.
6. **Reads stay inline** (lookup lists, filters, duplicate counts, the product list). The permission gain needs only the writes, and `db_datareader` stays. Moving reads would be a separate decision.
7. Every procedure is new. No existing procedure is changed or dropped (the standing rule against deleting stored procedures).

## Steps

| Step | Issue | Repository and Linear team | Work | Estimate |
|---|---|---|---|---|
| 1 | [KWDSS-45](https://linear.app/jhkelly-ktr/issue/KWDSS-45) | VCS-Database-Content-Schema, KWDSS | The two table types and the five product write procedures (`USP_Product_*`) | 2 |
| 2 | [KWDSS-46](https://linear.app/jhkelly-ktr/issue/KWDSS-46) | VCS-Database-Content-Schema, KWDSS | The two component procedures and the index read | 2 |
| 3 | [KWDSS-47](https://linear.app/jhkelly-ktr/issue/KWDSS-47) | VCS-Database-Content-Schema (Chris or the database administrator) | Publish steps 1 and 2 to the LocalDB copy `VCS Content Dev`, then to production. They only add objects, so they are safe before the application changes | 1 |
| 4a | [IPI-128](https://linear.app/jhkelly-ktr/issue/IPI-128) | Virtual-Construction-Data-Manager, IPI | `SqlProductAdder` and `SqlProductSizeWriter` call their procedures with table-valued parameters (`DataTable.AsTableValuedParameter`); the `ChunkStatement` tests become tests of the table built | 2 |
| 4b | [VCDM-109](https://linear.app/jhkelly-ktr/issue/VCDM-109) | Virtual-Construction-Data-Manager, VCDM | `SqlComponentWriter` and `SqlComponentRepository.InsertAsync` call their procedures; `ComponentWriterBase` swaps its SQL properties for procedure names | 4 |
| 5 | [KWDSS-48](https://linear.app/jhkelly-ktr/issue/KWDSS-48) | VCS-Database-Content-Schema, KWDSS (decision: Chris) | Grant `EXECUTE` on the new procedures to `db_executor`, then take `db_datawriter` away from `JHKELLY\Detailing` (and from `CDeaton` and `TLee` if they don't need it) | 2 |

Steps 4a and 4b are blocked by step 3, and step 5 is blocked by step 4 being released to every user.

## Testing

- The LocalDB tests that already write (`SqlProductAdderLocalDbTests`, `SqlProductSizeWriterLocalDbTests`, `RealTriggerSaveTests`, `ComponentWriterContractTests`, `SqlRepositoryTests`) become the procedures' contract tests: TDD starts each of steps 4a and 4b by pointing them at the procedures and watching them fail.
- `scripts/refresh-development-database.sh` refreshes `VCS Content Dev` from production. Check whether it copies the schema or only the data; if it copies the schema, the procedures reach the LocalDB copy only once production has them (step 3 first).
- Check the procedures against the system versioning in `Scripts/2026-12-11 Temporal Component And Product`: it changes nothing for `INSERT`, `UPDATE` and `DELETE`, but the tests should run on a versioned copy once that script is applied.

## Risks and costs

- **Mixed versions during rollout**: until every user runs the new release, older copies still write the tables directly. Step 5 waits for that, or it breaks them.
- **Other writers under `JHKELLY\Detailing`**: before step 5, list everything else that writes the VCS Content database as that group (Excel workbooks, scripts, Fabrication tools, `stratusapi` reads only). Removing `db_datawriter` breaks them.
- **Two-repository changes from now on**: a new editable column or default needs a schema change, a production deployment and an application release, in that order. `AGENTS.md` and `SPECIFICATION.md` of Virtual-Construction-Data-Manager must say so (step 4).
- **Development target**: the LocalDB copy must hold the procedures before any write test runs; a stale copy fails with "Could not find stored procedure".

## Decisions needed

1. Go ahead with the move, given that its payoff depends on step 5.
2. Whether step 5 (removing `db_datawriter`) is wanted, and who checks the other writers.
3. Whether reads move too (not planned here).
