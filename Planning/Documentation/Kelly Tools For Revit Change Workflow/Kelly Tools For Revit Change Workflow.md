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
    subgraph INTAKE["1 · Intake"]
        A["Request or bug report<br/>(user, field, management)"]
        B["Linear issue<br/>estimate · priority · type and function labels<br/>feature and module labels · release"]
        C{"Which Major Version<br/>does it affect?"}
        D{"Does it change<br/>the data files?"}
        A --> B --> C --> D
    end

    D -->|"New or changed CSV column:<br/>both Major Versions break"| BOTH["Done in Major Version 4<br/>and Major Version 5"]
    C -->|"Major Version 5"| V5START
    C -->|"Major Version 4: fixes only,<br/>distributed until 2027-01-15"| V4START
    BOTH --> V5START
    BOTH --> V4START

    %% ---------- Major Version 5 ----------
    subgraph V5["2a · Major Version 5"]
        V5START(["Start at the lowest layer the change touches.<br/>Every layer runs the per-layer loop (second diagram)."])
        subgraph V5WIN["Built for 3 .NET runtimes"]
            W1["Kelly-Windows-Data-v3<br/>data and file access"]
            W2["Kelly-Windows-v3<br/>Windows and WPF helpers"]
            W3["Kelly-Domain<br/>domain types"]
        end
        subgraph V5REV["Built for 4 Revit years"]
            R1["Kelly-Revit-Logic-v5<br/>Revit API logic"]
            R2["Kelly-Revit-UI<br/>ribbon, commands, MVVM framework"]
            R3["Kelly-Revit-v5<br/>the add-in: host and six ribbon-tab modules"]
        end
        V5START --> W1 -->|"package, repin"| W2 -->|"package, repin"| W3 -->|"package, repin"| R1 -->|"package, repin"| R2 -->|"package, repin"| R3
    end

    %% ---------- Major Version 4 ----------
    subgraph V4["2b · Major Version 4"]
        V4START(["Start at the lowest layer the change touches"])
        X1["Kelly-Windows-Data-v2"]
        X2["Kelly-Windows-v2"]
        XJ["Kelly-Windows-Data-Json<br/>Kelly-Windows-Data-Csv"]
        X3["Kelly-Revit-Logic-v4"]
        X4["Kelly-Revit-v4<br/>the add-in, one DLL"]
        X5["No automated tests in the Revit layers:<br/>hand checked in Revit 2024, 2025 and 2026"]
        V4START --> X1 --> X2 --> XJ --> X3 --> X4 --> X5
    end

    %% ---------- In-Revit testing ----------
    subgraph REVITTEST["3 · Testing inside Revit"]
        T2["Per Revit year: Revit installed and licensed,<br/>a test model saved in that year,<br/>the installed add-in disabled for the run"]
        T1["Automated in-Revit tests, one Revit year at a time<br/>Kelly-Revit-Logic-v5 full run: about 30 minutes"]
        T3["Hand check of the tool in Revit<br/>dialogs, ribbon, real models"]
        T2 --> T1 --> T3
    end
    R3 --> T2

    %% ---------- Release ----------
    subgraph RELEASE["4 · Release"]
        P1["Build the installer (.msi) for each Major Version"]
        P2["Install and check per Revit year<br/>only one Major Version is active per Revit year"]
        P3["Release notes for users<br/>Linear release marked Released"]
        P4["Commit, push,<br/>develop → main pull request"]
        P5["Distribute to users"]
        P1 --> P2 --> P3 --> P4 --> P5
    end
    T3 --> P1
    X5 --> P1

    Z["Linear issue closed with evidence:<br/>commit, what was and was not verified"]
    P5 --> Z

    %% ---------- Styles ----------
    classDef intake fill:#E8F0FE,stroke:#3367D6,color:#000
    classDef v5 fill:#E6F4EA,stroke:#137333,color:#000
    classDef v4 fill:#FEF7E0,stroke:#B06000,color:#000
    classDef test fill:#FCE8E6,stroke:#AD0002,color:#000
    classDef release fill:#F3E8FD,stroke:#8430CE,color:#000
    class A,B,C,D,BOTH intake
    class V5START,W1,W2,W3,R1,R2,R3 v5
    class V4START,X1,X2,XJ,X3,X4,X5 v4
    class T1,T2,T3 test
    class P1,P2,P3,P4,P5,Z release
```

## Repeated in every layer the change touches

Each layer is its own repository and NuGet package, so a change climbs one layer at a time:

```mermaid
flowchart LR
    L1["Write a failing<br/>NUnit test first"]
    L2["Change<br/>the code"]
    L3["Build and test in every configuration:<br/>3 .NET runtimes or 4 Revit years"]
    L4["Update README,<br/>Changelog, XML docs"]
    L5["Pack the<br/>NuGet package"]
    L6["Repin the layer above<br/>to the new version"]
    L1 --> L2 --> L3 --> L4 --> L5 --> L6
    L6 -.->|"next layer up"| L1

    classDef v5 fill:#E6F4EA,stroke:#137333,color:#000
    class L1,L2,L3,L4,L5,L6 v5
```

## What else the work depends on

- **Revit 2027 is new work on its own.** It moves the add-in to .NET 10, needs the Revit 2027 API packages, a Revit 2027 install and licence, a test model saved in Revit 2027, and every Revit layer built and tested once more. Today the only test model is for Revit 2024.
- **Data files tie the two Major Versions together.** Both read the same CSV data files exported by SQL Data Exporter, so a new or changed data column forces a Major Version 4 change even though Major Version 4 is fixes only.
- **Major Version 4 ends on 2027-01-15.** Until then every fix that also holds there is done twice, in two different code bases, and Major Version 4 has no automated tests in its Revit layers, so each one is checked by hand.
- **Revit testing is slow and serial.** One Revit year runs at a time, a full Kelly-Revit-Logic-v5 run takes about 30 minutes, and the machine is shared with other build and test runs.
- **Documentation and tracking are part of the change.** README, Changelog and XML docs are updated in the same commit; the Linear issue carries the estimate, labels and release so delivery reports and release notes stay accurate.
