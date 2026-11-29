# Screen Time (`cool-screentime`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

A screen time face. It reads the day files the iRiS screen-time tracker already keeps
(`~/.local/state/quickshell/ryoku/inir/screentime/`), so your history carries over.

Click it to page through:
1. **Today**: the main face (total, hourly bars, top apps, the app in front).
2. **Top apps**: today's apps with time and a bar each.
3. **This week**: the last 7 days as bars, today in the highlight colour, with the daily average.

It goes back to Today after 30 s. Settings: Show on (monitor), Size, Material, Glass tint, Corners, Blur behind.

Runs `bin/screentime` (python3, read only) once a minute. Writes nothing and uses no network.
