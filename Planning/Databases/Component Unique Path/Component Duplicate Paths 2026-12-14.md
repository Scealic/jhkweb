# Component duplicate paths

Components in `VCS Content` that share a file path and file name with another component, read on 2026-12-14. Each path must belong to one component before the unique index of KWDSS-55 can be created. `Ancillaries.itm` (1,566 components sharing one file) and the blank placeholders (`.-`, or no path) are left out: the index excludes them.

**120 components in 47 paths.** None of them is referenced by `ComponentSupportType`, `ComponentWeldType`, `ComponentTag` or `ComponentExternal`. Deleting a component also deletes its products (`ON DELETE CASCADE`); the history tables keep both.

| Kind | Paths | Proposed action |
|---|---|---|
| A. Identical values; only one component, or none, has products | 21 | Keep the one with products (or the lowest Id when none has any); delete the others. |
| B. No file name (`.itm`) | 3 | No products and no name: delete all, or finish them so the trigger builds a name. |
| C. Identical values; more than one has products | 13 | Keep the component whose product codes the ITM file holds; the other's codes may be in models. Decide each. |
| D. Values differ but build the same path | 10 | Correct the component that holds the wrong value, or make the name include the differing value (a File Name Modifier). Decide each. |

## Kind A

### `Bolt Set STD CS ASTM A193 GR B7 CL150.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Bolts CS A193`

| Component Id | Long Description | Products |
|---|---|---|
| 2315 | Bolt Set STD CL150 CS ASTM A193 GR B7 | 46 |
| 9022 | Bolt Set STD CL150 CS ASTM A193 GR B7 | 0 |

**Proposed:** Keep **2315**; delete 9022.

### `Nipple Swage Concentric PE CS ASTM A234 WPB SCH 160.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel`

| Component Id | Long Description | Products |
|---|---|---|
| 7936 | Nipple Swage Concentric PE SCH 160 CS ASTM A234 WPB | 32 |
| 9254 | Nipple Swage Concentric PE SCH 160 CS ASTM A234 WPB | 0 |

**Proposed:** Keep **7936**; delete 9254.

### `Nipple Swage Concentric PE CS ASTM A234 WPB XS.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel`

| Component Id | Long Description | Products |
|---|---|---|
| 8022 | Nipple Swage Concentric PE XS CS ASTM A234 WPB | 32 |
| 8348 | Nipple Swage Concentric PE XS CS ASTM A234 WPB | 0 |

**Proposed:** Keep **8022**; delete 8348.

### `Nipple Swage Eccentric PE CS ASTM A234 WPB SCH 160.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel`

| Component Id | Long Description | Products |
|---|---|---|
| 7982 | Nipple Swage Eccentric PE SCH 160 CS ASTM A234 WPB | 49 |
| 8349 | Nipple Swage Eccentric PE SCH 160 CS ASTM A234 WPB | 0 |

**Proposed:** Keep **7982**; delete 8349.

### `Pipe SCH 40S SS ASTM A312 TP304L GRV.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Pipe Stainless`

| Component Id | Long Description | Products |
|---|---|---|
| 84 | Pipe SCH 40S SS ASTM A312 TP304L | 23 |
| 3454 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3455 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3456 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3457 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3458 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3459 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3460 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3461 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3462 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3463 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3464 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3465 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |
| 3466 | Pipe SCH 40S SS ASTM A312 TP304L | 0 |

**Proposed:** Keep **84**; delete 3454, 3455, 3456, 3457, 3458, 3459, 3460, 3461, 3462, 3463, 3464, 3465, 3466.

### `Expansion Joint FL EPDM CL150 Liner - MSRCDEE.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Metraflex\Accessory EPDM`

| Component Id | Long Description | Products |
|---|---|---|
| 6258 | Expansion Joint FL CL150 Liner EPDM - MSRCDEE | 9 |
| 9073 | Expansion Joint FL CL150 Liner EPDM - MSRCDEE | 0 |

**Proposed:** Keep **6258**; delete 9073.

### `Check Valve FPT Brass LF ASTM B283 C27450 200 WOG - UP967.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Milwaukee\Valves Brass - Bronze LF`

| Component Id | Long Description | Products |
|---|---|---|
| 2633 | Check Valve FPT 200 WOG Brass LF ASTM B283 C27450 - UP967 | 9 |
| 9406 | Check Valve FPT 200 WOG Brass LF ASTM B283 C27450 - UP967 | 0 |

