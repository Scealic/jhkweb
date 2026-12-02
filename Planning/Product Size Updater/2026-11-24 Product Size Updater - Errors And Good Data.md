# Product Size Updater: errors and good data

2026-11-24. Taken from the code in `Virtual-Construction-Data-Manager/src/VirtualConstructionDataManager.Core/ProductSizeUpdater` (`ProductSizeUpdaterPlanner`, `ProductSizeUpdaterAction`, `SizeCheck`). The tool reads a product size CSV file and matches each row with the database's products: the row's `ProductCode` is `dbo.Product.FabricationIdCalc`, and its `ProductName`, trimmed, is the size for `dbo.Product.Size`.

## Good data

A row is good when all of these hold:

- **The row can be read:** it has an ITM file path, and its Index and Quantity are whole numbers.
- **Product Code** is filled in and shaped `<ComponentId>-<ProductIndex>`.
- **Each Product Code appears once per ITM file.**
- **The database has the product:** a `dbo.Product` row with that Product Code.
- **ProductName (the size) is filled in.**
- **The size is at most 40 characters**, the width of `dbo.Product.Size` (NVARCHAR(40)).
- **Inches are written as two single quotes (`''`)**, never `"`, `“`, `”` or `″`.
- **Fractions use a slash and a power-of-two denominator:** `1-1/2''`, `3/4''`, `1/16''`. Not `1-12`, `1?2` or `1/3`.
- **The size is not an Excel date:** not a five-digit whole number.
- **Each Product Code of a component has its own size.** A size can repeat only when the component is sized by something else, such as a length or a pressure class. The check treats a component as sized by something else when more than 10% of its products repeat a size.
- **Copied ITM files agree with the original:** when the same Product Code appears in several ITM files with different sizes, the component's own ITM file must hold exactly one of them, and that one is used.

The size may have text after it, such as a supplier part number after the last inch marks (`2''x1-1/2'' SD0215`) or text in brackets (`1/2'' (15mm)`). The size checks ignore that text.

Good rows get one of these results:

| Action | Meaning |
|---|---|
| SQL Size Differs | The CSV size differs from the database's; Update In SQL writes it. The Difference column says why (Inch marks, Spaces, Letter case, Missing inch marks, Olet syntax, Dimension order, Text removed, Dimensions added, Dimensions removed, Size changed, Database blank). |
| SQL Size Matches | The database already has this size; nothing is written. |
| Copied ITM File | A copied ITM file has another size; the size from the component's own ITM file is used. |

## Errors

### Rows it blocks

Nothing is written, and the grid draws these rows in red.

- **Duplicate CSV Product Code:** an earlier row of the same ITM file already used this Product Code. Every row of the repeated code is marked.
- **Conflicting Copied ITM Sizes:** the code's rows give different sizes, and none of them comes from the component's own ITM file.
- **Bad CSV Index or Quantity:** Index or Quantity isn't a whole number, usually because the columns shifted.
- **Bad CSV Product Code:** the Product Code is blank or not shaped `<ComponentId>-<ProductIndex>`.
- **CSV Size Too Long:** the size is longer than 40 characters.
- **Double Quote in CSV Size:** inches are written with `"`, `“`, `”` or `″` instead of `''`.
- **Unreadable CSV Row:** the row can't be read for another reason, such as a blank ITM file path.

### Rows with nothing to write

The row is read, but there is nothing to update.

- **No SQL Component** (added 2026-12-01, PSU-110): the database has no component for this Product Code's component part, so it can have no product either ("The database has no component 8552.").
- **No SQL Product** (No SQL Record until 2026-12-01, PSU-110): the database has the component, but no product with this Product Code, and the row comes from the component's own ITM file (since 2026-12-02, PSU-115). These rows are the Data To Add group (PSU-113).
- **Not Component ITM File** (added 2026-12-02, PSU-115): the database has the component but no product with this Product Code, and the row's ITM path and name aren't the ITM file `dbo.Component` holds for the component (a copy), or the database names none. Nothing is added from it; the note names the component's ITM file.
- **SQL Index Differs** (added 2026-12-01, PSU-109): the database has no product with this Product Code, but exactly one other product of the same component has the row's size (ignoring inch marks, spaces and letter case), and no CSV row uses that product's code. The product is probably in the database under another index; the grid shows it, and the note names both codes.
- **No CSV Size:** the ProductName is blank.

### Sizes that need correcting

