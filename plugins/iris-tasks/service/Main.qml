pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Errands is the source of truth. This service reads its lists (bin/errands-list),
// sends ticks back (bin/errands-set-done), and opens the app. Nothing is typed on
// the desktop, so the widget never needs the keyboard.
Item {
    id: svc

    property var pluginApi
    readonly property string binDir: pluginApi && pluginApi.pluginDir ? pluginApi.pluginDir + "/bin" : ""

    // [{ uid, text, done, parent, list, color, file, created, priority }]
    property var tasks: []
    property var lists: []
    property bool loaded: false
    property bool available: true      // false when Errands has no lists yet
    // The list shown on the face: a list uid, or "" for every list. Kept in
    // $XDG_STATE_HOME/ryoku/plugins/iris-tasks/view.json (the desktop host has
    // no saveSetting, and the choice depends on the lists Errands has).
    property string selected: ""
    readonly property var selectedList: svc.lists.find(l => l.uid === svc.selected) || null
    readonly property var topTasks: svc.tasks.filter(t => t.parent === ""
        && (svc.selectedList === null || t.listUid === svc.selected))

    // Step through All -> each list -> All. dir is +1 or -1.
    function cycleList(dir) {
        const ids = [""].concat(svc.lists.map(l => l.uid));
        let at = ids.indexOf(svc.selectedList ? svc.selected : "");
        at = (at + (dir < 0 ? -1 : 1) + ids.length) % ids.length;
        svc.selected = ids[at];
        view.setText(JSON.stringify({ list: svc.selected }));
    }

    readonly property string stateDir: {
        const xdg = Quickshell.env("XDG_STATE_HOME");
        const base = (xdg && xdg.length > 0) ? xdg : Quickshell.env("HOME") + "/.local/state";
        return base + "/ryoku/plugins/iris-tasks";
    }
    FileView {
        id: view
        path: svc.stateDir + "/view.json"
        printErrors: false
        onLoaded: {
            try {
                const v = JSON.parse(view.text());
                svc.selected = typeof v.list === "string" ? v.list : "";
            } catch (e) {
                svc.selected = "";
            }
        }
    }
    readonly property int pendingCount: svc.topTasks.filter(t => !t.done).length
    readonly property int doneCount: svc.topTasks.length - svc.pendingCount

    // uid -> done, applied over fresh reads until the write lands.
    property var pending: ({})
    property var queue: []

    function openApp() {
        Quickshell.execDetached(["flatpak", "run", "io.github.mrvladus.List"]);
    }

    function setDone(task, done) {
        if (!task || svc.binDir === "")
            return;
        const p = Object.assign({}, svc.pending);
        p[task.uid] = done;
        svc.pending = p;
        svc.tasks = svc.tasks.map(t => t.uid === task.uid ? Object.assign({}, t, { done: done }) : t);
        const q = svc.queue.slice();
        q.push({ file: task.file, uid: task.uid, done: done });
        svc.queue = q;
        svc.pump();
    }

    function pump() {
        if (writer.running || svc.queue.length === 0)
            return;
        const job = svc.queue[0];
        svc.queue = svc.queue.slice(1);
        writer.uid = job.uid;
        writer.command = [svc.binDir + "/errands-set-done", job.file, job.uid, job.done ? "1" : "0"];
        writer.running = true;
    }

    function refresh() {
        if (svc.binDir === "" || reader.running)
            return;
        reader.running = true;
    }

    Process {
        id: writer
        property string uid: ""
        onExited: (code) => {
            const p = Object.assign({}, svc.pending);
            delete p[writer.uid];
            svc.pending = p;
            if (code !== 0)
                console.warn("[iris-tasks] errands-set-done failed:", code);
            svc.refresh();
            svc.pump();
        }
    }

    Process {
        id: reader
        command: [svc.binDir + "/errands-list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text);
                    const p = svc.pending;
                    svc.lists = data.lists || [];
                    svc.tasks = (data.tasks || []).map(t => (p[t.uid] !== undefined)
                        ? Object.assign({}, t, { done: p[t.uid] }) : t);
                    svc.available = svc.lists.length > 0;
                } catch (e) {
                    console.warn("[iris-tasks] could not read Errands:", e);
                }
                svc.loaded = true;
            }
        }
    }

    // Errands writes its files on every change; a light poll keeps the face current.
    Timer {
        interval: 3000
        running: svc.binDir !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }
}
