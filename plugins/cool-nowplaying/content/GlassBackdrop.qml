pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Quickshell
import Quickshell.Io

// Frosted glass like the iRiS faces: this monitor's wallpaper image (from
// ryogami's outputs.json), cut to where this widget sits, blurred and clipped
// to the card. Read only. Live wallpapers get no blur (see pick()).
Item {
    id: glass

    property real radius: 30
    property real blur: 1.0

    readonly property string home: Quickshell.env("HOME")
    readonly property string cfgHome: Quickshell.env("XDG_CONFIG_HOME") || (glass.home + "/.config")
    readonly property string cacheHome: Quickshell.env("XDG_CACHE_HOME") || (glass.home + "/.cache")
    property var outputs: ({})
    property string still: ""
    // The monitor this card is drawn on (the desktop layer is one window per screen).
    readonly property string screenName: glass.QsWindow.window && glass.QsWindow.window.screen
        ? glass.QsWindow.window.screen.name : ""

    function expand(p) { return String(p || "").replace(/^~(?=\/)/, glass.home); }

    // ryogami's per-output wallpaper: { "<output>": { path, type }, "*": {...} }
    FileView {
        path: glass.cacheHome + "/ryogami/outputs.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { glass.outputs = JSON.parse(text()); } catch (e) {}
        }
    }
    onOutputsChanged: glass.pick()
    onScreenNameChanged: glass.pick()
    function pick() {
        const out = glass.outputs[glass.screenName] || glass.outputs["*"];
        // Only a still image lines up with the screen. Wallpaper Engine scenes and
        // videos are framed differently from their thumbnails, so they get no blur.
        if (!out || !out.path || out.type === "we" || out.type === "video") {
            glass.still = "";
            return;
        }
        glass.still = "file://" + glass.expand(out.path);
    }
    readonly property bool active: glass.still !== ""

    // Where the card sits on its screen. mapToItem is not a binding, so it is
    // polled while shown; only a real change moves the image.
    property point at: Qt.point(0, 0)
    Timer {
        interval: 60
        running: glass.visible && glass.still !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const p = glass.mapToItem(null, 0, 0);
            if (Math.abs(p.x - glass.at.x) > 0.5 || Math.abs(p.y - glass.at.y) > 0.5)
                glass.at = Qt.point(p.x, p.y);
        }
    }

    Item {
        id: cut
        anchors.fill: parent
        visible: false
        layer.enabled: true
        clip: true
        Image {
            x: -glass.at.x
            y: -glass.at.y
            width: glass.Window.width > 0 ? glass.Window.width : 2560
            height: glass.Window.height > 0 ? glass.Window.height : 1440
            source: glass.still
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
        }
    }
    Rectangle {
        id: mask
        anchors.fill: parent
        radius: glass.radius
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: parent
        visible: glass.still !== ""
        source: cut
        blurEnabled: true
        blur: glass.blur
        blurMax: 48
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: mask
    }
}
