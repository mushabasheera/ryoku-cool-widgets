# Controls (`cool-controls`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

Quick controls. **Tap** a button to toggle it; **press and hold** to open its settings.

| Button | Tap | Hold |
|---|---|---|
| Wi-Fi | radio on/off (ryoku-shell daemon `network.wifiSetEnabled`) | Hub > Connections |
| Bluetooth | adapter on/off (BlueZ via Quickshell) | Hub > Connections |
| Game mode | Ryoku Game Mode, `ryoku-cmd-game-mode start/stop` (performance profile, deep idle off, compositor effects off, Wi-Fi power save off; AC only) | Hub > Graphics & Power |
| Night light | ryoku-shell daemon `nightlight.toggle` | Hub > Displays |
| Volume capsule | drag or scroll to set; tap the icon to mute | hold the icon: pavucontrol |

Focus (do not disturb) is not here: the shell keeps it in its own `flags.json` with no command or IPC to
change it, and a plugin may not write that file.

Reads: the daemon's `network` and `nightlight` topics over `$XDG_RUNTIME_DIR/ryoku-shell.sock`, PipeWire,
BlueZ, and `ryoku-cmd-game-mode status` every 4 s. Writes nothing. No network.
Settings: Show on (monitor), Size, Material, Glass tint, Corners, Blur behind.
