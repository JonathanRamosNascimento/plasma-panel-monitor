import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import "metrics.js" as Metrics

Item {
    id: ring

    property var value: null
    property bool colorByLoad: true
    property real thickness: Math.max(2.5, width * 0.1)
    readonly property real filled: value === null ? 0 : Metrics.clamp(value)

    implicitWidth: 32
    implicitHeight: 32

    component Arc: ShapePath {
        property real sweep: 360
        fillColor: "transparent"
        strokeWidth: ring.thickness
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: ring.width / 2
            centerY: ring.height / 2
            radiusX: (ring.width - ring.thickness) / 2
            radiusY: radiusX
            startAngle: -90
            sweepAngle: sweep
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        Arc { strokeColor: Qt.alpha(Kirigami.Theme.textColor, 0.18) }
        Arc {
            sweep: 360 * ring.filled
            strokeColor: ring.filled === 0 ? "transparent"
                : ring.colorByLoad ? Qt.hsla(Metrics.hue(ring.filled), 0.78, 0.48, 1)
                                   : Kirigami.Theme.highlightColor
        }
    }
}
