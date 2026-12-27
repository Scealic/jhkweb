# Required shared parameters and categories: the 29 category groups (2026-12-27)

Purpose: before Kelly Tools For Revit 5 checks that a project has the required JHK shared parameters, bound to the required categories, confirm that this list says what is really required. Nothing in Major Version 5 has ever used the categories, so mistakes in them would have gone unnoticed.

Source: `ExternalParameterDefinition.csv` and `BuiltInCategoryBinding.csv`, exported 2026-12-15, rows for Revit 2025 (Revit 2024 has the same). Category names are Revit's own, from `dbo.BuiltInCategoryMeta`, with the parent category in parentheses. The database marks all 180 categories used here as allowing bound parameters.

## How to review

1. Answer the eight questions below; they settle most of the list.
2. In the overview, write Keep, Change or Merge in the Decision column.
3. Correct the parameters and categories of a group under its heading.

## Questions to decide

1. **Are 175 to 178 categories really required?** Groups 24 to 29 hold 98 of the 214 parameters and bind them to nearly everything, bridges and massing included. A shorter list would make the report much easier to read. The table under "The long list" shows which kinds of category could go.
2. **Can groups 24 to 29 become fewer?** They are one list with small differences: whether it has Assemblies, Schedules, Views and Model Groups. Are those differences intended?
3. **Is Spool Number right to have Model Groups and not Views?** It is the only parameter in any group with Model Groups (group 29).
4. **Should groups 19 and 20 be one?** `JHK EL Source` has the nine other electrical parameters' categories plus Assemblies and Pipe Accessories.
5. **Should groups 21, 22 and 23 be closer?** Group 21 lacks Columns, Roofs and Security Devices, which groups 22 and 23 have. Group 23 adds Parts, Schedules and the parts of structural connections.
6. **Should Pipe Accessories be added to groups 9 and 12?** The Suspended Support updater writes `JHK Below Structure Dim` and `JHK Support Elevation` on fabrication hangers, mechanical equipment and pipe accessories, but neither parameter is bound to Pipe Accessories. A pipe hanger family placed as a pipe accessory gets the values only if the family carries the parameters itself.
7. **Should Size 2 and Size 3 have fittings?** Group 17 has cable tray and conduit fittings, but no duct fittings, pipes or pipe fittings.
8. **Leave these three out?** `JHK BIM Lite`, `JHK Description Flag`, `JHK Thickness`: the first two are retired in code and the third is deprecated in the data. The check already skips all three, which leaves 211 required parameters.

## Overview

The group names are suggestions.

| Group | Name | Parameters | Categories | Decision |
|---:|---|---:|---:|---|
| 1 | Sheets | 10 | 1 | |
| 2 | Project Information | 8 | 1 | |
| 3 | Fabrication Hangers | 5 | 1 | |
| 4 | Assemblies And Sheets | 40 | 2 | |
| 5 | Views And Schedules | 4 | 2 | |
| 6 | Weld Tags | 2 | 2 | |
| 7 | End Preparations | 2 | 3 | |
| 8 | Conductor Lengths | 2 | 4 | |
| 9 | Below Structure Dimensions | 2 | 4 | |
| 10 | Nondestructive Examination Sign-Off | 2 | 5 | |
| 11 | IFC Assembly Signature | 1 | 5 | |
| 12 | Support Elevation | 1 | 5 | |
| 13 | Fabrication Seam | 1 | 6 | |
| 14 | Layout Point Layer Prefix | 1 | 6 | |
| 15 | Anchor Length | 1 | 6 | |
| 16 | Pipe Size | 1 | 8 | |
| 17 | Second And Third Sizes | 2 | 10 | |
| 18 | Angle | 1 | 10 | |
| 19 | Electrical | 9 | 22 | |
| 20 | Electrical Source | 1 | 24 | |
| 21 | Layout Point Discipline | 2 | 43 | |
| 22 | Shapes And Sizes | 17 | 44 | |
| 23 | Fabrication Phase | 1 | 57 | |
| 24 | Component Data | 39 | 175 | |
| 25 | Item Data | 31 | 176 | |
| 26 | Services, Systems And Detailing | 16 | 177 | |
| 27 | Do Not Schedule | 1 | 177 | |
| 28 | Counts, Filters And Locations | 10 | 178 | |
| 29 | Spool Number | 1 | 178 | |
| | **Total** | **214** | | |

All 214 parameters are required as instance parameters, not type parameters.

## Groups 1 to 23

### 1. Sheets

