# 001. Habits and Today

- **Status:** Done
- **Roadmap:** Phase 1, row 001 ([roadmap](../../product/roadmap.md)); feature [F1. Daily habits](../../product/features.md#f1-daily-habits)
- **Related ADRs:** [0002](../../adr/0002-local-first-drift.md), [0004](../../adr/0004-feature-first-architecture.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Habits are the core entity of Habloom. Before users can check in, see streaks or grow a garden, they need to create habits with a name, an icon and a schedule, change them later, and see on the home screen which ones are expected today. This spec delivers that foundation: the habit data, the New habit / Edit habit form and the Today list.

## User stories

- As a user, I want to create a habit with a name, an icon and a frequency so that the app knows what I want to do and when.
- As a user, I want to open the app and see only the habits scheduled for today so that I know what to do now.
- As a user, I want to edit a habit's name, icon or frequency so that it keeps matching my routine.
- As a user, I want to archive a habit I paused so that it leaves Today without losing its history, and restore it later.
- As a user, I want to delete a habit I created by mistake.
- As a user, I want to drag my habits into the order I do them so that Today matches my day.

## Scope

**In:**
- Habit data persisted locally (sync-ready conventions from the [data model](../../architecture/data-model.md)).
- New habit form: name, icon, frequency (daily or specific weekdays).
- Edit habit form (same form, prefilled), with archive and delete actions.
- Today screen: header (logo, date, greeting), list of habits scheduled today, empty states, "+" button.
- Collapsible sections at the end of Today for habits not scheduled today ("Outros dias") and archived habits ("Arquivados").
- Drag to reorder habits on Today.

**Out:**
- Check-ins, check-in toggle, daily progress ring, streak / shield / at-risk display (spec 002).
- Habit detail screen (spec 003). Until then, tapping a habit opens Edit habit.
- Reminder time field (spec 006).
- Color picker: the color comes from the icon.
- User name in the greeting (may come with onboarding, spec 008).
- Onboarding (spec 008).

## Rules and behaviour

### Habit fields

| Field | Rule |
|---|---|
| Name | Required. Leading/trailing spaces are trimmed. 1–60 characters after trimming. Duplicate names are allowed. |
| Icon | Required. One of a curated set of about 24 stroke icons (4 rows of 6) covering health, exercise, reading, mind, sleep, study, finances and home; the exact list goes in plan.md. Default on New habit: the first icon of the set. |
| Color accent | Not chosen by the user. Each icon of the set has a fixed accent color (theme token), used for the icon tile and its tint. Changing the icon changes the color. |
| Schedule | `daily` (all 7 days) or `weekdays` (a set of 1–6 weekdays). Default on New habit: `daily`. |
| Start date | Set to today (from the app clock) when the habit is created. Not editable. Days before it are never scheduled. |
| Order | One order for all of the user's habits. New habits go to the end. The user changes it by dragging (see Reorder). |

### Schedule

- In **Dias específicos** mode the user must select at least one weekday; the save button is disabled with no day selected.
- Selecting all 7 weekdays saves the habit as `daily`.
- Weekdays are shown Monday first (S T Q Q S S D).
- Changing the schedule of an existing habit applies to the habit's whole history (MVP rule from the data model). This matters once check-ins exist (spec 002).

### Scheduled today

A habit appears in the Today list when all are true:
- not archived and not deleted;
- its schedule includes today's weekday;
- today is on or after its start date.

"Today" is the local date from the app clock. If the app stays open across midnight, the list updates to the new day without a restart.

### Other days and archived

- **Outros dias** lists active habits that are not scheduled today (wrong weekday or start date in the future), in the user's order, each with its schedule summary.
- **Arquivados** lists archived habits, in the user's order.
- Both sections are collapsed by default and hidden when empty. The header shows the count. Tapping a habit in either section opens Edit habit.

### Reorder

- Long-press a card in "Seus hábitos" and drag it to a new position. The new order is saved when the habit is dropped and is kept after restarting the app.
- Moving habit A above habit B in today's list puts A right above B in the overall order. Habits not visible today keep their order relative to each other.
- Screen readers get "Mover para cima" / "Mover para baixo" actions on each card as an alternative to dragging.
- Habits in "Outros dias" and "Arquivados" cannot be dragged.

### Archive, restore, delete

- **Archive** hides the habit from Today and moves it to "Arquivados". Its data (and, later, its check-ins) is kept. Restoring puts it back among the active habits, keeping its original start date and its position in the order.
- **Delete** asks for confirmation, then removes the habit from every screen. The data is soft-deleted (never hard-deleted) and cannot be restored from the UI.

### Form behaviour

- Closing the form (X or system back) with unsaved changes asks for confirmation to discard. With no changes it closes immediately.
- Saving returns to the previous screen, and the change is visible there at once.

## UX

Design canvas: [Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79), artboards **Hoje** (`Main`) and **Novo hábito** (`NovoHabito`). Elements of those artboards that belong to later specs (progress ring, streak pill, streak labels, check-in circle, at-risk banner, reminder row) are not built here.

### Today (Hoje)

- Header: logo (flower + "Habloom"), date in the long local format ("Quinta, 15 de outubro"), greeting by time of day, without a name.
  - "Bom dia" 05:00–11:59, "Boa tarde" 12:00–17:59, "Boa noite" 18:00–04:59.
- Section title "Seus hábitos" and one card per habit scheduled today, in order: icon tile (icon color + tint), name. Tapping the card opens Edit habit; long-press starts dragging.
- "Outros dias (n)": collapsible section; each row shows icon, name and schedule summary (e.g. "Seg, Qua, Sex").
- "Arquivados (n)": collapsible section; rows show icon and name in a muted style.
- Footer line: "1% melhor por dia = 37× melhor em um ano."
- "+" floating button (label for screen readers: "Adicionar novo hábito") opens New habit.
- **Empty state, no active habits:** "Nenhum hábito ainda" / "Comece pequeno: crie seu primeiro hábito e veja ele crescer." with a "Criar hábito" button. "Arquivados" still shows below when there are archived habits.
- **Empty state, active habits exist but none scheduled today:** "Dia livre" / "Nenhum hábito programado para hoje." in place of the list, with "Outros dias" below.
- Loading: no visible spinner for a local read; the list appears when data is ready.

### New habit / Edit habit

- Top bar: close button ("Fechar") and title "Novo hábito" or "Editar hábito".
- Name: label "Qual hábito você quer construir?", hint "Ex.: Caminhar 15 minutos", helper "Dica: comece pequeno. Um passo fácil todo dia vale mais que um grande de vez em quando."
  - Error when empty on save attempt: "Dê um nome ao seu hábito."
  - A character counter appears near the limit; input stops at 60.
- Icon: label "Ícone", grid of icon buttons; the selected one uses the primary color. Each button has an accessible name (e.g. "Caminhada").
- Frequency: label "Frequência", segmented control "Todos os dias" / "Dias específicos", then 7 weekday buttons (accessible names "Segunda" … "Domingo").
  - Error when no weekday is selected: "Escolha pelo menos um dia."
- Info card (shield icon): "Sua sequência começa no primeiro check-in. Com 21 dias seguidos você ganha um escudo extra contra dias ruins."
- Primary button: "Criar hábito" (new) / "Salvar" (edit). Disabled while the form is invalid.
- Edit only, below the form: "Arquivar hábito" (or "Restaurar hábito" when archived) and "Excluir hábito" (destructive style).
- Delete dialog: "Excluir hábito?" / "Esse hábito e todo o histórico dele vão sumir do app. Essa ação não pode ser desfeita." / "Cancelar" · "Excluir".
- Discard dialog: "Descartar alterações?" / "Cancelar" · "Descartar".
- Confirmation after archive: a floating notice "Hábito arquivado" on Today, above the "+" button (never covering it), with the action "Desfazer" and a close button ("Fechar"). It closes by itself after 3 seconds, or earlier when the user closes it. With a screen reader active it stays until closed, so there is time to reach "Desfazer".

All touch targets at least 48×48 dp; all icon-only buttons have accessible labels; no emoji.

## Acceptance criteria

- [x] AC1: Given no habits, when the user opens the app, then Today shows the "Nenhum hábito ainda" empty state with a "Criar hábito" button that opens New habit.
- [x] AC2: Given New habit with a name, an icon and "Todos os dias", when the user taps "Criar hábito", then the form closes and the habit appears at the end of the Today list.
- [x] AC3: Given a name of only spaces, then "Criar hábito" stays disabled; given a name with surrounding spaces, then it is saved trimmed; the name field accepts at most 60 characters.
- [x] AC4: Given "Dias específicos" with no weekday selected, then saving is not possible and "Escolha pelo menos um dia." is shown; given all 7 weekdays selected, then the habit is saved as daily.
- [x] AC5: Given a habit scheduled Mon/Wed/Fri and a clock set to a Tuesday, then it is not on the Today list; with the clock on a Wednesday, it is.
- [x] AC6: Given a habit created today, then its start date is today; a clock moved to a date before the start date does not list it.
- [x] AC7: Given the app open at 23:59 with the clock moving past midnight, then Today shows the new date and the habits scheduled for the new day.
- [x] AC8: Given an existing habit, when the user taps its card, edits name/icon/frequency and taps "Salvar", then Today reflects the changes.
- [x] AC9: Given the form with unsaved changes, when the user taps close or system back, then "Descartar alterações?" is shown; with no changes, the form closes immediately.
- [x] AC10: Given a habit, when the user archives it, then it leaves Today, a "Hábito arquivado" notice with "Desfazer" and a close button is shown above the "+" button for 3 seconds (or until closed), and the habit can be restored, returning to Today with its original start date.
- [x] AC11: Given a habit, when the user deletes it and confirms, then it disappears from every screen and its row is soft-deleted (`deleted_at` set, row still present).
- [x] AC12: Given active habits exist but none is scheduled today, then Today shows the "Dia livre" empty state and the habits under "Outros dias".
- [x] AC13: Given habits not scheduled today and archived habits, then "Outros dias (n)" and "Arquivados (n)" show the right counts, start collapsed, expand on tap, are hidden when empty, and tapping a row opens Edit habit (with "Restaurar hábito" for archived ones).
- [x] AC14: Given three habits A, B, C scheduled today, when the user drags C above A, then the order is C, A, B, and it stays so after restarting the app; the "Mover para cima" / "Mover para baixo" accessibility actions give the same result.
- [x] AC15: Given a habit X not scheduled today placed between A and B, when the user reorders A and B on Today, then X keeps its place relative to the other habits that are not visible.
- [x] AC16: Habits are stored with UUIDv7 ids and `created_at` / `updated_at` / `deleted_at`; the schema version is bumped with a migration and a migration test.
- [x] AC17: All new strings exist in pt-BR and en-US; with the device in English, the screens show en-US copy.
- [x] AC18: The greeting follows the time ranges above, driven by the app clock (unit-tested at the boundaries 04:59, 05:00, 11:59, 12:00, 17:59, 18:00).

## Open questions

None. Resolved on 2026-10-17:

- OQ1: The check-in toggle stays in spec 002, as in the roadmap.
- OQ2: The greeting has no name.
- OQ3: The color is fixed per icon; there is no color picker.
- OQ4: About 24 icons.
- OQ5: Collapsible "Outros dias" and "Arquivados" sections at the end of Today.
- OQ6: The reminder row comes with spec 006.
- OQ7: Both archive and delete (soft) are in the UI.
- OQ8: Drag to reorder is in 001.

## Changelog

- 2026-10-17: created; open questions OQ1–OQ8 resolved with the product owner; approved.
- 2026-10-18: archive confirmation changed by the product owner: floating notice for 3 seconds with a close button, shown above the "+" button (the snackbar covered it and, with an action, never closed by itself).
- 2026-10-18: verified (`/verify 001`) and manual emulator check (T30) passed; status Done.
