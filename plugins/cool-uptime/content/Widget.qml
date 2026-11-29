pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts

// iRiS Uptime, as a plugin: how long this session has run; opens Mission Center.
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
    readonly property bool showSince: root.cfg.showSince ?? true
    readonly property bool showBreakdown: root.cfg.showBreakdown ?? true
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

    readonly property int total: root.svc ? root.svc.seconds : 0
    readonly property int days: Math.floor(root.total / 86400)
    readonly property int hours: Math.floor(root.total % 86400 / 3600)
    readonly property int minutes: Math.floor(root.total % 3600 / 60)
    readonly property var parts: root.days > 0
        ? [{ value: root.days, unit: "d" }, { value: root.hours, unit: "h" }]
        : [{ value: root.hours, unit: "h" }, { value: root.minutes, unit: "min" }]
    readonly property string since: {
        if (!root.svc)
            return "";
        const b = root.svc.bootDate, now = new Date();
        const sameDay = b.toDateString() === now.toDateString();
        return root.locale.toString(b, sameDay ? "HH:mm" : "ddd HH:mm");
    }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: "small"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: "io.missioncenter.MissionCenter"

        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            FaceHeader {
                face: face
                Layout.fillWidth: true
                glyph: "timelapse"
                text: "Uptime"
            }
            Item { Layout.fillHeight: true }
            Row {
                spacing: 6
                Repeater {
                    model: root.parts
                    Row {
                        id: part
                        required property var modelData
                        spacing: 2
                        Figure {
                            id: figure
                            face: face
                            text: part.modelData.value
                            size: 38
                        }
                        FaceText {
                            face: face
                            anchors.baseline: figure.baseline
                            text: part.modelData.unit
                            color: face.inkSecondary
                            size: 15
                            weight: Font.DemiBold
                        }
                    }
                }
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                visible: root.showSince
                text: "Since " + root.since
                color: face.inkSecondary
                size: 12.5
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                visible: root.showBreakdown && root.days > 0
                text: "Day " + (root.days + 1) + " of this session"
                color: face.inkTertiary
                size: 11.5
            }
        }
    }
}
