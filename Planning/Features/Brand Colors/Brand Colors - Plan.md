# Brand colors in Kelly Tools For Revit v4 and v5: plan

Written 2026-12-10. Status: agreed 2026-12-10. Step 1 done (Kelly.Windows 3.26.1210.1434, repinned through Kelly.Domain 1.26.1210.1434 and Kelly.Revit.Logic 5.26.1210.1434). Step 2 done (Kelly.Revit.UI 1.26.1210.1442, KTRUI-64). Step 3 done (Kelly-Revit-v5 488a9d32, KTR5-4633, KTR5-5010). Step 4 done (d552bf82, KTR5-5011: no master used black ink, every `#000000` is a knockout mask; the 8 delete icons moved to `#AD0002`; red for deletes only, maintainer 2026-12-10). Step 5 done (Kelly.Windows 2.26.1210.1511, KW2-3, KW2-4: `BrandColors`, `StatusColors` and `Themes/Tokens.xaml` in `Kelly.Windows.Sets.Colors` and `Themes`, the same values as v5; Kelly.Revit.Logic 4.26.1210.1511 repinned). Step 6 done (Kelly-Revit-v4 8284192, KTR4-89 Done; KTR4-88 In Review until a window is seen in Revit after an install): `Tokens.xaml` merged first by `Styles.xaml`, every view and C# color on the tokens, built in all three years without installing. Step 7 done (Kelly-Revit-v4 159b934, KTR4-125: 86 of 88 icons already matched the v5 art and now match it again, the delete icons in `#AD0002`; the two v4-only icons and the slate masters recolored to Charcoal; no button left without an icon). Step 8 done 2026-12-11 (Kelly-Revit-v4 ee55571, KTR4-89: the grep found two padded values, `" #D5DFE5"` and `" DodgerBlue"`, now tokens; no color literal is left outside the token files in Kelly-Windows-v3, Kelly-Revit-UI, Kelly-Revit-v5, Kelly-Windows-v2 or Kelly-Revit-v4; v4 built in 2024, 2025 and 2026 without installing; both versions' release notes updated; KTR4-25 Done, KTR4-24 In Review behind KTR4-88). Plan complete. Closed 2026-12-11: v4 windows checked in Revit on the installed 4.26.1211.851; KTR4-88, KTR4-24 and KTR4-2 Done.

> **Superseding rule (maintainer, 2026-12-10): "aligning KTR v4 and v5 to other apps in the JHKelly domain is paramount."** The colors and brush names in this plan come from the shared JH Kelly UI tokens in the branding repository (`apps/ui-demo/src/styles/global.css`), named as its `native-ui` guide says (`PrimaryBrush`, `ForegroundBrush`, `MutedBrush`, `BorderBrush`, the `Success`, `Warning`, `Danger` and `Info` sets with `Foreground`, `Muted` and `Strong`), in `Themes/Tokens.xaml`. Where the text below says otherwise (the role table, the step 0 proposal, `Brushes.xaml`, `#DC3545`), the tokens win; see KTR5-4634 for the values. `StatusColors.Failure` is renamed `Danger`.

## Scope

- **In:** every color in the WPF windows, dockable panes and converters of Major Version 4 and Major Version 5, and the ribbon and pane icons.
- **Out:** fonts (decision 2026-12-10: no Lato or Ubuntu); a dark theme for Revit's dark UI and Windows High Contrast (later, on the same keys); the colors written into Revit models (Kelly-Domain `FilterRules` palettes such as `SpoolNameColors`, which need many distinct hues); Virtual-Construction-Data-Manager, which has its own `Brushes.xaml` and issues (PSU-7, FKS-73).
- **Sources:** the branding repository's `jhkelly-ui` skill (palette and roles) and `native-ui/wpf.md` (how to apply it in WPF inside Revit). `wpf.md` is not yet committed in `branding`.

## What is there today

| Repository | Hex in XAML | Named colors in XAML | Color code in C# |
|---|---|---|---|
| Kelly-Windows-v3 | 3 (`ProgressView`) | 1 | `Palettes`: `StatusColors`, `QualityCheckColors`, `MatchColors` (Bootstrap and saturated fills) |
| Kelly-Revit-UI | 9 (`Controls.xaml`, `Menu`, `DialogMenu`) | 7 | converters `MatchResultColorConverter`, `NonEmptyTextToCautionBrushConverter`, `CheckWindowViewModel` |
| Kelly-Revit-v5 | 22 (Layout Point Export, Linked Layout Point Export, Spool Create, both Assigner panes, Window Mockup) | 7 | `LayoutPointExportColors`, `TrueToErrorBrushConverter`, `StraightLengthRow`, `LayoutPointCsvImportView.xaml.cs` |
| Kelly-Windows-v2 | 3 (`ProgressView`) | 1 | `Sets/Colors`: `QualityCheckColors`, `MatchColors`, `ValidValueColors`; about 15 `IValueConverter` classes with `IndianRed`, `Ivory`, `Beige` and `ColorConverter` strings |
| Kelly-Revit-v4 | 24 (the same views as v5, plus `AssignerContext`, Telerik header orange `#F05A28`) | 15 | `DialogFooter`, `DocumentInformationManageView`, `OletCheckViewModel`, `LayoutPointExportColors` |

