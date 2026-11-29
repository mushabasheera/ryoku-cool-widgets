pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts

// iRiS Controls, as a plugin: Wi-Fi, Bluetooth, Game mode and Night light, plus
// the volume capsule. Tap toggles; press and hold opens that setting's page
// (Hub > Connections, Displays, Graphics & Power, or the volume mixer).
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

    readonly property bool small: (root.cfg.size ?? "medium") === "small"
    readonly property bool labelled: !root.small
    readonly property int columns: root.small ? 2 : 4
    readonly property real gap: root.small ? 14 : 12
    readonly property real cell: (face.contentWidth - root.gap * (root.columns - 1)) / root.columns
    readonly property real disc: Math.min(root.cell, root.small ? 60 : 48)

    component Toggle: Item {
        id: toggle
        property string glyph: ""
        property string label: ""
        property bool on: false
        property bool available: true
        signal toggled()
        signal held()
        Layout.preferredWidth: root.cell
        Layout.preferredHeight: root.disc + (root.labelled ? 20 : 0)
        opacity: toggle.available ? 1 : 0.4

        Rectangle {
            id: disc
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.disc
            height: root.disc
            radius: height / 2
            color: toggle.on ? face.ink : tap.pressed ? face.fillActive : tap.containsMouse ? face.fillHover : face.fill
            scale: tap.pressed ? 0.94 : 1
            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Glyph {
                face: face
                anchors.centerIn: parent
                text: toggle.glyph
                filled: toggle.on
                iconSize: Math.round(root.disc * 0.42)
                color: toggle.on ? face.onFill(face.ink) : face.ink
            }
            MouseArea {
                id: tap
                anchors.fill: parent
                enabled: toggle.available
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                pressAndHoldInterval: 450
                property bool wasHeld: false
                onPressed: tap.wasHeld = false
                onPressAndHold: {
                    tap.wasHeld = true;
                    toggle.held();
                }
                onClicked: if (!tap.wasHeld) toggle.toggled()
            }
        }
        FaceText {
            face: face
            visible: root.labelled
            anchors.top: disc.bottom
            anchors.topMargin: 5
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: toggle.label
            color: toggle.on ? face.ink : face.inkSecondary
            size: 11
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

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            GridLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillHeight: root.small
                columns: root.columns
                columnSpacing: root.gap
                rowSpacing: root.small ? 14 : 10

                Toggle {
                    readonly property bool eth: root.svc ? root.svc.ethernet : false
                    glyph: eth ? "lan" : (root.svc && root.svc.wifiOn) ? "wifi" : "wifi_off"
                    label: eth ? "Ethernet" : (root.svc && root.svc.ssid) || "Wi-Fi"
                    on: eth || (root.svc ? root.svc.wifiOn : false)
                    onToggled: root.svc.toggleWifi()
                    onHeld: root.svc.openHub("connections")
                }
                Toggle {
                    glyph: (root.svc && root.svc.btOn) ? "bluetooth" : "bluetooth_disabled"
                    label: (root.svc && root.svc.btDevice) || "Bluetooth"
                    on: root.svc ? root.svc.btOn : false
                    available: root.svc ? root.svc.btAvailable : false
                    onToggled: root.svc.toggleBluetooth()
                    onHeld: root.svc.openHub("connections")
                }
                Toggle {
                    glyph: "sports_esports"
                    label: "Game mode"
                    on: root.svc ? root.svc.gameOn : false
                    onToggled: root.svc.toggleGame()
                    onHeld: root.svc.openHub("gpu")
                }
                Toggle {
                    glyph: "nightlight"
                    label: "Night light"
                    on: root.svc ? root.svc.nightOn : false
                    onToggled: root.svc.toggleNight()
                    onHeld: root.svc.openHub("displays")
                }
            }

            // The iRiS volume capsule: drag or scroll to set, tap the icon to mute,
            // hold the icon for the mixer.
            Item {
                id: capsule
                visible: !root.small
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                readonly property real value: root.svc ? Math.min(1, root.svc.volume) : 0
                readonly property bool muted: root.svc ? root.svc.muted : false
                property real dragValue: -1
                readonly property real shown: Math.max(0, Math.min(1, capsule.dragValue >= 0 ? capsule.dragValue : capsule.value))
                readonly property real pocket: Math.min(height, 52)
                property real wheelAcc: 0

                Rectangle {
                    id: track
                    anchors.fill: parent
                    radius: height / 2
                    color: face.fill
                    Item {
                        id: fillClip
                        width: track.width * capsule.shown
                        height: track.height
                        clip: true
                        Behavior on width {
                            enabled: capsule.dragValue < 0
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }
                        Rectangle {
                            width: track.width
                            height: track.height
                            radius: track.radius
                            color: capsule.muted ? face.inkTertiary : face.ink
                        }
                    }
                    Glyph {
                        face: face
                        x: (capsule.pocket - width) / 2
                        anchors.verticalCenter: parent.verticalCenter
                        text: capsule.muted ? "volume_off" : capsule.value < 0.34 ? "volume_mute" : capsule.value < 0.67 ? "volume_down" : "volume_up"
                        iconSize: 20
                        color: !capsule.muted && fillClip.width >= capsule.pocket * 0.72 ? face.onFill(face.ink) : face.ink
                    }
                }
                MouseArea {
                    id: slide
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    preventStealing: true
                    pressAndHoldInterval: 450
                    property bool held: false
                    function valueAt(mouse) { return Math.max(0, Math.min(1, mouse.x / Math.max(1, width))); }
                    function inPocket(mouse) { return mouse.x < capsule.pocket; }
                    onPressed: mouse => {
                        slide.held = false;
                        if (inPocket(mouse))
                            return;
                        capsule.dragValue = valueAt(mouse);
                        root.svc.setVolume(capsule.dragValue);
                    }
                    onPressAndHold: mouse => {
                        if (inPocket(mouse)) {
                            slide.held = true;
                            root.svc.openMixer();
                        }
                    }
                    onPositionChanged: mouse => {
                        if (!pressed || capsule.dragValue < 0)
                            return;
                        capsule.dragValue = valueAt(mouse);
                        root.svc.setVolume(capsule.dragValue);
                    }
                    onReleased: mouse => {
                        if (capsule.dragValue < 0 && inPocket(mouse) && !slide.held)
                            root.svc.toggleMute();
                        capsule.dragValue = -1;
                    }
                    onCanceled: capsule.dragValue = -1
                    onWheel: wheel => {
                        capsule.wheelAcc += wheel.angleDelta.y || wheel.angleDelta.x;
                        const steps = Math.trunc(capsule.wheelAcc / 120);
                        if (steps === 0)
                            return;
                        capsule.wheelAcc -= steps * 120;
                        root.svc.setVolume(capsule.value + steps * 0.05);
                    }
                }
            }
        }
    }
}
