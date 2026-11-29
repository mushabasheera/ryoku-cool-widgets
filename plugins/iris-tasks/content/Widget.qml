pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Ryoku.PluginKit.Singletons

// Tasks: an iRiS-style face over Errands. The circle ticks a task (and Errands
// follows); a click anywhere else opens Errands, where tasks are added and edited.
Item {
    id: root

    // ── host-set ────────────────────────────────────────────────────────────
    property var pluginApi
    property var screen
    property bool active: false
    property string density: "compact"
    property real s: 1
    property real widthBudget: 0
    property color accentColor: Theme.accent
    property bool accentFromHost: true

    // ── service + settings ──────────────────────────────────────────────────
    readonly property var svc: pluginApi ? pluginApi.mainInstance : null
    readonly property var cfg: pluginApi && pluginApi.pluginSettings ? pluginApi.pluginSettings : ({})
    readonly property string size: ["small", "medium", "large"].indexOf(root.cfg.size) >= 0 ? root.cfg.size : "medium"
    readonly property bool small: root.size === "small"
    readonly property bool medium: root.size === "medium"
    readonly property bool large: root.size === "large"
    readonly property bool minimal: root.cfg.style === "minimal"
    readonly property bool showDone: root.cfg.showDone ?? true
    readonly property bool listDots: root.cfg.listDots ?? true
    readonly property real plateOpacity: Math.max(0, Math.min(1, Number(root.cfg.plate ?? 0.26)))
    // Glass tint: the theme surface colour (what the QS bar is made of); "iris" = neutral black.
    readonly property color tintBase: (root.cfg.tint ?? "theme") === "iris" ? "#101018" : Scheme.base
    readonly property real cornerRadius: Math.max(0, Math.min(40, Number(root.cfg.radius ?? 30)))

    // ── iRiS metrics ────────────────────────────────────────────────────────
    readonly property real unit: 170
    readonly property real gutter: 16
    readonly property real pad: 16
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
    implicitWidth: !root.onThisScreen ? 0 : root.small ? root.unit : root.unit * 2 + root.gutter
    implicitHeight: !root.onThisScreen ? 0 : root.large ? root.unit * 2 + root.gutter : root.unit

    // ── iRiS palette ────────────────────────────────────────────────────────
    readonly property color ink: "#f5f5f7"
    readonly property color inkSecondary: Qt.rgba(ink.r, ink.g, ink.b, 0.66)
    readonly property color inkTertiary: Qt.rgba(ink.r, ink.g, ink.b, 0.5)
    readonly property color fill: Qt.rgba(ink.r, ink.g, ink.b, 0.12)
    readonly property color fillHover: Qt.rgba(ink.r, ink.g, ink.b, 0.18)
    readonly property color fillActive: Qt.rgba(ink.r, ink.g, ink.b, 0.30)
    readonly property color hairline: Qt.rgba(ink.r, ink.g, ink.b, 0.10)
    readonly property color accent: root.accentFromHost ? root.accentColor : "#8ab4f8"
    function onFill(c) {
        const l = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
        return l > 0.55 ? "#1c1c1e" : "#ffffff";
    }
    readonly property string fontMain: "Roboto Flex"
    readonly property string iconFont: "Material Symbols Rounded"

    // ── data ────────────────────────────────────────────────────────────────
    readonly property var rows: root.svc ? root.svc.topTasks : []
    readonly property int pending: root.svc ? root.svc.pendingCount : 0
    readonly property bool multiList: root.svc ? root.svc.lists.length > 1 : false
    readonly property var picked: root.svc ? root.svc.selectedList : null
    // Dots only matter while several lists share the face.
    readonly property bool showDots: root.multiList && root.picked === null && root.listDots
    readonly property string listTitle: root.picked ? root.picked.name
        : !root.svc || root.svc.lists.length === 0 ? "Tasks"
        : root.svc.lists.length === 1 ? root.svc.lists[0].name : "All lists"
    readonly property var entries: {
        const open = root.rows.filter(t => !t.done);
        const fin = root.showDone ? root.rows.filter(t => t.done) : [];
        return open.concat(fin);
    }
    readonly property string emptyText: !root.svc || !root.svc.loaded ? ""
        : !root.svc.available ? "Open Errands to make a list"
        : root.rows.length > 0 ? "All done" : "Nothing yet"

    function openApp() {
        if (root.svc)
            root.svc.openApp();
    }

    // ── building blocks ─────────────────────────────────────────────────────
    component Glyph: Text {
        property real iconSize: 18
        property bool filled: false
        font.family: root.iconFont
        font.pixelSize: iconSize
        font.variableAxes: ({ "FILL": filled ? 1 : 0, "wght": 500 })
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
    }

    component Label: Text {
        property real size: 13
        font.family: root.fontMain
        font.pixelSize: size
        color: root.ink
        elide: Text.ElideRight
        maximumLineCount: 1
        style: root.minimal ? Text.Raised : Text.Normal
        styleColor: Qt.rgba(0, 0, 0, 0.45)
    }

    component Action: Rectangle {
        id: act
        property string glyph: "open_in_new"
        property color tint: root.ink
        signal activated()
        implicitWidth: 32
        implicitHeight: 32
        radius: height / 2
        color: actArea.containsMouse ? root.fillHover : root.fill
        scale: actArea.pressed ? 0.94 : 1
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 120 } }
        Glyph {
            anchors.centerIn: parent
            text: act.glyph
            filled: true
            iconSize: 17
            color: act.tint
        }
        MouseArea {
            id: actArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: act.activated()
        }
    }

    // The list name. With several lists, a click (or the wheel) steps
    // All lists -> each list -> All lists; the choice is remembered.
    component ListPicker: Item {
        id: picker
        readonly property bool canPick: root.multiList || root.picked !== null
        implicitHeight: 24
        implicitWidth: pickRow.implicitWidth + 12
        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: -6
            radius: height / 2
            color: pickArea.containsMouse && picker.canPick ? root.fillHover : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        RowLayout {
            id: pickRow
            anchors.fill: parent
            spacing: 5
            Rectangle {
                visible: root.picked !== null && root.picked.color !== ""
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: 3.5
                color: root.picked && root.picked.color ? root.picked.color : "transparent"
            }
            Label {
                Layout.fillWidth: true
                text: root.listTitle
                size: 13
                font.weight: Font.DemiBold
            }
            Glyph {
                visible: picker.canPick
                text: "unfold_more"
                iconSize: 15
                color: pickArea.containsMouse ? root.accent : root.inkTertiary
            }
        }
        MouseArea {
            id: pickArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: picker.canPick ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: picker.canPick ? root.svc.cycleList(1) : root.openApp()
            onWheel: (wheel) => {
                if (picker.canPick)
                    root.svc.cycleList(wheel.angleDelta.y > 0 ? -1 : 1);
            }
        }
    }

    component Header: RowLayout {
        spacing: 6
        property real figure: 22
        Glyph {
            text: "checklist"
            filled: true
            iconSize: 17
            color: root.accent
        }
        ListPicker { Layout.fillWidth: true }
        Label {
            text: root.pending
            size: parent.figure
            font.weight: Font.Bold
            font.features: ({ "tnum": 1 })
            color: root.accent
        }
    }

    component Task: Item {
        id: task
        required property var modelData
        implicitHeight: 26

        // The task's text opens Errands too (the ListView would eat the click).
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openApp()
        }

        RowLayout {
            anchors.fill: parent
            spacing: 9
            Rectangle {
                id: check
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                radius: width / 2
                color: task.modelData.done ? root.accent : "transparent"
                border.width: task.modelData.done ? 0 : 1.6
                border.color: checkArea.containsMouse ? root.accent : root.fillActive
                Behavior on color { ColorAnimation { duration: 140 } }
                Glyph {
                    anchors.centerIn: parent
                    visible: task.modelData.done
                    text: "check"
                    iconSize: 14
                    color: root.onFill(root.accent)
                }
                // A bigger hit area than the circle, so the tick is easy to land.
                MouseArea {
                    id: checkArea
                    anchors.centerIn: parent
                    width: 30
                    height: 30
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.svc) root.svc.setDone(task.modelData, !task.modelData.done)
                }
            }
            Label {
                Layout.fillWidth: true
                text: task.modelData.text
                color: task.modelData.done ? root.inkTertiary : root.ink
                font.strikeout: task.modelData.done
            }
            Rectangle {
                visible: root.showDots
                Layout.preferredWidth: 6
                Layout.preferredHeight: 6
                radius: 3
                color: task.modelData.color || root.inkTertiary
            }
        }
    }

    // Not a ListView: the desktop host refuses to drag a tile pressed on a
    // Flickable, so the list is a plain clipped column scrolled by the wheel.
    component Tasks: Item {
        id: box
        clip: true
        property real offset: 0
        readonly property real maxOffset: Math.max(0, col.implicitHeight - box.height)
        onMaxOffsetChanged: box.offset = Math.min(box.offset, box.maxOffset)
        Column {
            id: col
            width: parent.width
            y: -box.offset
            spacing: 7
            Behavior on y { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Repeater {
                model: root.entries
                Task { width: col.width }
            }
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: (wheel) => {
                box.offset = Math.max(0, Math.min(box.maxOffset, box.offset - wheel.angleDelta.y / 120 * 33));
            }
        }
        Rectangle {
            visible: box.offset < box.maxOffset
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 14
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        Label {
            visible: root.entries.length === 0
            anchors.top: parent.top
            width: parent.width
            text: root.emptyText
            color: root.inkTertiary
            size: 12.5
        }
    }

    // ── plate + click-through to Errands ────────────────────────────────────
    GlassBackdrop {
        anchors.fill: parent
        visible: !root.minimal && (root.cfg.blur ?? true)
        radius: root.cornerRadius
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.minimal
        radius: root.cornerRadius
        color: Qt.rgba(root.tintBase.r, root.tintBase.g, root.tintBase.b, root.plateOpacity)
        border.width: 1
        border.color: bgArea.containsMouse ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.16)
        Behavior on border.color { ColorAnimation { duration: 140 } }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.08) }
                GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.06) }
            }
        }
    }
    // Lowest layer: any click that is not a tick opens Errands.
    MouseArea {
        id: bgArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.openApp()
    }

    // ── small ───────────────────────────────────────────────────────────────
    ColumnLayout {
        visible: root.small
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 8
        Header { Layout.fillWidth: true; figure: 22 }
        Tasks { Layout.fillWidth: true; Layout.fillHeight: true }
    }

    // ── medium ──────────────────────────────────────────────────────────────
    RowLayout {
        visible: root.medium
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 16
        ColumnLayout {
            Layout.preferredWidth: (root.width - root.pad * 2) * 0.26
            Layout.fillWidth: false
            Layout.fillHeight: true
            spacing: 0
            Glyph {
                Layout.alignment: Qt.AlignLeft
                text: "checklist"
                filled: true
                iconSize: 22
                color: root.accent
            }
            Label {
                text: root.pending
                size: 38
                font.weight: Font.Bold
                font.features: ({ "tnum": 1 })
                color: root.accent
            }
            ListPicker { Layout.fillWidth: true }
            Item { Layout.fillHeight: true }
            Action {
                glyph: "add"
                tint: root.accent
                onActivated: root.openApp()
            }
        }
        Tasks {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }

    // ── large ───────────────────────────────────────────────────────────────
    ColumnLayout {
        visible: root.large
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 10
        Header { Layout.fillWidth: true; figure: 26 }
        Tasks { Layout.fillWidth: true; Layout.fillHeight: true }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Action {
                glyph: "add"
                tint: root.accent
                onActivated: root.openApp()
            }
            Label {
                Layout.fillWidth: true
                text: "New task in Errands"
                color: root.accent
                size: 13
                font.weight: Font.DemiBold
            }
        }
    }
}