These show in the Needs correcting column. The tool only flags them; Update All In SQL and Update Selection In SQL never write a flagged size.

- **Excel date in CSV size:** the size is a five-digit whole number, so Excel has turned it into a date.
- **Bad fraction in CSV size:** a denominator that isn't a power of two, a whole number and digits with no slash (`1-12`), or a question mark in place of the slash (`1?2`).
- **Repeated CSV size:** dropped in PSU-108; the code no longer has this check.

The size rules are provisional. They come from the content team's workbook reviewed on 2026-11-19 and are waiting for Vladimir to confirm them.

## Every scenario and its note (2026-12-02)

Taken from the code as of commit `fd9d080` (`ProductSizeUpdaterPlanner`, `ProductListParser`, `SizeFindingsText`). The note is what the grid's Note column shows; `{…}` marks the values filled in per row.

### Data Ok

| Scenario | Note |
|---|---|
| **SQL Size Matches** | *(no note)* |
| **Copied ITM File:** a copy's size differs, so the component's own file's size is used | A copied ITM file with another size; the size from the component's own ITM file `{path of the component's own ITM file}` is used. |

### Data To Change

| Scenario | Note |
|---|---|
| **SQL Size Differs** | *(no note; the Difference column says why: Inch marks, Spaces, Letter case, Missing inch marks, Olet syntax, Dimension order, Text removed, Dimensions added, Dimensions removed, Size changed or Database blank)* |

### Data To Add

| Scenario | Note |
|---|---|
| **No SQL Product:** the component exists, the product is missing, and the row is from the component's own ITM file (PSU-115) | The database has no product `{code}`. |

### Bad Data: nothing to write

| Scenario | Note |
|---|---|
| **No SQL Component** | The database has no component `{component Id}`. |
| **Not Component ITM File:** the row is from another ITM file (PSU-115) | The database has no product `{code}`, and this isn't component `{Id}`'s ITM file (`{database's ITM path}`), so nothing is added from it. |
| **Not Component ITM File:** the database holds no complete ITM file for the component, a blank `FilePath` or `FileName` (PSU-116) | The database has no product `{code}` and names no complete ITM file (folder and file name) for component `{Id}`, so nothing is added from it. |
| **SQL Index Differs** | The database has this size as `{other code}`, not `{code}`. |
| **No CSV Size** | The ProductName is blank. |

### Bad Data: blocks the row (drawn in red)

| Scenario | Note |
|---|---|
| **Duplicate CSV Product Code:** the first row of the code | Row `{n}`'s Product Code `{code}` is repeated by a later row in the same ITM file. |
| **Duplicate CSV Product Code:** each later repeat | Row `{n}` repeats the Product Code `{code}` of row `{first}` in the same ITM file. |
| **Conflicting Copied ITM Sizes** | The CSV file gives `{code}` `{count}` different sizes (`"{size}", "{size}"…`), and no single one comes from the component's own ITM file (`{its path after items}`, or "the database names none"). |
| **Bad CSV Index or Quantity** | Row `{n}`: `{Index or Quantity}` "`{value}`" is not a whole number. |
| **Bad CSV Product Code:** blank | Row `{n}` has no Product Code. |
| **Bad CSV Product Code:** index too short | Row `{n}`: the Product Code "`{code}`" has a `{d}`-digit index; the database writes it `{Id}-{001}` (three digits at least). |
| **Bad CSV Product Code:** wrong shape | Row `{n}`: the Product Code "`{code}`" is not shaped `<ComponentId>-<ProductIndex>` (for example 8650-001). |
| **CSV Size Too Long** | The ProductName is `{length}` characters long; dbo.Product.Size holds at most 40. |
| **Double Quote in CSV Size** | The ProductName uses a double quote for inches; dbo.Product.Size takes two single quotes (''). |
| **Unreadable CSV Row:** blank ITM path | Row `{n}` has no ITM file path. |

### Bad Data: size checks (never written)

These don't change the row's action or note: the Check column shows the finding, and the update buttons leave the row out.

| Scenario | Check column |
|---|---|
| **Excel date in CSV size:** a five-digit whole number | Excel date in CSV size |
| **Bad fraction in CSV size:** a denominator that isn't a power of two, `1-12`, or `1?2` | Bad fraction in CSV size |

### Not shown in the grid

- The reader also checks that an ITM file's row count matches its Quantity ("The ITM file `{path}` has `{n}` rows but Quantity `{q}`."). The problem has no row number, so it never becomes a grid row.
