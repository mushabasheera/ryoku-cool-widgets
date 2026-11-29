pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Which apps to show: the ids in pins.json (in this plugin's state folder, written
// by the picker the widget opens on a long press) when it lists any, else the most
// used apps of the week (bin/frequent, every 10 min).
Item {
    id: svc
    property var pluginApi
    readonly property string binDir: pluginApi && pluginApi.pluginDir ? pluginApi.pluginDir + "/bin" : ""
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/plugins/iris-launch"
    readonly property string pinsPath: svc.stateDir + "/pins.json"

    property var pins: []
    property var frequent: []
    readonly property bool pinned: svc.pins.length > 0
    // [{ id, entry }] with a desktop entry found for each
    readonly property var apps: {
        void DesktopEntries.applications.values.length;
        const ids = svc.pinned ? svc.pins : svc.frequent;
        const out = [], seen = {};
        for (const id of ids) {
            const e = DesktopEntries.heuristicLookup(String(id));
            if (!e || e.noDisplay || seen[e.id])
                continue;
            seen[e.id] = true;
            out.push(e);
        }
        return out;
    }

    // Save the picked apps (desktop ids, in order); an empty list means "most used".
    function setPins(ids) {
        svc.pins = ids.slice();
        if (!mkdir.done) {
            mkdir.pending = ids.slice();
            mkdir.running = true;
            return;
        }
        pinsFile.setText(JSON.stringify(ids, null, 2) + "\n");
    }
    Process {
        id: mkdir
        property bool done: false
        property var pending: null
        command: ["mkdir", "-p", svc.stateDir]
        onExited: {
            mkdir.done = true;
            if (mkdir.pending !== null) {
                pinsFile.setText(JSON.stringify(mkdir.pending, null, 2) + "\n");
                mkdir.pending = null;
            }
        }
    }

    FileView {
        id: pinsFile
        path: svc.pinsPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const v = JSON.parse(pinsFile.text());
                svc.pins = Array.isArray(v) ? v : (Array.isArray(v.apps) ? v.apps : []);
            } catch (e) {
                svc.pins = [];
            }
        }
        onLoadFailed: svc.pins = []
    }

    Process {
        id: freq
        command: [svc.binDir + "/frequent"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { svc.frequent = JSON.parse(this.text).apps || []; } catch (e) {}
            }
        }
    }
    Timer {
        interval: 600000
        running: svc.binDir !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!freq.running) freq.running = true
    }
}
