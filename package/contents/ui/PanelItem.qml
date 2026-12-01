import QtQuick
import org.kde.kirigami as Kirigami
import "metrics.js" as Metrics

// Um item da barra, desenhado conforme o estilo escolhido.
Loader {
    id: root

    property var item
    property var view // CompactView: estilo, tamanhos e opções

    readonly property bool isRate: item.kind === "rate"
    readonly property color valueColor: view.colorByLoad && item.fraction !== null && item.fraction > 0.5
        ? Qt.hsla(Metrics.hue(item.fraction), 0.9,
                  Kirigami.Theme.backgroundColor.hslLightness < 0.5 ? 0.62 : 0.32, 1)
        : Kirigami.Theme.textColor
    readonly property int tall: Math.max(18, view.height - 4)

    sourceComponent: view.style === "graph" ? graph
        : isRate ? (view.stacked ? rateLine : rateBlock)
        : view.style === "text" ? plain
        : view.style === "columns" ? columns
        : view.style === "rings" ? rings
        : bars

    component Label: Text {
        color: Kirigami.Theme.textColor
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: root.view.fontSize
        verticalAlignment: Text.AlignVCenter
    }
    component Name: Label {
        text: root.item.label
        font.bold: true
        opacity: 0.8
        visible: root.view.showLabels
    }
    component Value: Label {
        text: root.item.text
        color: root.valueColor
    }
    component Rate: Label {
        property int line: 0
        readonly property var reading: root.item.lines[line]
        text: reading ? reading.symbol + " " + reading.text : ""
        width: root.view.rateWidth
    }

    Component {
        id: plain
        Row {
            spacing: Kirigami.Units.smallSpacing
            Name { width: root.view.labelWidth }
            Value { width: root.view.valueWidth; horizontalAlignment: Text.AlignRight }
        }
    }

    Component {
        id: bars
        Row {
            spacing: Kirigami.Units.smallSpacing
            Name { width: root.view.labelWidth }
            LevelBar {
                anchors.verticalCenter: parent.verticalCenter
                width: root.view.fontSize * 3.2
                height: Math.max(4, Math.round(root.view.fontSize * 0.5))
                value: root.item.fraction
                colorByLoad: root.view.colorByLoad
            }
            Value { width: root.view.valueWidth; horizontalAlignment: Text.AlignRight }
        }
    }

    // Taxas nos estilos empilhados: tudo em uma linha.
    Component {
        id: rateLine
        Row {
            spacing: Kirigami.Units.smallSpacing
            Name { width: root.view.labelWidth }
            Rate { line: 0 }
            Rate { line: 1 }
        }
    }

    // Taxas nos estilos de altura cheia: duas linhas.
    Component {
        id: rateBlock
        Row {
            spacing: Kirigami.Units.smallSpacing
            Name { anchors.verticalCenter: parent.verticalCenter }
            Column {
                Rate { line: 0 }
                Rate { line: 1 }
            }
        }
    }

    Component {
        id: columns
        Row {
            spacing: Kirigami.Units.smallSpacing
            LevelBar {
                anchors.verticalCenter: parent.verticalCenter
                vertical: true
                width: 7
                height: root.tall - 4
                value: root.item.fraction
                colorByLoad: root.view.colorByLoad
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Name { width: Math.max(implicitWidth, root.view.valueWidth) }
                Value { width: root.view.valueWidth }
            }
        }
    }

    Component {
        id: rings
        Row {
            spacing: 3
            Ring {
                anchors.verticalCenter: parent.verticalCenter
                width: root.tall
                height: root.tall
                value: root.item.fraction
                colorByLoad: root.view.colorByLoad

                Label {
                    anchors.centerIn: parent
                    // Dentro do anel não cabe o símbolo de porcentagem.
                    text: root.item.text.replace("%", "")
                    color: root.valueColor
                    font.pixelSize: Math.max(8, Math.round(root.tall * 0.30))
                }
            }
            Name { anchors.verticalCenter: parent.verticalCenter }
        }
    }

    Component {
        id: graph
        Sparkline {
            width: Math.round(root.view.fontSize * (root.isRate ? (root.view.showLabels ? 9.5 : 6.5) : 5.5))
            height: root.tall
            points: 30
            series: root.item.series.map(s => s.slice(-30))
            colors: root.isRate || !root.view.colorByLoad
                ? [Kirigami.Theme.highlightColor, Kirigami.Theme.positiveTextColor]
                : [Qt.hsla(Metrics.hue(root.item.fraction || 0), 0.78, 0.48, 1)]

            Column {
                anchors.fill: parent
                anchors.leftMargin: 3
                anchors.rightMargin: 3

                Item {
                    width: parent.width
                    height: parent.height
                    visible: !root.isRate
                    Name { anchors.left: parent.left; anchors.top: parent.top }
                    Value { anchors.right: parent.right; anchors.bottom: parent.bottom; style: Text.Outline; styleColor: Qt.alpha(Kirigami.Theme.backgroundColor, 0.8) }
                }
            }

            Name {
                visible: root.isRate && root.view.showLabels
                anchors.left: parent.left
                anchors.leftMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                style: Text.Outline
                styleColor: Qt.alpha(Kirigami.Theme.backgroundColor, 0.8)
            }
            Column {
                visible: root.isRate
                anchors.right: parent.right
                anchors.rightMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                Rate { line: 0; width: implicitWidth; anchors.right: parent.right; style: Text.Outline; styleColor: Qt.alpha(Kirigami.Theme.backgroundColor, 0.8) }
                Rate { line: 1; width: implicitWidth; anchors.right: parent.right; style: Text.Outline; styleColor: Qt.alpha(Kirigami.Theme.backgroundColor, 0.8) }
            }
        }
    }
}
