pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Pulls the forecast through bin/weather-fetch (Open-Meteo, place from GNOME Weather).
Item {
    id: svc

    property var pluginApi
    readonly property var cfg: pluginApi && pluginApi.pluginSettings ? pluginApi.pluginSettings : ({})
    readonly property string unit: svc.cfg.unit === "fahrenheit" ? "fahrenheit" : "celsius"
    readonly property int minutes: Math.max(5, Number(svc.cfg.every ?? 15))

    property var data: null
    readonly property bool ready: svc.data !== null && svc.data.ok === true

    function refresh() {
        if (!svc.pluginApi || !svc.pluginApi.pluginDir || fetch.running)
            return;
        fetch.command = [svc.pluginApi.pluginDir + "/bin/weather-fetch", svc.unit];
        fetch.running = true;
    }
    onUnitChanged: svc.refresh()

    Process {
        id: fetch
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text);
                    if (d.ok || svc.data === null)
                        svc.data = d;
                } catch (e) {
                    console.warn("[iris-weather] bad forecast:", e);
                }
            }
        }
    }

    Timer {
        interval: svc.minutes * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }
    // pluginApi lands after construction; fetch as soon as it does.
    onPluginApiChanged: Qt.callLater(svc.refresh)
}
