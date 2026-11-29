pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// Runs bin/sysmon (one long-lived process, a line every 2 s) and keeps the latest numbers.
Item {
    id: svc
    property var pluginApi
    readonly property string binDir: pluginApi && pluginApi.pluginDir ? pluginApi.pluginDir + "/bin" : ""

    property real cpu: 0
    property real ram: 0
    property real ramTotal: 1
    property var cpuTemp: null
    property var gpus: []
    property var history: []        // last 30 CPU readings (1 minute)

    Process {
        id: proc
        command: [svc.binDir + "/sysmon"]
        running: svc.binDir !== ""
        stdout: SplitParser {
            onRead: line => {
                try {
                    const d = JSON.parse(line);
                    svc.cpu = d.cpu;
                    svc.ram = d.ram;
                    svc.ramTotal = d.ramTotal || 1;
                    svc.cpuTemp = d.cpuTemp;
                    svc.gpus = d.gpus || [];
                    svc.history = svc.history.concat([d.cpu]).slice(-30);
                } catch (e) {}
            }
        }
        onExited: restart.start()
    }
    Timer {
        id: restart
        interval: 3000
        onTriggered: proc.running = true
    }
}
