import QtQuick
import org.kde.kirigami as Kirigami
import "metrics.js" as Metrics

// Barra horizontal ou vertical (value de 0 a 1).
Rectangle {
    id: bar

    property var value: null
    property bool vertical: false
    property bool colorByLoad: true
    readonly property real filled: value === null ? 0 : Metrics.clamp(value)

    implicitWidth: vertical ? 6 : 60
    implicitHeight: vertical ? 24 : 6
    radius: Math.min(width, height) / 2
    color: Qt.alpha(Kirigami.Theme.textColor, 0.18)

    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: bar.vertical ? parent.width
             : bar.filled > 0 ? Math.max(bar.height, bar.width * bar.filled) : 0
        height: !bar.vertical ? parent.height
              : bar.filled > 0 ? Math.max(2, bar.height * bar.filled) : 0
        radius: bar.radius
        color: bar.colorByLoad ? Qt.hsla(Metrics.hue(bar.filled), 0.78, 0.48, 1)
                               : Kirigami.Theme.highlightColor
    }
}
