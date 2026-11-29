pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

// iRiS Date badge, as a plugin: weekday, day, month and the year's progress.
// Opens GNOME Calendar.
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
    readonly property bool showWeekday: root.cfg.showWeekday ?? true
    readonly property bool showYear: root.cfg.showYear ?? true
    readonly property bool showOrdinal: root.cfg.showOrdinal ?? true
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

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property var today: clock.date
    readonly property int year: root.today.getFullYear()
    readonly property int daysInYear: ((year % 4 === 0 && year % 100 !== 0) || year % 400 === 0) ? 366 : 365
    readonly property int dayOfYear: Math.round((new Date(year, root.today.getMonth(), root.today.getDate()) - new Date(year, 0, 1)) / 86400000) + 1

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: "small"
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: "org.gnome.Calendar"

        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            FaceText {
                face: face
                Layout.fillWidth: true
                visible: root.showWeekday
                text: root.locale.toString(root.today, "dddd")
                color: face.highlight
                size: 13.5
                weight: Font.DemiBold
            }
            Figure {
                face: face
                Layout.fillWidth: true
                Layout.topMargin: -4
                text: root.today.getDate()
                size: 62
            }
            FaceText {
                face: face
                Layout.fillWidth: true
                text: root.locale.toString(root.today, root.showYear ? "MMMM yyyy" : "MMMM")
                color: face.inkSecondary
                size: 13
                weight: Font.DemiBold
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                visible: root.showOrdinal
                Layout.fillWidth: true
                spacing: 8
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 4
                    radius: 2
                    color: face.fill
                    Rectangle {
                        width: Math.max(parent.height, parent.width * root.dayOfYear / root.daysInYear)
                        height: parent.height
                        radius: 2
                        color: face.highlight
                    }
                }
                FaceText {
                    face: face
                    text: "Day " + root.dayOfYear
                    color: face.inkTertiary
                    size: 11
                    font.features: ({ "tnum": 1 })
                }
            }
        }
    }
}
