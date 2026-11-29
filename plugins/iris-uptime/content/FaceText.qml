import QtQuick

// iRiS FaceText: Roboto Flex, medium weight, one line.
Text {
    required property var face
    property real size: 13
    property int weight: Font.Medium
    color: face.ink
    font.family: face.fontMain
    font.pixelSize: Math.round(size)
    font.weight: weight
    elide: Text.ElideRight
    maximumLineCount: 1
    style: face.clear ? Text.Raised : Text.Normal
    styleColor: Qt.rgba(0, 0, 0, 0.4)
}
