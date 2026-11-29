#!/usr/bin/env python3
# Builds docs/widgets.md: hand-written notes per widget + a settings table read from each manifest.
# Run from the repo root after changing a manifest: python3 docs/gen.py
import json, os

ORDER = ["cool-clock", "cool-weather", "cool-calendar", "cool-date", "cool-tasks", "cool-controls",
         "cool-uptime", "cool-screentime", "cool-countdown", "cool-pomodoro", "cool-nowplaying",
         "cool-sysmon", "cool-batteries", "cool-launch"]
COMMON = {"monitor", "style", "tint", "plate", "radius", "blur"}

NOTES = {
"cool-clock": dict(
  what="An analog dial (ticks, numerals, hour and minute hands, a purple second hand) or a big digital clock.",
  use=["**Click** → **GNOME Clocks** (alarms, timers, stopwatch, world clocks).",
       "The second hand **sweeps** smoothly like a real watch. Prefer the classic tick-tick? Switch *Second hand motion* to *Tick*."],
  data="The system clock. No internet, no drama.",
  needs="GNOME Clocks (`org.gnome.clocks`, Flatpak)."),
"cool-weather": dict(
  what="Current weather (temperature, condition, feels-like, high/low), the next few hours and 5 days.",
  use=["**Click** → **GNOME Weather**.",
       "The location comes from the city you added in GNOME Weather. Add yours there first, or enjoy the "
       "*Add your city in GNOME Weather* message forever."],
  data="[Open-Meteo](https://open-meteo.com) (free, no account). Refreshes every 15 minutes (adjustable); "
       "offline, it keeps showing the last good forecast.",
  needs="GNOME Weather (`org.gnome.Weather`, Flatpak) and an internet connection."),
"cool-calendar": dict(
  what="A month view with today circled, dots on days that have events, and your next event.",
  use=["**Click** → **GNOME Calendar**.",
       "**Scroll** over it → next / previous month. It snaps back to this month after 30 seconds.",
       "*Large* size has ‹ › arrows too."],
  data="Events saved by GNOME Calendar (`~/.local/share/evolution/calendar/`), checked every minute.",
  needs="GNOME Calendar (`org.gnome.Calendar`) + `evolution-data-server` (so Calendar can actually save events) and `python-dateutil`."),
"cool-date": dict(
  what="The weekday (purple), a big date, month and year, and a year-progress bar (\"Day 334\"). Time flies.",
  use=["**Click** → **GNOME Calendar**."],
  data="The system clock.",
  needs="GNOME Calendar."),
"cool-tasks": dict(
  what="Your **Errands** to-dos on the desktop, with a count of what's still open.",
  use=["**Click the circle** next to a task → tick / untick. It **syncs straight to Errands**, and the other way "
       "around too (changes in Errands show up in about 3 seconds).",
       "**Click the list name** (\"All lists\") or scroll over it → pick which list to show (all of them or one).",
       "**Click anywhere else** → open **Errands** to add or edit tasks.",
       "**Scroll** the list when you have more tasks than self-control.",
       "Heads-up: open tasks always sit on top, so the order shifts after you tick one."],
  data="Errands' list files (`~/.var/app/io.github.mrvladus.List/data/errands/calendars/*.ics`). When you tick a task, "
       "Errands is closed for a moment, the file is updated safely, and Errands comes back the way it was (window or background).",
  needs="Errands (`io.github.mrvladus.List`, Flatpak)."),
"cool-controls": dict(
  what="Quick toggles: Wi-Fi, Bluetooth, Game mode, Night light, plus a volume slider.",
  use=["**Tap** a button → on / off.",
       "**Hold** a button → its settings: Wi-Fi/Bluetooth → Ryoku Settings › Connections, "
       "Game mode → Graphics & Power, Night light → Displays.",
       "**Volume**: drag or scroll; tap the speaker to mute; hold it for the mixer (pavucontrol).",
       "**Game mode** is Ryoku's real Game Mode (`ryoku-cmd-game-mode`): performance power profile, CPU deep idle off, "
       "compositor eye candy (blur, animations) off. Only on AC power, because physics.",
       "No *Focus / Do Not Disturb* button: Ryoku doesn't give plugins a way to flip it (yet)."],
  data="Ryoku's daemon (`ryoku-shell.sock`) for Wi-Fi and Night light, BlueZ for Bluetooth, PipeWire for volume.",
  needs="Ryoku. Optional: `pavucontrol` (mixer)."),
"cool-uptime": dict(
  what="How long your PC has been on (\"5h 20min\"), since when, and which day of the session this is.",
  use=["**Click** → **Mission Center** (Task Manager energy: CPU, RAM, GPU, disks, processes)."],
  data="`/proc/uptime`, every 30 seconds.",
  needs="Mission Center (`io.missioncenter.MissionCenter`, Flatpak)."),
"cool-screentime": dict(
  what="Today's screen time: total, an hourly chart, your top apps, and what's in front right now.",
  use=["**Click** → flip pages: **Today** → **Top apps** (time per app) → **This week** (7 days + average). "
       "Goes back to Today after 30 seconds, so you can't hide from it."],
  data="The screen-time day files Ryoku's built-in tracker already keeps "
       "(`~/.local/state/quickshell/ryoku/inir/screentime/`). Screen Time must be on in Ryoku.",
  needs="Ryoku with Screen Time tracking on."),
"cool-countdown": dict(
  what="Counts down to the next thing: Errands tasks with a **due date** and GNOME Calendar events. Days for all-day stuff, "
       "hours/minutes when it gets close; missed tasks turn *Overdue* (purple, judgemental).",
  use=["**Scroll** → see the next item (snaps back to the nearest after 30 seconds).",
       "**Click** → Errands (for a task) or GNOME Calendar (for an event).",
       "*Medium* size adds an *Up next* list.",
       "To feed it: give an Errands task a due date, or add an event in GNOME Calendar."],
  data="Errands' files and GNOME's calendars, checked every minute.",
  needs="Errands and/or GNOME Calendar."),
"cool-pomodoro": dict(
  what="A Pomodoro timer: focus → short break → (every few rounds) a long break, drawn as a ring "
       "(purple while focusing, blue on breaks).",
  use=["**Click** → start / pause. **Hold** → reset to round one.",
       "*Medium* size gets reset / play / skip buttons and round dots.",
       "When a phase ends: a **chime** + a notification. Changing *Chime* or *Chime volume* plays it once as a preview.",
       "Set your own rhythm in the menu: *Focus*, *Short break*, *Long break*, *Rounds before long break*. 20/5? Go for it."],
  data="Nothing. The timer lives in the plugin's service, so dragging the widget doesn't reset it.",
  needs="`pw-play` (PipeWire) and `notify-send` (libnotify)."),
"cool-nowplaying": dict(
  what="What's playing: cover art, title, artist, progress, and prev / play-pause / next.",
  use=["**Click the card** → bring the player window up.",
       "**Scroll** → switch players when more than one is running.",
       "Works with any MPRIS player: Spotify, YouTube / YouTube Music in a browser, mpv, VLC, and friends."],
  data="MPRIS over D-Bus. Cover art only from what the player hands over (nothing is downloaded).",
  needs="Nothing extra."),
"cool-sysmon": dict(
  what="Four rings: CPU, RAM, GPU and temperature. A ring turns purple above 80% / 80 °C (things are getting spicy).",
  use=["**Click** → **Mission Center**.",
       "Pick the GPU (*Busiest*, NVIDIA, AMD) and the temperature source (CPU/GPU) in the menu."],
  data="`/proc` and `/sys` every 2 seconds. NVIDIA is read with `nvidia-smi` **only while the card is already awake**, "
       "so a sleeping dGPU stays asleep.",
  needs="Mission Center. Optional: `nvidia-smi` (NVIDIA driver) for NVIDIA GPUs."),
"cool-batteries": dict(
  what="Battery levels for everything, lowest first: Bluetooth headsets / mice / keyboards / controllers, your laptop, "
       "and a phone paired with Ryoku's Phone feature. Purple at 20% or less, a bolt while charging.",
  use=["**Click** → Ryoku Settings › Connections (to pair Bluetooth devices)."],
  data="UPower, plus KDE Connect status from the Ryoku shell (every minute).",
  needs="Bluetooth devices that report battery, or a phone via Ryoku's Phone feature. No devices = a polite empty state."),
"cool-launch": dict(
  what="App icons, one click away: 8 (Medium) or 4 (Small).",
  use=["**Click an icon** → open the app.",
       "**Hold the widget** → a picker window: search, **click to tick**. Tick order = widget order (#1, #2, …), "
       "changes apply instantly. *Use most used* goes back to auto mode. Close with *Done* or Esc.",
       "Pick nothing and it shows the apps **you used most in the last 7 days**. It knows."],
  data="Screen-time files (for auto mode) and the system app list. Your picks are saved in "
       "`~/.local/state/ryoku/plugins/cool-launch/pins.json`.",
  needs="Nothing extra."),
}

