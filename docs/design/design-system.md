# Design system

Source of truth for visuals: the Design canvas with the 5 prototype screens (https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79). This file turns it into tokens for `lib/app/theme/`.

## Style

Light, warm and welcoming, built on a garden and growth metaphor. Stroke (outline) icons. **No emoji in the UI.**

## Color tokens

| Token | Hex | Use |
|---|---|---|
| `background` | `#FBF7F0` | App background |
| `textPrimary` | `#22302A` | Main text |
| `textSecondary` | `#5E6B63` | Secondary text, captions |
| `primary` | `#2E7D50` | Main green: buttons, logo text, completed states |
| `primarySoft` | `#E3F0E6` | Light green surfaces, chips, garden low levels |
| `flame` | `#F08A3C` | Streak flame |
| `flameDeep` | `#C85A12` | Flame accent, at-risk text |
| `alertBackground` | `#FFF1E4` | "Streak at risk" banner |
| `surface` | `#FFFFFF` | Cards, inputs |
| `outline` | `#ECE5D8` | Card borders |
| `outlineStrong` | `#DCD3C3` | Input and chip borders |
| `surfaceMuted` | `#EFE9DE` | Segmented control track, archived icon tiles |
| `logoPetal` | `#F6B26B` | Logo flower petals |
| `logoCenter` | `#FFE08A` | Logo flower center |
| `onPrimary` | `#FFFFFF` | Text and marks on `primary`: progress ring arc and number, progress card text, check mark (5.04:1) |
| `ringTrack` | `#5A9A74` | Progress ring track on `primary` (white arc on it: 3.33:1) |
| `flameText` | `#9A430B` | Streak label "N dias seguidos" (6.60:1 on `surface`; `flameDeep` is 4.26:1, too low for small text) |
| `alertText` | `#8A3D0A` | "Sequência em risco" text (6.89:1 on `alertBackground`) |
| `checkOutline` | `#948A79` | Unchecked check circle border (3.40:1 on `surface`; the canvas's `#CFC6B5` is 1.69:1) |
| `primaryText` | `#1F5C39` | Text in the highlighted shield level tile on Habit detail (6.75:1 on `primarySoft`; `primary` is 4.29:1) |
| `barSoft` | `#9CC7AC` | Weekly chart bars of incomplete weeks (decorative: each value is printed and announced) |
| `gardenSoil` | `#F1ECE2` | Agenda `soil` tile and legend swatch; number `textSecondary` (4.74:1) |
| `gardenSprout` | `#DCEBDF` | Agenda `sprout` tile; number and sprout icon `primaryText` (6.42:1) |
| `gardenLeaves` | `#A9D0B5` | Agenda `leaves` tile; number and leaf icon `primaryText` (4.67:1) |

Garden calendar (Agenda): the `flower` tile is `primary` with an `onPrimary` number and the flower accent (`FlowerIcon`, the logo's flower); a future date has no fill, a 1 dp `outline` border and a `textSecondary` number. Today's ring (2 dp dashed `primary`) and the selected ring (2 dp solid `textPrimary`, which wins) are drawn **outside** the tile with a 2 dp gap, on the card's `surface`, so they stay visible on a `flower` day. Adjacent tints are close (soil vs sprout 1.05:1), so levels are also told apart by the icon (none / sprout / leaf / flower), the legend and each cell's label.

Metrics (spec 005): the period selector is a `surfaceMuted` track (`AppRadius.md`, 4 dp padding) with the selected segment on `surface` with a soft `outlineStrong` shadow and `textPrimary` text, the others `textSecondary`. The "média geral" tile is `primary` with `onPrimary` value and label (the canvas label `#E3F0E6` is 4.29:1, below 4.5:1). The "Desempenho geral" chart draws 1 dp `gardenSoil` guide lines at 50% and 100% with `textSecondary` labels, an `outlineStrong` baseline (the canvas `#E2DACB`), a `primarySoft` area and a 3 dp `primary` line, `surface` dots with a 2.5 dp `primary` stroke, and the last point as a larger filled `primary` dot; a day or bucket with no counted habit-day is a gap. "Por hábito" bars are a 10 dp `gardenSoil` track with the habit's accent `foreground` fill. The "Ponto de atenção" card is `alertBackground` (`AppRadius.lg`) with the `circleAlert` stroke icon and all text in `alertText`.

The canvas uses `#E3F0E6` for the progress card subline; it is 4.29:1 on `primary`, below 4.5:1, so the subline uses `onPrimary`.

### Habit accents

Each habit icon has a fixed accent (`HabitAccent`), exposed by the `HabitAccentColors` `ThemeExtension` (`context.habitAccentColors.foreground/tint(accent)`). Icon-on-tint contrast is at least 4.2:1 (3:1 minimum for non-text).

| Accent | Foreground | Tint |
|---|---|---|
| green | `#2E7D50` | `#E3F0E6` |
| blue | `#2563A8` | `#E4EEF8` |
| purple | `#7A4BB0` | `#EFE7F8` |
| indigo | `#3B4A8C` | `#E6E9F6` |
| orange | `#B9520F` | `#FBEBDD` |
| teal | `#1F7A75` | `#E0F1EF` |
| rose | `#B03A5B` | `#F9E6EC` |
| ochre | `#8A6410` | `#F6EED9` |

Archived habits use the muted tile: `textSecondary` on `surfaceMuted`.

Rules:
- Widgets read colors from `Theme.of(context)` / a `HabloomColors` `ThemeExtension`, never raw hex.
- Text contrast at least 4.5:1 (3:1 for 24px+). `textSecondary` on `background` is fine; check new combinations.
- Dark mode: not in MVP. Keep tokens semantic so it can be added later.

## Typography

| Role | Font | Notes |
|---|---|---|
| Display / titles | **Bricolage Grotesque** | Logo text, screen titles, big numbers (streak count) |
| Body / UI | **DM Sans** | Everything else |

Fonts are bundled in `assets/fonts/` (Google Fonts, OFL license). Do not fetch them at runtime.

## Logo (provisional)

Orange flower icon plus "Habloom" in Bricolage Grotesque, green `#2E7D50`. Final logo and app icon: spec 009.

## Iconography

- Stroke icons (Lucide set via `lucide_icons_flutter`, or custom SVG in the same style).
- Custom illustrations (flame, shield, garden stages: soil, sprout, leaves, flower) as `CustomPainter` or SVG assets.

## Spacing, radius, touch

- Spacing scale: 4, 8, 12, 16, 24, 32, 48.
- Radius: 8 (chips), 16 (cards, inputs, icon tiles), 18 (primary buttons, 56 dp high), 20 (FAB), 24 (sheets), full (pills/ring).
- Minimum touch target 48×48 dp.

## Navigation

Bottom navigation with three tabs: **Today · Agenda · Metrics** (Hoje · Agenda · Métricas). "+" opens New habit.
