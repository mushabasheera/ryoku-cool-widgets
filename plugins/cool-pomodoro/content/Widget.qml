pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts
import QtQuick.Shapes

// iRiS-style Pomodoro: click to start or pause, hold to reset, the skip button moves to the next phase.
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

    readonly property bool running: root.svc ? root.svc.running : false
    readonly property string phase: root.svc ? root.svc.phase : "focus"
    readonly property string phaseName: root.phase === "focus" ? "Focus" : root.phase === "short" ? "Short break" : "Long break"
    readonly property string clock: {
        const s = Math.ceil((root.svc ? root.svc.leftMs : 0) / 1000);
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }
    readonly property color ringColor: root.phase === "focus" ? face.highlight : face.accent

    component Ring: Item {
        id: ring
        property real thickness: Math.max(6, width * 0.075)
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: face.fillActive
                strokeWidth: ring.thickness
                fillColor: "transparent"
                PathAngleArc {
                    centerX: ring.width / 2; centerY: ring.height / 2
                    radiusX: (ring.width - ring.thickness) / 2; radiusY: radiusX
                    startAngle: 0; sweepAngle: 360
                }
            }
            ShapePath {
                strokeColor: (root.svc && root.svc.progress > 0.002) ? root.ringColor : "transparent"
                strokeWidth: ring.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: ring.width / 2; centerY: ring.height / 2
                    radiusX: (ring.width - ring.thickness) / 2; radiusY: radiusX
                    startAngle: -90
                    sweepAngle: 360 * Math.max(0.001, Math.min(1, root.svc ? root.svc.progress : 0))
                }
            }
        }
        Column {
            anchors.centerIn: parent
            spacing: 0
            Figure {
                anchors.horizontalCenter: parent.horizontalCenter
                face: face
                text: root.clock
                size: Math.round(ring.width * 0.24)
            }
            Glyph {
                anchors.horizontalCenter: parent.horizontalCenter
                face: face
                text: root.running ? "pause" : "play_arrow"
                iconSize: Math.round(ring.width * 0.15)
                color: face.inkSecondary
            }
        }
    }

    component Button: Item {
        id: btn
        property string glyph: ""
        property bool primary: false
        signal tapped()
        implicitWidth: btn.primary ? 44 : 34
        implicitHeight: implicitWidth
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: btn.primary ? face.ink : hit.pressed ? face.fillActive : hit.containsMouse ? face.fillHover : face.fill
            scale: hit.pressed ? 0.92 : 1
            Behavior on scale { NumberAnimation { duration: 120 } }
        }
        Glyph {
            face: face
            anchors.centerIn: parent
            text: btn.glyph
            iconSize: btn.primary ? 24 : 18
            color: btn.primary ? face.onFill(face.ink) : face.ink
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.tapped()
        }
    }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.small ? "small" : "medium"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: ""
        padding: root.small ? 12 : 16
        onClicked: if (root.svc) root.svc.toggle()
        onHeld: if (root.svc) root.svc.reset()

        // Small: the ring is the face
        Item {
            anchors.fill: parent
            visible: root.small
            Ring {
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height)
                height: width
            }
        }

        // Medium: ring, then phase, rounds and buttons
        RowLayout {
            anchors.fill: parent
            visible: !root.small
            spacing: 18
            Ring {
                Layout.preferredWidth: parent.height
                Layout.preferredHeight: parent.height
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4
                FaceHeader {
                    face: face
                    Layout.fillWidth: true
                    glyph: root.phase === "focus" ? "target" : "coffee"
                    text: root.phaseName
                    tint: root.ringColor
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.running ? "Running" : (root.svc && root.svc.progress > 0.001 ? "Paused" : "Ready")
                    color: face.inkSecondary
                    size: 12
                }
                Row {
                    spacing: 6
                    Layout.topMargin: 4
                    Repeater {
                        model: root.svc ? root.svc.rounds : 4
                        Rectangle {
                            required property int index
                            width: 8
                            height: 8
                            radius: 4
                            readonly property int done: root.svc ? root.svc.round - (root.phase === "focus" ? 1 : 0) : 0
                            color: index < done ? face.highlight : index === done && root.phase === "focus" ? face.inkSecondary : face.fill
                        }
                    }
                }
                Item { Layout.fillHeight: true }
                RowLayout {
                    spacing: 10
                    Button { glyph: "restart_alt"; onTapped: root.svc.reset() }
                    Button { glyph: root.running ? "pause" : "play_arrow"; primary: true; onTapped: root.svc.toggle() }
                    Button { glyph: "skip_next"; onTapped: root.svc.skip() }
                }
            }
        }
    }
}
