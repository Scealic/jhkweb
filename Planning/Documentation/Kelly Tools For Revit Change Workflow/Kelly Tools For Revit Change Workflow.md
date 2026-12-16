# Kelly Tools For Revit: what one Add, Change or Fix takes

2026-12-16. How a single request moves from the backlog to the people using Kelly Tools For Revit (KTR), in both Major Version 4 and Major Version 5, for every .NET framework and every Revit year.

## Why one change becomes many builds

Each Revit year runs on its own .NET runtime, so every layer is built and tested once per runtime:

| Revit year | .NET runtime the add-in runs on |
|---|---|
| Revit 2024 | .NET Framework 4.8.1 |
| Revit 2025 | .NET 8 |
| Revit 2026 | .NET 8 |
| Revit 2027 (forthcoming) | .NET 10 |

Major Version 5 is six layers, each its own repository and NuGet package. A change in a low layer travels up through every layer above it. Carried through all six layers, one change in Major Version 5 alone means **21 builds**: three Revit-free layers × three .NET runtimes (9), plus three Revit layers × four Revit years (12), before any in-Revit test runs or hand checks.

## The workflow

```mermaid
flowchart TD
    %% ---------- Intake ----------
    subgraph INTAKE["1 · Intake and planning"]
        A["Request or bug report<br/>(user, field, management)"]
        B["Linear issue<br/>estimate · priority · type label<br/>function label · feature and module labels<br/>release in the pipeline"]
        C{"Which Major Version<br/>does it affect?"}
        D{"Does it change the data files?<br/>(CSV from SQL Data Exporter)"}
        A --> B --> C
        C --> D
    end

    D -->|"A new or changed data column<br/>breaks both Major Versions"| BOTH["Must be done in<br/>Major Version 4 and Major Version 5"]
    C -->|"Major Version 5"| V5START
    C -->|"Major Version 4<br/>(fixes only, distributed until 2027-01-15)"| V4START
    BOTH --> V5START
    BOTH --> V4START

    %% ---------- Major Version 5 ----------
    subgraph V5["2 · Major Version 5: six layers, bottom up"]
        V5START(["Start at the lowest layer the change touches"])

        subgraph V5WIN["Revit-free layers · built and tested for<br/>.NET Framework 4.8.1 · .NET 8 · .NET 10"]
            W1["Kelly-Windows-Data-v3<br/>data and file access"]
            W2["Kelly-Windows-v3<br/>Windows and WPF helpers"]
            W3["Kelly-Domain<br/>domain types"]
        end

        subgraph V5REV["Revit layers · built for<br/>Revit 2024 · Revit 2025 · Revit 2026 · Revit 2027"]
            R1["Kelly-Revit-Logic-v5<br/>Revit API logic"]
            R2["Kelly-Revit-UI<br/>ribbon, commands, MVVM framework"]
            R3["Kelly-Revit-v5<br/>the add-in: host + six ribbon-tab modules"]
        end

        V5START --> W1 --> W2 --> W3 --> R1 --> R2 --> R3
    end

    %% ---------- Per-layer loop ----------
    subgraph LOOP["Repeated in EVERY layer touched"]
        L1["Write a failing NUnit test first<br/>(Test Driven Design)"]
        L2["Change the code"]
        L3["Build and test in every configuration<br/>3 .NET runtimes, or 4 Revit years"]
        L4["Update README, Changelog, XML docs"]
        L5["Pack the NuGet package"]
        L6["Repin the layer above to the new version<br/>and rebuild it"]
        L1 --> L2 --> L3 --> L4 --> L5 --> L6
    end
    W1 -.-> LOOP
    R1 -.-> LOOP

    %% ---------- In-Revit testing ----------
    subgraph REVITTEST["3 · Testing inside Revit (one Revit year at a time)"]
        T1["Automated in-Revit tests<br/>Revit opened and driven by the test runner<br/>Kelly-Revit-Logic-v5 full run ≈ 30 minutes"]
        T2["Needs per Revit year: Revit installed and licensed,<br/>a test model saved in that year,<br/>the installed add-in disabled during the run"]
        T3["Hand check of the tool in Revit<br/>(dialogs, ribbon, real models)"]
        T1 --> T3
        T2 -.-> T1
    end
    R3 --> REVITTEST

    %% ---------- Major Version 4 ----------
    subgraph V4["2b · Major Version 4: four layers + two format libraries"]
        V4START(["Start at the lowest layer the change touches"])
        X1["Kelly-Windows-Data-v2"]
        X2["Kelly-Windows-v2"]
        XJ["Kelly-Windows-Data-Json<br/>Kelly-Windows-Data-Csv"]
        X3["Kelly-Revit-Logic-v4"]
        X4["Kelly-Revit-v4<br/>the add-in, one DLL"]
        X5["No automated tests in the Revit layers:<br/>every change is hand checked in<br/>Revit 2024 · Revit 2025 · Revit 2026"]
        V4START --> X1 --> X2 --> XJ --> X3 --> X4 --> X5
    end

    %% ---------- Release ----------
    subgraph RELEASE["4 · Release"]
        P1["Build the installer (.msi) for each Major Version"]
        P2["Install and check per Revit year<br/>(only one Major Version can be active per Revit year)"]
        P3["Release notes for users<br/>Linear release marked Released"]
        P4["Commit · push · develop → main pull request"]
        P5["Distribute to users"]
        P1 --> P2 --> P3 --> P4 --> P5
    end
    REVITTEST --> RELEASE
    X5 --> RELEASE

    %% ---------- Close ----------
    Z["Linear issue closed with evidence<br/>(commit, what was and was not verified)"]
    RELEASE --> Z

    %% ---------- Styles ----------
    classDef intake fill:#E8F0FE,stroke:#3367D6,color:#000
    classDef v5 fill:#E6F4EA,stroke:#137333,color:#000
    classDef v4 fill:#FEF7E0,stroke:#B06000,color:#000
    classDef test fill:#FCE8E6,stroke:#AD0002,color:#000
    classDef release fill:#F3E8FD,stroke:#8430CE,color:#000
    class A,B,C,D,BOTH intake
    class V5START,W1,W2,W3,R1,R2,R3,L1,L2,L3,L4,L5,L6 v5
    class V4START,X1,X2,XJ,X3,X4,X5 v4
    class T1,T2,T3 test
    class P1,P2,P3,P4,P5,Z release
```

## What else the work depends on

- **Revit 2027 is new work on its own.** It moves the add-in to .NET 10, needs the Revit 2027 API packages, a Revit 2027 install and licence, a test model saved in Revit 2027, and every Revit layer built and tested once more. Today the only test model is for Revit 2024.
- **Data files tie the two Major Versions together.** Both read the same CSV data files exported by SQL Data Exporter, so a new or changed data column forces a Major Version 4 change even though Major Version 4 is fixes only.
- **Major Version 4 ends on 2027-01-15.** Until then every fix that also holds there is done twice, in two different code bases, and Major Version 4 has no automated tests in its Revit layers, so each one is checked by hand.
- **Revit testing is slow and serial.** One Revit year runs at a time, a full Kelly-Revit-Logic-v5 run takes about 30 minutes, and the machine is shared with other build and test runs.
- **Documentation and tracking are part of the change.** README, Changelog and XML docs are updated in the same commit; the Linear issue carries the estimate, labels and release so delivery reports and release notes stay accurate.