**Proposed:** Keep **2633**; delete 9406.

### `Tee Bullhead PF CU ASME B16.22 C12200 - 2918.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Viega\Fittings Copper`

| Component Id | Long Description | Products |
|---|---|---|
| 377 | Tee Bullhead PF CU ASME B16.22 C12200 - 2918 | 4 |
| 9292 | Tee Bullhead PF CU ASME B16.22 C12200 - 2918 | 0 |

**Proposed:** Keep **377**; delete 9292.

### `Wye Type B.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\duravent`

| Component Id | Long Description | Products |
|---|---|---|
| 9168 | Wye Type B | 15 |
| 9186 | Wye Type B | 0 |
| 9187 | Wye Type B | 0 |
| 9188 | Wye Type B | 0 |

**Proposed:** Keep **9168**; delete 9186, 9187, 9188.

### `Hanger Full Saddle Galv.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 8042 | Hanger Full Saddle Galv | 0 |
| 9280 | Hanger Full Saddle Galv | 0 |
| 9281 | Hanger Full Saddle Galv | 0 |
| 9282 | Hanger Full Saddle Galv | 0 |
| 9283 | Hanger Full Saddle Galv | 0 |

**Proposed:** Keep **8042**; delete 9280, 9281, 9282, 9283.

### `Hanger Seismic 2 way Oval.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Oval`

| Component Id | Long Description | Products |
|---|---|---|
| 7621 | Hanger Seismic 2 way Oval | 0 |
| 7656 | Hanger Seismic 2 way Oval | 0 |

**Proposed:** Keep **7621**; delete 7656.

### `Hanger Seismic 4 Way Oval.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Oval`

| Component Id | Long Description | Products |
|---|---|---|
| 7624 | Hanger Seismic 4 Way Oval | 0 |
| 7659 | Hanger Seismic 4 Way Oval | 0 |

**Proposed:** Keep **7624**; delete 7659.

### `Hanger Seismic 2 way Rect.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular`

| Component Id | Long Description | Products |
|---|---|---|
| 7622 | Hanger Seismic 2 way Rect | 0 |
| 7657 | Hanger Seismic 2 way Rect | 0 |

**Proposed:** Keep **7622**; delete 7657.

### `Hanger Seismic 4 Way Rect.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular`

| Component Id | Long Description | Products |
|---|---|---|
| 7625 | Hanger Seismic 4 Way Rect | 0 |
| 7660 | Hanger Seismic 4 Way Rect | 0 |

**Proposed:** Keep **7625**; delete 7660.

### `Hanger Seismic 2 way Round.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round`

| Component Id | Long Description | Products |
|---|---|---|
| 7623 | Hanger Seismic 2 way Round | 0 |
| 7658 | Hanger Seismic 2 way Round | 0 |

**Proposed:** Keep **7623**; delete 7658.

### `Hanger Seismic 4 Way Round.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round`

| Component Id | Long Description | Products |
|---|---|---|
| 7626 | Hanger Seismic 4 Way Round | 0 |
| 7661 | Hanger Seismic 4 Way Round | 0 |

**Proposed:** Keep **7626**; delete 7661.

### `Straight.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\PS Stack`

| Component Id | Long Description | Products |
|---|---|---|
| 5309 | Straight | 0 |
| 5310 | Straight | 0 |
| 5311 | Straight | 0 |
| 5376 | Straight | 0 |

**Proposed:** Keep **5309**; delete 5310, 5311, 5376.

### `Vent Wye.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\PS Stack`

| Component Id | Long Description | Products |
|---|---|---|
| 5314 | Vent Wye | 0 |
| 5315 | Vent Wye | 0 |

**Proposed:** Keep **5314**; delete 5315.

### `Pipe Support Insulated Slide CS HDG Pipe Shields - B1100.rfa`

`UNIFI`

| Component Id | Long Description | Products |
|---|---|---|
| 10503 | Pipe Support Insulated Slide CS HDG - B1100 | 147 |
| 10554 | Pipe Support Insulated Slide CS HDG - B1100 | 0 |

**Proposed:** Keep **10503**; delete 10554.

### `Spring Mount Mason - SLF-B2.rfa`

`UNIFI`

| Component Id | Long Description | Products |
|---|---|---|
| 7044 | Spring Mount - SLF-B2 | 4 |
| 7047 | Spring Mount - SLF-B2 | 0 |