def fmt_default(s):
    d = s.get("default")
    if s["type"] == "choice":
        for o in s.get("options", []):
            if o["value"] == d:
                return o["label"]
    if s["type"] == "toggle":
        return "on" if d else "off"
    return "" if d is None else str(d)

def fmt_values(s):
    if s["type"] == "choice":
        return " / ".join(o["label"] for o in s["options"])
    if s["type"] == "toggle":
        return "on / off"
    if s["type"] in ("slider", "int"):
        return f"{s.get('min', '')}–{s.get('max', '')}"
    return s["type"]

out = ["# The widgets, one by one", "",
       "Every widget: **drag** to move it, **right-click** for its settings. The settings every widget shares are "
       "at the [end](#settings-every-widget-has).", "",
       "> Generated by `docs/gen.py` from each widget's `manifest.json`. Edit that, not this.", ""]
out += ["| Widget | Id |", "|---|---|"]
for pid in ORDER:
    m = json.load(open(f"plugins/{pid}/manifest.json"))
    anchor = m["name"].lower().replace(" ", "-")
    out.append(f"| [{m['name']}](#{anchor}) | `{pid}` |")
out.append("")
for pid in ORDER:
    m = json.load(open(f"plugins/{pid}/manifest.json")); n = NOTES[pid]
    out += [f"## {m['name']}", "", f"`{pid}` · version {m['version']}", "", n["what"], "",
            "**How to use it**", ""] + [f"- {u}" for u in n["use"]] + ["",
            f"**Reads:** {n['data']}", "", f"**Needs:** {n['needs']}", ""]
    own = [s for s in m["metadata"]["settings"] if s["key"] not in COMMON]
    if own:
        out += ["**Its own settings**", "", "| Setting | Options | Default |", "|---|---|---|"]
        out += [f"| {s['label']} | {fmt_values(s)} | {fmt_default(s)} |" for s in own]
        out.append("")
    out += [f"Technical details: [plugins/{pid}/README.md](../plugins/{pid}/README.md)", ""]

