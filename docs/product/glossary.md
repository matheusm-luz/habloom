# Glossary

Use these terms consistently in code, docs and specs. The UI label (pt-BR / en-US) is in parentheses.

| Term | Definition |
|---|---|
| **Habit** (Hábito / Habit) | Something the user wants to do regularly. Has a name, icon, schedule and optional reminder. |
| **Schedule** | Which weekdays a habit is expected. `daily` = all 7 days. |
| **Scheduled day** | A local date on which the habit is expected, per its schedule and after its start date. |
| **Check-in** | The record that a habit was completed on a given local date. Absence of a check-in on a past scheduled day = a miss. |
| **LocalDate** | A calendar date (`yyyy-MM-dd`) in the user's local time zone, with no time component. Check-ins are keyed by it. |
| **Miss** | A past scheduled day with no check-in. Today is never a miss. |
| **Streak** (Sequência / Streak) | Number of completed scheduled days in the current unbroken run, where "unbroken" follows the shield rule. Shown with a flame. |
| **Best streak** (Recorde / Best) | Highest streak ever reached for the habit. |
| **Shield** (Escudo / Shield) | How many consecutive misses the current streak tolerates before resetting. Grows with streak length (2 / 3 / 4). |
| **Shield level** | `sprouting` (1–20), `growing` (21–65), `formed` (66+). |
| **At risk** (Sequência em risco / Streak at risk) | State when the most recent scheduled day(s) before today were missed but the shield has not been exhausted yet. |
| **Formed habit** (Hábito formado) | Habit whose streak reached 66+ days. |
| **Daily progress** | Completed / scheduled habits for a date. Shown as a ring on Today. |
| **Garden level** | Visual level of a day in the Agenda: `soil`, `sprout`, `leaves`, `flower`. Derived from daily progress. |
| **Archived habit** | Hidden from Today and new metrics, history kept. Can be restored. |
| **Completion rate** | Completed scheduled days / scheduled days, for a habit or all habits, over a period. |
