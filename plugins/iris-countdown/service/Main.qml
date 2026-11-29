pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// Upcoming deadlines: open Errands tasks with a due date (bin/due) and GNOME
// Calendar events (bin/events), merged and sorted. Polls once a minute.
Item {
    id: svc
    property var pluginApi
    readonly property string binDir: pluginApi && pluginApi.pluginDir ? pluginApi.pluginDir + "/bin" : ""
    readonly property var cfg: pluginApi && pluginApi.pluginSettings ? pluginApi.pluginSettings : ({})
    readonly property string source: svc.cfg.source ?? "both"

    property var tasks: []
    property var events: []
    property date now: new Date()
    // [{ title, when: Date, allDay, from: "errands"|"calendar", note }]
    readonly property var items: {
        const out = [];
        const horizon = svc.now.getTime();
        if (svc.source !== "calendar")
            for (const t of svc.tasks)
                out.push({ title: t.title, when: new Date(t.when), allDay: t.allDay, from: "errands", note: t.list });
        if (svc.source !== "errands")
            for (const e of svc.events) {
                const end = new Date(e.end);
                if (end.getTime() > horizon)
                    out.push({ title: e.title, when: new Date(e.start), allDay: e.allDay, from: "calendar", note: "Calendar" });
            }
        // Overdue tasks stay listed; past events drop off.
        out.sort((a, b) => a.when - b.when);
        return out;
    }

    function refresh() {
        svc.now = new Date();
        if (svc.binDir === "")
            return;
        if (!due.running)
            due.running = true;
        if (!ev.running)
            ev.running = true;
    }
    Process {
        id: due
        command: [svc.binDir + "/due"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { svc.tasks = JSON.parse(this.text).items || []; } catch (e) {}
            }
        }
    }
    Process {
        id: ev
        command: [svc.binDir + "/events"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { svc.events = JSON.parse(this.text).events || []; } catch (e) {}
            }
        }
    }
    Timer {
        interval: 60000
        running: svc.binDir !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }
    onSourceChanged: svc.refresh()
}
