# Brand colors in Virtual Construction Data Manager: where changes are needed

Written 2026-12-11, read from `Virtual-Construction-Data-Manager` at 96e78a2. Decisions A to D taken as recommended and issues filed 2026-12-11 (VCDM-93, VCDM-94, KW3-84); no code changed yet. The same check as the Kelly Tools For Revit plan beside this file (`Brand Colors - Plan.md`), which left this application out because it had its own `Brushes.xaml`.

> **Rule (maintainer, 2026-12-10): aligning with the other JH Kelly apps is paramount.** The source is the branding repository's UI tokens (`branding/apps/ui-demo/src/styles/global.css`), which `Kelly.Windows` 3.26.1210.1434 already holds as `Palettes/BrandColors`, `Palettes/StatusColors` and `Themes/Tokens.xaml` (KW3-83). Fonts are out of scope, as for Kelly Tools For Revit.

## Summary

The application is in good shape structurally: every view takes its colors with `DynamicResource` from one dictionary, `Resources/Brushes.xaml`, and `AppTheme` swaps in `Resources/HighContrastBrushes.xaml` under the same keys (PSU-73, PSU-74). What is off is the **names and the values**:

- **35 brush keys of its own** (`BrandGreen`, `Surface`, `Hint`, …), not the shared token names (`PrimaryBrush`, `BackgroundBrush`, `MutedForegroundBrush`, …).
- **28 of the 35 values change what people see**: an older destructive red `#DC3545` (now `#AD0002`), two greens that aren't on the green ramp, near-miss grays (`#F4F4F4`, `#F0F0F0` for Smoke `#F5F5F5`; `#D5DFE5`, `#C8C8C8` for Silver `#DDDEDF`), black text where the brand uses Charcoal, and the old Bootstrap warning and information colors.
- **4 color values written straight into views** (outside the dictionary, so High Contrast never reaches them).
- **The app icon** uses four greens that aren't on the ramp.
- The `Kelly.Windows` pin is `3.26.1203.1028`, from before the tokens existed.

## 1. Repin `Kelly.Windows`

`Directory.Packages.props`: `Kelly.Windows.Net100` `3.26.1203.1028` → `3.26.1210.1434` or later. This brings `Kelly.Windows;component/Themes/Tokens.xaml` and the `BrandColors` and `StatusColors` classes. Every other Kelly pin can stay.

## 2. Use the shared dictionary instead of `Brushes.xaml`

| Now | Change |
|---|---|
| `App.xaml` merges `Resources/Brushes.xaml` | Merge `pack://application:,,,/Kelly.Windows;component/Themes/Tokens.xaml` instead, and delete `Brushes.xaml`. `Application.Resources` is right here: this is a standalone app, not a window inside Revit. |
| `Resources/HighContrastBrushes.xaml` (35 keys) | Rename to `HighContrastTokens.xaml`, keyed with the token names (system colors as now). It stays in this repository: `Kelly.Windows` has no High Contrast dictionary yet. |
| `Views/Common/AppTheme.cs` `BrandPalette`, `IsPalette` (matches `Brushes.xaml` by file name) | Point `BrandPalette` at the `Kelly.Windows` pack URI and recognise `Tokens.xaml` and `HighContrastTokens.xaml`. |
| `tests/.../Views/BrandPaletteTests.cs`, `Views/Common/AppThemeTests.cs` (assert `BrandGreen`, `BrandGreenDeep` values) | Test first: the token keys resolve, `PrimaryBrush` is `BrandColors.KellyGreen`, the High Contrast dictionary holds every key `Tokens.xaml` holds, no XAML file uses a key that neither defines. |

## 3. Key by key

Values on the left are today's; "Uses" counts references in the XAML. **Bold** rows change the color people see, not just the name.

