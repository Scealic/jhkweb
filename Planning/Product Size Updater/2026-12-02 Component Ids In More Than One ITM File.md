# Component Ids in more than one ITM file

2026-12-02. From the product size CSV file `ALL_VL_Cod_Source_From_ITM.csv` (148,093 rows, 6,779 component Ids) and the development copy of VCS Content (`VCS Content Dev`), read only. A component Id is the part of the Product Code before the dash. Two ITM files are the same when their paths after the `items` folder match, ignoring letter case, as the Product Size Updater compares them (PSU-115).

**7 component Ids** appear in more than one ITM file, each in exactly two; 528 rows in all. Grouped by component Id, then by ITM file (path after `items`).

## Findings

- **No Product Code is in both files.** Each pair splits the component's product indexes between the two files, so the second file isn't a copy holding the same products: it holds other products under the same component Id.
- **122 of the 135 Not Component ITM File rows** on the real file come from these seven components: 270 (3), 1754 (4), 7118 (114) and 9654 (1). The other 13 are components that appear in one ITM file in the CSV whose path differs from the one `dbo.Component` holds, or for which it holds none.
- **7118:** the Projects copy (`Projects/Kiaser`) holds 114 products the database doesn't have, under the same component Id as the Generic file. Adding them would put a project copy's products under the Generic component.
- **270:** NH-42A and NH-42B are two different ITM files in the same folder with one component Id. The database holds NH-42B; NH-42A's three products are missing.
- **9654:** the Generic Alloy 20 flange and a Deprecated stainless steel (F304) flange share one component Id: different items.
- **8587, 9903, 9942:** every row of both files is already in the database, so they cause no rows to add; for 9903 the database's ITM file is the project copy (`Projects/NWN MILLER`), not the Cameron original, and for 9942 it is the `PPP` file, not the `Projects/Micron` one.

The Result column is what the Product Size Updater shows for the row: SQL Size Matches or SQL Size Differs when the database has the product; otherwise SQL Index Differs when exactly one other product of the component, with no CSV row of its own, has the size (inch marks, spaces and letter case ignored); otherwise No SQL Product (Data To Add) from the component's own ITM file, and Not Component ITM File from the other one. "In the other file" says whether the same Product Code is also in the component's other ITM file.

## Summary

