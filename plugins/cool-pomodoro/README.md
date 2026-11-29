# Pomodoro (`cool-pomodoro`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

Pomodoro: focus, short break, and a long break every few rounds, drawn as a ring
(highlight colour while focusing, accent while on a break).

- **Click**: start or pause. **Press and hold**: reset to the first focus round.
- Medium size adds reset / play-pause / skip buttons and the round dots.
- When a phase ends: a **chime** (`pw-play`, a freedesktop sound: Bell, Complete, Alarm or Soft, or Off) and a
  desktop notification (`notify-send`). Changing the Chime or Chime volume setting plays it once as a preview.

The timer lives in the plugin's service, so moving or restyling the widget never resets it; a shell restart does.
Settings: Show on (monitor), Size, Focus, Short break, Long break, Rounds before long break, Start next phase
automatically, Chime, Chime volume, Material, Tint colour, Glass tint, Corners, Blur behind. Writes nothing, no network.