**Proposed:** Keep **7044**; delete 7047.

### `Strut Fitting Beam Clamp CS Unistrut - P2787.rfa`

`UNIFI`

| Component Id | Long Description | Products |
|---|---|---|
| 10447 | Strut Fitting Beam Clamp CS - P2787 | 6 |
| 10502 | Strut Fitting Beam Clamp CS - P2787 | 0 |

**Proposed:** Keep **10447**; delete 10502.

## Kind B

### `.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\-`

| Component Id | Long Description | Products |
|---|---|---|
| 8100 |  | 0 |
| 8869 |  | 0 |
| 9284 |  | 0 |

**Proposed:** Delete 8100, 8869, 9284, or finish them.

### `.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\PS Stack`

| Component Id | Long Description | Products |
|---|---|---|
| 5378 |  | 0 |
| 5379 |  | 0 |
| 5380 |  | 0 |
| 5381 |  | 0 |
| 5382 |  | 0 |
| 5383 |  | 0 |

**Proposed:** Delete 5378, 5379, 5380, 5381, 5382, 5383, or finish them.

### `.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Unistrut`

| Component Id | Long Description | Products |
|---|---|---|
| 5318 |  | 0 |
| 5319 |  | 0 |
| 5320 |  | 0 |

**Proposed:** Delete 5318, 5319, 5320, or finish them.

## Kind C

### `Pipe SCH 10S SS ASTM A312 TP304L BVLxTOE.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Deleted`

| Component Id | Long Description | Products |
|---|---|---|
| 72 | Pipe SCH 10S SS ASTM A312 TP304L | 22 |
| 73 | Pipe SCH 10S SS ASTM A312 TP304L | 22 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Nipple Swage Concentric PExMPT CS ASTM A234 WPB SCH 160.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel`

| Component Id | Long Description | Products |
|---|---|---|
| 8023 | Nipple Swage Concentric PExMPT SCH 160 CS ASTM A234 WPB | 32 |
| 9044 | Nipple Swage Concentric PExMPT SCH 160 CS ASTM A234 WPB | 32 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Adapter FUxMPT Poly Pro PP-H SDR 11 - 727.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Georg Fischer\PROGEF Standard PP`

| Component Id | Long Description | Products |
|---|---|---|
| 10090 | Adapter FUxMPT SDR 11 Poly Pro PP-H - 727 | 6 |
| 10091 | Adapter FUxMPT SDR 11 Poly Pro PP-H - 727 | 6 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Stub End Long OWxFL SS ASTM A269 F304L BA - 201.itm`

`\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Valex\Flanges Stainless`

| Component Id | Long Description | Products |
|---|---|---|
| 9791 | Stub End Long OWxFL SS ASTM A269 F304L BA - 201 | 9 |
| 9800 | Stub End Long OWxFL SS ASTM A269 F304L BA - 201 | 9 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Rails Turn Vane Large Double.DB`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\-\Ancillaries`

| Component Id | Long Description | Products |
|---|---|---|
| 3557 | Rails Turn Vane Large Double | 1 |
| 3567 | Rails Turn Vane Large Double | 1 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Rails Turn Vane Large Single.DB`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\-\Ancillaries`

| Component Id | Long Description | Products |
|---|---|---|
| 3556 | Rails Turn Vane Large Single | 1 |
| 3566 | Rails Turn Vane Large Single | 1 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Air Handler Unit VAV LH.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 7631 | Air Handler Unit VAV LH | 11 |
| 7668 | Air Handler Unit VAV LH | 11 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Air Handler Unit VAV RH.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 7639 | Air Handler Unit VAV RH | 11 |
| 7669 | Air Handler Unit VAV RH | 11 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Air Handler Unit VAV w attenuator LH.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 7640 | Air Handler Unit VAV w attenuator LH | 11 |
| 7670 | Air Handler Unit VAV w attenuator LH | 11 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Air Handler Unit VAV w attenuator RH.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 7642 | Air Handler Unit VAV w attenuator RH | 11 |
| 7671 | Air Handler Unit VAV w attenuator RH | 11 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Air Handler Unit VAV w coil LH.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 7643 | Air Handler Unit VAV w coil LH | 22 |
| 7672 | Air Handler Unit VAV w coil LH | 22 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Air Handler Unit VAV w coil RH.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated`

| Component Id | Long Description | Products |
|---|---|---|
| 7644 | Air Handler Unit VAV w coil RH | 22 |
| 7673 | Air Handler Unit VAV w coil RH | 22 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one.

