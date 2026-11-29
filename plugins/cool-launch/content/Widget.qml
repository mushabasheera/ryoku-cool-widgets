pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

// iRiS-style Quick Launch: your most used (or picked) apps, one click to open;
// press and hold to open the picker.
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

    readonly property var apps: root.svc ? root.svc.apps : []
    readonly property bool showLabels: !root.small && (root.cfg.labels ?? true)
    readonly property int columns: root.small ? 2 : 4
    readonly property int slots: root.small ? 4 : 8
    readonly property real gap: root.small ? 12 : 10
    readonly property real cellW: (face.contentWidth - root.gap * (root.columns - 1)) / root.columns
    readonly property real iconSize: root.small ? 46 : (root.showLabels ? 36 : 44)

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.small ? "small" : "medium"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: ""
        onHeld: picker.visible = true

        FaceText {
            face: face
            anchors.centerIn: parent
            visible: root.apps.length === 0
            text: "Hold to pick apps"
            color: face.inkTertiary
            size: 12
        }

        GridLayout {
            anchors.centerIn: parent
            columns: root.columns
            columnSpacing: root.gap
            rowSpacing: root.small ? 12 : 6
            Repeater {
                model: root.apps.slice(0, root.slots)
                Item {
                    id: tile
                    required property var modelData
                    Layout.preferredWidth: root.cellW
                    Layout.preferredHeight: root.iconSize + (root.showLabels ? 20 : 0) + 6
                    Rectangle {
                        id: plate
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 0
                        width: root.iconSize + 10
                        height: width
                        radius: width * 0.3
                        color: hit.pressed ? face.fillActive : hit.containsMouse ? face.fillHover : "transparent"
                        scale: hit.pressed ? 0.9 : 1
                        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Image {
                            anchors.centerIn: parent
                            width: root.iconSize
                            height: root.iconSize
                            sourceSize.width: root.iconSize * 2
                            sourceSize.height: root.iconSize * 2
                            source: Quickshell.iconPath(tile.modelData.icon || "", "application-x-executable")
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }
                    FaceText {
                        face: face
                        visible: root.showLabels
                        anchors.top: plate.bottom
                        anchors.topMargin: 1
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: tile.modelData.name
                        color: face.inkSecondary
                        size: 10.5
                    }
                    MouseArea {
                        id: hit
                        anchors.fill: plate
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: tile.modelData.execute()
                    }
                }
            }
        }
    }

    // Press and hold the tile: pick which apps it shows.
    AppPicker {
        id: picker
        visible: false
        svc: root.svc
        face: face
        slots: root.slots
    }
}
