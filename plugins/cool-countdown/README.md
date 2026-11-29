# Countdown (`cool-countdown`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

Countdown to what is coming next: open **Errands** tasks with a due date, and **GNOME Calendar**
events. Days for all-day items, then hours and minutes as it gets close; past-due tasks show as Overdue.

- **Scroll** to step through what is coming (returns to the nearest after 30 s).
- **Click** to open Errands (for a task) or GNOME Calendar (for an event).

To count down to something, give an Errands task a due date, or add an event in GNOME Calendar.

Runs `bin/due` (reads Errands' `~/.var/app/io.github.mrvladus.List/data/errands/calendars/*.ics`) and
`bin/events` (reads `~/.local/share/evolution/calendar/*/calendar.ics`) once a minute. Read only, no network.
Settings: Show on (monitor), Size, Count down to, Material, Tint colour, Glass tint, Corners, Blur behind.
