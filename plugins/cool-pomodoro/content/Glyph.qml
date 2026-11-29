import QtQuick

// A Material Symbols Rounded glyph, set up exactly like the shell's MaterialSymbol
// (regular weight, optical size 24, FILL axis, no hinting) so icons match iRiS.
Text {
    required property var face
    property real iconSize: 18
    property bool filled: true
    font.family: face.iconFont
    font.pixelSize: Math.round(iconSize)
    font.weight: Font.Normal
    font.hintingPreference: Font.PreferNoHinting
    font.variableAxes: ({ "FILL": filled ? 1 : 0, "opsz": 24 })
    renderType: Text.NativeRendering
    color: face.ink
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
