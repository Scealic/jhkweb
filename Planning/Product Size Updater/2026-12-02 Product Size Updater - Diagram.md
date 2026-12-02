# Product Size Updater: diagram (2026-12-02)

Drawn from the code in `Virtual-Construction-Data-Manager/src/VirtualConstructionDataManager.Core/ProductSizeUpdater` and the specification's section 4, "The product size CSV file".

## The correction cycle

```mermaid
flowchart LR
    Update["1. Chris or Stephen update<br/>the Fabrication database"] --> Export["2. The product list<br/>CSV file is exported"]
    Export --> Examine["3. Product Size Updater<br/>examines the items"]
    Examine --> Correct["4. The user corrects sizes, adds products<br/>and more in SQL Server, using the<br/>Product Size Updater's tools"]
    Correct -->|"5. Repeat"| Update

    classDef step fill:#016043,color:#ffffff,stroke:#016043
    class Update,Export,Examine,Correct step
```

## How the tool works

```mermaid
flowchart TD
    User([User]) -->|"Open CSV file (Ctrl+O) / Reload (F5)"| ViewModel

    subgraph Shell["Virtual Construction Data Manager shell"]
        Factory["ProductSizeUpdaterFactory.Create(AppSettings)"] --> ViewModel["ProductSizeUpdaterViewModel"]
    end

    CsvFile[("Product list CSV file<br/>ItemPath, Index, Quantity, ProductName, ProductCode ...")] --> Reader["CsvProductListReader<br/>UTF-8, else Windows-1252"]
    Reader -->|"ProductListReadResult<br/>entries + rejected rows"| ViewModel

    SqlServer[("VCS Content database<br/>dbo.Component, dbo.Product")] -->|"ReadAllAsync / ReadComponentsAsync"| SqlReader["SqlProductReader"]
    SqlReader --> ViewModel

    ViewModel -->|"CSV rows + products + components"| Planner["ProductSizeUpdaterPlanner.Plan"]
    Planner -->|"ProductSizeUpdaterPlan<br/>Rows + Changes"| ViewModel

    ViewModel --> Grid["Grid: one row per CSV row<br/>Show filter, summary counts,<br/>Group by component"]

    Grid -->|"Update All / Selection / Component / Product In SQL"| ChangesFor["Plan.ChangesFor(rows)<br/>SQL Size Differs only,<br/>products with a size finding left out"]
    ChangesFor --> Writer["SqlProductSizeWriter<br/>one transaction"]
    Writer -->|"UPDATE dbo.Product.Size"| SqlServer

    Grid -->|"Add All / Selection To SQL"| AdditionsFor["Plan.AdditionsFor(rows)<br/>No SQL Product only,<br/>one per Product Code"]
    AdditionsFor --> Adder["SqlProductAdder"]
    Adder -->|"INSERT dbo.Product"| SqlServer

    Writer -->|"written changes"| Replan["ProductSizeUpdaterPlanner.Replan"]
    Adder -->|"re-read and plan again"| Planner
    Replan --> Grid

    Grid -->|"Export"| Export["ProductSizeUpdaterCsvExport<br/>TextFileWriter"] --> ExportFile[("Exported CSV of the rows shown")]

    SqlServer -.->|"SQL Data Exporter"| DataFiles[("Revit data files")]
```

## How the planner decides each row's action

```mermaid
flowchart TD
    Start(["CSV row"]) --> Readable{"Did the reader accept the row?"}

    Readable -->|"Repeated code in the same ITM file"| DuplicateCode["Duplicate CSV Product Code"]
    Readable -->|"Blank or malformed code"| BadCode["Bad CSV Product Code"]
    Readable -->|"Index or Quantity not whole"| BadIndex["Bad CSV Index or Quantity"]
    Readable -->|"Other problem"| Unreadable["Unreadable CSV Row"]
    Readable -->|"Yes"| HasProduct{"Is the Product Code in dbo.Product<br/>(FabricationIdCalc)?"}

    HasProduct -->|"No"| HasComponent{"Is the component Id in dbo.Component?"}
    HasComponent -->|"No"| NoComponent["No SQL Component<br/>(Missing component)"]
    HasComponent -->|"Yes"| OtherIndex{"Does exactly one other product of the component<br/>have the same size, with no CSV row of its own?"}
    OtherIndex -->|"Yes"| IndexDiffers["SQL Index Differs"]
    OtherIndex -->|"No"| OwnFile{"Is the row from the ITM file<br/>dbo.Component holds?"}
    OwnFile -->|"No, or none held"| NotOwnFile["Not Component ITM File"]
    OwnFile -->|"Yes"| NoProduct["No SQL Product<br/>(To add)"]

    HasProduct -->|"Yes"| Copies{"Do the code's rows give different sizes?"}
    Copies -->|"Yes, none from the component's own ITM file"| Conflicting["Conflicting Copied ITM Sizes"]
    Copies -->|"Yes, this row is a copy"| Copied["Copied ITM File<br/>(own file's size used)"]
    Copies -->|"No, or this row is the own file's"| SizeChecks{"CSV size"}

    SizeChecks -->|"Blank"| NoCsvSize["No CSV Size"]
    SizeChecks -->|"Over 40 characters"| TooLong["CSV Size Too Long"]
    SizeChecks -->|"Double quote for inches"| DoubleQuote["Double Quote in CSV Size"]
    SizeChecks -->|"Equal to dbo.Product.Size"| Matches["SQL Size Matches<br/>(Already right)"]
    SizeChecks -->|"Differs"| Differs["SQL Size Differs<br/>(Written)"]

    classDef write fill:#016043,color:#ffffff,stroke:#016043
    classDef add fill:#2e7d32,color:#ffffff,stroke:#2e7d32
    classDef unusable fill:#DC3545,color:#ffffff,stroke:#DC3545
    classDef nothing fill:#f0ad4e,color:#000000,stroke:#f0ad4e
    class Differs write
    class NoProduct add
    class DuplicateCode,BadCode,BadIndex,Unreadable,Conflicting,TooLong,DoubleQuote unusable
    class NoComponent,IndexDiffers,NotOwnFile,NoCsvSize nothing
```

Every row is also flagged **Component With More Than One ITM File** when its component's CSV rows name more than one ITM file (PSU-120); the flag is a Show filter, not an action. Green-dark rows are written, green rows can be added, amber rows have nothing to write, red rows can't be used.