- **Parameters (10):** JHK Sheet Category, JHK Sheet Discipline, JHK Sheet Rls Drafting, JHK Sheet Rls QC, JHK Sheet Status IFA, JHK Sheet Status IFC, JHK Sheet Status IFIR, JHK Sheet Status IFR, JHK Sheet Type, JHK Sheet Watermark
- **Categories (1):** Sheets

### 2. Project Information

- **Parameters (8):** JHK Active Project, JHK BIM Lite, JHK Project ID, JHK Project Name, JHK Project Number, JHK VC ROC CSO, JHK VC ROC IFC, JHK VC ROC Model
- **Categories (1):** Project Information

### 3. Fabrication Hangers

- **Parameters (5):** JHK Layout Point Coordinates, JHK Layout Point Descriptions, JHK Layout Point Exported, JHK Layout Point Ids, JHK Layout Point Layers
- **Categories (1):** MEP Fabrication Hangers

### 4. Assemblies And Sheets

- **Parameters (40):** JHK ENG Design Pressure, JHK ENG Design Temp, JHK ENG Duct Pressure Class, JHK ENG Heat Trace, JHK ENG Insulation, JHK ENG Liner, JHK ENG Oper Pressure, JHK ENG Oper Temp, JHK ENG Paint Code, JHK ENG Paint Color, JHK ENG Pipe Spec, JHK FAB CL Length, JHK FAB Dia Inches, JHK FAB Misc, JHK FAB NDE BHN%, JHK FAB NDE MT%, JHK FAB NDE OL%, JHK FAB NDE PMI, JHK FAB NDE PT%, JHK FAB NDE PWHT, JHK FAB NDE RT%, JHK FAB NDE RTSW%, JHK FAB NDE Shop Hydro, JHK FAB NDE VT%, JHK FAB Shipping Caps, JHK FAB Shipping Cleaning, JHK FAB Shop Paint, JHK FAB Spool Weight, JHK FAB Surface Area, JHK FAB Weld Inches, JHK FAB WPS, JHK FAB WPS GTAW Root, JHK FAB WPS Interpass, JHK FAB WPS Preheat, JHK NDE BHN Value, JHK NDE Code, JHK NDE Cyclic Condition, JHK NDE Test Duration, JHK NDE Test Pressure, JHK NDE Test Type
- **Categories (2):** Assemblies, Sheets

### 5. Views And Schedules

- **Parameters (4):** JHK View Detailer, JHK View Discipline, JHK View Purpose, JHK View Type
- **Categories (2):** Schedules, Views

### 6. Weld Tags

- **Parameters (2):** JHK Weld Tag Number, JHK Weld Tag Prefix
- **Categories (2):** MEP Fabrication Pipework, Pipe Accessories

### 7. End Preparations

- **Parameters (2):** JHK End 1 Preparation, JHK End 2 Preparation
- **Categories (3):** MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Pipework

### 8. Conductor Lengths

- **Parameters (2):** JHK EL Conductor Length, JHK EL Conductor Length Extra
- **Categories (4):** Cable Trays, Conduits, MEP Fabrication Containment, Wires

### 9. Below Structure Dimensions

- **Parameters (2):** JHK Below Structure Dim, JHK Bottom of Hanger
- **Categories (4):** Mechanical Equipment, MEP Fabrication Hangers, Structural Columns, Structural Framing

### 10. Nondestructive Examination Sign-Off

- **Parameters (2):** JHK NDE K Number, JHK NDE Signoff
- **Categories (5):** Generic Models, MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Hangers, MEP Fabrication Pipework

### 11. IFC Assembly Signature

- **Parameters (1):** JHK IFC Assembly Signature
- **Categories (5):** Columns, Generic Models, Specialty Equipment, Structural Connections, Structural Framing

### 12. Support Elevation

- **Parameters (1):** JHK Support Elevation
- **Categories (5):** Mechanical Equipment, MEP Fabrication Hangers, Structural Columns, Structural Connections, Structural Framing

### 13. Fabrication Seam

- **Parameters (1):** JHK FAB Seam
- **Categories (6):** Duct Fittings, Ducts, MEP Fabrication Ductwork, MEP Fabrication Pipework, Pipe Fittings, Pipes

### 14. Layout Point Layer Prefix

- **Parameters (1):** JHK Layout Point Layer Prefix
- **Categories (6):** Generic Models, Mechanical Equipment, MEP Fabrication Hangers, Plumbing Fixtures, Specialty Equipment, Structural Foundations

### 15. Anchor Length

- **Parameters (1):** JHK Anchor Length
- **Categories (6):** Mechanical Equipment, MEP Fabrication Hangers, Pipe Accessories, Structural Columns, Structural Connections, Structural Framing

