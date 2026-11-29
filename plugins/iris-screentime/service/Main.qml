pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// Today's screen time and the last 7 days, read from the iRiS tracker's files
// by bin/screentime once a minute. Read only.
Item {
    id: svc
    property var pluginApi
    readonly property string binDir: pluginApi && pluginApi.pluginDir ? pluginApi.pluginDir + "/bin" : ""

    property bool on: true
    property int total: 0
    property var hourly: new Array(24).fill(0)
    property var apps: []
    property var week: []

    function refresh() {
        if (svc.binDir !== "" && !reader.running)
            reader.running = true;
    }
    Process {
        id: reader
        command: [svc.binDir + "/screentime"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text);
                    svc.on = d.on;
                    svc.total = d.today.total;
                    svc.hourly = d.today.hourly;
                    svc.apps = d.today.apps;
                    svc.week = d.week;
                } catch (e) {
                    console.warn("[iris-screentime] could not read screen time:", e);
                }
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
}