| Today's key | Value | Uses | Token | Token value |
|---|---|---|---|---|
| `BrandGreen` | `#016043` | 15 | `PrimaryBrush` (fills), `PrimaryTextBrush` (green text and links) | `#016043` |
| **`BrandGreenDark`** | `#01452F` | 1 (button pressed) | `PrimaryHoverBrush` | `#00402D` |
| `BrandGreenDeep` | `#00402D` | 2 | `PrimaryHoverBrush` | `#00402D` |
| **`BrandGreenLight`** | `#2E7D5B` | 1 (button hover) | `PrimaryHoverBrush`, so hover darkens, as on the web | `#00402D` |
| `OnBrand` | `#FFFFFF` | 4 | `PrimaryForegroundBrush` | `#FFFFFF` |
| **`Destructive`** | `#DC3545` | 7 | `DestructiveBrush` (text on it: `DestructiveForegroundBrush`) | `#AD0002` |
| **`Information`** | `#0B5CAD` | 4 | `InfoStrongBrush` (text) | `#00436D` |
| **`FilterAccent`** | `#0B5CAD` | 2 | `InfoStrongBrush`; the same role as `Information`, so one key | `#00436D` |
| **`InformationBackground`** | `#E8F1FB` | 1 | `InfoMutedBrush` | `#EDF6FF` |
| **`ChipBackground`** | `#FFF3CD` | 1 | `WarningMutedBrush` | `#FEF3E9` |
| **`ChipBorder`** | `#E0B44C` | 1 | `WarningBrush` | `#E39D53` |
| **`ChipForeground`** | `#7A5300` | 1 | `WarningStrongBrush` | `#5D3500` |
| **`Hint`** | `#595959` | 2 | `MutedForegroundBrush` (5.5:1 on white) | `#696969` |
| **`Text`** | `#000000` | 1 | `ForegroundBrush` | `#2F2F2F` |
| **`HeaderForeground`** | `#1F2D27` | 3 | `ForegroundBrush` | `#2F2F2F` |
| **`SelectedRowForeground`** | `#000000` | 1 | `ForegroundBrush` | `#2F2F2F` |
| **`SelectedRowBackground`** | `#D7E8E0` | 2 | `SelectionBrush` | `#D4E6DE` |
| `Surface` | `#FFFFFF` | 5 | `BackgroundBrush` (window), `CardBrush` (panels on it) | `#FFFFFF` |
| **`TabBackground`** | `#F4F4F4` | 1 | `MutedBrush` | `#F5F5F5` |
| **`ReadOnlyBackground`** | `#F4F4F4` | 1 | `MutedBrush` | `#F5F5F5` |
| **`GroupHeaderBackground`** | `#F4F4F4` | 1 | `MutedBrush` | `#F5F5F5` |
| **`StatusBarBackground`** | `#F0F0F0` | 1 | `MutedBrush` | `#F5F5F5` |
| **`ResultBand`** | `#F0F0F0` | 1 | `MutedBrush` | `#F5F5F5` |
| **`SidebarBackground`** | `#F2F5F4` | 1 | `SecondaryBrush` | `#F5F5F5` |
| **`HeaderBackground`** | `#E8F0EC` | 3 (Component Editor tab and grid headers) | decision A | |
| **`BrandTint`** | `#E6F2ED` | 3 (current sidebar item, link hover, a row highlight) | decision A | |
| **`CsvDataBand`** | `#E6F2ED` | 1 (ITM Product Importer CSV columns' header band) | decision B | |
| **`SqlDataBand`** | `#E3ECF7` | 1 (SQL columns' header band) | decision B | |
| **`SeparatorBrush`** | `#D5DFE5` | 3 | `BorderBrush` | `#DDDEDF` |
| **`BorderSubtle`** | `#C8C8C8` | 4 (text box and card borders) | `BorderBrush` for cards; `InputBrush` for text boxes (decision C) | `#DDDEDF` / `#8C8C8C` |
| **`FocusBorder`** | `#000000` | 4 | `RingBrush` (7.6:1 on white) | `#016043` |
| **`DisabledBackground`** | `#B8C2BE` | 1 | decision D | |
| `DisabledForeground` | `#FFFFFF` | 1 | decision D | |
| `ButtonBorder` | transparent | 1 | `Transparent` in the style; no key | |
| `DisabledBorder` | transparent | 1 | `Transparent` in the style; no key | |

## 4. Colors written straight into views

| Where | Today | Change |
|---|---|---|
| `Views/ComponentEditor/ComponentEditorView.xaml:70-71`, `WriteRefusalBar` | `Background="#FFF4CE"`, `Foreground="#5C3C00"` | `WarningMutedBrush`, `WarningStrongBrush` (the brand also wants a label or icon with a status color; the bar's text is the label) |
| `Views/ItmProductImporter/ItmProductImporterView.xaml:310, 315`, `FilterLabel`, `FilterDescription` | `Foreground="White"` on the green title bar | `PrimaryForegroundBrush`. Today they stay white under High Contrast too, where the bar is a system color. |

Add a guard test, as Kelly-Revit-UI has: no color literal (hex or named, `Transparent` allowed) in any XAML file outside the High Contrast dictionary.

## 5. App icon

`Resources/VirtualConstructionDataManager.svg` (and the `.ico` made from it) uses `#016043` and `#00402D`, which are brand, and four greens that are not:

| Today | Brand step |
|---|---|
| `#01744F` (gradient stop) | `#13825D` (primary-600) |
| `#004F37` (fill and stroke) | `#00402D` (Deep Green, primary-800) |
| `#A8E3C9` | `#AFD9C5` (primary-300) |
| `#DDF3E9` | `#D4E6DE` (Mint, primary-200) |

Re-rasterize the `.ico` at 16, 24, 32, 48 and 256 after the change.

## Decisions (taken as recommended, Chris, 2026-12-11)

- **A. Green tints** (`HeaderBackground`, `BrandTint`). The tokens have no light green except Mint, which is the selection color, so a header in Mint reads as a selected row. Recommended: `MutedBrush` (Smoke) for tab and grid headers, `SelectionBrush` (Mint) for the current sidebar item and highlighted row, and `MutedBrush` for link hover. The look turns grayer in the Component Editor headers.
- **B. Data source bands** (`CsvDataBand`, `SqlDataBand`). They tell the CSV columns from the SQL columns in ITM Product Importer, which is not a status. Recommended: `MutedBrush` for the CSV band and `InfoMutedBrush` for the SQL band, keeping the two apart by hue as now. Alternative: both `MutedBrush`, with the band's text saying which source.
- **C. `InputBrush`** (`--input`, `#8C8C8C`, 3.4:1 on white, the contrast WCAG asks of a control's border). `Kelly.Windows` `Tokens.xaml` doesn't have it yet. Recommended: add `InputBrush` there (a `Kelly.Windows` issue; Kelly-Revit-UI's text boxes would use it too) and use it for text box borders here.
- **D. Disabled buttons.** The tokens define no disabled colors; the web components dim the control instead. Recommended: `MutedBrush` background and `MutedForegroundBrush` text, which reads as disabled without a new color.

## Linear

Filed 2026-12-11, all Backlog, Low, "Styles, themes and accessibility":

1. VCDM-93, move the palette onto the shared tokens (steps 1 to 4, the guard test, decisions A to D). 4 points, Change. Blocked by KW3-84; related to PSU-7 and KW3-83.
2. VCDM-94, recolor the app icon (step 5). 1 point, Change.
3. KW3-84, add `InputBrush` to `Tokens.xaml` and `BrandColors` (decision C). 1 point, Add.

PSU-7 (Backlog, the old parent "Brand styles, Windows High Contrast and text size") still names `#DC3545`; VCDM-93 supersedes that part.
