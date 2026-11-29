import QtQuick

// iRiS FaceFigure: a large light numeral with tabular figures.
Text {
    required property var face
    property real size: 40
    color: face.ink
    font.family: face.fontNumbers
    font.pixelSize: Math.round(size)
    font.weight: face.figureWeight
    font.features: ({ "tnum": 1 })
    font.letterSpacing: Math.round(-size * 0.03)
    maximumLineCount: 1
    style: face.clear ? Text.Raised : Text.Normal
    styleColor: Qt.rgba(0, 0, 0, 0.4)
}