### `Pipe Support Insulated Slide CS HDG Pipe Shields - B5200.rfa`

`UNIFI`

| Component Id | Long Description | Products |
|---|---|---|
| 10434 | Pipe Support Insulated Slide CS HDG - B5200 | 147 |
| 10564 | Pipe Support Insulated Slide CS HDG - B5200 | 147 |

**Proposed:** Decide which component's product codes the ITM file holds; keep that one. Their product sizes differ.

## Kind D

### `Spiral Flat Oval Raw Galv.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Columbia\Oval`

| Component Id | Long Description | Products |
|---|---|---|
| 6777 | Spiral Raw Galv | 19 |
| 6914 | Spiral Raw Galv | 19 |

**Proposed:** They differ in MaterialCode: 6777 has [AlternateLookup] (2); 6914 has - (1).

### `Hanger Gripple Oval.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Oval`

| Component Id | Long Description | Products |
|---|---|---|
| 7628 | Hanger Gripple Oval | 0 |
| 7663 | Hanger Gripple Oval | 0 |

**Proposed:** They differ in FileType: 7628 has Fabrication Item (2); 7663 has Fabrication Item Product Listed (5).

### `Hanger Gripple Rect.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular`

| Component Id | Long Description | Products |
|---|---|---|
| 7629 | Hanger Gripple Rect | 0 |
| 7666 | Hanger Gripple Rect | 0 |

**Proposed:** They differ in FileType: 7629 has Fabrication Item (2); 7666 has Fabrication Item Product Listed (5).

### `Sleeve Rect.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular`

| Component Id | Long Description | Products |
|---|---|---|
| 5389 | Sleeve Rect | 0 |
| 5828 | Sleeve Rect | 0 |

**Proposed:** They differ in CategoryType, MainSchedule: 5389 has Sleeve (30), - (1); 5828 has Fittings (4), [AlternateLookup] (2).

### `Tap Square Flanged.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular`

| Component Id | Long Description | Products |
|---|---|---|
| 5815 | Tap Square Flanged | 0 |
| 7713 | Tap Square Flanged | 0 |

**Proposed:** They differ in ConnectionType, MainSchedule, SubCategory, SubCategoryModifierAlpha: 5815 has Flanged (266), [AlternateLookup] (2), - (1), Square (220); 7713 has - (1), - (1), Square (645), Flanged (295).

### `End Cap.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round`

| Component Id | Long Description | Products |
|---|---|---|
| 5218 | End Cap | 0 |
| 5865 | End Cap | 0 |

**Proposed:** They differ in MainSchedule: 5218 has - (1); 5865 has [AlternateLookup] (2).

### `Takeoff Straight on Flat with Damper.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round`

| Component Id | Long Description | Products |
|---|---|---|
| 5363 | Takeoff Straight on Flat with Damper | 0 |
| 6984 | Takeoff Straight on Flat with Damper | 0 |

**Proposed:** They differ in MainSchedule: 5363 has - (1); 6984 has [AlternateLookup] (2).

### `Wye 45 Round.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round`

| Component Id | Long Description | Products |
|---|---|---|
| 5390 | Wye 45 Round | 0 |
| 6180 | Wye 45 Round | 0 |

**Proposed:** They differ in MainSchedule, SubCategoryModifierAlpha: 5390 has - (1), Round (223); 6180 has [AlternateLookup] (2), Round (117).

### `Elbow 90.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Nordfab`

| Component Id | Long Description | Products |
|---|---|---|
| 5374 | Elbow 90 | 0 |
| 8672 | Elbow 90 | 38 |

**Proposed:** They differ in FileType: 5374 has Fabrication Item (2); 8672 has Fabrication Item Product Listed (5).

### `Straight Pipe.itm`

`\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Nordfab`

| Component Id | Long Description | Products |
|---|---|---|
| 5234 | Straight Pipe | 0 |
| 6607 | Straight Pipe | 30 |
| 8676 | Straight Pipe | 30 |

**Proposed:** They differ in Category, ComponentModifier, FileType, SubCategoryModifierAlpha: 5234 has Straight Pipe (558), - (1), Fabrication Item (2), - (1); 6607 has Straight (329), Pipe (195), Fabrication Item (2), - (149); 8676 has Straight Pipe (558), - (1), Fabrication Item Product Listed (5), - (1).