m = json.load(open("plugins/cool-clock/manifest.json"))
common = [s for s in m["metadata"]["settings"] if s["key"] in COMMON]
out += ["## Settings every widget has", "", "| Setting | Options | Default | What it does |", "|---|---|---|---|"]
why = {"monitor": "Every monitor, or just one (counted from the left).",
       "style": "*Glass* = a glass card; *Clear* = no card, just the content floating.",
       "tint": "*Theme* = glass follows your Ryoku theme (like the QS Bar); *Midnight* = a neutral blue-black.",
       "plate": "How thick the glass tint is (0 = see-through, 0.8 = solid).",
       "radius": "Corner roundness.",
       "blur": "Blur the wallpaper behind the glass (still-image wallpapers only)."}
out += [f"| {s['label']} | {fmt_values(s)} | {fmt_default(s)} | {why[s['key']]} |" for s in common]
out += ["", "Ryoku's own widget menu adds **Size/Opacity**, **Lock** (pin it in place), **Hide**, and **Colour** "
        "(*Auto* = accent follows the theme; *Custom* = pick your own; this repo defaults to a blue/purple accent).", ""]
open("docs/widgets.md", "w").write("\n".join(out))
print("wrote docs/widgets.md", sum(1 for _ in open("docs/widgets.md")), "lines")
