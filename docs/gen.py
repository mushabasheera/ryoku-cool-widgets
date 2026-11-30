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
  use=["Click it to open GNOME Clocks for alarms, timers, the stopwatch and world clocks.",
       "The second hand sweeps like a real watch. If you miss the tick-tick, set *Second hand motion* to *Tick*."],
  data="the system clock. It works offline.",
  needs="GNOME Clocks (`org.gnome.clocks`, Flatpak)."),
"cool-weather": dict(
  what="Current weather (temperature, condition, feels-like, high and low), the next few hours and 5 days.",
  use=["Click it to open GNOME Weather.",
       "It uses the city you added in GNOME Weather. Until you add one, it shows "
       "*Add your city in GNOME Weather* and nothing else."],
  data="[Open-Meteo](https://open-meteo.com), free and without an account, every 15 minutes (you can change that). "
       "When you're offline it keeps the last forecast it got.",
  needs="GNOME Weather (`org.gnome.Weather`, Flatpak) and an internet connection."),
"cool-calendar": dict(
  what="A month view with today circled, a dot on each day that has events, and your next event.",
  use=["Click it to open GNOME Calendar.",
       "Scroll over it to go to the next or previous month. After 30 seconds it jumps back to this month.",
       "The *Large* size also has ‹ › arrows."],
  data="the events GNOME Calendar saves in `~/.local/share/evolution/calendar/`, once a minute.",
  needs="GNOME Calendar (`org.gnome.Calendar`), `evolution-data-server` (without it Calendar can't save events) and `python-dateutil`."),
"cool-date": dict(
  what="The weekday in purple, a big date, the month and year, and a bar for how far into the year we are (\"Day 334\").",
  use=["Click it to open GNOME Calendar."],
  data="the system clock.",
  needs="GNOME Calendar."),
"cool-tasks": dict(
  what="Your Errands to-dos on the desktop, with a count of the ones still open.",
  use=["Click the circle next to a task to tick or untick it. Errands gets the change straight away, and changes "
       "you make in Errands show up here in about 3 seconds.",
       "Click the list name (\"All lists\") or scroll over it to choose which list to show, or all of them.",
       "Click anywhere else to open Errands, where you add and edit tasks.",
       "Scroll the list when you have more tasks than self-control.",
       "Open tasks always stay on top, so the order moves after you tick one."],
  data="Errands' list files in `~/.var/app/io.github.mrvladus.List/data/errands/calendars/`. To tick a task it closes "
       "Errands for a moment, edits the file, and starts Errands again the way it was running (window or background).",
  needs="Errands (`io.github.mrvladus.List`, Flatpak)."),
"cool-controls": dict(
  what="Toggles for Wi-Fi, Bluetooth, Game mode and Night light, plus a volume slider.",
  use=["Tap a button to turn it on or off.",
       "Hold a button to open its page in Ryoku Settings: Connections for Wi-Fi and Bluetooth, Graphics & Power "
       "for Game mode, Displays for Night light.",
       "Drag or scroll the volume bar. Tap the speaker to mute, or hold it to open the mixer (pavucontrol).",
       "Game mode runs Ryoku's own Game Mode (`ryoku-cmd-game-mode`): performance power profile, CPU deep idle off, "
       "blur and animations off. It only works on AC power.",
       "There's no Focus / Do Not Disturb button because Ryoku has no way for a plugin to switch it yet."],
  data="Ryoku's daemon (`ryoku-shell.sock`) for Wi-Fi and Night light, BlueZ for Bluetooth, PipeWire for volume.",
  needs="Ryoku. `pavucontrol` if you want the mixer."),
"cool-uptime": dict(
  what="How long your PC has been on (\"5h 20min\"), since when, and which day of the session it is.",
  use=["Click it to open Mission Center, which shows CPU, RAM, GPU, disks and processes like a task manager."],
  data="`/proc/uptime`, every 30 seconds.",
  needs="Mission Center (`io.missioncenter.MissionCenter`, Flatpak)."),
"cool-screentime": dict(
  what="Today's screen time: the total, an hourly chart, your top apps and the app you're in right now.",
  use=["Click it to flip from *Today* to *Top apps* (time per app) to *This week* (7 days and the average). "
       "After 30 seconds it goes back to *Today*, so there's no hiding."],
  data="the screen-time day files that Ryoku's built-in tracker already writes to "
       "`~/.local/state/quickshell/ryoku/inir/screentime/`.",
  needs="Ryoku with Screen Time tracking turned on."),
"cool-countdown": dict(
  what="A countdown to whatever comes next: Errands tasks with a due date, or GNOME Calendar events. It counts days for "
       "all-day things and hours or minutes when it gets close. A missed task turns purple and says *Overdue*.",
  use=["Scroll to see the next item. After 30 seconds it goes back to the nearest one.",
       "Click it to open Errands for a task, or GNOME Calendar for an event.",
       "The *Medium* size adds an *Up next* list.",
       "To give it something to count, set a due date on an Errands task or add an event in GNOME Calendar."],
  data="Errands' files and GNOME's calendars, once a minute.",
  needs="Errands, GNOME Calendar, or both."),
