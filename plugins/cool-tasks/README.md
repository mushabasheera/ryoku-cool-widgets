# Tasks (`cool-tasks`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

A desktop face over **Errands** (`io.github.mrvladus.List`).
Errands owns the tasks. The widget shows them and sends your ticks back to Errands.

## Use

- Click a task's **circle** to tick or untick it. Errands gets the same change.
- Click **anywhere else** (the title, a task, **+**) to open Errands. Add, edit and delete tasks there.
- Tasks you add or change in Errands appear on the desktop within about 3 seconds.
- **Pick a list**: with several lists, click the list name (or scroll on it) to step
  All lists → each list → All lists. The choice is saved in
  `$XDG_STATE_HOME/ryoku/plugins/cool-tasks/view.json`.

## How the sync works

Errands loads its lists once and keeps them in memory; it does not watch its files.
To tick a task, `bin/errands-set-done` does the following:

1. stops Errands (`flatpak kill`), if it is running;
2. rewrites the one VTODO in the list's `.ics` file atomically (`STATUS`, `COMPLETED`, `PERCENT-COMPLETE`, `LAST-MODIFIED`);
3. reopens Errands the way it was: with its window if that was open, or in the
   background (`--gapplication-service`, no window) if it was only running there, so
   its reminders keep going.

## Customise (Edit widgets / right-click the widget)

The host provides Lock, Depth, Hide, Size, Opacity and Colour (Auto, Default or Custom accent).

| key      | type   | default | description                                 |
| -------- | ------ | ------- | ------------------------------------------- |
| size     | choice | medium  | Face size: Small, Medium or Large           |
| style    | choice | card    | Card (dark plate) or Minimal (on wallpaper) |
| plate    | slider | 0.55    | Backing opacity for Card                    |
| radius   | slider | 22      | Corner radius                               |
| showDone | toggle | true    | Show finished tasks                         |
| listDots | toggle | true    | With several lists, mark each task's list   |

## What it runs, reads and writes

- Every 3 s it runs `bin/errands-list` (python3), which reads
  `~/.var/app/io.github.mrvladus.List/data/errands/calendars/*.ics`.
- When you tick a task it runs `bin/errands-set-done`. That script uses `flatpak ps`, `flatpak kill`,
  `hyprctl clients` and `flatpak run`, and writes only the one `.ics` file under that folder.
  It refuses any other path.
- Clicking the widget runs `flatpak run io.github.mrvladus.List`.
- Writes `view.json` (the chosen list) under its own state dir.
- No network access and no privileged actions.
