pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire

// The state behind the Controls face, through the same doors the shell uses:
// Wi-Fi and night light are the ryoku-shell daemon's `network` and `nightlight`
// topics (subscribe for state, `call` for intent), Bluetooth is BlueZ through
// Quickshell, volume is PipeWire, and game mode is Ryoku's ryoku-cmd-game-mode.
Item {
    id: svc
    property var pluginApi

    readonly property string sockPath: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ryoku-shell.sock"

    // ---- Wi-Fi -------------------------------------------------------------
    property var wifi: ({})
    property var connection: ({})
    property var wired: ({})
    readonly property bool wifiOn: svc.wifi.enabled === true
    readonly property bool ethernet: svc.connection.online === true && svc.connection.kind === "ethernet"
        || (svc.connection.kind !== "wifi" && svc.wired.connectivity === "Connected")
    readonly property string ssid: svc.wifi.connectivity === "Connected" ? (svc.wifi.ssid || "") : ""
    function toggleWifi() {
        svc.wifi = Object.assign({}, svc.wifi, { enabled: !svc.wifiOn });
        svc.call("network.wifiSetEnabled", { enabled: svc.wifi.enabled });
    }

    // ---- Night light -------------------------------------------------------
    property bool nightOn: false
    function toggleNight() {
        svc.nightOn = !svc.nightOn;
        svc.call("nightlight.toggle", {});
    }

    // ---- Bluetooth ---------------------------------------------------------
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btAvailable: svc.adapter !== null
    readonly property bool btOn: svc.adapter ? svc.adapter.enabled : false
    readonly property string btDevice: {
        const list = Bluetooth.devices ? Bluetooth.devices.values : [];
        const c = list.filter(d => d.connected);
        return c.length === 0 ? "" : c.length === 1 ? (c[0].name || c[0].deviceName || "") : c.length + " devices";
    }
    function toggleBluetooth() {
        if (svc.adapter)
            svc.adapter.enabled = !svc.adapter.enabled;
    }

    // ---- Volume ------------------------------------------------------------
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: svc.sink ? [svc.sink] : [] }
    readonly property real volume: svc.sink && svc.sink.audio ? svc.sink.audio.volume : 0
    readonly property bool muted: svc.sink && svc.sink.audio ? svc.sink.audio.muted : false
    function setVolume(v) {
        if (svc.sink && svc.sink.audio) {
            svc.sink.audio.muted = false;
            svc.sink.audio.volume = Math.max(0, Math.min(1, v));
        }
    }
    function toggleMute() {
        if (svc.sink && svc.sink.audio)
            svc.sink.audio.muted = !svc.sink.audio.muted;
    }

    // ---- Game mode -------------------------------------------------------
    // Ryoku's real Game Mode: ryoku-cmd-game-mode (performance profile, deep idle
    // off, compositor effects stripped, Wi-Fi power save off; refuses on battery).
    // Its state is ~/.local/state/ryoku/game-mode.enabled; `status` exits 0 = on.
    property bool gameOn: false
    function toggleGame() {
        if (gameRun.running)
            return;
        svc.gameOn = !svc.gameOn;
        gameRun.command = ["ryoku-cmd-game-mode", svc.gameOn ? "start" : "stop"];
        gameRun.running = true;
    }
    Process {
        id: gameRun
        onExited: gameState.running = true
    }
    Process {
        id: gameState
        command: ["ryoku-cmd-game-mode", "status"]
        onExited: (code) => {
            if (!gameRun.running)
                svc.gameOn = code === 0;
        }
    }
    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!gameRun.running && !gameState.running) gameState.running = true
    }

    // ---- Openers (press and hold) -------------------------------------------
    function openHub(section) {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", section]);
    }
    function openMixer() {
        Quickshell.execDetached(["pavucontrol"]);
    }

    // ---- Daemon plumbing ---------------------------------------------------
    function call(method, args) {
        ctl.queued += "call " + method + " " + JSON.stringify(args) + "\n";
        if (ctl.connected)
            ctl.flushQueued();
        else
            ctl.connected = true;
    }

    component Topic: Socket {
        id: topic
        required property string name
        signal frame(var f)
        path: svc.sockPath
        parser: SplitParser {
            onRead: line => {
                try {
                    topic.frame(JSON.parse(line));
                } catch (e) {
                    // "err ..." lines and torn frames keep the last good state.
                }
            }
        }
        Component.onCompleted: connected = true
        onConnectionStateChanged: {
            if (connected) {
                write("subscribe " + topic.name + "\n");
                flush();
            } else {
                again.restart();
            }
        }
        property Timer again: Timer {
            interval: 2000
            onTriggered: if (!topic.connected) topic.connected = true
        }
    }

    Topic {
        name: "network"
        onFrame: f => {
            svc.wifi = f.wifi || {};
            svc.connection = f.connection || {};
            svc.wired = f.wired || {};
        }
    }
    Topic {
        name: "nightlight"
        onFrame: f => svc.nightOn = f.on === true
    }

    Socket {
        id: ctl
        path: svc.sockPath
        property string queued: ""
        function flushQueued() {
            if (queued.length === 0)
                return;
            write(queued);
            flush();
            queued = "";
        }
        onConnectionStateChanged: if (connected) flushQueued()
    }
}