Every view already merges one hub dictionary, `Resources/Styles.xaml` (22 views in each version), so a brush dictionary merged first in that hub reaches every window without touching the views' headers.

Icons:

- **v5:** 181 SVG masters, already on the palette (Charcoal line art, Kelly Green action marks, `#DC3545` for deletes), except about 51 icons (102 files, 16 and 32 masters) that fill with black `#000000`. 227 PNGs, so some buttons have no master.
- **v4:** 176 ribbon PNGs but only 55 SVG masters (in `res/Masters`), drawn in the old slate `#5E6F80` and `#8A97A4`, plus `#094D31` and `#231F20`. Most v4 icons have no master.

## Design

### One set of role tokens

Named after the role, never the view (`wpf.md`). The hex value lives once, as a C# `Color` in the Windows layer; the XAML brushes take it with `{x:Static}`, so XAML and converters can't drift apart.

| Brush key | Color | Value | Used for |
|---|---|---|---|
| `PrimaryBrush` | Kelly Green | `#016043` | primary buttons, links, current menu item, progress bar |
| `PrimaryHoverBrush` | Deep Green | `#00402D` | hover and pressed |
| `OnPrimaryBrush` | White | `#FFFFFF` | text on green |
| `ForegroundBrush` | Charcoal | `#2F2F2F` | strong text, headers (replaces `#333333`, `#1A1A1A`, `Black`) |
| `MutedForegroundBrush` | Gray | `#696969` | secondary text, hints |
| `BackgroundBrush` | White | `#FFFFFF` | windows, panes, cards |
| `PanelBrush` | Smoke | `#F5F5F5` | alternate panels (replaces `#EEEEEE`, `#F1EDED`) |
| `SelectionBrush` | Mint | `#D4E6DE` | selected rows, light fills (replaces `#F4FFF0`) |
| `BorderBrush` | Silver | `#DDDEDF` | borders, separators (replaces `#D5DFE5`, `#E0E0E0`, `#B4B4B4`, `LightGray`) |
| `DestructiveBrush` | Red | `#DC3545` | delete buttons and marks |
| `SuccessBrush`, `SuccessFillBrush` | step 0 | | status text and cell fills |
| `WarningBrush`, `WarningFillBrush` | step 0 | | |
| `DangerBrush`, `DangerFillBrush` | step 0 | | |
| `InformationBrush`, `InformationFillBrush` | step 0 | | |

Off-palette colors with no role go to the nearest role: Spool Create's `#007ACC` and Window Mockup's `#1342D0` → `PrimaryBrush`; v4's Telerik grid header orange `#F05A28` → `PrimaryBrush` with `OnPrimaryBrush` text.

### Where it lives

| | v5 | v4 |
|---|---|---|
| C# colors | Kelly-Windows-v3 `Palettes/BrandColors.cs` and a reworked `StatusColors.cs` | Kelly-Windows-v2 `Sets/Colors/BrandColors.cs` and `StatusColors.cs` |
| Brush dictionary | Kelly-Windows-v3 `Resources/Brushes.xaml` (the first of the dictionaries KW3-60 moves there) | Kelly-Revit-v4 `src/Resources/Brushes.xaml` |
| Merged by | Kelly-Revit-UI `Resources/Styles.xaml`, first | Kelly-Revit-v4 `Resources/Styles.xaml`, first |

Not `Application.Resources`: inside Revit, `Application.Current` is Revit's or null (`wpf.md`). KTR4-88 says "application resources" and is corrected to the `Styles.xaml` hub. Every color reference becomes `{DynamicResource …}`, so a dark or high-contrast dictionary can be swapped in later on the same keys.

`QualityCheckColors`, `MatchColors` and `ValidValueColors` keep their public names (callers and tests depend on them) but return the `StatusColors` values, so there is one set of status hex values per version.

### Guard

A test in Kelly-Revit-UI `test/Revit.UI.Tests` scans every XAML file of Kelly-Revit-UI and Kelly-Revit-v5 and fails on a color literal (hex or named, `Transparent` allowed) outside `Brushes.xaml`, and checks that every key used with `DynamicResource` exists in it. v4 has no tests (its override of the TDD rule), so v4 is checked once by grep at the end.

