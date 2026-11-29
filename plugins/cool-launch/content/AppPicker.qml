pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

// The Quick Launch picker: a small window listing every app with a check circle.
// Ticks save straight away (in the order you tick them); "Most used" clears the
// picks and goes back to the week's most used apps.
FloatingWindow {
    id: win
    required property var svc
    required property var face
    property int slots: 8

    title: "Quick Launch apps"
    implicitWidth: 440
    implicitHeight: 620
    minimumSize: Qt.size(360, 420)
    color: Qt.rgba(win.face.tintBase.r * 0.85, win.face.tintBase.g * 0.85, win.face.tintBase.b * 0.85, 1)

    // While the picker is open, ticks edit this working list.
    property var picked: []
    onVisibleChanged: if (visible) {
        win.picked = win.svc.pinned ? win.svc.apps.map(e => e.id) : [];
        search.text = "";
        search.forceActiveFocus();
    }
    function toggle(id) {
        const at = win.picked.indexOf(id);
        const next = win.picked.slice();
        if (at >= 0)
            next.splice(at, 1);
        else
            next.push(id);
        win.picked = next;
        win.svc.setPins(next);
    }

    readonly property var all: {
        const list = DesktopEntries.applications.values.filter(e => !e.noDisplay && e.name);
        const seen = {}, out = [];
        for (const e of list) {
            if (seen[e.id])
                continue;
            seen[e.id] = true;
            out.push(e);
        }
        out.sort((a, b) => a.name.localeCompare(b.name));
        return out;
    }
    readonly property var shown: {
        const q = search.text.trim().toLowerCase();
        const match = win.all.filter(e => q === "" || e.name.toLowerCase().includes(q)
            || String(e.genericName || "").toLowerCase().includes(q) || e.id.toLowerCase().includes(q));
        const on = win.picked.map(id => match.find(e => e.id === id)).filter(e => e);
        return on.concat(match.filter(e => win.picked.indexOf(e.id) < 0));
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Glyph { face: win.face; text: "apps"; iconSize: 20; color: win.face.accent }
            FaceText { face: win.face; text: "Quick Launch"; size: 16; weight: Font.DemiBold; Layout.fillWidth: true }
            FaceText {
                face: win.face
                text: win.picked.length === 0 ? "Most used" : win.picked.length + " picked"
                color: win.face.inkSecondary
                size: 12
            }
        }
        FaceText {
            face: win.face
            Layout.fillWidth: true
            text: win.picked.length === 0
                ? "Showing your most used apps. Tick apps to choose them yourself."
                : "The first " + win.slots + " ticked show on the widget, in the order you ticked them."
            color: win.face.inkTertiary
            size: 11.5
            wrapMode: Text.Wrap
            maximumLineCount: 2
        }

        // Search
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 38
            radius: 19
            color: win.face.fill
            border.width: search.activeFocus ? 1 : 0
            border.color: win.face.accent
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 8
                Glyph { face: win.face; text: "search"; iconSize: 18; color: win.face.inkSecondary }
                TextInput {
                    id: search
                    Layout.fillWidth: true
                    color: win.face.ink
                    font.family: win.face.fontMain
                    font.pixelSize: 14
                    selectByMouse: true
                    Keys.onEscapePressed: win.visible = false
                    clip: true
                    Text {
                        visible: search.text === ""
                        text: "Search apps"
                        color: win.face.inkTertiary
                        font: search.font
                    }
                }
            }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            model: win.shown
            boundsBehavior: Flickable.StopAtBounds
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property int order: win.picked.indexOf(row.modelData.id)
                readonly property bool on: row.order >= 0
                width: list.width
                height: 46
                radius: 12
                color: hit.pressed ? win.face.fillActive : hit.containsMouse ? win.face.fillHover : row.on ? win.face.fillQuiet : "transparent"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 12
                    spacing: 12
                    Image {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        sourceSize.width: 56
                        sourceSize.height: 56
                        source: Quickshell.iconPath(row.modelData.icon || "", "application-x-executable")
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        FaceText { face: win.face; Layout.fillWidth: true; text: row.modelData.name; size: 13; weight: Font.DemiBold }
                        FaceText {
                            face: win.face
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: row.modelData.genericName || ""
                            color: win.face.inkTertiary
                            size: 11
                        }
                    }
                    FaceText {
                        face: win.face
                        visible: row.on
                        text: row.order < win.slots ? "#" + (row.order + 1) : "hidden"
                        color: row.order < win.slots ? win.face.inkSecondary : win.face.inkTertiary
                        size: 11
                    }
                    Rectangle {
                        implicitWidth: 22
                        implicitHeight: 22
                        radius: 11
                        color: row.on ? win.face.accent : "transparent"
                        border.width: row.on ? 0 : 1.5
                        border.color: win.face.inkTertiary
                        Glyph {
                            face: win.face
                            anchors.centerIn: parent
                            visible: row.on
                            text: "check"
                            iconSize: 16
                            color: win.face.onFill(win.face.accent)
                        }
                    }
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.toggle(row.modelData.id)
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Rectangle {
                implicitWidth: resetText.implicitWidth + 32
                implicitHeight: 36
                radius: 18
                color: resetHit.containsMouse ? win.face.fillHover : win.face.fill
                opacity: win.picked.length > 0 ? 1 : 0.4
                FaceText { id: resetText; face: win.face; anchors.centerIn: parent; text: "Use most used"; size: 12.5 }
                MouseArea {
                    id: resetHit
                    anchors.fill: parent
                    enabled: win.picked.length > 0
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        win.picked = [];
                        win.svc.setPins([]);
                    }
                }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 92
                implicitHeight: 36
                radius: 18
                color: win.face.ink
                FaceText { face: win.face; anchors.centerIn: parent; text: "Done"; size: 12.5; weight: Font.DemiBold; color: win.face.onFill(win.face.ink) }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.visible = false
                }
            }
        }
    }
}
