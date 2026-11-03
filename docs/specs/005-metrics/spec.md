# 005. Metrics

- **Status:** Done
- **Roadmap:** Phase 1, row 005 ([roadmap](../../product/roadmap.md)); feature [F4. Metrics](../../product/features.md#f4-metrics)
- **Related ADRs:** [0004](../../adr/0004-feature-first-architecture.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Today shows one day, Habit detail shows one habit and the Agenda shows one month as a garden. None of them answers "am I getting better?" across all habits. The Metrics tab shows the overall completion rate over time (week, month, year), how it compares with the period before, how each habit is doing in that period, and one insight that points at a weak spot the user can act on. It replaces the Metrics placeholder from spec 000.

## User stories

- As a user, I want to see my overall completion rate over the last week, month and year so that I can tell whether I am improving.
- As a user, I want to compare a period with the one before it so that I know if I am going up or down.
- As a user, I want to see how many check-ins I made in the period so that I feel the effort I put in.
- As a user, I want to see each habit's completion rate and streak side by side so that I know which habit needs attention.
- As a user, I want a short insight about the habit I miss most on a given weekday so that I can plan that day better.
- As a user, I want to open a habit from Metrics so that I can see its details.

## Scope

**In:**
- Metrics tab (replaces the placeholder): header, period selector (Semana / Mês / Ano), summary tiles, "Desempenho geral" line chart, "Por hábito" list, "Ponto de atenção" insight.
- Overall and per-habit completion rates for the selected period, derived from check-ins.
- Opening Habit detail from a "Por hábito" row.

**Out:**
- Overall "Últimas 6 semanas" grid and "Dias cumpridos por semana" chart: they exist per habit in Habit detail (spec 003), and the Agenda shows the month across habits (spec 004).
- "Melhor mês até agora" comparison (deferred from spec 004).
- Header streak pill on Today (deferred from spec 002).
- More than one insight type, or insights in notifications.
- Custom date ranges, export of metrics, comparison between habits on the chart.
- Reminder suggestions that act on the reminder (spec 006); the insight only suggests.
- Changes to the streak engine (spec 002), Habit detail (spec 003) or Agenda (spec 004).

## Rules and behaviour

Terms follow the [glossary](../../product/glossary.md). Everything here is derived from habits and check-ins, never stored ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)).

### Habit-days counted

- A **habit-day** is a pair (habit, date) where the habit **counts on the date**, exactly as defined in spec 004: not deleted, a scheduled day on or after its start date, and not archived or the date is before its archive date.
- A habit-day is **done** when it has a live check-in; check-ins where the habit does not count are ignored.
- **Today** follows the spec 003 rule: a habit-day of today is counted only when it is done (an unchecked habit today is pending, neither counted nor missed). Dates after today are never counted.

### Completion rate of a set of habit-days

- Rate = done habit-days / counted habit-days, as a whole percent (rounded half up).
- With no counted habit-day, the rate is empty ("—"), never 0%.
- Rates of a period are **pooled** over all its habit-days, not an average of the chart points.

### Periods

| Tab | Period | Chart points | Point label (pt-BR / en-US) |
|---|---|---|---|
| Semana | today − 6 … today (7 days) | one per day | weekday abbreviation, "Sex" / "Fri" |
| Mês | the last 6 calendar weeks (Monday–Sunday), the last one is the current week | one per week | the week's Monday, "dd/MM" / "MM/dd" |
| Ano | the last 12 calendar months, the last one is the current month | one per month | month abbreviation, "Mai" / "May" |

- Each point is the completion rate of its bucket (day, week or month).
- A bucket with no counted habit-day has no point (a gap in the line), e.g. days before the first habit started or days with no scheduled habit.
- The **previous period** is the same-length period right before: the 7 days before, the 6 weeks before, the 12 months before.
- The selector opens on **Semana**. The chosen tab is kept while the app is open; it does not need to survive a restart.
- If the app stays open across midnight, the periods move to the new date.

### Summary tiles

