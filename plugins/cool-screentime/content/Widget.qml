pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// iRiS Screen Time, as a plugin. Click to page through: today (the iRiS face),
// the top apps, and the last 7 days. It drifts back to today after 30 s.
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

    readonly property int total: root.svc ? root.svc.total : 0
    readonly property var hourly: root.svc ? root.svc.hourly : new Array(24).fill(0)
    readonly property real hourPeak: Math.max(900, ...root.hourly)
    readonly property var apps: root.svc ? root.svc.apps : []
    readonly property var week: root.svc ? root.svc.week : []
    readonly property real weekPeak: Math.max(3600, ...root.week.map(d => d.total))
    readonly property int weekAverage: root.week.length
        ? Math.round(root.week.reduce((a, d) => a + d.total, 0) / Math.max(1, root.week.filter(d => d.total > 0).length)) : 0
    readonly property int appCount: root.large ? 5 : root.medium ? 2 : 1
    readonly property var topApps: root.apps.slice(0, root.appCount)
    property int hourNow: new Date().getHours()

    // 0 today, 1 apps, 2 week
    property int page: 0
    readonly property var pageNames: ["Today", "Top apps", "This week"]
    function next() {
        root.page = (root.page + 1) % 3;
        backHome.restart();
    }
    Timer {
        id: backHome
        interval: 30000
        onTriggered: root.page = 0
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.hourNow = new Date().getHours()
    }

    readonly property string nowApp: {
        const t = ToplevelManager.activeToplevel;
        if (!t || !t.appId)
            return "";
        const e = DesktopEntries.heuristicLookup(t.appId);
        return e && e.name ? e.name : t.appId;
    }

    function duration(seconds) {
        const h = Math.floor(seconds / 3600), m = Math.floor(seconds % 3600 / 60);
        return h > 0 ? h + " h " + m + " min" : m + " min";
    }
    function shortDuration(seconds) {
        const h = Math.floor(seconds / 3600), m = Math.floor(seconds % 3600 / 60);
        return h > 0 ? h + "h " + m + "m" : m + "m";
    }
    function iconFor(id) {
        const e = DesktopEntries.heuristicLookup(String(id || ""));
        return Quickshell.iconPath(e && e.icon ? e.icon : String(id || "").toLowerCase(), "application-x-executable");
    }

    component AppIcon: Image {
        required property var app
        property real size: root.small ? 22 : 20
        Layout.preferredWidth: size
        Layout.preferredHeight: size
        sourceSize.width: size * 2
        sourceSize.height: size * 2
        source: root.iconFor(app ? app.id : "")
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    component HourBars: Row {
        id: bars
        property real barHeight: 56
        spacing: 2
        readonly property real barWidth: (width - bars.spacing * 23) / 24
        Repeater {
            model: 24
            Item {
                id: hour
                required property int index
                width: bars.barWidth
                height: bars.barHeight
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(3, parent.height * root.hourly[hour.index] / root.hourPeak)
                    radius: Math.min(width / 2, 3)
                    color: hour.index === root.hourNow ? face.highlight
                        : root.hourly[hour.index] > 0 ? face.accent : face.fill
                }
            }
        }
    }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.sizeKey
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: ""
        onClicked: root.next()

        ColumnLayout {
            anchors.fill: parent
            spacing: root.small ? 2 : 6

            FaceHeader {
                face: face
                Layout.fillWidth: true
                glyph: "hourglass_bottom"
                text: "Screen Time"
                trailing: root.small && root.page === 0 ? "" : root.pageNames[root.page]
                tint: face.ink
            }

            // ---- Today: the iRiS face --------------------------------------
            RowLayout {
                visible: root.page === 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 16

                ColumnLayout {
                    Layout.fillHeight: true
                    Layout.fillWidth: root.small
                    Layout.preferredWidth: root.medium ? Math.max(96, totalFigure.implicitWidth) : -1
                    visible: !root.large
                    spacing: 2
                    Item { Layout.fillHeight: true }
                    Figure {
                        id: totalFigure
                        face: face
                        Layout.fillWidth: true
                        text: root.shortDuration(root.total)
                        size: root.small ? 32 : 30
                        elide: Text.ElideRight
                    }
                    RowLayout {
                        visible: root.small && root.topApps.length > 0
                        Layout.fillWidth: true
                        spacing: 6
                        AppIcon { app: root.topApps[0] ?? null }
                        FaceText {
                            face: face
                            Layout.fillWidth: true
                            text: root.topApps[0] ? root.topApps[0].name : ""
                            color: face.inkSecondary
                            size: 12
                        }
                    }
                    FaceText {
                        face: face
                        visible: root.medium && root.nowApp.length > 0
                        Layout.fillWidth: true
                        text: "Now: " + root.nowApp
                        color: face.inkTertiary
                        size: 11.5
                    }
                }

                ColumnLayout {
                    visible: root.medium
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    Item { Layout.fillHeight: true }
                    HourBars {
                        Layout.fillWidth: true
                        barHeight: 52
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Repeater {
                            model: root.topApps
                            RowLayout {
                                id: chip
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 4
                                AppIcon { app: chip.modelData }
                                FaceText {
                                    face: face
                                    Layout.fillWidth: true
                                    text: root.shortDuration(chip.modelData.seconds)
                                    color: face.inkSecondary
                                    font.family: face.fontNumbers
                                    font.features: ({ "tnum": 1 })
                                    size: 11.5
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    visible: root.large
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8
                    Figure {
                        face: face
                        text: root.duration(root.total)
                        size: 34
                    }
                    HourBars {
                        Layout.fillWidth: true
                        barHeight: 70
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        implicitHeight: 1
                        color: face.hairline
                    }
                    AppRows {
                        Layout.fillWidth: true
                        count: 5
                    }
                    Item { Layout.fillHeight: true }
                }
            }

            // ---- Top apps --------------------------------------------------
            Item {
                visible: root.page === 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                AppRows {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    count: root.small ? 3 : root.medium ? 4 : 8
                    compact: !root.large
                }
                FaceText {
                    face: face
                    anchors.centerIn: parent
                    visible: root.apps.length === 0
                    text: "Nothing yet today"
                    color: face.inkTertiary
                    size: 12.5
                }
            }

            // ---- Last 7 days -----------------------------------------------
            ColumnLayout {
                visible: root.page === 2
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    visible: !root.small
                    text: "Average " + root.shortDuration(root.weekAverage) + " a day"
                    color: face.inkSecondary
                    size: 11.5
                }
                Row {
                    id: days
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: root.small ? 6 : 10
                    readonly property real colWidth: (width - spacing * 6) / 7
                    Repeater {
                        model: root.week
                        ColumnLayout {
                            id: day
                            required property var modelData
                            required property int index
                            readonly property bool isToday: day.index === root.week.length - 1
                            width: days.colWidth
                            height: days.height
                            spacing: 3
                            FaceText {
                                face: face
                                Layout.alignment: Qt.AlignHCenter
                                visible: !root.small
                                text: day.modelData.total > 0 ? root.shortDuration(day.modelData.total).split(" ")[0] : ""
                                color: face.inkTertiary
                                font.family: face.fontNumbers
                                font.features: ({ "tnum": 1 })
                                size: 10
                            }
                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(parent.width, 22)
                                    height: Math.max(4, parent.height * day.modelData.total / root.weekPeak)
                                    radius: Math.min(width / 2, 5)
                                    color: day.isToday ? face.highlight
                                        : day.modelData.total > 0 ? face.accent : face.fill
                                }
                            }
                            FaceText {
                                face: face
                                Layout.alignment: Qt.AlignHCenter
                                text: day.modelData.label
                                color: day.isToday ? face.highlight : face.inkSecondary
                                size: 11
                                weight: day.isToday ? Font.DemiBold : Font.Medium
                            }
                        }
                    }
                }
            }
        }
    }

    // Icon, name, time and a bar against the busiest app.
    component AppRows: ColumnLayout {
        id: rows
        property int count: 5
        property bool compact: false
        spacing: rows.compact ? 5 : 8
        Repeater {
            model: root.apps.slice(0, rows.count)
            RowLayout {
                id: appRow
                required property var modelData
                Layout.fillWidth: true
                spacing: rows.compact ? 8 : 10
                AppIcon {
                    app: appRow.modelData
                    size: rows.compact ? 18 : 22
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: rows.compact ? 2 : 3
                    RowLayout {
                        Layout.fillWidth: true
                        FaceText {
                            face: face
                            Layout.fillWidth: true
                            text: appRow.modelData.name
                            size: rows.compact ? 11.5 : 12.5
                            weight: Font.DemiBold
                        }
                        FaceText {
                            face: face
                            text: root.shortDuration(appRow.modelData.seconds)
                            color: face.inkSecondary
                            font.family: face.fontNumbers
                            font.features: ({ "tnum": 1 })
                            size: 11.5
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: rows.compact ? 3 : 4
                        radius: height / 2
                        color: face.fill
                        Rectangle {
                            width: parent.width * Math.min(1, appRow.modelData.seconds / Math.max(1, root.apps[0] ? root.apps[0].seconds : 1))
                            height: parent.height
                            radius: height / 2
                            color: face.accent
                        }
                    }
                }
            }
        }
    }
}
