pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts

// iRiS Weather, as a plugin: Open-Meteo data, opens GNOME Weather.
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
    readonly property var w: root.svc && root.svc.ready ? root.svc.data : null
    readonly property string size: ["small", "medium", "large"].indexOf(root.cfg.size) >= 0 ? root.cfg.size : "small"
    readonly property bool showCity: root.cfg.showCity ?? true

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

    function deg(v) { return v === null || v === undefined ? "" : v + "°"; }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.size
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: "org.gnome.Weather"

        component Now: ColumnLayout {
            spacing: 0
            FaceText {
                face: face
                Layout.fillWidth: true
                visible: root.showCity && root.w !== null
                text: root.w ? root.w.city : ""
                size: 13.5
                weight: Font.DemiBold
            }
            Figure {
                face: face
                Layout.fillWidth: true
                text: root.w ? root.deg(root.w.temp) : ""
                size: face.large ? 50 : 44
            }
        }
        component Condition: ColumnLayout {
            spacing: 1
            Glyph {
                face: face
                Layout.alignment: Qt.AlignLeft
                text: root.w ? root.w.icon : "cloud"
                iconSize: 20
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                text: root.w ? root.w.desc : ""
                size: 12.5
                weight: Font.DemiBold
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                text: !root.w ? "" : root.w.stale ? "Offline · last forecast"
                    : "H:" + root.deg(root.w.hi) + "  L:" + root.deg(root.w.lo)
                color: root.w && root.w.stale ? face.inkTertiary : face.inkSecondary
                size: 12
            }
        }
        component Hours: RowLayout {
            spacing: 0
            Repeater {
                model: root.w ? root.w.hours.slice(0, face.large ? 6 : 5) : []
                ColumnLayout {
                    id: hour
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    spacing: 4
                    FaceText {
                        face: face
                        Layout.alignment: Qt.AlignHCenter
                        text: hour.modelData.label
                        color: hour.index === 0 ? face.ink : face.inkSecondary
                        size: 11.5
                        weight: hour.index === 0 ? Font.DemiBold : Font.Medium
                        font.features: ({ "tnum": 1 })
                    }
                    Glyph {
                        face: face
                        Layout.alignment: Qt.AlignHCenter
                        text: hour.modelData.icon
                        iconSize: 19
                    }
                    FaceText {
                        face: face
                        Layout.alignment: Qt.AlignHCenter
                        text: root.deg(hour.modelData.temp)
                        size: 13
                        weight: Font.DemiBold
                        font.family: face.fontNumbers
                        font.features: ({ "tnum": 1 })
                    }
                }
            }
        }

        // Waiting for the first forecast, or offline with nothing cached.
        ColumnLayout {
            visible: root.w === null
            anchors.centerIn: parent
            width: parent.width
            spacing: 6
            Glyph {
                face: face
                Layout.alignment: Qt.AlignHCenter
                text: "cloud_off"
                filled: false
                iconSize: 28
                color: face.inkTertiary
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.svc && root.svc.data && root.svc.data.noPlace ? "Add your city in GNOME Weather"
                    : root.svc && root.svc.data && root.svc.data.ok === false ? "No connection" : "Looking for the sky…"
                color: face.inkSecondary
                size: 12.5
            }
        }

        ColumnLayout {
            visible: root.w !== null && face.small
            anchors.fill: parent
            spacing: 0
            Now { Layout.fillWidth: true }
            Item { Layout.fillHeight: true }
            Condition { Layout.fillWidth: true }
        }

        RowLayout {
            visible: root.w !== null && face.medium
            anchors.fill: parent
            spacing: 14
            ColumnLayout {
                Layout.fillWidth: false
                Layout.preferredWidth: face.contentWidth * 0.36
                Layout.maximumWidth: face.contentWidth * 0.36
                Layout.fillHeight: true
                spacing: 0
                Now { Layout.fillWidth: true }
                Item { Layout.fillHeight: true }
                Condition { Layout.fillWidth: true }
            }
            Hours {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }
        }

        ColumnLayout {
            visible: root.w !== null && face.large
            anchors.fill: parent
            spacing: 10
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                Now { Layout.fillWidth: true; Layout.alignment: Qt.AlignTop }
                Condition { Layout.preferredWidth: face.contentWidth * 0.42; Layout.alignment: Qt.AlignBottom }
            }
            Hours { Layout.fillWidth: true }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: face.hairline
            }
            Repeater {
                model: root.w ? root.w.days : []
                RowLayout {
                    id: day
                    required property var modelData
                    readonly property var lows: root.w ? root.w.days.map(d => d.lo) : [0]
                    readonly property var highs: root.w ? root.w.days.map(d => d.hi) : [1]
                    readonly property real low: Math.min(...day.lows)
                    readonly property real span: Math.max(1, Math.max(...day.highs) - day.low)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    FaceText {
                        face: face
                        Layout.preferredWidth: face.contentWidth * 0.24
                        text: day.modelData.name
                        size: 13
                        weight: Font.DemiBold
                    }
                    Glyph {
                        face: face
                        Layout.preferredWidth: 22
                        text: day.modelData.icon
                        iconSize: 18
                    }
                    FaceText {
                        face: face
                        Layout.preferredWidth: 30
                        horizontalAlignment: Text.AlignRight
                        text: root.deg(day.modelData.lo)
                        color: face.inkSecondary
                        size: 13
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 5
                        radius: height / 2
                        color: face.fill
                        Rectangle {
                            x: parent.width * (day.modelData.lo - day.low) / day.span
                            width: Math.max(parent.height, parent.width * (day.modelData.hi - day.modelData.lo) / day.span)
                            height: parent.height
                            radius: height / 2
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: face.accent }
                                GradientStop { position: 1; color: face.highlight }
                            }
                        }
                    }
                    FaceText {
                        face: face
                        Layout.preferredWidth: 30
                        text: root.deg(day.modelData.hi)
                        size: 13
                        weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
