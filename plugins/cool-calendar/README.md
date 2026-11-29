# Calendar (`cool-calendar`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

A month calendar for the Ryoku desktop: today is marked, days with events get a dot,
and your next event this week is shown. Click it to open **GNOME Calendar** (`org.gnome.Calendar`).
Scroll on it (mouse wheel or touchpad) to browse months: down for next, up for previous. It returns
to this month after 30 s untouched. In Large size, the arrows browse months as well. Any other click opens the app.

Events come from evolution-data-server's local calendars, which is where GNOME Calendar stores them:
`~/.local/share/evolution/calendar/*/calendar.ics`. Recurring events are expanded with python-dateutil.
GNOME Calendar (Flatpak) needs the host package `evolution-data-server` to save events.

Settings: Size, Week starts, Days of other months, Material, Glass tint, Corners.

Runs `bin/events` (python3, read only) every minute, and `flatpak run org.gnome.Calendar` when you click.
It writes nothing and uses no network.
