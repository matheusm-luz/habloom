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
- Radius: 8 (chips), 16 (cards), 24 (sheets), full (pills/ring).
- Minimum touch target 48×48 dp.

## Navigation

Bottom navigation with three tabs: **Today · Agenda · Metrics** (Hoje · Agenda · Métricas). "+" opens New habit.
