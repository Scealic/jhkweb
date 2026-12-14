# Component duplicate file paths, 2026-12-14

Components in VCS Content that share a file path and file name with another component. A unique index on `dbo.Component (FilePath, FileName)` can only be added once each group is down to one component.

Left out because the index will leave them out: the file names `Ancillaries.itm` (1,566 components), `.-` (81) and `.itm` (6), which the derived-fields trigger gives components that have no real file yet.

For each group, change the lookups of all but one component so the trigger gives it another file name, or retire the extra components. A blank path counts as a path: two components with no path and the same file name are duplicates too.

**46 groups, 112 components.** Read from production on 2026-12-14; the Full Path filter button in the Access front end shows each group.

| File path | File name | Count | Component Ids |
|---|---|---|---|
| (blank) | `Hex Nut SS 316.DB` | 2 | 3543, 4014 |
| (blank) | `Screw Tek SS 304.DB` | 2 | 3447, 3482 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Bolts CS A193` | `Bolt Set STD CS ASTM A193 GR B7 CL150.itm` | 2 | 2315, 9022 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Deleted` | `Pipe SCH 10S SS ASTM A312 TP304L BVLxTOE.itm` | 2 | 72, 73 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel` | `Nipple Swage Concentric PE CS ASTM A234 WPB SCH 160.itm` | 2 | 7936, 9254 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel` | `Nipple Swage Concentric PE CS ASTM A234 WPB XS.itm` | 2 | 8022, 8348 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel` | `Nipple Swage Concentric PExMPT CS ASTM A234 WPB SCH 160.itm` | 2 | 8023, 9044 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Fittings Carbon Steel` | `Nipple Swage Eccentric PE CS ASTM A234 WPB SCH 160.itm` | 2 | 7982, 8349 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Generic\Pipe Stainless` | `Pipe SCH 40S SS ASTM A312 TP304L GRV.itm` | 14 | 84, 3454, 3455, 3456, 3457, 3458, 3459, 3460, 3461, 3462, 3463, 3464, 3465, 3466 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Georg Fischer\PROGEF Standard PP` | `Adapter FUxMPT Poly Pro PP-H SDR 11 - 727.itm` | 2 | 10090, 10091 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Metraflex\Accessory EPDM` | `Expansion Joint FL EPDM CL150 Liner - MSRCDEE.itm` | 2 | 6258, 9073 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Milwaukee\Valves Brass - Bronze LF` | `Check Valve FPT Brass LF ASTM B283 C27450 200 WOG - UP967.itm` | 2 | 2633, 9406 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Valex\Flanges Stainless` | `Stub End Long OWxFL SS ASTM A269 F304L BA - 201.itm` | 2 | 9791, 9800 |
| `\\vcdetailing\FABmep\DB\JHK Master Database 2022 (WIP)\ITEMS\Piping\Viega\Fittings Copper` | `Tee Bullhead PF CU ASME B16.22 C12200 - 2918.itm` | 2 | 377, 9292 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\-\Ancillaries` | `Rails Turn Vane Large Double.DB` | 2 | 3557, 3567 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\-\Ancillaries` | `Rails Turn Vane Large Single.DB` | 2 | 3556, 3566 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Columbia\Oval` | `Spiral Flat Oval Raw Galv.itm` | 2 | 6777, 6914 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\duravent` | `Wye Type B.itm` | 4 | 9168, 9186, 9187, 9188 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Air Handler Unit VAV LH.itm` | 2 | 7631, 7668 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Air Handler Unit VAV RH.itm` | 2 | 7639, 7669 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Air Handler Unit VAV w attenuator LH.itm` | 2 | 7640, 7670 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Air Handler Unit VAV w attenuator RH.itm` | 2 | 7642, 7671 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Air Handler Unit VAV w coil LH.itm` | 2 | 7643, 7672 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Air Handler Unit VAV w coil RH.itm` | 2 | 7644, 7673 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated` | `Hanger Full Saddle Galv.itm` | 5 | 8042, 9280, 9281, 9282, 9283 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Oval` | `Hanger Gripple Oval.itm` | 2 | 7628, 7663 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Oval` | `Hanger Seismic 2 way Oval.itm` | 2 | 7621, 7656 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Oval` | `Hanger Seismic 4 Way Oval.itm` | 2 | 7624, 7659 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular` | `Hanger Gripple Rect.itm` | 2 | 7629, 7666 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular` | `Hanger Seismic 2 way Rect.itm` | 2 | 7622, 7657 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular` | `Hanger Seismic 4 Way Rect.itm` | 2 | 7625, 7660 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular` | `Sleeve Rect.itm` | 2 | 5389, 5828 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Rectangular` | `Tap Square Flanged.itm` | 2 | 5815, 7713 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round` | `End Cap.itm` | 2 | 5218, 5865 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round` | `Hanger Seismic 2 way Round.itm` | 2 | 7623, 7658 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round` | `Hanger Seismic 4 Way Round.itm` | 2 | 7626, 7661 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round` | `Takeoff Straight on Flat with Damper.itm` | 2 | 5363, 6984 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Fabricated\Round` | `Wye 45 Round.itm` | 2 | 5390, 6180 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Nordfab` | `Elbow 90.itm` | 2 | 5374, 8672 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\Nordfab` | `Straight Pipe.itm` | 3 | 5234, 6607, 8676 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\PS Stack` | `Straight.itm` | 4 | 5309, 5310, 5311, 5376 |
| `\\vcdetailing\FABmep\DB\JHK SM Database (WIP)\ITEMS\Sheetmetal\PS Stack` | `Vent Wye.itm` | 2 | 5314, 5315 |
| `UNIFI` | `Pipe Support Insulated Slide CS HDG Pipe Shields - B1100.rfa` | 2 | 10503, 10554 |
| `UNIFI` | `Pipe Support Insulated Slide CS HDG Pipe Shields - B5200.rfa` | 2 | 10434, 10564 |
| `UNIFI` | `Spring Mount Mason - SLF-B2.rfa` | 2 | 7044, 7047 |
| `UNIFI` | `Strut Fitting Beam Clamp CS Unistrut - P2787.rfa` | 2 | 10447, 10502 |
