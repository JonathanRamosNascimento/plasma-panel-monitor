import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// Gráfico de linha com os últimos valores (de 0 a 1), o mais novo à direita.
Rectangle {
    id: chart

    property var series: [] // uma lista de valores por linha
    property var colors: [Kirigami.Theme.highlightColor, Kirigami.Theme.positiveTextColor]
    property int points: 60

    implicitWidth: 80
    implicitHeight: 32
    radius: 3
    color: Qt.alpha(Kirigami.Theme.textColor, 0.08)
    clip: true

    function line(values) {
        var step = width / (points - 1)
        var start = width - step * (values.length - 1)
        return values.map((v, i) => Qt.point(start + i * step,
            height - 1 - Math.max(0, Math.min(1, v)) * (height - 2)))
    }

    function area(values) {
        var path = line(values)
        if (path.length < 2) return []
        return [Qt.point(path[0].x, height)].concat(path, Qt.point(path[path.length - 1].x, height))
    }

    Repeater {
        model: chart.series.length

        Shape {
            id: shape
            required property int index
            readonly property var values: chart.series[index] || []
            readonly property color tint: chart.colors[index % chart.colors.length]
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            visible: values.length > 1

            ShapePath {
                strokeColor: "transparent"
                fillColor: Qt.alpha(shape.tint, 0.22)
                PathPolyline { path: chart.area(shape.values) }
            }
            ShapePath {
                strokeColor: shape.tint
                strokeWidth: 1.3
                fillColor: "transparent"
                PathPolyline { path: chart.line(shape.values) }
            }
        }
    }
}