"cool-pomodoro": dict(
  what="A Pomodoro timer drawn as a ring: focus, a short break, and a long break every few rounds. The ring is purple "
       "while you focus and blue on breaks.",
  use=["Click it to start or pause. Hold it to reset to round one.",
       "The *Medium* size has reset, play and skip buttons and a dot for each round.",
       "When a phase ends you get a chime and a notification. Changing *Chime* or *Chime volume* plays the sound once "
       "so you can hear it.",
       "*Focus*, *Short break*, *Long break* and *Rounds before long break* are all in the menu, so 20 and 5 works fine."],
  data="nothing. The timer runs in the plugin's service, so dragging the widget doesn't reset it.",
  needs="`pw-play` (PipeWire) and `notify-send` (libnotify)."),
"cool-nowplaying": dict(
  what="What's playing: cover art, title, artist, progress, and previous, play/pause and next buttons.",
  use=["Click the card to bring the player's window up.",
       "Scroll to switch players when more than one is running.",
       "Any MPRIS player works: Spotify, YouTube or YouTube Music in a browser, mpv, VLC and so on."],
  data="MPRIS over D-Bus. Cover art comes from the player; the widget never downloads any.",
  needs="nothing extra."),
"cool-sysmon": dict(
  what="Four rings for CPU, RAM, GPU and temperature. A ring turns purple above 80% or 80 °C.",
  use=["Click it to open Mission Center.",
       "Choose the GPU (*Busiest*, NVIDIA or AMD) and the temperature source (CPU or GPU) in the menu."],
  data="`/proc` and `/sys` every 2 seconds. It asks `nvidia-smi` about an NVIDIA card only while the card is already "
       "awake, so a sleeping dGPU stays asleep.",
  needs="Mission Center, and `nvidia-smi` (from the NVIDIA driver) for NVIDIA cards."),
"cool-batteries": dict(
  what="Battery levels, lowest first, for Bluetooth headsets, mice, keyboards and controllers, your laptop, and a phone "
       "paired through Ryoku's Phone feature. A bar turns purple at 20% or less and gets a bolt while charging.",
  use=["Click it to open Ryoku Settings › Connections, where you pair Bluetooth devices."],
  data="UPower, plus the KDE Connect status from the Ryoku shell once a minute.",
  needs="Bluetooth devices that report their battery, or a phone through Ryoku's Phone feature. With neither, it "
        "shows a polite empty state."),
"cool-launch": dict(
  what="App icons you can click: 8 in *Medium*, 4 in *Small*.",
  use=["Click an icon to open the app.",
       "Hold the widget to open a picker. Search, then click apps to tick them; the order you tick them in is the order "
       "on the widget (#1, #2, …), and changes show up right away. *Use most used* switches back to automatic. "
       "Close it with *Done* or Esc.",
       "If you pick nothing, it shows the apps you used most over the last 7 days."],
  data="the screen-time files (for the automatic mode) and the system's app list. Your picks are saved in "
       "`~/.local/state/ryoku/plugins/cool-launch/pins.json`.",
  needs="nothing extra."),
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
       "Drag any widget to move it and right-click it for its settings. The settings they all share are "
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
            "#### How to use it", ""] + [f"- {u}" for u in n["use"]] + ["",
            f"It reads {n['data']}", "", f"Needs: {n['needs']}", ""]
    own = [s for s in m["metadata"]["settings"] if s["key"] not in COMMON]
    if own:
        out += ["#### Settings", "", "| Setting | Options | Default |", "|---|---|---|"]
        out += [f"| {s['label']} | {fmt_values(s)} | {fmt_default(s)} |" for s in own]
        out.append("")
    out += [f"Technical details: [plugins/{pid}/README.md](../plugins/{pid}/README.md)", ""]

m = json.load(open("plugins/cool-clock/manifest.json"))
common = [s for s in m["metadata"]["settings"] if s["key"] in COMMON]
out += ["## Settings every widget has", "", "| Setting | Options | Default | What it does |", "|---|---|---|---|"]
why = {"monitor": "Show it on every monitor or on one (counted from the left).",
       "style": "*Glass* puts it on a glass card; *Clear* drops the card.",
       "tint": "*Theme* tints the glass with your Ryoku theme, like the QS Bar; *Midnight* uses a neutral blue-black.",
       "plate": "How strong the tint is, from 0 (clear) to 0.8 (almost solid).",
       "radius": "Corner roundness.",
       "blur": "Blurs the wallpaper behind the glass. Only works with still-image wallpapers."}
out += [f"| {s['label']} | {fmt_values(s)} | {fmt_default(s)} | {why[s['key']]} |" for s in common]
out += ["", "Ryoku's own widget menu has the rest: Size/Opacity, Lock (keeps it in place), Hide, and Colour "
        "(*Auto* follows the theme's accent, *Custom* lets you pick; this repo starts every widget on blue and purple).", ""]
open("docs/widgets.md", "w").write("\n".join(out))
print("wrote docs/widgets.md", sum(1 for _ in open("docs/widgets.md")), "lines")
