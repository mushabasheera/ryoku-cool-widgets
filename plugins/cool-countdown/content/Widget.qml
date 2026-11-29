pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts

// iRiS-style Countdown to your next Errands deadline or GNOME Calendar event. Scroll to step through what is coming; click to open its app.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "compact"
    property real s: 1
    property real widthBudget: 0
    property color accentColor: "transparent"
    property bool accentFromHost: false

    readonly property var cfg: pluginApi && pluginApi.pluginSettings ? pluginApi.pluginSettings : ({})
    readonly property var svc: pluginApi ? pluginApi.mainInstance : null

    // The host mounts every desktop plugin on every monitor; this keeps the
    // widget to the one picked under "Show on" (zero size elsewhere, so it
    // never catches clicks there).
    // "Show on": "all", "1".."3" (monitors counted left to right, then top to
    // bottom), or an output name. A number past the last monitor shows everywhere.
    readonly property bool onThisScreen: {
        const want = String(root.cfg.monitor ?? "all");
        if (want === "all" || !root.screen)
            return true;
        if (/^[1-9]$/.test(want)) {
            const list = Array.from(Quickshell.screens).sort((a, b) => a.x - b.x || a.y - b.y);
            const pick = list[Number(want) - 1];
            return !pick || pick.name === root.screen.name;
        }
        return root.screen.name === want;
    }
    visible: root.onThisScreen
    implicitWidth: root.onThisScreen ? face.implicitWidth : 0
    implicitHeight: root.onThisScreen ? face.implicitHeight : 0

    readonly property string sizeKey: root.cfg.size ?? "small"
    readonly property bool small: root.sizeKey === "small"
    readonly property bool medium: root.sizeKey === "medium"
    readonly property bool large: root.sizeKey === "large"

    readonly property var items: root.svc ? root.svc.items : []
    property int pick: 0
    readonly property var item: root.items.length ? root.items[Math.min(root.pick, root.items.length - 1)] : null
    readonly property var locale: Qt.locale("en_US")
    property date tick: new Date()
    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.tick = new Date()
    }
    Timer {
        id: backHome
        interval: 30000
        onTriggered: root.pick = 0
    }

    // { big, unit, overdue } for the time left until d
    function timeLeft(it) {
        if (!it)
            return { big: "–", unit: "", overdue: false };
        void root.tick;
        const now = new Date();
        let ms = it.when - now;
        const overdue = ms < 0;
        ms = Math.abs(ms);
        if (it.allDay && !overdue) {
            const a = new Date(now.getFullYear(), now.getMonth(), now.getDate());
            const b = new Date(it.when.getFullYear(), it.when.getMonth(), it.when.getDate());
            const days = Math.round((b - a) / 86400000);
            if (days === 0)
                return { big: "Today", unit: "", overdue: false };
            if (days === 1)
                return { big: "1", unit: "day", overdue: false };
            return { big: String(days), unit: "days", overdue: false };
        }
        const mins = Math.floor(ms / 60000);
        if (mins < 60)
            return { big: String(mins), unit: "min", overdue: overdue };
        const hours = Math.floor(mins / 60);
        if (hours < 48)
            return { big: String(hours), unit: hours === 1 ? "hour" : "hours", overdue: overdue };
        const days = Math.floor(hours / 24);
        return { big: String(days), unit: "days", overdue: overdue };
    }
    function dateText(it) {
        if (!it)
            return "";
        const fmt = it.allDay ? "ddd d MMM" : "ddd d MMM, HH:mm";
        return root.locale.toString(it.when, it.when.getFullYear() !== new Date().getFullYear() ? fmt + " yyyy" : fmt);
    }
    readonly property var head: root.timeLeft(root.item)

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.small ? "small" : "medium"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: ""
        onClicked: {
            if (root.item && root.item.from === "calendar")
                face.app = "org.gnome.Calendar";
            else
                face.app = "io.github.mrvladus.List";
            face.launch();
            face.app = "";
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -face.padding
            acceptedButtons: Qt.NoButton
            property real acc: 0
            onWheel: wheel => {
                acc += wheel.angleDelta.y;
                if (Math.abs(acc) >= 120 && root.items.length > 1) {
                    root.pick = (root.pick + (acc > 0 ? -1 : 1) + root.items.length) % root.items.length;
                    backHome.restart();
                    acc = 0;
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            spacing: 16

            // The countdown itself (the whole face when small)
            ColumnLayout {
                Layout.fillHeight: true
                Layout.fillWidth: root.small
                Layout.preferredWidth: root.small ? -1 : 132
                spacing: 0
                FaceHeader {
                    face: face
                    Layout.fillWidth: true
                    glyph: root.item && root.item.from === "calendar" ? "event" : "flag"
                    text: root.head.overdue ? "Overdue" : "Countdown"
                    tint: root.head.overdue ? face.highlight : face.accent
                    trailing: root.items.length > 1 ? (root.pick + 1) + "/" + root.items.length : ""
                }
                Item { Layout.fillHeight: true }
                Row {
                    spacing: 4
                    Figure {
                        id: big
                        face: face
                        text: root.head.big
                        size: root.head.big.length > 3 ? 34 : 46
                        color: root.head.overdue ? face.highlight : face.ink
                    }
                    FaceText {
                        face: face
                        anchors.baseline: big.baseline
                        text: root.head.unit
                        color: face.inkSecondary
                        size: 15
                        weight: Font.DemiBold
                    }
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.item ? root.item.title : "Nothing coming up"
                    size: 13
                    weight: Font.DemiBold
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.item ? root.dateText(root.item) : "Set a due date in Errands"
                    color: face.inkTertiary
                    size: 11.5
                }
            }

            // Medium: what comes after
            Rectangle {
                visible: !root.small
                Layout.fillHeight: true
                implicitWidth: 1
                color: face.hairline
            }
            ColumnLayout {
                visible: !root.small
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: "Up next"
                    color: face.inkSecondary
                    size: 12
                    weight: Font.DemiBold
                }
                Repeater {
                    model: root.items.filter((x, i) => i !== root.pick).slice(0, 3)
                    RowLayout {
                        id: row
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 8
                        Rectangle {
                            implicitWidth: 6
                            implicitHeight: 6
                            radius: 3
                            color: row.modelData.from === "calendar" ? face.highlight : face.accent
                        }
                        FaceText {
                            face: face
                            Layout.fillWidth: true
                            text: row.modelData.title
                            size: 12
                        }
                        FaceText {
                            face: face
                            text: { const l = root.timeLeft(row.modelData); return l.overdue ? "late" : l.big + (l.unit ? " " + l.unit.charAt(0) : ""); }
                            color: face.inkTertiary
                            size: 11.5
                            font.features: ({ "tnum": 1 })
                        }
                    }
                }
                FaceText {
                    face: face
                    visible: root.items.length <= 1
                    Layout.fillWidth: true
                    text: "Nothing else planned"
                    color: face.inkTertiary
                    size: 11.5
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}
