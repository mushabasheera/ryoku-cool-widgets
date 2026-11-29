pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// Seconds since boot, from /proc/uptime (read only), refreshed every 30 s.
Item {
    id: svc
    property var pluginApi
    property int seconds: 0
    readonly property date bootDate: new Date(Date.now() - svc.seconds * 1000)

    FileView {
        id: up
        path: "/proc/uptime"
        printErrors: false
        onLoaded: svc.seconds = Math.floor(Number(String(text()).split(" ")[0]) || 0)
    }
    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: up.reload()
    }
}
