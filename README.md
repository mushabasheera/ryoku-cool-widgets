# ryoku-cool-widgets

Fourteen glass desktop widgets for [Ryoku Linux](https://ryoku.dev), and you can click every one of them.
The clock opens GNOME Clocks, ticking a task on the desktop ticks it in Errands, scrolling the calendar
flips the month, and the Game mode button turns on Ryoku's real Game Mode. You can drag them anywhere
and change their settings from the right-click menu.

![The widgets on a Ryoku desktop](docs/screenshot.png)

<details>
<summary>The whole desktop (click)</summary>

![Full desktop](docs/desktop.jpg)

</details>

> The look is inspired by the iRiS desktop faces in [iNiR](https://github.com/snowarch/inir) by snowarch.
> This is a separate project, not part of iNiR or iRiS and not endorsed by them. See [Credits](#credits).

## What's in the box

| Widget | What it shows | Click it and… |
|---|---|---|
| Clock | Analog clock with a smooth second hand, or digital | GNOME Clocks opens |
| Weather | Now, the next few hours, 5 days (Open-Meteo) | GNOME Weather opens |
| Calendar | The month and your events; scroll to change month | GNOME Calendar opens |
| Date | Day, date, and how much of the year is already gone | GNOME Calendar opens |
| Tasks | Your Errands to-dos, tickable from the desktop | Errands opens |
| Controls | Wi-Fi, Bluetooth, Game mode, Night light, volume | it toggles; hold for settings |
| Uptime | How long since you last turned the PC on | Mission Center opens |
| Screen Time | Today, top apps, last 7 days (prepare to feel judged) | it flips pages |
| Countdown | Your next Errands deadline or calendar event | Errands or Calendar opens |
| Pomodoro | Focus and break timer with a chime and notifications | start or pause; hold to reset |
| Now Playing | Whatever's playing (Spotify, YouTube, mpv…) | the player comes up |
| System Monitor | CPU, RAM, GPU and temperature rings | Mission Center opens |
| Batteries | Bluetooth gadgets, your phone, your laptop | Bluetooth settings open |
| Quick Launch | 8 apps; hold to pick which ones | the app opens |

Every click and every setting, widget by widget, is in [docs/widgets.md](docs/widgets.md).

## You need

- Ryoku Linux, Hyprland or niri edition. These are Ryoku desktop plugins, so they won't run on plain
  Hyprland, GNOME or KDE. No Ryoku, no party.
- `git` and `jq`, which you probably have already.
- Flatpak for the apps the widgets open. Ryoku ships with it.

## Install

### 1. Grab it

Open a terminal and paste:

```bash
cd ~/Documents
git clone https://github.com/mushabasheera/ryoku-cool-widgets.git
cd ryoku-cool-widgets
```

### 2. Install the widgets and their apps

```bash
./install.sh --apps
```

First it installs the apps the widgets open from Flathub (GNOME Clocks, Weather, Calendar, Errands and
Mission Center) and a few helpers with pacman (evolution-data-server, python-dateutil, pavucontrol,
libnotify). pacman will ask for your sudo password. Then it validates each widget, installs all 14 and
lines them up in the top-left of your screen.

If you already have the apps or don't want them, run plain `./install.sh`.

To install only a few, name them:

```bash
./install.sh cool-clock cool-weather cool-calendar cool-tasks
```

`./install.sh --list` shows every widget and whether it's installed.

### 3. Make it yours

Drag a widget wherever you want it. Right-click it for its settings (size, glass, which monitor…),
or use Edit widgets on the desktop. If one of ours replaces a built-in face, right-click the built-in
one and pick Hide.

### 4. First-run checklist

| If you want… | Do this |
|---|---|
| Weather for your city | Add your city in GNOME Weather. The widget follows it. |
| Something in Tasks | Make a list in Errands and fill it with your hopes and dreams. |
| Events in Calendar and Countdown | Add events in GNOME Calendar, or give Errands tasks a due date. |
| A widget on one monitor only | Right-click → Show on → Monitor 1, 2 or 3 (counted from the left). |
| The accent colour to match your theme | Right-click → Colour → Auto. The glass already follows the theme (Tint colour → Theme). |

## Update

```bash
cd ~/Documents/ryoku-cool-widgets
git pull
./install.sh --update
```

`--update` reinstalls from this folder and leaves each widget's position, settings and on/off state
alone. For one widget: `./install.sh --update cool-pomodoro`.

If you installed an older version, when the widgets were called `iris-*`, `./install.sh` moves them to
`cool-*` and keeps all of that too.

## Uninstall

```bash
./install.sh --uninstall              # all of them (it's not you, it's me)
./install.sh --uninstall cool-sysmon  # just one
```

## Reinstalling your OS

Install Ryoku and repeat steps 1 and 2. Positions and settings live in `~/.config/ryoku/plugins.json`,
so if you back that file up and put it back after the reinstall, `./install.sh --update` restores
your old layout.

## Something's off

| Symptom | Fix |
|---|---|
| `This needs Ryoku Linux` | It does. See [You need](#you-need). |
| A widget is missing | Run `./install.sh --list`, then check it isn't hidden or set to another monitor (Show on). |
| Weather says *Add your city in GNOME Weather* | Do what it says. |
| GNOME Calendar won't save events | `sudo pacman -S evolution-data-server`, then log out and back in. |
| Now Playing shows no times | Some players (Firefox, looking at you) don't report the track length, so the widget hides the times. |
| A widget won't drag | Grab an empty spot or the edge instead of a button. |

Logs: `ryoku-rashin logs shell | grep cool-`.

## For tinkerers

Each widget is a normal Ryoku plugin in `plugins/<id>/`:

```
plugins/cool-clock/
├── manifest.json      # name, version, commands it runs, network hosts, settings
├── content/Widget.qml # what you see
├── service/Main.qml   # the brains (keeps running while you drag the widget around)
├── bin/               # helper scripts (Python/Bash), when there are any
└── README.md          # what it runs, reads and writes
```

Ryoku plugins can't import each other, so every plugin carries its own copy of the shared look:
`GlassFace.qml`, `GlassBackdrop.qml`, `FaceText.qml`, `Figure.qml`, `Glyph.qml` and `FaceHeader.qml`.
Check a plugin with `ryoku plugin validate plugins/<id>`; the plugin rules are in `plugins/<id>/AGENTS.md`.
After you change a manifest, rebuild the docs with `python3 docs/gen.py`.

The widgets read your own files locally. Weather is the only one that goes online, to
`api.open-meteo.com` and `geocoding-api.open-meteo.com`, with no account or API key.

## Credits

- The look comes from iRiS, the desktop faces in [iNiR](https://github.com/snowarch/inir) by snowarch.
  Go give their repo a star. The names "iNiR" and "iRiS" belong to that project, and this one is
  unofficial and not endorsed by them. The code here was written from scratch as Ryoku plugins, with
  its own backends.
- Made for [Ryoku Linux](https://ryoku.dev).
- Weather data from [Open-Meteo](https://open-meteo.com); icons from Material Symbols.
- The apps the widgets open: GNOME Clocks, Weather, Calendar, [Errands](https://github.com/mrvladus/Errands)
  and [Mission Center](https://missioncenter.io).

## License

The code in this repo is MIT licensed. See [LICENSE](LICENSE).
