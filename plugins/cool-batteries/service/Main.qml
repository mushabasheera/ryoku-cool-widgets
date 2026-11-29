pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import Quickshell.Services.UPower

// Every battery the system can see: this machine's (if any), Bluetooth headsets,
// mice, keyboards and controllers (UPower), and the phone paired through Ryoku's
// Phone feature (the shell's `kdeconnect status` IPC, once a minute).
Item {
    id: svc
    property var pluginApi

    property var phone: null    // { name, level } or null
    readonly property var devices: {
        const out = [];
        const list = UPower.devices ? UPower.devices.values : [];
        for (const d of list) {
            if (!d.isPresent && !d.isLaptopBattery)
                continue;
            const kind = UPowerDeviceType.toString(d.type);
            if (kind === "LinePower" || kind === "Unknown")
                continue;
            const p = d.percentage > 1 ? d.percentage / 100 : d.percentage;
            out.push({
                name: d.model || (d.isLaptopBattery ? "This computer" : kind),
                kind: d.isLaptopBattery ? "Battery" : kind,
                level: p,
                charging: UPowerDeviceState.toString(d.state) === "Charging"
            });
        }
        if (svc.phone)
            out.push({ name: svc.phone.name, kind: "Phone", level: svc.phone.level, charging: false });
        out.sort((a, b) => a.level - b.level);
        return out;
    }

    Process {
        id: phoneQuery
        command: ["qs", "-c", "shell", "ipc", "call", "kdeconnect", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const s = JSON.parse(this.text);
                    svc.phone = s.activeReachable && s.activeBattery >= 0
                        ? { name: s.activeName, level: s.activeBattery / 100 } : null;
                } catch (e) {
                    svc.phone = null;
                }
            }
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!phoneQuery.running) phoneQuery.running = true
    }
}