- **Média geral**: completion rate of the selected period.
- **Trend**: rate of the period minus rate of the previous period, in percentage points, signed ("+6", "−3", "0"). When either rate is empty, shows "—".
- **Check-ins**: number of done habit-days in the period (today's included).

### Por hábito

- One row per **active** habit (not archived, not deleted), in the order of the rates, highest first; empty rates last; ties keep the Today order.
- Each row: habit name, current streak (spec 002, with the flame when ≥ 1), and the habit's completion rate **in the selected period** with a bar whose length is the rate, in the habit's color accent.
- A habit with no counted day in the period (e.g. created today and not checked) shows "—" and an empty bar.
- Tapping a row opens that habit's Habit detail; back returns to Metrics with the same tab selected.

### Ponto de atenção (insight)

- Looks at the **last 8 calendar weeks** before today (today excluded), independent of the selected tab.
- For each active habit and weekday, counts the scheduled habit-days and the misses on that weekday.
- A pair (habit, weekday) qualifies when it has at least **3** counted habit-days and a miss rate of at least **50%**.
- The insight names the qualifying pair with the highest miss rate; ties: more misses, then the habit order on Today, then the earlier weekday (Monday first).
- With no qualifying pair, the card is not shown.
- The thresholds (8 weeks, 3 days, 50%) are named, tunable constants.

## UX

Design canvas: [Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79), artboard **Métricas** (`Metricas`). Differences from the artboard: the Mês tab labels weeks by their Monday date instead of "Set 1"; the Ano tab shows 12 months instead of 6; the trend label for Ano compares with the previous 12 months instead of "desde maio"; the flame is the existing filled accent; days with no data are gaps in the line.

Screen, top to bottom (scrolls as one column, bottom navigation stays):

1. **Header:** "Seu progresso" (small, muted) above "Métricas" (title).
2. **Period selector:** segmented control with three tabs "Semana", "Mês", "Ano" (en-US "Week", "Month", "Year"); targets ≥ 48 dp tall; announced as tabs with the selected one.
3. **Summary tiles** (3 across):
   - "92%" / "média geral" (primary green tile); "—" when empty;
   - "+6" / "pts vs. semana passada" · "pts vs. mês anterior" · "pts vs. ano anterior" (Semana / Mês / Ano: "previous 7 days", "previous 6 weeks", "previous 12 months" in meaning; en-US "pts vs. last week" / "pts vs. previous month" / "pts vs. previous year"); "—" when empty;
   - "22" / "check-ins".
   - Screen readers: "Média geral: 92%", "Variação: mais 6 pontos em relação à semana passada", "22 check-ins".
4. **"Desempenho geral"** card, caption "% de hábitos cumpridos": line chart from 0 to 100% with guide lines at 50% and 100%, area fill under the line, one dot per point, the last point emphasised; point labels under the chart. Screen readers get one summary for the chart, e.g. "Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, …".
5. **"Por hábito"** card: rows as in the rules; each row is a button (≥ 48 dp tall) labelled e.g. "Ler 10 páginas: 92% de conclusão, sequência de 35 dias. Abrir detalhes."
6. **"Ponto de atenção"** card (warm attention style, attention stroke icon): "“Treinar 30 minutos” é o hábito que mais escapa às sextas. Que tal planejar esse dia com mais carinho?". Weekday forms: "às segundas", "às terças", "às quartas", "às quintas", "às sextas", "aos sábados", "aos domingos" (en-US "on Fridays").

States:
- **No habits at all:** header and "Nenhum hábito ainda" / "Comece pequeno: crie seu primeiro hábito e veja ele crescer." (Today's empty copy) with a "Criar hábito" button that opens New habit; no selector, tiles, chart or insight.
- **Habits but no counted day in the period** (e.g. all created today, none checked): tiles show "—", "—", "0"; the chart shows its axes with no line and "Seus dados aparecem aqui depois do primeiro dia." in the card; "Por hábito" lists the habits with "—".
- **Only archived habits:** as "habits but no counted day" when the period has no counted day, otherwise rates include the archived habits' days before their archive date; "Por hábito" shows "Nenhum hábito ativo."
- **Loading:** no spinner for a local read; content appears when ready.

All touch targets ≥ 48×48 dp; stroke icons only (the flame is the existing accent); no emoji; colors from theme tokens.

## Acceptance criteria

- [x] AC1 (domain, table-tested): habit-days count only where the habit counts on the date (spec 004 rule); today counts only when checked; dates after today never count; check-ins where the habit does not count are ignored.
- [x] AC2 (domain, table-tested): the completion rate is pooled done / counted habit-days, rounded half up to a whole percent, and empty with no counted habit-day.
- [x] AC3 (domain): Semana has 7 daily buckets ending today; Mês has 6 Monday-start weekly buckets ending with the current week; Ano has 12 monthly buckets ending with the current month; each has the right previous period; buckets with no counted habit-day have no point.
- [x] AC4 (domain): the trend is the signed difference in points between the period and the previous period, and empty when either rate is empty; check-ins counts done habit-days in the period.
- [x] AC5 (domain): per-habit rates use the selected period; rows are sorted by rate (highest first, empty last, ties in Today order); archived and deleted habits are not listed.
- [x] AC6 (domain, table-tested): the insight picks the (habit, weekday) with the highest miss rate over the last 8 weeks before today, with ≥ 3 counted days and ≥ 50% misses, using the tie rules; with no qualifying pair there is no insight.
- [x] AC7: Given the Metrics tab, when it opens, then "Semana" is selected and the tiles, chart and "Por hábito" show the last 7 days; switching to "Mês" and "Ano" updates all of them.
- [x] AC8: Given a check-in made on Today (or a past day edited in Habit detail or the Agenda), when the user returns to Metrics, then the tiles, chart, rows and insight reflect it.
- [x] AC9: When the user taps a "Por hábito" row, then that habit's Habit detail opens; back returns to Metrics with the same tab selected.
- [x] AC10: Given a qualifying insight for "Treinar 30 minutos" on Fridays, then the card reads "“Treinar 30 minutos” é o hábito que mais escapa às sextas. …"; with no qualifying pair, no card is shown.
- [x] AC11: Given no habits, then the empty state with "Criar hábito" is shown and tapping it opens New habit; given habits with no counted day in the period, then the tiles show "—", "—", "0" and the chart shows the no-data message.
- [x] AC12: Given the app open on Metrics at 23:59, when the clock passes midnight, then the periods, tiles and chart follow the new date.
- [x] AC13: The selector tabs, tiles, chart and rows have accessible labels as in UX; tabs and rows have targets ≥ 48 dp.
- [x] AC14: All new strings exist in pt-BR and en-US with correct plural forms; no emoji; no raw colors in widgets.

## Open questions

None. Resolved on 2026-10-28:

- OQ1: Rolling periods as the artboard: Semana = last 7 days (daily points), Mês = last 6 calendar weeks (weekly points), Ano = last 12 months (monthly points).
- OQ2: Today counts only for habits already checked (the spec 003 rule).
- OQ3: "Média geral" is the pooled rate over all habit-days of the period, not the average of the chart points.
- OQ4: The trend compares with the previous period of the same length; "—" without data.
- OQ5: No overall 6-week grid or days-per-week chart in Metrics; they exist per habit in Habit detail.
- OQ6: "Melhor mês até agora" and the Today streak pill stay out of this spec.
- OQ7: One insight type (habit missed most on a weekday), last 8 weeks before today, ≥ 3 counted days and ≥ 50% misses, hidden otherwise; thresholds are tunable constants.
- OQ8: Neutral closing line "Que tal planejar esse dia com mais carinho?" until reminders exist (spec 006).
- OQ9: "Por hábito" lists active habits only, sorted by the selected period's rate (highest first, empty last, ties in Today order).

## Changelog

- 2026-10-28: created; open questions OQ1–OQ9 resolved with the product owner; approved.
- 2026-10-28: `/verify 005`: quality gate green (918 tests), AC1–AC14 proven by automated tests. Status stays In progress until the emulator and TalkBack check (tasks T24) is confirmed.
- 2026-10-28: marked Done at the product owner's request; the emulator and TalkBack check (T24) was not run.
- 2026-11-03: spec 006 changes the insight closing line to "Que tal um lembrete nesse dia?" when the named habit has no reminder (see [006](../006-reminders/spec.md#metrics-insight-change-to-spec-005)).