| Component | ITM files | Rows per ITM file | Database ITM file is | Codes in both files | Codes whose sizes differ |
|---|---|---|---|---|---|
| [270](#component-270) | 2 | 1, 3 | file 1 | 0 | 0 |
| [1754](#component-1754) | 2 | 6, 4 | file 1 | 0 | 0 |
| [7118](#component-7118) | 2 | 101, 114 | file 1 | 0 | 0 |
| [8587](#component-8587) | 2 | 202, 68 | file 1 | 0 | 0 |
| [9654](#component-9654) | 2 | 20, 1 | file 1 | 0 | 0 |
| [9903](#component-9903) | 2 | 1, 1 | file 2 | 0 | 0 |
| [9942](#component-9942) | 2 | 5, 1 | file 2 | 0 | 0 |

## Component 270

- **ITM file in `dbo.Component`:** `Piping/Charlotte/DWV Fittings Cast Iron/P-Trap w 0.5'' Primer Tap NH CI ASTM A888 - NH-42B.itm`

### File 1: `Piping/Charlotte/DWV Fittings Cast Iron/P-Trap w 0.5'' Primer Tap NH CI ASTM A888 - NH-42B.itm`

- 1 row; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 270-001 | 6'' | 6'' | no | SQL Size Matches |

### File 2: `Piping/Charlotte/DWV Fittings Cast Iron/P-Trap w 0.5'' Primer Tap NH CI ASTM A888 - NH-42A.itm`

- 3 rows; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 270-002 | 3'' | (none) | no | Not Component ITM File |
| 270-003 | 4'' | (none) | no | Not Component ITM File |
| 270-004 | 6'' | (none) | no | Not Component ITM File |

## Component 1754

- **ITM file in `dbo.Component`:** `Piping/Aquatherm/Fittings Polypropylene/Elbow 45 Segmented FU Poly Pro ASTM F2389 Blue SDR 17.6.itm`

### File 1: `Piping/Aquatherm/Fittings Polypropylene/Elbow 45 Segmented FU Poly Pro ASTM F2389 Blue SDR 17.6.itm`

- 6 rows; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 1754-001 | 12'' | 12'' | no | SQL Size Matches |
| 1754-002 | 14'' | 14'' | no | SQL Size Matches |
| 1754-003 | 16'' | 16'' | no | SQL Size Matches |
| 1754-004 | 18'' | 18'' | no | SQL Size Matches |
| 1754-005 | 20'' | 20'' | no | SQL Size Matches |
| 1754-006 | 24'' | 24'' | no | SQL Size Matches |

### File 2: `Piping/Deprecated/Elbow 45 FU Poly Pro ASTM F2389 Blue SDR 17.6.itm`

- 4 rows; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 1754-007 | 18'' | (none) | no | Not Component ITM File |
| 1754-008 | 20'' | (none) | no | Not Component ITM File |
| 1754-009 | 22'' | (none) | no | Not Component ITM File |
| 1754-010 | 24'' | (none) | no | Not Component ITM File |

## Component 7118

- **ITM file in `dbo.Component`:** `Piping/Generic/Fittings Carbon Steel/Tee Reducing BW CS ASTM A234 WPB STD WT.itm`

### File 1: `Piping/Generic/Fittings Carbon Steel/Tee Reducing BW CS ASTM A234 WPB STD WT.itm`

- 101 rows; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 7118-001 | 3/4''x1/2'' | 3/4''x1/2'' | no | SQL Size Matches |
| 7118-002 | 1''x1/2'' | 1''x1/2'' | no | SQL Size Matches |
| 7118-003 | 1''x3/4'' | 1''x3/4'' | no | SQL Size Matches |
| 7118-004 | 1-1/4''x1/2'' | 1-1/4''x1/2'' | no | SQL Size Matches |
| 7118-005 | 1-1/4''x3/4'' | 1-1/4''x3/4'' | no | SQL Size Matches |
| 7118-006 | 1-1/4''x1'' | 1-1/4''x1'' | no | SQL Size Matches |
| 7118-007 | 1-1/2''x1/2'' | 1-1/2''x1/2'' | no | SQL Size Matches |
| 7118-008 | 1-1/2''x3/4'' | 1-1/2''x3/4'' | no | SQL Size Matches |
| 7118-009 | 1-1/2''x1'' | 1-1/2''x1'' | no | SQL Size Matches |
| 7118-010 | 1-1/2''x1-1/4'' | 1-1/2''x1-1/4'' | no | SQL Size Matches |
| 7118-011 | 2''x3/4'' | 2''x3/4'' | no | SQL Size Matches |
| 7118-012 | 2''x1'' | 2''x1'' | no | SQL Size Matches |
| 7118-013 | 2''x1-1/4'' | 2''x1-1/4'' | no | SQL Size Matches |
| 7118-014 | 2''x1-1/2'' | 2''x1-1/2'' | no | SQL Size Matches |
| 7118-015 | 2-1/2''x1'' | 2-1/2''x1'' | no | SQL Size Matches |
| 7118-016 | 2-1/2''x1-1/4'' | 2-1/2''x1-1/4'' | no | SQL Size Matches |
| 7118-017 | 2-1/2''x1-1/2'' | 2-1/2''x1-1/2'' | no | SQL Size Matches |
| 7118-018 | 2-1/2''x2'' | 2-1/2''x2'' | no | SQL Size Matches |
| 7118-019 | 3''x1'' | 3''x1'' | no | SQL Size Matches |
| 7118-020 | 3''x1-1/4'' | 3''x1-1/4'' | no | SQL Size Matches |
| 7118-021 | 3''x1-1/2'' | 3''x1-1/2'' | no | SQL Size Matches |
| 7118-022 | 3''x2'' | 3''x2'' | no | SQL Size Matches |
| 7118-023 | 3''x2-1/2'' | 3''x2-1/2'' | no | SQL Size Matches |
| 7118-024 | 3-1/2''x1-1/2'' | 3-1/2''x1-1/2'' | no | SQL Size Matches |
| 7118-025 | 3-1/2''x2'' | 3-1/2''x2'' | no | SQL Size Matches |
| 7118-026 | 3-1/2''x2-1/2'' | 3-1/2''x2-1/2'' | no | SQL Size Matches |
| 7118-027 | 3-1/2''x3'' | 3-1/2''x3'' | no | SQL Size Matches |
| 7118-028 | 4''x1-1/2'' | 4''x1-1/2'' | no | SQL Size Matches |
| 7118-029 | 4''x2'' | 4''x2'' | no | SQL Size Matches |
| 7118-030 | 4''x2-1/2'' | 4''x2-1/2'' | no | SQL Size Matches |
| 7118-031 | 4''x3'' | 4''x3'' | no | SQL Size Matches |
| 7118-032 | 4''x3-1/2'' | 4''x3-1/2'' | no | SQL Size Matches |
| 7118-033 | 5''x2'' | 5''x2'' | no | SQL Size Matches |
| 7118-034 | 5''x2-1/2'' | 5''x2-1/2'' | no | SQL Size Matches |
| 7118-035 | 5''x3'' | 5''x3'' | no | SQL Size Matches |
| 7118-036 | 5''x3-1/2'' | 5''x3-1/2'' | no | SQL Size Matches |
| 7118-037 | 5''x4'' | 5''x4'' | no | SQL Size Matches |
| 7118-038 | 6''x2'' | 6''x2'' | no | SQL Size Matches |
| 7118-039 | 6''x2-1/2'' | 6''x2-1/2'' | no | SQL Size Matches |
| 7118-040 | 6''x3'' | 6''x3'' | no | SQL Size Matches |
| 7118-041 | 6''x3-1/2'' | 6''x3-1/2'' | no | SQL Size Matches |
| 7118-042 | 6''x4'' | 6''x4'' | no | SQL Size Matches |
| 7118-043 | 6''x5'' | 6''x5'' | no | SQL Size Matches |
| 7118-044 | 8''x3'' | 8''x3'' | no | SQL Size Matches |
| 7118-045 | 8''x3-1/2'' | 8''x3-1/2'' | no | SQL Size Matches |
| 7118-046 | 8''x4'' | 8''x4'' | no | SQL Size Matches |
| 7118-047 | 8''x5'' | 8''x5'' | no | SQL Size Matches |
| 7118-048 | 8''x6'' | 8''x6'' | no | SQL Size Matches |
| 7118-049 | 10''x3'' | 10''x3'' | no | SQL Size Matches |
| 7118-050 | 10''x4'' | 10''x4'' | no | SQL Size Matches |
| 7118-051 | 10''x5'' | 10''x5'' | no | SQL Size Matches |
| 7118-052 | 10''x6'' | 10''x6'' | no | SQL Size Matches |
| 7118-053 | 10''x8'' | 10''x8'' | no | SQL Size Matches |
| 7118-054 | 12''x4'' | 12''x4'' | no | SQL Size Matches |
| 7118-055 | 12''x5'' | 12''x5'' | no | SQL Size Matches |
| 7118-056 | 12''x6'' | 12''x6'' | no | SQL Size Matches |
| 7118-057 | 12''x8'' | 12''x8'' | no | SQL Size Matches |
| 7118-058 | 12''x10'' | 12''x10'' | no | SQL Size Matches |
| 7118-059 | 14''x6'' | 14''x6'' | no | SQL Size Matches |
| 7118-060 | 14''x8'' | 14''x8'' | no | SQL Size Matches |
| 7118-061 | 14''x10'' | 14''x10'' | no | SQL Size Matches |
| 7118-062 | 14''x12'' | 14''x12'' | no | SQL Size Matches |
| 7118-063 | 16''x6'' | 16''x6'' | no | SQL Size Matches |
| 7118-064 | 16''x8'' | 16''x8'' | no | SQL Size Matches |
| 7118-065 | 16''x10'' | 16''x10'' | no | SQL Size Matches |
| 7118-066 | 16''x12'' | 16''x12'' | no | SQL Size Matches |
| 7118-067 | 16''x14'' | 16''x14'' | no | SQL Size Matches |
| 7118-068 | 18''x8'' | 18''x8'' | no | SQL Size Matches |
| 7118-069 | 18''x10'' | 18''x10'' | no | SQL Size Matches |
| 7118-070 | 18''x12'' | 18''x12'' | no | SQL Size Matches |
| 7118-071 | 18''x14'' | 18''x14'' | no | SQL Size Matches |
| 7118-072 | 18''x16'' | 18''x16'' | no | SQL Size Matches |
| 7118-073 | 20''x8'' | 20''x8'' | no | SQL Size Matches |
| 7118-074 | 20''x10'' | 20''x10'' | no | SQL Size Matches |
| 7118-075 | 20''x12'' | 20''x12'' | no | SQL Size Matches |
| 7118-076 | 20''x14'' | 20''x14'' | no | SQL Size Matches |
| 7118-077 | 20''x16'' | 20''x16'' | no | SQL Size Matches |
| 7118-078 | 20''x18'' | 20''x18'' | no | SQL Size Matches |
| 7118-079 | 24''x10'' | 24''x10'' | no | SQL Size Matches |
| 7118-080 | 24''x12'' | 24''x12'' | no | SQL Size Matches |
| 7118-081 | 24''x14'' | 24''x14'' | no | SQL Size Matches |
| 7118-082 | 24''x16'' | 24''x16'' | no | SQL Size Matches |
| 7118-083 | 24''x18'' | 24''x18'' | no | SQL Size Matches |
| 7118-084 | 24''x20'' | 24''x20'' | no | SQL Size Matches |
| 7118-085 | 30''x16'' | 30''x16'' | no | SQL Size Matches |
| 7118-086 | 30''x18'' | 30''x18'' | no | SQL Size Matches |
| 7118-087 | 30''x20'' | 30''x20'' | no | SQL Size Matches |
| 7118-088 | 30''x24'' | 30''x24'' | no | SQL Size Matches |
| 7118-089 | 36''x18'' | 36''x18'' | no | SQL Size Matches |
| 7118-090 | 36''x20'' | 36''x20'' | no | SQL Size Matches |
| 7118-091 | 36''x24'' | 36''x24'' | no | SQL Size Matches |
| 7118-092 | 36''x30'' | 36''x30'' | no | SQL Size Matches |
| 7118-093 | 42''x20'' | 42''x20'' | no | SQL Size Matches |
| 7118-094 | 42''x24'' | 42''x24'' | no | SQL Size Matches |
| 7118-095 | 42''x30'' | 42''x30'' | no | SQL Size Matches |
| 7118-096 | 42''x36'' | 42''x36'' | no | SQL Size Matches |
| 7118-097 | 48''x24'' | 48''x24'' | no | SQL Size Matches |
| 7118-098 | 48''x30'' | 48''x30'' | no | SQL Size Matches |
| 7118-099 | 48''x36'' | 48''x36'' | no | SQL Size Matches |
| 7118-100 | 48''x42'' | 48''x42'' | no | SQL Size Matches |
| 7118-101 | 36''x16'' | (none) | no | No SQL Product (Data To Add) |

### File 2: `Piping/Projects/Kiaser/CS BW/Tee Reducing BW CS ASTM A234 WPB STD WT.itm`

- 114 rows; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 7118-102 | 28''x18'' | (none) | no | Not Component ITM File |
| 7118-103 | 28''x20'' | (none) | no | Not Component ITM File |
| 7118-104 | 28''x22'' | (none) | no | Not Component ITM File |
| 7118-105 | 28''x24'' | (none) | no | Not Component ITM File |
| 7118-106 | 28''x26'' | (none) | no | Not Component ITM File |
| 7118-107 | 30''x10'' | (none) | no | Not Component ITM File |
| 7118-108 | 30''x12'' | (none) | no | Not Component ITM File |
| 7118-109 | 30''x14'' | (none) | no | Not Component ITM File |
| 7118-110 | 30''x16'' | (none) | no | Not Component ITM File |
| 7118-111 | 30''x18'' | (none) | no | Not Component ITM File |
| 7118-112 | 30''x20'' | (none) | no | Not Component ITM File |
| 7118-113 | 30''x22'' | (none) | no | Not Component ITM File |
| 7118-114 | 30''x24'' | (none) | no | Not Component ITM File |
| 7118-115 | 30''x26'' | (none) | no | Not Component ITM File |
| 7118-116 | 30''x28'' | (none) | no | Not Component ITM File |
| 7118-117 | 32''x14'' | (none) | no | Not Component ITM File |
| 7118-118 | 32''x16'' | (none) | no | Not Component ITM File |
| 7118-119 | 32''x18'' | (none) | no | Not Component ITM File |
| 7118-120 | 32''x20'' | (none) | no | Not Component ITM File |
| 7118-121 | 32''x22'' | (none) | no | Not Component ITM File |
| 7118-122 | 32''x24'' | (none) | no | Not Component ITM File |
| 7118-123 | 32''x26'' | (none) | no | Not Component ITM File |
| 7118-124 | 32''x28'' | (none) | no | Not Component ITM File |
| 7118-125 | 32''x30'' | (none) | no | Not Component ITM File |
| 7118-126 | 34''x16'' | (none) | no | Not Component ITM File |
| 7118-127 | 34''x18'' | (none) | no | Not Component ITM File |
| 7118-128 | 34''x20'' | (none) | no | Not Component ITM File |
| 7118-129 | 34''x22'' | (none) | no | Not Component ITM File |
| 7118-130 | 34''x24'' | (none) | no | Not Component ITM File |
| 7118-131 | 34''x26'' | (none) | no | Not Component ITM File |
| 7118-132 | 34''x28'' | (none) | no | Not Component ITM File |
| 7118-133 | 34''x30'' | (none) | no | Not Component ITM File |
| 7118-134 | 34''x32'' | (none) | no | Not Component ITM File |
| 7118-135 | 36''x16'' | (none) | no | Not Component ITM File |
| 7118-136 | 36''x18'' | (none) | no | Not Component ITM File |
| 7118-137 | 36''x20'' | (none) | no | Not Component ITM File |
| 7118-138 | 36''x22'' | (none) | no | Not Component ITM File |
| 7118-139 | 36''x24'' | (none) | no | Not Component ITM File |
| 7118-140 | 36''x26'' | (none) | no | Not Component ITM File |
| 7118-141 | 36''x28'' | (none) | no | Not Component ITM File |
| 7118-142 | 36''x30'' | (none) | no | Not Component ITM File |
| 7118-143 | 36''x32'' | (none) | no | Not Component ITM File |
| 7118-144 | 36''x34'' | (none) | no | Not Component ITM File |
| 7118-145 | 38''x18'' | (none) | no | Not Component ITM File |
| 7118-146 | 38''x20'' | (none) | no | Not Component ITM File |
| 7118-147 | 38''x22'' | (none) | no | Not Component ITM File |
| 7118-148 | 38''x24'' | (none) | no | Not Component ITM File |
| 7118-149 | 38''x26'' | (none) | no | Not Component ITM File |
| 7118-150 | 38''x28'' | (none) | no | Not Component ITM File |
| 7118-151 | 38''x30'' | (none) | no | Not Component ITM File |
| 7118-152 | 38''x32'' | (none) | no | Not Component ITM File |
| 7118-153 | 38''x34'' | (none) | no | Not Component ITM File |
| 7118-154 | 38''x36'' | (none) | no | Not Component ITM File |
| 7118-155 | 40''x18'' | (none) | no | Not Component ITM File |
| 7118-156 | 40''x20'' | (none) | no | Not Component ITM File |
| 7118-157 | 40''x22'' | (none) | no | Not Component ITM File |
| 7118-158 | 40''x24'' | (none) | no | Not Component ITM File |
| 7118-159 | 40''x26'' | (none) | no | Not Component ITM File |
| 7118-160 | 40''x28'' | (none) | no | Not Component ITM File |
| 7118-161 | 40''x30'' | (none) | no | Not Component ITM File |
| 7118-162 | 40''x32'' | (none) | no | Not Component ITM File |
| 7118-163 | 40''x34'' | (none) | no | Not Component ITM File |
| 7118-164 | 40''x36'' | (none) | no | Not Component ITM File |
| 7118-165 | 40''x38'' | (none) | no | Not Component ITM File |
| 7118-166 | 42''x16'' | (none) | no | Not Component ITM File |
| 7118-167 | 42''x18'' | (none) | no | Not Component ITM File |
| 7118-168 | 42''x20'' | (none) | no | Not Component ITM File |
| 7118-169 | 42''x22'' | (none) | no | Not Component ITM File |
| 7118-170 | 42''x24'' | (none) | no | Not Component ITM File |
| 7118-171 | 42''x26'' | (none) | no | Not Component ITM File |
| 7118-172 | 42''x28'' | (none) | no | Not Component ITM File |
| 7118-173 | 42''x30'' | (none) | no | Not Component ITM File |
| 7118-174 | 42''x32'' | (none) | no | Not Component ITM File |
| 7118-175 | 42''x34'' | (none) | no | Not Component ITM File |
| 7118-176 | 42''x36'' | (none) | no | Not Component ITM File |
| 7118-177 | 42''x38'' | (none) | no | Not Component ITM File |
| 7118-178 | 42''x40'' | (none) | no | Not Component ITM File |
| 7118-179 | 44''x20'' | (none) | no | Not Component ITM File |
| 7118-180 | 44''x22'' | (none) | no | Not Component ITM File |
| 7118-181 | 44''x24'' | (none) | no | Not Component ITM File |
| 7118-182 | 44''x26'' | (none) | no | Not Component ITM File |
| 7118-183 | 44''x28'' | (none) | no | Not Component ITM File |
| 7118-184 | 44''x30'' | (none) | no | Not Component ITM File |
| 7118-185 | 44''x32'' | (none) | no | Not Component ITM File |
| 7118-186 | 44''x34'' | (none) | no | Not Component ITM File |
| 7118-187 | 44''x36'' | (none) | no | Not Component ITM File |
| 7118-188 | 44''x38'' | (none) | no | Not Component ITM File |
| 7118-189 | 44''x40'' | (none) | no | Not Component ITM File |
| 7118-190 | 44''x42'' | (none) | no | Not Component ITM File |
| 7118-191 | 46''x22'' | (none) | no | Not Component ITM File |
| 7118-192 | 46''x24'' | (none) | no | Not Component ITM File |
| 7118-193 | 46''x26'' | (none) | no | Not Component ITM File |
| 7118-194 | 46''x28'' | (none) | no | Not Component ITM File |
| 7118-195 | 46''x30'' | (none) | no | Not Component ITM File |
| 7118-196 | 46''x32'' | (none) | no | Not Component ITM File |
| 7118-197 | 46''x34'' | (none) | no | Not Component ITM File |
| 7118-198 | 46''x36'' | (none) | no | Not Component ITM File |
| 7118-199 | 46''x38'' | (none) | no | Not Component ITM File |
| 7118-200 | 46''x40'' | (none) | no | Not Component ITM File |
| 7118-201 | 46''x42'' | (none) | no | Not Component ITM File |
| 7118-202 | 46''x44'' | (none) | no | Not Component ITM File |
| 7118-203 | 48''x22'' | (none) | no | Not Component ITM File |
| 7118-204 | 48''x24'' | (none) | no | Not Component ITM File |
| 7118-205 | 48''x26'' | (none) | no | Not Component ITM File |
| 7118-206 | 48''x28'' | (none) | no | Not Component ITM File |
| 7118-207 | 48''x30'' | (none) | no | Not Component ITM File |
| 7118-208 | 48''x32'' | (none) | no | Not Component ITM File |
| 7118-209 | 48''x34'' | (none) | no | Not Component ITM File |
| 7118-210 | 48''x36'' | (none) | no | Not Component ITM File |
| 7118-211 | 48''x38'' | (none) | no | Not Component ITM File |
| 7118-212 | 48''x40'' | (none) | no | Not Component ITM File |
| 7118-213 | 48''x42'' | (none) | no | Not Component ITM File |
| 7118-214 | 48''x44'' | (none) | no | Not Component ITM File |
| 7118-215 | 48''x46'' | (none) | no | Not Component ITM File |

## Component 8587

- **ITM file in `dbo.Component`:** `Piping/Bonney Forge/Fittings Forged Steel/Olet Threaded Reducing MSS SP-97 FPT FS ASTM A105 3000#.itm`

### File 1: `Piping/Bonney Forge/Fittings Forged Steel/Olet Threaded Reducing MSS SP-97 FPT FS ASTM A105 3000#.itm`

- 202 rows; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 8587-001 | 1/8''on3/8'' | 1/8''on3/8'' | no | SQL Size Matches |
| 8587-002 | 1/8''on1/2'' | 1/8''on1/2'' | no | SQL Size Matches |
| 8587-003 | 1/8''on3/4'' | 1/8''on3/4'' | no | SQL Size Matches |
| 8587-004 | 1/8''on1'' | 1/8''on1'' | no | SQL Size Matches |
| 8587-005 | 1/8''on1-1/4'' | 1/8''on1-1/4'' | no | SQL Size Matches |
| 8587-006 | 1/8''on1-1/2'' | 1/8''on1-1/2'' | no | SQL Size Matches |
| 8587-007 | 1/8''on2'' | 1/8''on2'' | no | SQL Size Matches |
| 8587-008 | 1/8''on2-1/2'' | 1/8''on2-1/2'' | no | SQL Size Matches |
| 8587-009 | 1/8''on3'' | 1/8''on3'' | no | SQL Size Matches |
| 8587-010 | 1/8''on3-1/2'' | 1/8''on3-1/2'' | no | SQL Size Matches |
| 8587-011 | 1/8''on4'' | 1/8''on4'' | no | SQL Size Matches |
| 8587-012 | 1/8''on5'' | 1/8''on5'' | no | SQL Size Matches |
| 8587-013 | 1/8''on6'' | 1/8''on6'' | no | SQL Size Matches |
| 8587-014 | 1/8''on8'' | 1/8''on8'' | no | SQL Size Matches |
| 8587-015 | 1/8''on10'' | 1/8''on10'' | no | SQL Size Matches |
| 8587-016 | 1/8''on12'' | 1/8''on12'' | no | SQL Size Matches |
| 8587-017 | 1/8''on14'' | 1/8''on14'' | no | SQL Size Matches |
| 8587-018 | 1/8''on16'' | 1/8''on16'' | no | SQL Size Matches |
| 8587-019 | 1/8''on18'' | 1/8''on18'' | no | SQL Size Matches |
| 8587-020 | 1/8''on20'' | 1/8''on20'' | no | SQL Size Matches |
| 8587-021 | 1/8''on22'' | 1/8''on22'' | no | SQL Size Matches |
| 8587-022 | 1/8''on24'' | 1/8''on24'' | no | SQL Size Matches |
| 8587-023 | 1/8''on26'' | 1/8''on26'' | no | SQL Size Matches |
| 8587-024 | 1/8''on28'' | 1/8''on28'' | no | SQL Size Matches |
| 8587-025 | 1/8''on30'' | 1/8''on30'' | no | SQL Size Matches |
| 8587-026 | 1/8''on32'' | 1/8''on32'' | no | SQL Size Matches |
| 8587-027 | 1/8''on34'' | 1/8''on34'' | no | SQL Size Matches |
| 8587-028 | 1/8''on36'' | 1/8''on36'' | no | SQL Size Matches |
| 8587-029 | 1/4''on3/8'' | 1/4''on3/8'' | no | SQL Size Matches |
| 8587-030 | 1/4''on1/2'' | 1/4''on1/2'' | no | SQL Size Matches |
| 8587-031 | 1/4''on3/4'' | 1/4''on3/4'' | no | SQL Size Matches |
| 8587-032 | 1/4''on1'' | 1/4''on1'' | no | SQL Size Matches |
| 8587-033 | 1/4''on1-1/4'' | 1/4''on1-1/4'' | no | SQL Size Matches |
| 8587-034 | 1/4''on1-1/2'' | 1/4''on1-1/2'' | no | SQL Size Matches |
| 8587-035 | 1/4''on2'' | 1/4''on2'' | no | SQL Size Matches |
| 8587-036 | 1/4''on2-1/2'' | 1/4''on2-1/2'' | no | SQL Size Matches |
| 8587-037 | 1/4''on3'' | 1/4''on3'' | no | SQL Size Matches |
| 8587-038 | 1/4''on3-1/2'' | 1/4''on3-1/2'' | no | SQL Size Matches |
| 8587-039 | 1/4''on4'' | 1/4''on4'' | no | SQL Size Matches |
| 8587-040 | 1/4''on5'' | 1/4''on5'' | no | SQL Size Matches |
| 8587-041 | 1/4''on6'' | 1/4''on6'' | no | SQL Size Matches |
| 8587-042 | 1/4''on8'' | 1/4''on8'' | no | SQL Size Matches |
| 8587-043 | 1/4''on10'' | 1/4''on10'' | no | SQL Size Matches |
| 8587-044 | 1/4''on12'' | 1/4''on12'' | no | SQL Size Matches |
| 8587-045 | 1/4''on14'' | 1/4''on14'' | no | SQL Size Matches |
| 8587-046 | 1/4''on16'' | 1/4''on16'' | no | SQL Size Matches |
| 8587-047 | 1/4''on18'' | 1/4''on18'' | no | SQL Size Matches |
| 8587-048 | 1/4''on20'' | 1/4''on20'' | no | SQL Size Matches |
| 8587-049 | 1/4''on22'' | 1/4''on22'' | no | SQL Size Matches |
| 8587-050 | 1/4''on24'' | 1/4''on24'' | no | SQL Size Matches |
| 8587-051 | 1/4''on26'' | 1/4''on26'' | no | SQL Size Matches |
| 8587-052 | 1/4''on28'' | 1/4''on28'' | no | SQL Size Matches |
| 8587-053 | 1/4''on30'' | 1/4''on30'' | no | SQL Size Matches |
| 8587-054 | 1/4''on32'' | 1/4''on32'' | no | SQL Size Matches |
| 8587-055 | 1/4''on34'' | 1/4''on34'' | no | SQL Size Matches |
| 8587-056 | 1/4''on36'' | 1/4''on36'' | no | SQL Size Matches |
| 8587-057 | 3/8''on1/2'' | 3/8''on1/2'' | no | SQL Size Matches |
| 8587-058 | 3/8''on3/4'' | 3/8''on3/4'' | no | SQL Size Matches |
| 8587-059 | 3/8''on1'' | 3/8''on1'' | no | SQL Size Matches |
| 8587-060 | 3/8''on1-1/4'' | 3/8''on1-1/4'' | no | SQL Size Matches |
| 8587-061 | 3/8''on1-1/2'' | 3/8''on1-1/2'' | no | SQL Size Matches |
| 8587-062 | 3/8''on2'' | 3/8''on2'' | no | SQL Size Matches |
| 8587-063 | 3/8''on2-1/2'' | 3/8''on2-1/2'' | no | SQL Size Matches |
| 8587-064 | 3/8''on3'' | 3/8''on3'' | no | SQL Size Matches |
| 8587-065 | 3/8''on3-1/2'' | 3/8''on3-1/2'' | no | SQL Size Matches |
| 8587-066 | 3/8''on4'' | 3/8''on4'' | no | SQL Size Matches |
| 8587-067 | 3/8''on5'' | 3/8''on5'' | no | SQL Size Matches |
| 8587-068 | 3/8''on6'' | 3/8''on6'' | no | SQL Size Matches |
| 8587-069 | 3/8''on8'' | 3/8''on8'' | no | SQL Size Matches |
| 8587-070 | 3/8''on10'' | 3/8''on10'' | no | SQL Size Matches |
| 8587-071 | 3/8''on12'' | 3/8''on12'' | no | SQL Size Matches |
| 8587-072 | 3/8''on14'' | 3/8''on14'' | no | SQL Size Matches |
| 8587-073 | 3/8''on16'' | 3/8''on16'' | no | SQL Size Matches |
| 8587-074 | 3/8''on18'' | 3/8''on18'' | no | SQL Size Matches |
| 8587-075 | 3/8''on20'' | 3/8''on20'' | no | SQL Size Matches |
| 8587-076 | 3/8''on22'' | 3/8''on22'' | no | SQL Size Matches |
| 8587-077 | 3/8''on24'' | 3/8''on24'' | no | SQL Size Matches |
| 8587-078 | 3/8''on26'' | 3/8''on26'' | no | SQL Size Matches |
| 8587-079 | 3/8''on28'' | 3/8''on28'' | no | SQL Size Matches |
| 8587-080 | 3/8''on30'' | 3/8''on30'' | no | SQL Size Matches |
| 8587-081 | 3/8''on32'' | 3/8''on32'' | no | SQL Size Matches |
| 8587-082 | 3/8''on34'' | 3/8''on34'' | no | SQL Size Matches |
| 8587-083 | 3/8''on36'' | 3/8''on36'' | no | SQL Size Matches |
| 8587-084 | 1/2''on3/4'' | 1/2''on3/4'' | no | SQL Size Matches |
| 8587-085 | 1/2''on1'' | 1/2''on1'' | no | SQL Size Matches |
| 8587-086 | 1/2''on1-1/4'' | 1/2''on1-1/4'' | no | SQL Size Matches |
| 8587-087 | 1/2''on1-1/2'' | 1/2''on1-1/2'' | no | SQL Size Matches |
| 8587-088 | 1/2''on2'' | 1/2''on2'' | no | SQL Size Matches |
| 8587-089 | 1/2''on2-1/2'' | 1/2''on2-1/2'' | no | SQL Size Matches |
| 8587-090 | 1/2''on3'' | 1/2''on3'' | no | SQL Size Matches |
| 8587-091 | 1/2''on3-1/2'' | 1/2''on3-1/2'' | no | SQL Size Matches |
| 8587-092 | 1/2''on4'' | 1/2''on4'' | no | SQL Size Matches |
| 8587-093 | 1/2''on5'' | 1/2''on5'' | no | SQL Size Matches |
| 8587-094 | 1/2''on6'' | 1/2''on6'' | no | SQL Size Matches |
| 8587-095 | 1/2''on8'' | 1/2''on8'' | no | SQL Size Matches |
| 8587-096 | 1/2''on10'' | 1/2''on10'' | no | SQL Size Matches |
| 8587-097 | 1/2''on12'' | 1/2''on12'' | no | SQL Size Matches |
| 8587-098 | 1/2''on14'' | 1/2''on14'' | no | SQL Size Matches |
| 8587-099 | 1/2''on16'' | 1/2''on16'' | no | SQL Size Matches |
| 8587-100 | 1/2''on18'' | 1/2''on18'' | no | SQL Size Matches |
| 8587-101 | 1/2''on20'' | 1/2''on20'' | no | SQL Size Matches |
| 8587-102 | 1/2''on22'' | 1/2''on22'' | no | SQL Size Matches |
| 8587-103 | 1/2''on24'' | 1/2''on24'' | no | SQL Size Matches |
| 8587-104 | 1/2''on26'' | 1/2''on26'' | no | SQL Size Matches |
| 8587-105 | 1/2''on28'' | 1/2''on28'' | no | SQL Size Matches |
| 8587-106 | 1/2''on30'' | 1/2''on30'' | no | SQL Size Matches |
| 8587-107 | 1/2''on32'' | 1/2''on32'' | no | SQL Size Matches |
| 8587-108 | 1/2''on34'' | 1/2''on34'' | no | SQL Size Matches |
| 8587-109 | 1/2''on36'' | 1/2''on36'' | no | SQL Size Matches |
| 8587-110 | 3/4''on1'' | 3/4''on1'' | no | SQL Size Matches |
| 8587-111 | 3/4''on1-1/4'' | 3/4''on1-1/4'' | no | SQL Size Matches |
| 8587-112 | 3/4''on1-1/2'' | 3/4''on1-1/2'' | no | SQL Size Matches |
| 8587-113 | 3/4''on2'' | 3/4''on2'' | no | SQL Size Matches |
| 8587-114 | 3/4''on2-1/2'' | 3/4''on2-1/2'' | no | SQL Size Matches |
| 8587-115 | 3/4''on3'' | 3/4''on3'' | no | SQL Size Matches |
| 8587-116 | 3/4''on3-1/2'' | 3/4''on3-1/2'' | no | SQL Size Matches |
| 8587-117 | 3/4''on4'' | 3/4''on4'' | no | SQL Size Matches |
| 8587-118 | 3/4''on5'' | 3/4''on5'' | no | SQL Size Matches |
| 8587-119 | 3/4''on6'' | 3/4''on6'' | no | SQL Size Matches |
| 8587-120 | 3/4''on8'' | 3/4''on8'' | no | SQL Size Matches |
| 8587-121 | 3/4''on10'' | 3/4''on10'' | no | SQL Size Matches |
| 8587-122 | 3/4''on12'' | 3/4''on12'' | no | SQL Size Matches |
| 8587-123 | 3/4''on14'' | 3/4''on14'' | no | SQL Size Matches |
| 8587-124 | 3/4''on16'' | 3/4''on16'' | no | SQL Size Matches |
| 8587-125 | 3/4''on18'' | 3/4''on18'' | no | SQL Size Matches |
| 8587-126 | 3/4''on20'' | 3/4''on20'' | no | SQL Size Matches |
| 8587-127 | 3/4''on22'' | 3/4''on22'' | no | SQL Size Matches |
| 8587-128 | 3/4''on24'' | 3/4''on24'' | no | SQL Size Matches |
| 8587-129 | 3/4''on26'' | 3/4''on26'' | no | SQL Size Matches |
| 8587-130 | 3/4''on28'' | 3/4''on28'' | no | SQL Size Matches |
| 8587-131 | 3/4''on30'' | 3/4''on30'' | no | SQL Size Matches |
| 8587-132 | 3/4''on32'' | 3/4''on32'' | no | SQL Size Matches |
| 8587-133 | 3/4''on34'' | 3/4''on34'' | no | SQL Size Matches |
| 8587-134 | 3/4''on36'' | 3/4''on36'' | no | SQL Size Matches |
| 8587-135 | 1''on1-1/4'' | 1''on1-1/4'' | no | SQL Size Matches |
| 8587-136 | 1''on1-1/2'' | 1''on1-1/2'' | no | SQL Size Matches |
| 8587-137 | 1''on2'' | 1''on2'' | no | SQL Size Matches |
| 8587-138 | 1''on2-1/2'' | 1''on2-1/2'' | no | SQL Size Matches |
| 8587-139 | 1''on3'' | 1''on3'' | no | SQL Size Matches |
| 8587-140 | 1''on3-1/2'' | 1''on3-1/2'' | no | SQL Size Matches |
| 8587-141 | 1''on4'' | 1''on4'' | no | SQL Size Matches |
| 8587-142 | 1''on5'' | 1''on5'' | no | SQL Size Matches |
| 8587-143 | 1''on6'' | 1''on6'' | no | SQL Size Matches |
| 8587-144 | 1''on8'' | 1''on8'' | no | SQL Size Matches |
| 8587-145 | 1''on10'' | 1''on10'' | no | SQL Size Matches |
| 8587-146 | 1''on12'' | 1''on12'' | no | SQL Size Matches |
| 8587-147 | 1''on14'' | 1''on14'' | no | SQL Size Matches |
| 8587-148 | 1''on16'' | 1''on16'' | no | SQL Size Matches |
| 8587-149 | 1''on18'' | 1''on18'' | no | SQL Size Matches |
| 8587-150 | 1''on20'' | 1''on20'' | no | SQL Size Matches |
| 8587-151 | 1''on22'' | 1''on22'' | no | SQL Size Matches |
| 8587-152 | 1''on24'' | 1''on24'' | no | SQL Size Matches |
| 8587-153 | 1''on26'' | 1''on26'' | no | SQL Size Matches |
| 8587-154 | 1''on28'' | 1''on28'' | no | SQL Size Matches |
| 8587-155 | 1''on30'' | 1''on30'' | no | SQL Size Matches |
| 8587-156 | 1''on32'' | 1''on32'' | no | SQL Size Matches |
| 8587-157 | 1''on34'' | 1''on34'' | no | SQL Size Matches |
| 8587-158 | 1''on36'' | 1''on36'' | no | SQL Size Matches |
| 8587-159 | 1-1/4''on1-1/2'' | 1-1/4''on1-1/2'' | no | SQL Size Matches |
| 8587-160 | 1-1/4''on2'' | 1-1/4''on2'' | no | SQL Size Matches |
| 8587-161 | 1-1/4''on2-1/2'' | 1-1/4''on2-1/2'' | no | SQL Size Matches |
| 8587-162 | 1-1/4''on3'' | 1-1/4''on3'' | no | SQL Size Matches |
| 8587-163 | 1-1/4''on3-1/2'' | 1-1/4''on3-1/2'' | no | SQL Size Matches |
| 8587-164 | 1-1/4''on4'' | 1-1/4''on4'' | no | SQL Size Matches |
| 8587-165 | 1-1/4''on5'' | 1-1/4''on5'' | no | SQL Size Matches |
| 8587-166 | 1-1/4''on6'' | 1-1/4''on6'' | no | SQL Size Matches |
| 8587-167 | 1-1/4''on8'' | 1-1/4''on8'' | no | SQL Size Matches |
| 8587-168 | 1-1/4''on10'' | 1-1/4''on10'' | no | SQL Size Matches |
| 8587-169 | 1-1/4''on12'' | 1-1/4''on12'' | no | SQL Size Matches |
| 8587-170 | 1-1/4''on14'' | 1-1/4''on14'' | no | SQL Size Matches |
| 8587-171 | 1-1/4''on16'' | 1-1/4''on16'' | no | SQL Size Matches |
| 8587-172 | 1-1/4''on18'' | 1-1/4''on18'' | no | SQL Size Matches |
| 8587-173 | 1-1/4''on20'' | 1-1/4''on20'' | no | SQL Size Matches |
| 8587-174 | 1-1/4''on22'' | 1-1/4''on22'' | no | SQL Size Matches |
| 8587-175 | 1-1/4''on24'' | 1-1/4''on24'' | no | SQL Size Matches |
| 8587-176 | 1-1/4''on26'' | 1-1/4''on26'' | no | SQL Size Matches |
| 8587-177 | 1-1/4''on28'' | 1-1/4''on28'' | no | SQL Size Matches |
| 8587-178 | 1-1/4''on30'' | 1-1/4''on30'' | no | SQL Size Matches |
| 8587-179 | 1-1/4''on32'' | 1-1/4''on32'' | no | SQL Size Matches |
| 8587-180 | 1-1/4''on34'' | 1-1/4''on34'' | no | SQL Size Matches |
| 8587-181 | 1-1/4''on36'' | 1-1/4''on36'' | no | SQL Size Matches |
| 8587-182 | 2''on2-1/2'' | 2''on2-1/2'' | no | SQL Size Matches |
| 8587-183 | 2''on3'' | 2''on3'' | no | SQL Size Matches |
| 8587-184 | 2''on3-1/2'' | 2''on3-1/2'' | no | SQL Size Matches |
| 8587-185 | 2''on4'' | 2''on4'' | no | SQL Size Matches |
| 8587-186 | 2''on5'' | 2''on5'' | no | SQL Size Matches |
| 8587-187 | 2''on6'' | 2''on6'' | no | SQL Size Matches |
| 8587-188 | 2''on8'' | 2''on8'' | no | SQL Size Matches |
| 8587-189 | 2''on10'' | 2''on10'' | no | SQL Size Matches |
| 8587-190 | 2''on12'' | 2''on12'' | no | SQL Size Matches |
| 8587-191 | 2''on14'' | 2''on14'' | no | SQL Size Matches |
| 8587-192 | 2''on16'' | 2''on16'' | no | SQL Size Matches |
| 8587-193 | 2''on18'' | 2''on18'' | no | SQL Size Matches |
| 8587-194 | 2''on20'' | 2''on20'' | no | SQL Size Matches |
| 8587-195 | 2''on22'' | 2''on22'' | no | SQL Size Matches |
| 8587-196 | 2''on24'' | 2''on24'' | no | SQL Size Matches |
| 8587-197 | 2''on26'' | 2''on26'' | no | SQL Size Matches |
| 8587-198 | 2''on28'' | 2''on28'' | no | SQL Size Matches |
| 8587-199 | 2''on30'' | 2''on30'' | no | SQL Size Matches |
| 8587-200 | 2''on32'' | 2''on32'' | no | SQL Size Matches |
| 8587-201 | 2''on34'' | 2''on34'' | no | SQL Size Matches |
| 8587-202 | 2''on36'' | 2''on36'' | no | SQL Size Matches |

### File 2: `Piping/Projects/NW Turbine/CS NPT/Olet Threaded Reducing MSS SP-97 FPT FS ASTM A105 3000#.itm`

- 68 rows; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 8587-203 | 3-1/2''on14'' | 3-1/2''on14'' | no | SQL Size Matches |
| 8587-204 | 3-1/2''on16'' | 3-1/2''on16'' | no | SQL Size Matches |
| 8587-205 | 3-1/2''on18'' | 3-1/2''on18'' | no | SQL Size Matches |
| 8587-206 | 3-1/2''on20'' | 3-1/2''on20'' | no | SQL Size Matches |
| 8587-207 | 3-1/2''on22'' | 3-1/2''on22'' | no | SQL Size Matches |
| 8587-208 | 3-1/2''on24'' | 3-1/2''on24'' | no | SQL Size Matches |
| 8587-209 | 3-1/2''on26'' | 3-1/2''on26'' | no | SQL Size Matches |
| 8587-210 | 3-1/2''on28'' | 3-1/2''on28'' | no | SQL Size Matches |
| 8587-211 | 3-1/2''on30'' | 3-1/2''on30'' | no | SQL Size Matches |
| 8587-212 | 3-1/2''on32'' | 3-1/2''on32'' | no | SQL Size Matches |
| 8587-213 | 3-1/2''on34'' | 3-1/2''on34'' | no | SQL Size Matches |
| 8587-214 | 3-1/2''on36'' | 3-1/2''on36'' | no | SQL Size Matches |
| 8587-215 | 3-1/2''on42'' | 3-1/2''on42'' | no | SQL Size Matches |
| 8587-216 | 3-1/2''on48'' | 3-1/2''on48'' | no | SQL Size Matches |
| 8587-217 | 4''on5'' | 4''on5'' | no | SQL Size Matches |
| 8587-218 | 4''on6'' | 4''on6'' | no | SQL Size Matches |
| 8587-219 | 4''on8'' | 4''on8'' | no | SQL Size Matches |
| 8587-220 | 4''on10'' | 4''on10'' | no | SQL Size Matches |
| 8587-221 | 4''on12'' | 4''on12'' | no | SQL Size Matches |
| 8587-222 | 4''on14'' | 4''on14'' | no | SQL Size Matches |
| 8587-223 | 4''on16'' | 4''on16'' | no | SQL Size Matches |
| 8587-224 | 4''on18'' | 4''on18'' | no | SQL Size Matches |
| 8587-225 | 4''on20'' | 4''on20'' | no | SQL Size Matches |
| 8587-226 | 4''on22'' | 4''on22'' | no | SQL Size Matches |
| 8587-227 | 4''on24'' | 4''on24'' | no | SQL Size Matches |
| 8587-228 | 4''on26'' | 4''on26'' | no | SQL Size Matches |
| 8587-229 | 4''on28'' | 4''on28'' | no | SQL Size Matches |
| 8587-230 | 4''on30'' | 4''on30'' | no | SQL Size Matches |
| 8587-231 | 4''on32'' | 4''on32'' | no | SQL Size Matches |
| 8587-232 | 4''on34'' | 4''on34'' | no | SQL Size Matches |
| 8587-233 | 4''on36'' | 4''on36'' | no | SQL Size Matches |
| 8587-234 | 4''on42'' | 4''on42'' | no | SQL Size Matches |
| 8587-235 | 4''on48'' | 4''on48'' | no | SQL Size Matches |
| 8587-236 | 5''on6'' | 5''on6'' | no | SQL Size Matches |
| 8587-237 | 5''on8'' | 5''on8'' | no | SQL Size Matches |
| 8587-238 | 5''on10'' | 5''on10'' | no | SQL Size Matches |
| 8587-239 | 5''on12'' | 5''on12'' | no | SQL Size Matches |
| 8587-240 | 5''on14'' | 5''on14'' | no | SQL Size Matches |
| 8587-241 | 5''on16'' | 5''on16'' | no | SQL Size Matches |
| 8587-242 | 5''on18'' | 5''on18'' | no | SQL Size Matches |
| 8587-243 | 5''on20'' | 5''on20'' | no | SQL Size Matches |
| 8587-244 | 5''on22'' | 5''on22'' | no | SQL Size Matches |
| 8587-245 | 5''on24'' | 5''on24'' | no | SQL Size Matches |
| 8587-246 | 5''on26'' | 5''on26'' | no | SQL Size Matches |
| 8587-247 | 5''on28'' | 5''on28'' | no | SQL Size Matches |
| 8587-248 | 5''on30'' | 5''on30'' | no | SQL Size Matches |
| 8587-249 | 5''on32'' | 5''on32'' | no | SQL Size Matches |
| 8587-250 | 5''on34'' | 5''on34'' | no | SQL Size Matches |
| 8587-251 | 5''on36'' | 5''on36'' | no | SQL Size Matches |
| 8587-252 | 5''on42'' | 5''on42'' | no | SQL Size Matches |
| 8587-253 | 5''on48'' | 5''on48'' | no | SQL Size Matches |
| 8587-254 | 6''on8'' | 6''on8'' | no | SQL Size Matches |
| 8587-255 | 6''on10'' | 6''on10'' | no | SQL Size Matches |
| 8587-256 | 6''on12'' | 6''on12'' | no | SQL Size Matches |
| 8587-257 | 6''on14'' | 6''on14'' | no | SQL Size Matches |
| 8587-258 | 6''on16'' | 6''on16'' | no | SQL Size Matches |
| 8587-259 | 6''on18'' | 6''on18'' | no | SQL Size Matches |
| 8587-260 | 6''on20'' | 6''on20'' | no | SQL Size Matches |
| 8587-261 | 6''on22'' | 6''on22'' | no | SQL Size Matches |
| 8587-262 | 6''on24'' | 6''on24'' | no | SQL Size Matches |
| 8587-263 | 6''on26'' | 6''on26'' | no | SQL Size Matches |
| 8587-264 | 6''on28'' | 6''on28'' | no | SQL Size Matches |
| 8587-265 | 6''on30'' | 6''on30'' | no | SQL Size Matches |
| 8587-266 | 6''on32'' | 6''on32'' | no | SQL Size Matches |
| 8587-267 | 6''on34'' | 6''on34'' | no | SQL Size Matches |
| 8587-268 | 6''on36'' | 6''on36'' | no | SQL Size Matches |
| 8587-269 | 6''on42'' | 6''on42'' | no | SQL Size Matches |
| 8587-270 | 6''on48'' | 6''on48'' | no | SQL Size Matches |

## Component 9654

- **ITM file in `dbo.Component`:** `Piping/Generic/Flanges Alloy 20/Flange Weld Neck FL Alloy 20 ASTM B462 CL150 FF SCH 10S.itm`

### File 1: `Piping/Generic/Flanges Alloy 20/Flange Weld Neck FL Alloy 20 ASTM B462 CL150 FF SCH 10S.itm`

- 20 rows; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 9654-001 | 1/2'' | 1/2'' | no | SQL Size Matches |
| 9654-002 | 3/4'' | 3/4'' | no | SQL Size Matches |
| 9654-003 | 1'' | 1'' | no | SQL Size Matches |
| 9654-004 | 1-1/4'' | 1-1/4'' | no | SQL Size Matches |
| 9654-005 | 1-1/2'' | 1-1/2'' | no | SQL Size Matches |
| 9654-006 | 2'' | 2'' | no | SQL Size Matches |
| 9654-007 | 2-1/2'' | 2-1/2'' | no | SQL Size Matches |
| 9654-008 | 3'' | 3'' | no | SQL Size Matches |
| 9654-009 | 3-1/2'' | 3-1/2'' | no | SQL Size Matches |
| 9654-010 | 4'' | 4'' | no | SQL Size Matches |
| 9654-011 | 5'' | 5'' | no | SQL Size Matches |
| 9654-012 | 6'' | 6'' | no | SQL Size Matches |
| 9654-013 | 8'' | 8'' | no | SQL Size Matches |
| 9654-014 | 10'' | 10'' | no | SQL Size Matches |
| 9654-015 | 12'' | 12'' | no | SQL Size Matches |
| 9654-016 | 14'' | 14'' | no | SQL Size Matches |
| 9654-017 | 16'' | 16'' | no | SQL Size Matches |
| 9654-018 | 18'' | 18'' | no | SQL Size Matches |
| 9654-019 | 20'' | 20'' | no | SQL Size Matches |
| 9654-020 | 24'' | 24'' | no | SQL Size Matches |

### File 2: `Piping/Deprecated/Flange Weld Neck BWxFL SS ASTM A182 F304 CL150 FF SCH 10S.itm`

- 1 row; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 9654-021 | 24'' | (none) | no | Not Component ITM File |

## Component 9903

- **ITM file in `dbo.Component`:** `Piping/Projects/NWN MILLER/Valves Carbon Steel/Check Valve FL CS API 6D WCB CL600 RF - Tom Wheatley 55.itm`

### File 1: `Piping/Cameron/Valves Carbon Steel/Check Valve FL CS API 6D WCB CL600 RF - Tom Wheatley 55.itm`

- 1 row; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 9903-001 | 16'' | 16'' | no | SQL Size Matches |

### File 2: `Piping/Projects/NWN MILLER/Valves Carbon Steel/Check Valve FL CS API 6D WCB CL600 RF - Tom Wheatley 55.itm`

- 1 row; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 9903-006 | 20'' | 20'' | no | SQL Size Matches |

## Component 9942

- **ITM file in `dbo.Component`:** `Piping/PPP/Accessory Stainless/Water Hammer Arrestor Water Hammer MPT SS ASTM A240 316 - SS-XXXX.itm`

### File 1: `Piping/Projects/Micron/Accessories Stainless/Water Hammer Arrestor Water Hammer MPT SS ASTM A240 316 - SS-XXXX.itm`

- 5 rows; not the component's ITM file in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 9942-002 | 3/4'' | 3/4'' | no | SQL Size Matches |
| 9942-003 | 1'' | 1'' | no | SQL Size Matches |
| 9942-004 | 1'' | 1'' | no | SQL Size Matches |
| 9942-005 | 1'' | 1'' | no | SQL Size Matches |
| 9942-006 | 1'' | 1'' | no | SQL Size Matches |

### File 2: `Piping/PPP/Accessory Stainless/Water Hammer Arrestor Water Hammer MPT SS ASTM A240 316 - SS-XXXX.itm`

- 1 row; **the component's own ITM file** in the database.

| Product Code | CSV size | Database size | In the other file | Result |
|---|---|---|---|---|
| 9942-001 | 1/2'' | 1/2'' | no | SQL Size Matches |

