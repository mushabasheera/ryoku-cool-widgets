pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts
import QtQuick.Effects

// iRiS-style Now Playing: art, track, progress and controls for any MPRIS player. Click to bring the player forward, scroll to switch players.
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

    readonly property var player: root.svc ? root.svc.player : null
    readonly property bool has: root.player !== null
    readonly property string art: {
        const u = root.has ? String(root.player.trackArtUrl || "") : "";
        return u.startsWith("file://") || u.startsWith("data:") ? u : "";
    }
    // Only trust a player that reports a length and a position inside it
    // (Firefox, for one, sometimes sends neither and the estimate runs wild).
    readonly property bool timed: root.has && root.player.lengthSupported && root.player.positionSupported
        && root.player.length > 1 && root.player.position > 0 && root.player.position < root.player.length
    readonly property real progress: root.timed ? root.player.position / root.player.length : 0
    function clock(s) {
        s = Math.max(0, Math.floor(s || 0));
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), x = s % 60;
        return (h > 0 ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(x).padStart(2, "0");
    }

    component Button: Item {
        id: btn
        property string glyph: ""
        property bool primary: false
        property bool enabledHere: true
        signal tapped()
        implicitWidth: btn.primary ? 40 : 30
        implicitHeight: implicitWidth
        opacity: btn.enabledHere ? 1 : 0.35
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: btn.primary ? face.ink : hit.pressed ? face.fillActive : hit.containsMouse ? face.fillHover : "transparent"
            scale: hit.pressed ? 0.92 : 1
            Behavior on scale { NumberAnimation { duration: 120 } }
        }
        Glyph {
            face: face
            anchors.centerIn: parent
            text: btn.glyph
            iconSize: btn.primary ? 22 : 20
            color: btn.primary ? face.onFill(face.ink) : face.ink
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            enabled: btn.enabledHere
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.tapped()
        }
    }

    component Cover: Rectangle {
        radius: 18
        color: face.fill
        clip: true
        Image {
            id: coverImg
            anchors.fill: parent
            source: root.art
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        Item {
            id: coverMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Rectangle { anchors.fill: parent; radius: 18 }
        }
        MultiEffect {
            anchors.fill: parent
            source: coverImg
            visible: root.art !== "" && coverImg.status === Image.Ready
            maskEnabled: true
            maskSource: coverMask
        }
        Glyph {
            face: face
            anchors.centerIn: parent
            visible: root.art === "" || coverImg.status !== Image.Ready
            text: "music_note"
            iconSize: 40
            color: face.inkTertiary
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
        onClicked: if (root.has && root.player.canRaise) root.player.raise()

        MouseArea {
            anchors.fill: parent
            anchors.margins: -face.padding
            acceptedButtons: Qt.NoButton
            property real acc: 0
            onWheel: wheel => {
                acc += wheel.angleDelta.y;
                if (Math.abs(acc) >= 120) {
                    root.svc.cycle(acc > 0 ? -1 : 1);
                    acc = 0;
                }
            }
        }

        // Nothing playing
        ColumnLayout {
            anchors.fill: parent
            visible: !root.has
            spacing: 6
            FaceHeader { face: face; Layout.fillWidth: true; glyph: "music_note"; text: "Now Playing" }
            Item { Layout.fillHeight: true }
            FaceText { face: face; Layout.fillWidth: true; text: "Nothing playing"; size: 15; weight: Font.DemiBold }
            FaceText { face: face; Layout.fillWidth: true; text: "Play something in any app"; color: face.inkSecondary; size: 12 }
        }

        // Small: title, artist and play
        ColumnLayout {
            anchors.fill: parent
            visible: root.has && root.small
            spacing: 2
            RowLayout {
                Layout.fillWidth: true
                Cover { Layout.preferredWidth: 52; Layout.preferredHeight: 52; radius: 12 }
                Item { Layout.fillWidth: true }
                Button {
                    glyph: root.has && root.player.isPlaying ? "pause" : "play_arrow"
                    primary: true
                    enabledHere: root.has && root.player.canTogglePlaying
                    onTapped: root.player.togglePlaying()
                }
            }
            Item { Layout.fillHeight: true }
            FaceText { face: face; Layout.fillWidth: true; text: root.has ? root.player.trackTitle || root.player.identity : ""; size: 13; weight: Font.DemiBold }
            FaceText { face: face; Layout.fillWidth: true; text: root.has ? root.player.trackArtist || "" : ""; color: face.inkSecondary; size: 11.5 }
            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 6
                implicitHeight: 3
                radius: 1.5
                color: face.fill
                Rectangle { width: parent.width * root.progress; height: parent.height; radius: 1.5; color: face.accent }
            }
        }

        // Medium: cover on the left, the rest on the right
        RowLayout {
            anchors.fill: parent
            visible: root.has && !root.small
            spacing: 16
            Cover {
                Layout.preferredWidth: parent.height
                Layout.preferredHeight: parent.height
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 2
                FaceHeader {
                    face: face
                    Layout.fillWidth: true
                    glyph: root.has && root.player.isPlaying ? "graphic_eq" : "music_note"
                    text: root.has ? root.player.identity : "Now Playing"
                    trailing: root.svc && root.svc.players.length > 1 ? (root.svc.players.indexOf(root.player) + 1) + "/" + root.svc.players.length : ""
                }
                Item { Layout.fillHeight: true }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.has ? root.player.trackTitle || "Unknown title" : ""
                    size: 15
                    weight: Font.DemiBold
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                FaceText {
                    face: face
                    Layout.fillWidth: true
                    text: root.has ? root.player.trackArtist || "" : ""
                    color: face.inkSecondary
                    size: 12
                }
                Item { Layout.fillHeight: true }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 4
                    radius: 2
                    color: face.fill
                    visible: root.timed
                    Rectangle { width: parent.width * root.progress; height: parent.height; radius: 2; color: face.accent }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    FaceText {
                        face: face
                        text: root.timed ? root.clock(root.player.position) : ""
                        color: face.inkTertiary
                        size: 10.5
                        font.features: ({ "tnum": 1 })
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        glyph: "skip_previous"
                        enabledHere: root.has && root.player.canGoPrevious
                        onTapped: root.player.previous()
                    }
                    Button {
                        glyph: root.has && root.player.isPlaying ? "pause" : "play_arrow"
                        primary: true
                        enabledHere: root.has && root.player.canTogglePlaying
                        onTapped: root.player.togglePlaying()
                    }
                    Button {
                        glyph: "skip_next"
                        enabledHere: root.has && root.player.canGoNext
                        onTapped: root.player.next()
                    }
                    Item { Layout.fillWidth: true }
                    FaceText {
                        face: face
                        text: root.timed ? root.clock(root.player.length) : ""
                        color: face.inkTertiary
                        size: 10.5
                        font.features: ({ "tnum": 1 })
                    }
                }
            }
        }
    }
}
