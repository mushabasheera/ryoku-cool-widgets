pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// A pomodoro timer: focus, short break, and a long break every N rounds. Lives in
// the service so moving or restyling the widget never resets it. Counts against
// an end time, so it stays exact. Sends a desktop notification at each change.
Item {
    id: svc
    property var pluginApi
    readonly property var cfg: pluginApi && pluginApi.pluginSettings ? pluginApi.pluginSettings : ({})
    readonly property int focusMin: Math.max(1, Number(svc.cfg.focus ?? 25))
    readonly property int shortMin: Math.max(1, Number(svc.cfg.shortBreak ?? 5))
    readonly property int longMin: Math.max(1, Number(svc.cfg.longBreak ?? 15))
    readonly property int rounds: Math.max(1, Number(svc.cfg.rounds ?? 4))
    readonly property bool autoNext: svc.cfg.autoNext ?? false

    // ---- Chime -------------------------------------------------------------
    // A freedesktop sound played with pw-play when a phase ends. Changing the
    // chime or its volume plays it once, so the settings menu doubles as a preview.
    readonly property string chimeKey: svc.cfg.chime ?? "bell"
    readonly property real chimeVolume: Math.max(0, Math.min(1, Number(svc.cfg.chimeVolume ?? 0.8)))
    readonly property var chimeFiles: ({
        bell: "bell.oga",
        complete: "complete.oga",
        alarm: "alarm-clock-elapsed.oga",
        soft: "message.oga"
    })
    function chime() {
        const f = svc.chimeFiles[svc.chimeKey];
        if (!f)
            return;
        // The shell can run this service once per monitor; both would preview at
        // once. flock -n on the sound file itself (read only) lets one play it.
        const path = "/usr/share/sounds/freedesktop/stereo/" + f;
        Quickshell.execDetached(["flock", "-n", path, "pw-play", "--volume", String(svc.chimeVolume), path]);
    }
    property bool settled: false
    Component.onCompleted: Qt.callLater(() => svc.settled = true)
    onChimeKeyChanged: if (svc.settled) preview.restart()
    onChimeVolumeChanged: if (svc.settled) preview.restart()
    Timer {
        id: preview
        interval: 350
        onTriggered: svc.chime()
    }

    property string phase: "focus"      // focus | short | long
    property int round: 1                // 1..rounds
    property bool running: false
    property real endAt: 0               // ms epoch while running
    property real remaining: svc.lengthOf("focus")   // ms while paused
    property real now: Date.now()

    function lengthOf(p) {
        return (p === "focus" ? svc.focusMin : p === "short" ? svc.shortMin : svc.longMin) * 60000;
    }
    readonly property real total: svc.lengthOf(svc.phase)
    readonly property real leftMs: svc.running ? Math.max(0, svc.endAt - svc.now) : svc.remaining
    readonly property real progress: 1 - svc.leftMs / Math.max(1, svc.total)

    function toggle() {
        if (svc.running) {
            svc.remaining = Math.max(0, svc.endAt - Date.now());
            svc.running = false;
        } else {
            svc.endAt = Date.now() + svc.remaining;
            svc.now = Date.now();
            svc.running = true;
        }
    }
    function reset() {
        svc.running = false;
        svc.phase = "focus";
        svc.round = 1;
        svc.remaining = svc.lengthOf("focus");
    }
    function skip() {
        svc.advance(false);
    }
    function advance(finished) {
        let next;
        if (svc.phase === "focus")
            next = svc.round >= svc.rounds ? "long" : "short";
        else {
            next = "focus";
            svc.round = svc.phase === "long" ? 1 : svc.round + 1;
        }
        svc.phase = next;
        svc.remaining = svc.lengthOf(next);
        const go = finished && svc.autoNext;
        svc.running = go;
        if (go)
            svc.endAt = Date.now() + svc.remaining;
        if (finished)
            svc.chime();
        if (finished)
            Quickshell.execDetached(["notify-send", "-a", "Pomodoro", "-i", "alarm",
                next === "focus" ? "Break over" : "Focus done",
                next === "focus" ? "Time to focus (" + svc.focusMin + " min)."
                    : (next === "long" ? "Long break: " + svc.longMin : "Short break: " + svc.shortMin) + " min. Stand up, drink water."]);
    }
    // Settings changed while idle at the start of a phase: take the new length.
    onTotalChanged: if (!svc.running && svc.remaining > svc.total) svc.remaining = svc.total
    onFocusMinChanged: if (!svc.running && svc.phase === "focus") svc.remaining = svc.lengthOf("focus")

    Timer {
        interval: 250
        repeat: true
        running: svc.running
        onTriggered: {
            svc.now = Date.now();
            if (svc.endAt - svc.now <= 0)
                svc.advance(true);
        }
    }
}
