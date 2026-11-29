import QtQuick
import QtQuick.Layouts

// iRiS FaceHeader: a filled glyph and a label in the accent, optional trailing note.
RowLayout {
    id: root
    required property var face
    property string glyph: ""
    property string text: ""
    property string trailing: ""
    property color tint: face.accent
    spacing: 5
    Glyph {
        face: root.face
        visible: root.glyph.length > 0
        text: root.glyph
        iconSize: 15
        color: root.tint
    }
    FaceText {
        face: root.face
        Layout.fillWidth: true
        text: root.text
        color: root.tint
        size: 12.5
        weight: Font.DemiBold
    }
    FaceText {
        face: root.face
        visible: root.trailing.length > 0
        text: root.trailing
        color: root.face.inkTertiary
        size: 11.5
    }
}
