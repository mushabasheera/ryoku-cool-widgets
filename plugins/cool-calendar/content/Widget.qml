pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

// iRiS Calendar, as a plugin: month grid + next event, opens GNOME Calendar.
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
    readonly property string size: ["small", "medium", "large"].indexOf(root.cfg.size) >= 0 ? root.cfg.size : "medium"
    readonly property int weekStart: root.cfg.weekStart === "sunday" ? 0 : 1
    readonly property bool adjacent: root.cfg.adjacent ?? true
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
    property int monthShift: 0
    // Scroll browses months; after a while untouched it drifts back to today.
    property real wheelAcc: 0
    function step(n) {
        root.monthShift += n;
        backHome.restart();
    }
    Timer {
        id: backHome
        interval: 30000
        onTriggered: root.monthShift = 0
    }
    readonly property var viewing: new Date(root.today.getFullYear(), root.today.getMonth() + root.monthShift, 1)
    readonly property string monthName: root.locale.standaloneMonthName(root.viewing.getMonth())
    readonly property var nextEvent: root.svc ? (root.svc.upcoming(7)[0] ?? null) : null

    // 42 cells, weeks starting on weekStart.
    readonly property var cells: {
        const y = root.viewing.getFullYear(), m = root.viewing.getMonth();
        const lead = (new Date(y, m, 1).getDay() - root.weekStart + 7) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(y, m, 1 - lead + i);
            out.push({
                date: d,
                day: d.getDate(),
                current: d.getMonth() === m,
                today: d.toDateString() === root.today.toDateString()
            });
        }
        return out;
    }

    function when(e) {
        const s = new Date(e.start);
        const day0 = new Date(root.today.getFullYear(), root.today.getMonth(), root.today.getDate());
        const diff = Math.round((new Date(s.getFullYear(), s.getMonth(), s.getDate()) - day0) / 86400000);
        const dayName = diff <= 0 ? "Today" : diff === 1 ? "Tomorrow" : root.locale.toString(s, "ddd d MMM");
        return e.allDay ? dayName + " · All day" : dayName + " · " + root.locale.toString(s, "HH:mm");
    }

    GlassFace {
        id: face
        anchors.fill: parent
        cfg: root.cfg
        size: root.size
        hostAccent: root.accentColor
        hostAccentOn: root.accentFromHost
        app: "org.gnome.Calendar"

        // Wheel or touchpad: down = next month, up = previous. A plain MouseArea
        // that takes no buttons, so clicks still open Calendar and drags still move.
        MouseArea {
            anchors.fill: parent
            anchors.margins: -face.padding
            acceptedButtons: Qt.NoButton
            onWheel: (wheel) => {
                root.wheelAcc += wheel.angleDelta.y;
                if (Math.abs(root.wheelAcc) >= 120) {
                    root.step(root.wheelAcc > 0 ? -1 : 1);
                    root.wheelAcc = 0;
                }
            }
        }

        component MonthGrid: ColumnLayout {
            id: grid
            property real cellText: 10.5
            property bool dots: false
            property bool header: true
            spacing: 2
            RowLayout {
                visible: grid.header
                Layout.fillWidth: true
                spacing: 4
                FaceText {
                    face: face
                    text: root.monthName
                    color: face.highlight
                    size: grid.cellText + 2
                    weight: Font.DemiBold
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    visible: root.viewing.getFullYear() !== root.today.getFullYear()
                    text: root.viewing.getFullYear()
                    color: face.inkTertiary
                    size: grid.cellText + 2
                }
            }
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                rowSpacing: 0
                columnSpacing: 0
                Repeater {
                    model: 7
                    FaceText {
                        required property int index
                        face: face
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        horizontalAlignment: Text.AlignHCenter
                        text: root.locale.dayName((root.weekStart + index) % 7, Locale.NarrowFormat).toUpperCase()
                        color: face.inkTertiary
                        size: grid.cellText - 1
                        weight: Font.DemiBold
                    }
                }
                Repeater {
                    model: root.cells
                    Item {
                        id: cell
                        required property var modelData
                        readonly property bool busy: grid.dots && cell.modelData.current && root.svc
                            && root.svc.busyDays[root.svc.key(cell.modelData.date)] === true
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 1
                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width, parent.height) * 0.9
                            height: width
                            radius: width / 2
                            visible: cell.modelData.today
                            color: face.highlight
                        }
                        FaceText {
                            face: face
                            anchors.centerIn: parent
                            visible: cell.modelData.current || root.adjacent
                            text: cell.modelData.day
                            color: cell.modelData.today ? face.onFill(face.highlight)
                                : cell.modelData.current ? face.ink : face.inkTertiary
                            size: grid.cellText
                            weight: cell.modelData.today ? Font.Bold : Font.Medium
                            font.family: face.fontNumbers
                            font.features: ({ "tnum": 1 })
                        }
                        Rectangle {
                            visible: cell.busy && !cell.modelData.today
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            width: 4
                            height: 4
                            radius: 2
                            color: face.accent
                        }
                    }
                }
            }
        }

        component EventLine: RowLayout {
            id: line
            property var event: null
            spacing: 8
            Rectangle {
                Layout.preferredWidth: 3
                Layout.fillHeight: true
                radius: 1.5
                color: line.event && line.event.color ? line.event.color : face.accent
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: line.event ? line.event.title : ""
                    size: 12.5
                    weight: Font.DemiBold
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: line.event ? root.when(line.event) : ""
                    color: face.inkSecondary
                    size: 11.5
                }
            }
        }

        MonthGrid {
            visible: face.small
            anchors.fill: parent
            cellText: 10
        }

        RowLayout {
            visible: face.medium
            anchors.fill: parent
            spacing: 14
            ColumnLayout {
                Layout.fillWidth: false
                Layout.preferredWidth: face.contentWidth * 0.36
                Layout.maximumWidth: face.contentWidth * 0.36
                Layout.fillHeight: true
                spacing: 0
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.locale.toString(root.today, "dddd")
                    color: face.highlight
                    size: 13
                    weight: Font.DemiBold
                }
                Figure {
                    face: face
                    Layout.fillWidth: true
                    text: root.today.getDate()
                    size: 46
                }
                Item { Layout.fillHeight: true }
                EventLine {
                    visible: root.nextEvent !== null
                    Layout.fillWidth: true
                    event: root.nextEvent
                }
                FaceText {
                    face: face
                    visible: root.nextEvent === null
                    Layout.fillWidth: true
                    text: "No events this week"
                    color: face.inkTertiary
                    size: 12
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                }
            }
            MonthGrid {
                Layout.fillWidth: true
                Layout.fillHeight: true
                cellText: 10
                dots: true
            }
        }

        ColumnLayout {
            visible: face.large
            anchors.fill: parent
            spacing: 8
            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                FaceText {
                    face: face
                    text: root.monthName
                    color: face.highlight
                    size: 18
                    weight: Font.Bold
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.viewing.getFullYear()
                    color: face.inkTertiary
                    size: 18
                }
                Repeater {
                    model: [
                        { glyph: "today", shift: 0, shown: root.monthShift !== 0 },
                        { glyph: "chevron_left", shift: -1, shown: true },
                        { glyph: "chevron_right", shift: 1, shown: true }
                    ]
                    Rectangle {
                        id: nav
                        required property var modelData
                        visible: nav.modelData.shown
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        radius: 14
                        color: navArea.containsMouse ? face.fillHover : face.fillQuiet
                        Glyph {
                            face: face
                            anchors.centerIn: parent
                            text: nav.modelData.glyph
                            filled: false
                            iconSize: 18
                            color: face.inkSecondary
                        }
                        MouseArea {
                            id: navArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: nav.modelData.shift === 0 ? (root.monthShift = 0) : root.step(nav.modelData.shift)
                        }
                    }
                }
            }
            MonthGrid {
                Layout.fillWidth: true
                Layout.fillHeight: true
                header: false
                cellText: 13.5
                dots: true
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: face.hairline
            }
            EventLine {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                visible: root.nextEvent !== null
                event: root.nextEvent
            }
            FaceText {
                face: face
                visible: root.nextEvent === null
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                text: "No events this week"
                color: face.inkTertiary
                size: 12.5
            }
        }
    }
}
