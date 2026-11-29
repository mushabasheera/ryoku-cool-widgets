pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

// iRiS-style Batteries: every device with a battery, lowest first. Click to open Bluetooth settings.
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

    readonly property var devices: root.svc ? root.svc.devices : []
    readonly property int shown: root.small ? 3 : 4
    function glyphFor(kind) {
        return ({ Phone: "smartphone", Mouse: "mouse", Keyboard: "keyboard", Headset: "headset",
                  Headphones: "headphones", Gaming_input: "sports_esports", GamingInput: "sports_esports",
                  Tablet: "tablet", Speakers: "speaker", Pen: "stylus", Touchpad: "touchpad_mouse",
                  Battery: "battery_full", Ups: "battery_charging_full" })[kind] || "battery_full";
    }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.small ? "small" : "medium"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: ""
        onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "connections"])

        ColumnLayout {
            anchors.fill: parent
            spacing: root.small ? 6 : 8
            FaceHeader {
                face: face
                Layout.fillWidth: true
                glyph: "battery_profile"
                text: "Batteries"
                trailing: root.small || root.devices.length === 0 ? "" : root.devices.length + (root.devices.length === 1 ? " device" : " devices")
            }
            Item {
                visible: root.devices.length === 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                ColumnLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    spacing: 2
                    FaceText { face: face; Layout.fillWidth: true; text: "No devices yet"; size: 14; weight: Font.DemiBold }
                    FaceText {
                        face: face
                        Layout.fillWidth: true
                        text: root.small ? "Connect Bluetooth or your phone" : "Connect a Bluetooth headset, mouse or controller, or pair your phone"
                        color: face.inkSecondary
                        size: 11.5
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                }
            }
            Repeater {
                model: root.devices.slice(0, root.shown)
                RowLayout {
                    id: row
                    required property var modelData
                    readonly property bool low: row.modelData.level <= 0.2
                    Layout.fillWidth: true
                    spacing: 10
                    Glyph {
                        face: face
                        text: root.glyphFor(row.modelData.kind)
                        iconSize: 18
                        color: row.low ? face.highlight : face.ink
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        RowLayout {
                            Layout.fillWidth: true
                            FaceText { face: face; Layout.fillWidth: true; text: row.modelData.name; size: 12; weight: Font.DemiBold }
                            Glyph {
                                face: face
                                visible: row.modelData.charging
                                text: "bolt"
                                iconSize: 13
                                color: face.accent
                            }
                            FaceText {
                                face: face
                                text: Math.round(row.modelData.level * 100) + "%"
                                color: row.low ? face.highlight : face.inkSecondary
                                size: 11.5
                                font.features: ({ "tnum": 1 })
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 4
                            radius: 2
                            color: face.fill
                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, row.modelData.level))
                                height: parent.height
                                radius: 2
                                color: row.low ? face.highlight : face.accent
                            }
                        }
                    }
                }
            }
            Item { Layout.fillHeight: true; visible: root.devices.length > 0 }
        }
    }
}