### 16. Pipe Size

- **Parameters (1):** JHK Pipe Size
- **Categories (8):** Flex Pipes, MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Hangers, MEP Fabrication Pipework, Pipe Accessories, Pipe Fittings, Pipes

### 17. Second And Third Sizes

- **Parameters (2):** JHK Size 2, JHK Size 3
- **Categories (10):** Cable Tray Fittings, Cable Trays, Conduit Fittings, Conduits, Ducts, Flex Ducts, MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Hangers, MEP Fabrication Pipework

### 18. Angle

- **Parameters (1):** JHK Angle
- **Categories (10):** Cable Trays, Conduits, Ducts, Flex Ducts, Flex Pipes, MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Hangers, MEP Fabrication Pipework, Pipes

### 19. Electrical

- **Parameters (9):** JHK EL Circuit Number, JHK EL Conductor Colors, JHK EL Conductor QTY, JHK EL Conductor Size, JHK EL Conductor Type, JHK EL Load, JHK EL Raceway Size, JHK EL Raceway Type, JHK EL System
- **Categories (22):** Cable Tray Fittings, Cable Tray Runs, Cable Trays, Communication Devices, Conduit Fittings, Conduit Runs, Conduits, Data Devices, Electrical Circuits, Electrical Equipment, Electrical Fixtures, Fire Alarm Devices, Generic Models, Lighting Devices, Lighting Fixtures, Mechanical Equipment, MEP Fabrication Containment, Nurse Call Devices, Security Devices, Specialty Equipment, Telephone Devices, Wires

### 20. Electrical Source

- **Parameters (1):** JHK EL Source
- **Categories (24):** the 22 of group 19, plus Assemblies, Pipe Accessories

### 21. Layout Point Discipline

- **Parameters (2):** JHK Layout Point Discipline Color, JHK Layout Point Discipline Name
- **Categories (43):** Air Terminals, Assemblies, Cable Tray Fittings, Cable Tray Runs, Cable Trays, Communication Devices, Conduit Fittings, Conduit Runs, Conduits, Data Devices, Duct Accessories, Duct Fittings, Duct Insulations, Duct Linings, Ducts, Electrical Equipment, Electrical Fixtures, Fire Alarm Devices, Flex Ducts, Flex Pipes, Floors, Generic Models, Lighting Devices, Lighting Fixtures, Mechanical Equipment, MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Hangers, MEP Fabrication Pipework, Nurse Call Devices, Pipe Accessories, Pipe Fittings, Pipe Insulations, Pipes, Plumbing Fixtures, Sheets, Specialty Equipment, Sprinklers, Structural Columns, Structural Connections, Structural Framing, Telephone Devices, Walls

### 22. Shapes And Sizes

- **Parameters (17):** JHK Shape Branch, JHK Shape Branch 2, JHK Shape Run, JHK Shape Run 2, JHK Size Branch 2 Diameter, JHK Size Branch 2 Height, JHK Size Branch 2 Width, JHK Size Branch Diameter, JHK Size Branch Height, JHK Size Branch Width, JHK Size Run 2 Diameter, JHK Size Run 2 Height, JHK Size Run 2 Width, JHK Size Run Diameter, JHK Size Run Height, JHK Size Run Width, JHK Thickness
- **Categories (44):** the 43 of group 21, plus Columns, Roofs, Security Devices; without Assemblies, Sheets

### 23. Fabrication Phase

- **Parameters (1):** JHK FAB Phase
- **Categories (57):** the 44 of group 22, plus Anchors (Structural Connections), Assemblies, Bolts (Structural Connections), Holes (Structural Connections), Modifiers (Structural Connections), Others (Structural Connections), Parts, Plates (Structural Connections), Profiles (Structural Connections), Schedules, Shear Studs (Structural Connections), Sheets, Welds (Structural Connections)

## Groups 24 to 29: the long list and its differences

| Group | Categories | Assemblies | Schedules | Views | Model Groups |
|---:|---:|---|---|---|---|
| 24 | 175 | No | No | No | No |
| 25 | 176 | Yes | No | No | No |
| 26 | 177 | Yes | Yes | No | No |
| 27 | 177 | Yes | No | Yes | No |
| 28 | 178 | Yes | Yes | Yes | No |
| 29 | 178 | Yes | Yes | No | Yes |

### 24. Component Data

