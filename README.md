# ryoku-cool-widgets

**14 glassy desktop widgets for [Ryoku Linux](https://ryoku.dev) that actually do stuff.**

Pretty widgets that just sit there looking pretty? Not here. Click the clock and GNOME Clocks opens.
Tick a task and Errands knows. Scroll the calendar and the month changes. Hit Game mode and your PC
actually goes into game mode, not "vibes mode". Every widget can be dragged around and tweaked from
its right-click menu.

![The widgets on a Ryoku desktop](docs/screenshot.png)

<details>
<summary>The whole desktop (click)</summary>

![Full desktop](docs/desktop.jpg)

</details>

> Look inspired by the **iRiS** desktop faces of [**iNiR**](https://github.com/snowarch/inir) by **snowarch**.
> This is a separate project, not part of iNiR or iRiS and not endorsed by them. See [Credits](#credits).

---

## What's in the box

| Widget | What it shows | Click it and… |
|---|---|---|
| **Clock** | Analog clock with a buttery smooth second hand, or digital | GNOME Clocks opens |
| **Weather** | Now, the next few hours, 5 days (Open-Meteo) | GNOME Weather opens |
| **Calendar** | The month and your events; **scroll** to time travel | GNOME Calendar opens |
| **Date** | Day, date, and how much of the year you've already wasted | GNOME Calendar opens |
| **Tasks** | Your Errands to-dos; tick them right on the desktop | Errands opens |
| **Controls** | Wi-Fi, Bluetooth, Game mode, Night light, volume | toggles; **hold** for settings |
| **Uptime** | How long since you last touched the power button | Mission Center opens |
| **Screen Time** | Today, top apps, last 7 days. Prepare to feel judged | flips between pages |
| **Countdown** | Next Errands deadline or calendar event | Errands / Calendar opens |
| **Pomodoro** | Focus / break timer with a chime and notifications | start / pause; **hold** to reset |
| **Now Playing** | Whatever's playing (Spotify, YouTube, mpv…) | brings the player up |
| **System Monitor** | CPU, RAM, GPU, temperature rings | Mission Center opens |
| **Batteries** | Bluetooth gadgets, your phone, your laptop | Bluetooth settings open |
| **Quick Launch** | 8 apps; **hold** to pick which ones | the app opens |

Each widget in detail (every click, every setting): **[docs/widgets.md](docs/widgets.md)**.

---

## You need

- **Ryoku Linux** (Hyprland or niri flavour). These are *Ryoku desktop plugins*, so plain Hyprland,
  GNOME, KDE and friends won't run them. Sorry, no Ryoku, no party.
- `git` and `jq`. You probably have them already.
- Flatpak for the apps the widgets open. Ryoku ships with it.

## Install (the full walkthrough)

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

This does three things:

1. Installs the apps the widgets open from Flathub (**GNOME Clocks, Weather, Calendar, Errands,
   Mission Center**) and a few helpers with pacman (**evolution-data-server**, **python-dateutil**,
   **pavucontrol**, **libnotify**). pacman asks for your sudo password. That's normal, not a hack.
2. Checks (validates) every widget.
3. Installs all 14 and lines them up neatly in the top-left of your screen.

Already have the apps, or don't want them? Just run `./install.sh`.

Only want a few? Name them:

```bash
./install.sh cool-clock cool-weather cool-calendar cool-tasks
```

See what's there and what's installed: `./install.sh --list`.

### 3. Make it yours

- **Move**: drag a widget anywhere.
- **Tweak**: right-click a widget for its settings (size, glass, which monitor…), or use
  **Edit widgets** on the desktop.
- **Ditch the built-in faces** you're replacing: right-click them → *Hide*.

### 4. First-run checklist

| If you want… | Do this |
|---|---|
| Weather for *your* city | Open **GNOME Weather** and add your city. The widget follows it. |
| Tasks to show something | Open **Errands** and make a list. Fill it with your hopes and dreams. |
| Events in Calendar and Countdown | Add events in **GNOME Calendar**, or give Errands tasks a due date. |
| A widget on one monitor only | Right-click → **Show on** → *Monitor 1 / 2 / 3* (counted from the left). |
| Accent colour to match your theme | Right-click → **Colour → Auto**. The glass already follows the theme (**Tint colour → Theme**). |

## Update

```bash
cd ~/Documents/ryoku-cool-widgets
git pull
./install.sh --update
```

`--update` reinstalls from this folder **without touching position, settings, or on/off**. Your carefully
arranged desktop survives. One widget only: `./install.sh --update cool-pomodoro`.

Coming from an older version with `iris-*` names? `./install.sh` moves them to `cool-*` and keeps
everything.

## Uninstall

```bash
./install.sh --uninstall              # all of them (it's not you, it's me)
./install.sh --uninstall cool-sysmon  # just one
```

## Fresh OS install?

Install Ryoku, then do steps 1 and 2 again. Positions and settings live in
`~/.config/ryoku/plugins.json`. Back that file up, put it back after the reinstall, run
`./install.sh --update`, and your old layout comes back.

## Something's off

| Symptom | Fix |
|---|---|
| `This needs Ryoku Linux` | It really does. See [You need](#you-need). |
| A widget is missing | `./install.sh --list`. Check it isn't *Hidden* or set to another monitor (**Show on**). |
| Weather says *Add your city in GNOME Weather* | Do what it says. |
| GNOME Calendar won't save events | `sudo pacman -S evolution-data-server`, then log out and back in. |
| Now Playing shows no times | Some players (Firefox, looking at you) don't share the track length, so the widget hides it. |
| Can't drag a widget | Grab it by an empty spot or the edge, not a button. |

Logs: `ryoku-rashin logs shell | grep cool-`.

## For tinkerers

Every widget is a normal Ryoku plugin under `plugins/<id>/`:

```
plugins/cool-clock/
├── manifest.json      # name, version, commands it runs, network hosts, settings
├── content/Widget.qml # what you see
├── service/Main.qml   # the brains (keeps running while you drag the widget around)
├── bin/               # helper scripts (Python/Bash), when there are any
└── README.md          # what it runs, reads and writes
```

The shared look (`GlassFace.qml`, `GlassBackdrop.qml`, `FaceText.qml`, `Figure.qml`, `Glyph.qml`,
`FaceHeader.qml`) is copied into each plugin, because Ryoku plugins can't import each other.
Check one with `ryoku plugin validate plugins/<id>`; the plugin rules are in `plugins/<id>/AGENTS.md`.
After changing a manifest, regenerate the docs with `python3 docs/gen.py`.

**Privacy:** the widgets only read your own stuff, locally. The one thing that talks to the internet is
Weather (`api.open-meteo.com` and `geocoding-api.open-meteo.com`, no account, no API key).

## Credits

- The look is inspired by **iRiS**, the desktop faces in [**iNiR**](https://github.com/snowarch/inir)
  by **snowarch**. Huge respect: go star their repo. "iNiR" and "iRiS" are their names and
  identity, not ours. This project is unofficial and not endorsed by iNiR. The widget code here was
  written from scratch as Ryoku plugins, with its own backends.
- Built for [Ryoku Linux](https://ryoku.dev).
- Weather data: [Open-Meteo](https://open-meteo.com). Icons: Material Symbols.
- Apps the widgets open: GNOME Clocks, Weather, Calendar, [Errands](https://github.com/mrvladus/Errands),
  [Mission Center](https://missioncenter.io).

## License

MIT for the code in this repo. See [LICENSE](LICENSE).
