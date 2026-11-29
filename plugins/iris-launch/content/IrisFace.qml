pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Ryoku.PluginKit.Singletons

// The iRiS face, rebuilt for a Ryoku plugin: the 170px unit and 16px gutter,
// the glass plate with its rim, the palette and the type. A click anywhere a
// child does not take opens `app` (a Flatpak id).
Item {
    id: face

    property var cfg: ({})
    property color hostAccent: "transparent"
    property bool hostAccentOn: false
    property string size: "small"
    property string app: ""
    property real padding: 16
    default property alias content: body.data
    // A click that no child took: opens `app`, and lets the widget react too.
    signal clicked()
    // Press and hold (0.7 s) on the face.
    signal held()

    readonly property bool small: face.size === "small"
    readonly property bool medium: face.size === "medium"
    readonly property bool large: face.size === "large"

    // ── geometry (iRiS: unit 170, gutter 16) ────────────────────────────────
    readonly property real unit: 170
    readonly property real gutter: 16
    implicitWidth: face.small ? face.unit : face.unit * 2 + face.gutter
    implicitHeight: face.large ? face.unit * 2 + face.gutter : face.unit
    readonly property real radius: Math.max(0, Math.min(40, Number(face.cfg.radius ?? 30)))
    readonly property real innerRadius: Math.max(6, face.radius - face.padding)
    readonly property real contentWidth: face.width - face.padding * 2

    // ── palette (sampled from the iRiS faces on this desktop) ───────────────
    readonly property color ink: Qt.rgba(Scheme.onSurface.r, Scheme.onSurface.g, Scheme.onSurface.b, 0.86)
    readonly property color inkSecondary: Qt.rgba(ink.r, ink.g, ink.b, 0.66)
    readonly property color inkTertiary: Qt.rgba(ink.r, ink.g, ink.b, 0.46)
    readonly property color fill: Qt.rgba(ink.r, ink.g, ink.b, 0.12)
    readonly property color fillQuiet: Qt.rgba(ink.r, ink.g, ink.b, 0.07)
    readonly property color fillHover: Qt.rgba(ink.r, ink.g, ink.b, 0.18)
    readonly property color fillActive: Qt.rgba(ink.r, ink.g, ink.b, 0.30)
    readonly property color hairline: Qt.rgba(ink.r, ink.g, ink.b, 0.12)
    // Glass tint: the theme's surface colour (what the QS bar is made of), live
    // with theme changes; "iris" keeps the neutral iRiS black.
    readonly property color tintBase: (face.cfg.tint ?? "theme") === "iris" ? "#101018" : Scheme.base
    readonly property color accent: face.hostAccentOn ? face.hostAccent : "#4074dc"
    readonly property color highlight: face.hostAccentOn ? face.hostAccent : "#a168db"
    readonly property color danger: "#e67e80"
    function onFill(c) {
        const l = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
        return l > 0.6 ? "#1c1c1e" : "#ffffff";
    }

    // ── type (iRiS: Roboto Flex, light figures) ─────────────────────────────
    readonly property string fontMain: "Roboto Flex"
    readonly property string fontNumbers: "Roboto Flex"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int figureWeight: Font.Light

    function launch() {
        if (face.app.length > 0)
            Quickshell.execDetached(["flatpak", "run", face.app]);
    }

    // ── plate: glass (default) or clear ─────────────────────────────────────
    readonly property bool clear: face.cfg.style === "clear"
    readonly property real plateOpacity: Math.max(0, Math.min(1, Number(face.cfg.plate ?? 0.26)))
    GlassBackdrop {
        anchors.fill: parent
        visible: !face.clear && (face.cfg.blur ?? true)
        radius: face.radius
    }
    Rectangle {
        anchors.fill: parent
        visible: !face.clear
        radius: face.radius
        color: Qt.rgba(face.tintBase.r, face.tintBase.g, face.tintBase.b, face.plateOpacity)
        border.width: 1
        border.color: clickArea.containsMouse && face.app.length > 0
            ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.16)
        Behavior on border.color { ColorAnimation { duration: 160 } }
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

    MouseArea {
        id: clickArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: face.app.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
        // A long press is its own gesture: it fires held() and swallows the click.
        pressAndHoldInterval: 700
        property bool wasHeld: false
        onPressed: clickArea.wasHeld = false
        onPressAndHold: {
            clickArea.wasHeld = true;
            face.held();
        }
        onClicked: {
            if (clickArea.wasHeld)
                return;
            face.clicked();
            face.launch();
        }
    }

    Item {
        id: body
        anchors.fill: parent
        anchors.margins: face.padding
    }
}