- **Parameters (39):** JHK Bought Out, JHK CAHF, JHK Category Type, JHK CIPE, JHK Class Description, JHK Component Description, JHK Component Id, JHK Description Flag, JHK ENG Valve Position, JHK ENG Valve Type, JHK Estimating Data Id, JHK Field Trim, JHK Finish, JHK Item Number Suffix, JHK JLSW, JHK JMVC, JHK Long Description, JHK Manufacturer, JHK Material Description, JHK Material Type, JHK Model Number, JHK NDE MTR, JHK Part Category, JHK Product Code, JHK Product Id, JHK Product Range, JHK Schedule Or Gauge, JHK Short Description, JHK Size, JHK Size Dia, JHK Size H, JHK Size L, JHK Size W, JHK Submittal Not Approved, JHK Total Length, JHK Total Weight, JHK Trade Name, JHK Weld Location, JHK Weld Type

### 25. Item Data

- **Parameters (31):** JHK BOM Type, JHK Do Not Bill Material, JHK Do Not Number, JHK Do Not Tag, JHK ENG Area Served, JHK ENG Location, JHK ENG Manufacturer, JHK ENG Mark, JHK ENG Model, JHK ENG Notes, JHK ENG Type, JHK Item Number, JHK Model Status CSO, JHK Model Status IFC, JHK Navis System, JHK QC 01, JHK QC 02, JHK QC 03, JHK QC 04, JHK QC 05, JHK QC 06, JHK QC 07, JHK QC 08, JHK QC 09, JHK QC 10, JHK QC 11, JHK QC 12, JHK Stratus QR Code, JHK Stratus Status, JHK Tag, JHK Tag Signature

### 26. Services, Systems And Detailing

- **Parameters (16):** JHK Detailing Phase, JHK Detailing Pkg, JHK Field Phase, JHK Line Number, JHK Load Number, JHK Module Group, JHK Module Number, JHK Reference DWG, JHK Reference PID, JHK Service Abbreviation, JHK Service Name, JHK Service Signature, JHK Stratus Package, JHK System Abbreviation, JHK System Name, JHK System Signature

### 27. Do Not Schedule

- **Parameters (1):** JHK Do Not Schedule

### 28. Counts, Filters And Locations

- **Parameters (10):** JHK Count 1, JHK Count 2, JHK Count 3, JHK Filter 1, JHK Filter 2, JHK Filter 3, JHK Location A, JHK Location B, JHK Location C, JHK Orientation

### 29. Spool Number

- **Parameters (1):** JHK Spool Number

### The long list

The 178 categories of group 28, sorted into kinds for this review only. Write Keep or Drop for each kind.