## Steps

### 0. Decide the status colors (done 2026-12-10)

KTR5-4634 and KTR4-26. The brand says only: not a further green, clearly lighter or bluer than Kelly Green, always with a label and an icon, fills differing in lightness. The current fills are Bootstrap's alert colors, and Bootstrap's success fill `#D4EDDA` is almost the brand's Mint `#D4E6DE`, so a success cell reads as a selected row. Decided 2026-12-10 (maintainer: "Yes, use them"; KTR5-4634 and KTR4-26 Done):

| Status | Text | Fill | Text on fill contrast |
|---|---|---|---|
| Success | `#0B6E8A` (teal blue) | `#DFF1F6` | 5.0:1 |
| Warning | `#7A5300` | `#FFF3CD` | 6.2:1 |
| Danger | `#A4232F` | `#F8D7DA` | 5.5:1 |
| Information | `#0B5CAD` | `#E8F1FB` | 5.9:1 |

Warning and Information are the values Virtual-Construction-Data-Manager already uses. The check windows (Duct Length, Duct Mirror, Olet Check) and Match results show the fill; each then also needs its label and icon, filed separately where missing.

### 1. v5 Windows layer (Kelly-Windows-v3, KW3-83)

`BrandColors`, `StatusColors` with the step 0 values, `QualityCheckColors` and `MatchColors` pointed at them, `Resources/Brushes.xaml`, `ProgressView` on the keys. Tests first: each color's value, the dictionary loads by pack URI and holds every key. Pack in Net481, Net80 and Net100. Then repin and pack Kelly-Domain and Kelly-Revit-Logic-v5 (no code change).

### 2. v5 UI layer (Kelly-Revit-UI, KTRUI-64)

`Styles.xaml` merges `Brushes.xaml` first; `Controls.xaml`, `Menu`, `DialogMenu` on the keys; the converters and `CheckWindowViewModel` on `StatusColors`; the XAML guard test. Pack in 2024, 2025 and 2026.

### 3. v5 add-in (Kelly-Revit-v5, KTR5-4633 and KTR5-5010)

The views and panes on the keys (Layout Point Export and Import, Linked Layout Point Export, Spool Create, Assigner and AssignerB panes and `AssignerPaneIcons`, Window Mockup); `LayoutPointExportColors`, `TrueToErrorBrushConverter`, `StraightLengthRow` on `StatusColors`. Build all three years with the no-install target.

### 4. v5 icons (Kelly-Revit-v5, KTR5-5011)

With the `revit-ribbon-buttons` skill: black fills in the about 51 masters → Charcoal, re-rasterize; draw masters for the PNGs that have none. Kelly Green stays the action color though it is faint on Revit's dark ribbon (maintainer's decision, 2026-11-02).

### 5. v4 Windows layer (Kelly-Windows-v2, KW2-3 and KW2-4)

`BrandColors`, `StatusColors`, the three old classes pointed at them, the `IValueConverter` classes on the named colors (KW2-4), `ProgressView`. Pack in Net481, Net80 and Net100; repin and pack Kelly-Revit-Logic-v4.

### 6. v4 add-in (Kelly-Revit-v4, KTR4-88 and KTR4-89)

`Resources/Brushes.xaml` from the Kelly-Windows-v2 colors, merged first by `Styles.xaml` (KTR4-88); views, Telerik header, `DialogFooter`, `DocumentInformationManageView`, `OletCheckViewModel`, `LayoutPointExportColors` on the keys (KTR4-89). Build all three years (installs).

### 7. v4 icons (Kelly-Revit-v4, KTR4-125)

v4 retires by 2027-01-30, so no new drawing where it can be avoided: for each v4 button whose tool has a v5 icon (same feature label), copy the v5 PNGs; recolor the remaining slate masters to Charcoal and re-rasterize; list the buttons left with neither for a decision.

### 8. Check and release notes

Grep both versions for color literals and named colors; build every configuration; install v4 when asked; update the release notes of both versions.

## Linear

Existing: KTR5-4627 (umbrella), KTR5-4632, KTR5-4633, KTR5-4634; KTR4-24 (umbrella), KTR4-25, KTR4-26, KTR4-88, KTR4-89; KW2-3, KW2-4; KW3-60; KTRUI-43, KTRUI-52.

Filed 2026-12-10: KW3-83 (step 1), KTRUI-64 (step 2), KTR5-5010 (step 3, C# colors), KTR5-5011 (step 4), KTR4-125 (step 7); KTR4-88 corrected to the `Styles.xaml` hub; KTR5-4632 is now a parent with no estimate of its own. Project: "Brand Colors And Themes" (KTR5 and its layer teams).
