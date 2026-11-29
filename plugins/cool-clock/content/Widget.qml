pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

// iRiS Clock, as a plugin: an analog dial (or digital time) that opens GNOME Clocks.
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
    readonly property string size: root.cfg.size === "medium" ? "medium" : "small"
    readonly property bool analog: (root.cfg.face ?? "analog") === "analog"
    readonly property bool seconds: root.cfg.seconds ?? true
    readonly property bool h24: root.cfg.h24 ?? true
    readonly property var locale: Qt.locale("en_US")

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

    SystemClock {
        id: clock
        precision: root.analog && root.seconds ? SystemClock.Seconds : SystemClock.Minutes
    }
    // Sweep: a smooth second hand, redrawn every frame (about 60 times a second)
    // only while the dial is shown with seconds; "tick" steps once a second.
    readonly property bool sweep: root.analog && root.seconds && (root.cfg.motion ?? "sweep") === "sweep"
    property var frameNow: new Date()
    Timer {
        interval: 16
        repeat: true
        running: root.sweep && root.visible
        onTriggered: root.frameNow = new Date()
    }
    readonly property var now: root.sweep ? root.frameNow : clock.date
    readonly property string timeText: root.locale.toString(root.now, root.h24 ? "HH:mm" : "h:mm")
    readonly property string period: root.h24 ? "" : root.locale.toString(root.now, "AP")

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.size
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: "org.gnome.clocks"
        padding: root.analog && face.small ? 8 : 16

        Dial {
            id: dial
            face: face
            visible: root.analog
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: face.small ? parent.width : parent.height
            height: width
            time: root.now
            seconds: root.seconds
            sweep: root.sweep
            caption: face.small ? root.locale.toString(root.now, "ddd d") : ""
        }

        ColumnLayout {
            visible: !root.analog || !face.small
            anchors.left: root.analog ? dial.right : parent.left
            anchors.leftMargin: root.analog ? 18 : 0
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            FaceText {
                face: face
                Layout.fillWidth: true
                text: root.locale.toString(root.now, "dddd")
                color: face.highlight
                size: face.small ? 13 : 14
                weight: Font.DemiBold
            }
            Row {
                spacing: 0
                Figure {
                    id: hh
                    face: face
                    text: root.timeText.split(":")[0]
                    size: face.small ? 42 : root.analog ? 46 : 58
                }
                Figure {
                    face: face
                    text: ":"
                    color: face.highlight
                    size: hh.size
                    anchors.baseline: hh.baseline
                    anchors.baselineOffset: -Math.round(hh.size * 0.06)
                    leftPadding: Math.round(hh.size * 0.03)
                    rightPadding: Math.round(hh.size * 0.03)
                }
                Figure {
                    face: face
                    text: root.timeText.split(":")[1]
                    size: hh.size
                    anchors.baseline: hh.baseline
                }
                FaceText {
                    face: face
                    visible: root.period.length > 0
                    text: root.period
                    color: face.inkSecondary
                    size: hh.size * 0.58
                    weight: Font.DemiBold
                    leftPadding: Math.round(hh.size * 0.16)
                    anchors.baseline: hh.baseline
                }
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                text: root.locale.toString(root.now, "d MMMM")
                color: face.inkSecondary
                size: face.small ? 12.5 : 13.5
            }
        }
    }
}
