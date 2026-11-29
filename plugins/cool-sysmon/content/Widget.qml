pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts
import QtQuick.Shapes

// iRiS-style System Monitor: CPU, RAM, GPU and temperature rings. Click to open Mission Center.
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

    readonly property string sizeKey: root.cfg.size ?? "medium"
    readonly property bool small: root.sizeKey === "small"
    readonly property bool medium: root.sizeKey === "medium"
    readonly property bool large: root.sizeKey === "large"

    readonly property string gpuPick: root.cfg.gpu ?? "auto"
    readonly property var gpu: {
        const list = root.svc ? root.svc.gpus.filter(g => g.busy !== null && g.busy !== undefined) : [];
        if (list.length === 0)
            return null;
        if (root.gpuPick === "amd" || root.gpuPick === "nvidia")
            return list.find(g => g.name.toLowerCase() === root.gpuPick) || null;
        return list.reduce((a, b) => (b.busy > a.busy ? b : a));
    }
    readonly property string tempSource: root.cfg.temp ?? "cpu"
    readonly property var temp: root.tempSource === "gpu" ? (root.gpu ? root.gpu.temp : null) : (root.svc ? root.svc.cpuTemp : null)
    // Fixed from the face's own size (never from the cells), so the layout settles in one pass.
    readonly property real ringSize: root.small ? Math.floor((face.contentWidth - 10) / 2)
        : Math.min(70, Math.floor((face.contentWidth - 36) / 4))
    function gb(b) { return (b / 1073741824).toFixed(1); }

    component Ring: Item {
        id: ring
        property real value: 0          // 0..1
        property string text: ""
        property string unit: ""
        property string label: ""
        property bool hot: ring.value >= 0.8
        property real thickness: Math.max(5, width * 0.09)
        readonly property real clamped: Math.max(0, Math.min(1, ring.value))
        Behavior on value { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: face.fill
                strokeWidth: ring.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: ring.width / 2; centerY: ring.height / 2
                    radiusX: (ring.width - ring.thickness) / 2; radiusY: radiusX
                    startAngle: 0; sweepAngle: 360
                }
            }
            ShapePath {
                strokeColor: ring.hot ? face.highlight : face.accent
                strokeWidth: ring.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: ring.width / 2; centerY: ring.height / 2
                    radiusX: (ring.width - ring.thickness) / 2; radiusY: radiusX
                    startAngle: -90; sweepAngle: 360 * ring.clamped
                }
            }
        }
        Column {
            anchors.centerIn: parent
            spacing: -2
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                Figure {
                    id: fig
                    face: face
                    text: ring.text
                    size: Math.round(ring.width * 0.27)
                }
                FaceText {
                    face: face
                    anchors.baseline: fig.baseline
                    text: ring.unit
                    color: face.inkSecondary
                    size: Math.round(ring.width * 0.14)
                    weight: Font.DemiBold
                }
            }
            FaceText {
                face: face
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.small
                text: ring.label
                color: face.inkTertiary
                size: 9.5
            }
        }
    }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.small ? "small" : "medium"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: "io.missioncenter.MissionCenter"

        ColumnLayout {
            anchors.fill: parent
            spacing: root.small ? 0 : 8
            FaceHeader {
                face: face
                visible: !root.small
                Layout.fillWidth: true
                glyph: "monitoring"
                text: "System"
                trailing: root.svc ? root.gb(root.svc.ram) + " / " + root.gb(root.svc.ramTotal) + " GB" : ""
            }
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: root.small ? 2 : 4
                columnSpacing: root.small ? 10 : 12
                rowSpacing: root.small ? 10 : 4
                Repeater {
                    model: [
                        { label: "CPU", value: root.svc ? root.svc.cpu / 100 : 0, text: root.svc ? Math.round(root.svc.cpu) : "–", unit: "%" },
                        { label: "RAM", value: root.svc ? root.svc.ram / root.svc.ramTotal : 0, text: root.svc ? Math.round(100 * root.svc.ram / root.svc.ramTotal) : "–", unit: "%" },
                        { label: root.gpu ? "GPU · " + root.gpu.name : "GPU", value: root.gpu ? root.gpu.busy / 100 : 0, text: root.gpu ? root.gpu.busy : "–", unit: root.gpu ? "%" : "" },
                        { label: root.tempSource === "gpu" ? "GPU temp" : "CPU temp", value: root.temp !== null ? root.temp / 100 : 0, text: root.temp !== null ? Math.round(root.temp) : "–", unit: "°", hot: root.temp !== null && root.temp >= 80 }
                    ]
                    ColumnLayout {
                        id: cellBox
                        required property var modelData
                        Layout.preferredWidth: root.ringSize
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                        spacing: 4
                        Ring {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: root.ringSize
                            Layout.preferredHeight: root.ringSize
                            value: cellBox.modelData.value
                            text: String(cellBox.modelData.text)
                            unit: cellBox.modelData.unit
                            label: cellBox.modelData.label.split(" · ")[0]
                            hot: cellBox.modelData.hot ?? (cellBox.modelData.value >= 0.8)
                        }
                        FaceText {
                            face: face
                            visible: !root.small
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: cellBox.modelData.label
                            color: face.inkSecondary
                            size: 11
                        }
                    }
                }
            }
        }
    }
}