| Kind | Count | Categories | Decision |
|---|---:|---|---|
| MEP fabrication | 8 | Insulation (MEP Fabrication Ductwork), Insulation (MEP Fabrication Pipework), Lining (MEP Fabrication Ductwork), MEP Fabrication Containment, MEP Fabrication Ductwork, MEP Fabrication Ductwork Stiffeners, MEP Fabrication Hangers, MEP Fabrication Pipework | |
| Mechanical and plumbing | 25 | Air Terminals, Duct Accessories, Duct Fittings, Duct Insulations, Duct Linings, Duct Placeholders, Duct Systems, Ducts, Fire Protection, Flex Ducts, Flex Pipes, Mechanical Control Devices, Mechanical Equipment, Mechanical Equipment Sets, MEP Ancillary Framing, Pipe Accessories, Pipe Fittings, Pipe Insulations, Pipe Placeholders, Pipes, Piping Systems, Plumbing Equipment, Plumbing Fixtures, Sprinklers, Zone Equipment | |
| Electrical | 20 | Audio Visual Devices, Cable Tray Fittings, Cable Tray Runs, Cable Trays, Communication Devices, Conduit Fittings, Conduit Runs, Conduits, Data Devices, Electrical Circuits, Electrical Equipment, Electrical Fixtures, Fire Alarm Devices, Lighting Devices, Lighting Fixtures, Nurse Call Devices, Security Devices, Switch System, Telephone Devices, Wires | |
| Assemblies, parts and generic models | 4 | Assemblies, Generic Models, Parts, Temporary Structures | |
| Views, sheets and documentation | 5 | Data Exchanges, Detail Items, Schedules, Sheets, Views | |
| Structure | 7 | Columns, Structural Beam Systems, Structural Columns, Structural Foundations, Structural Framing, Structural Stiffeners, Structural Trusses | |
| Structural connections | 10 | Anchors (Structural Connections), Bolts (Structural Connections), Holes (Structural Connections), Modifiers (Structural Connections), Others (Structural Connections), Plates (Structural Connections), Profiles (Structural Connections), Shear Studs (Structural Connections), Structural Connections, Welds (Structural Connections) | |
| Architecture | 34 | Areas, Casework, Ceilings, Curtain Panels, Curtain Systems, Curtain Wall Mullions, Doors, Fascias (Roofs), Floors, Food Service Equipment, Furniture, Furniture Systems, Gutters (Roofs), Handrails (Railings), Landings (Stairs), Medical Equipment, Path of Travel Lines (Lines), Railings, Ramps, Roof Soffits (Roofs), Roofs, Rooms, Runs (Stairs), Shaft Openings, Signage, Slab Edges (Floors), Specialty Equipment, Stairs, Terminations (Railings), Top Rails (Railings), Vertical Circulation, Wall Sweeps (Walls), Walls, Windows | |
| MEP analytical, zones and spaces | 9 | Air Systems, Electrical Analytical Bus, Electrical Analytical Load Set, Electrical Analytical Power Source, Electrical Analytical Transfer Switch, Electrical Analytical Transformer, HVAC Zones, Spaces, Water Loops | |
| Reinforcement | 8 | Fabric Wire (Structural Fabric Reinforcement), Rebar Shape, Structural Area Reinforcement, Structural Fabric Areas, Structural Fabric Reinforcement, Structural Path Reinforcement, Structural Rebar, Structural Rebar Couplers | |
| Site | 13 | Entourage, Hardscape, Pads (Site), Parking, Planting, Property Lines (Site), Roads, RVT Links, Site, Topography, Topography Links (Topography), Toposolid, Toposolid Links (Toposolid) | |
| Massing | 9 | Mass, Mass Exterior Wall (Mass), Mass Floor (Mass), Mass Glazing (Mass), Mass Interior Wall (Mass), Mass Opening (Mass), Mass Roof (Mass), Mass Skylight (Mass), Mass Zone (Mass) | |
| Bridges | 26 | Abutment Foundations (Abutments), Abutment Piles (Abutments), Abutment Walls (Abutments), Abutments, Approach Slabs (Abutments), Arches (Bridge Framing), Bearings, Bridge Cables, Bridge Decks, Bridge Framing, Cross Bracing (Bridge Framing), Diaphragms (Bridge Framing), Expansion Joints, Girders (Bridge Framing), Pier Caps (Piers), Pier Columns (Piers), Pier Foundations (Piers), Pier Piles (Piers), Pier Towers (Piers), Pier Walls (Piers), Piers, Structural Tendons, Trusses (Bridge Framing), Vibration Dampers (Vibration Management), Vibration Isolators (Vibration Management), Vibration Management | |

## Parameters with no category

These 77 definitions are bound to no category, so a project is not checked for them. Is any of them required in a project?

- **Family parameters (73):** A1, A2, A3, B1, BL, Dim A, Dim B, Dim C, Dim D, Dim E, Dim F, Dim G, Dim H, Dim K, Dim M, Dim N, Dim P, Dim R, Dim T, Dim W, E1, E2, E3, JHK Authorized Content, JHK Bend Developed Length, JHK Bend Radius, JHK Bend Shot Angle, JHK Bend Shot Distance, JHK Bend Shot Number, JHK Bolt Count, JHK Box Elevation, JHK Depth, JHK Flange to End, JHK Height, JHK Hex Nut Count, JHK HVAC Airflow, JHK HVAC Airflow Cooling, JHK HVAC Airflow Heating, JHK HVAC Airflow Return, JHK HVAC Airflow Supply, JHK HVAC Airflow Ventilation, JHK Item Number Type, JHK Layout Point Description 1, JHK Layout Point Description 2, JHK Layout Point Description 3, JHK Layout Point Index, JHK Layout Point Layer, JHK Layout Point Number, JHK Layout Point Prefix, JHK Length, JHK LOD, JHK LOD Disclaimer, JHK MultiShot, JHK Offset, JHK Part Number, JHK Placeholder, JHK Revision By, JHK Revision Date, JHK Strut Nut Count, JHK Sub Assembly, JHK Symbol Description, JHK Tag Prefix, JHK Tag Suffix, JHK Width, O1, O2, R1, R2, R3, RD, SE1, SE2, SE3
- **Deprecated (4):** JHK Component Code, JHK Weight, JHK Weight Unit, Pipe End Prep

## Notes for the check itself

- **Revit versions:** a required category that the running Revit does not have must be skipped, not reported. All 180 are in the data for Revit 2024 and 2025. Revit 2026 and 2027 have no rows in the current data files (KTR5-5024), so whether any category was renamed or removed there was not checked.
- **Not checked:** what real projects are bound to today. Running the check as a report on a few projects would show it.
