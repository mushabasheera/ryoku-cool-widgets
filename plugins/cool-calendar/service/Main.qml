pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Events from evolution-data-server's local calendars (GNOME Calendar), via bin/events.
Item {
    id: svc

    property var pluginApi
    property var events: []
    property bool store: false

    // Local "YYYY-MM-DD" keys that have at least one event.
    readonly property var busyDays: {
        const set = {};
        for (const e of svc.events) {
            const s = new Date(e.start), end = new Date(e.end);
            const d = new Date(s.getFullYear(), s.getMonth(), s.getDate());
            // Mark every day the event touches (an all-day event ends at the next midnight).
            for (let n = 0; n < 60; n++) {
                set[svc.key(d)] = true;
                d.setDate(d.getDate() + 1);
                if (d >= end)
                    break;
            }
        }
        return set;
    }
    function key(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }
    // Events still to come within `days` days, soonest first.
    function upcoming(days) {
        const now = new Date();
        const until = new Date(now.getTime() + days * 86400000);
        return svc.events.filter(e => new Date(e.end) > now && new Date(e.start) < until);
    }

    function refresh() {
        if (!svc.pluginApi || !svc.pluginApi.pluginDir || reader.running)
            return;
        reader.command = [svc.pluginApi.pluginDir + "/bin/events"];
        reader.running = true;
    }
    onPluginApiChanged: Qt.callLater(svc.refresh)

    Process {
        id: reader
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text);
                    svc.events = d.events || [];
                    svc.store = !!d.store;
                } catch (e) {
                    console.warn("[cool-calendar] bad events:", e);
                }
            }
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }
}
