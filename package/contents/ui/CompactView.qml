import QtQuick
import org.kde.kirigami as Kirigami
import "metrics.js" as Metrics

// O que aparece na barra. "text" e "bars" empilham em linhas; os outros estilos
// põem um item ao lado do outro usando a altura toda.
Item {
    id: view

    property var items: [] // saída de Metrics.panelModel
    property string style: "bars"
    property bool showLabels: true
    property bool colorByLoad: true

    readonly property int fontSize: Math.max(8, Math.min(12, Math.floor(height * 0.30)))
    readonly property bool stacked: style === "text" || style === "bars"
    readonly property int rows: stacked
        ? Math.max(1, Math.min(items.length, Math.floor(height / 15))) : 1

    // Larguras fixas pelo maior texto possível, para a barra não tremer.
    readonly property int labelWidth: Math.ceil(items.reduce(
        (width, item) => Math.max(width, boldMetrics.advanceWidth(item.label)), 0))
    readonly property int valueWidth: Math.ceil(plainMetrics.advanceWidth("100%"))
    readonly property int rateWidth: Math.ceil(plainMetrics.advanceWidth("L 999M"))

    implicitWidth: (items.length ? grid.implicitWidth : empty.implicitWidth)
        + Kirigami.Units.smallSpacing * 2

    FontMetrics { id: plainMetrics; font.family: Kirigami.Theme.defaultFont.family; font.pixelSize: view.fontSize }
    FontMetrics { id: boldMetrics; font.family: Kirigami.Theme.defaultFont.family; font.pixelSize: view.fontSize; font.bold: true }

    Text {
        id: empty
        anchors.centerIn: parent
        visible: view.items.length === 0
        text: "Monitor"
        color: Kirigami.Theme.textColor
        font.pixelSize: view.fontSize
    }

    Grid {
        id: grid
        anchors.centerIn: parent
        flow: Grid.TopToBottom
        rows: view.rows
        rowSpacing: 1
        columnSpacing: view.stacked ? Kirigami.Units.largeSpacing * 1.5 : Kirigami.Units.largeSpacing
        verticalItemAlignment: Grid.AlignVCenter

        // O modelo é a quantidade, não a lista: assim os itens não são
        // recriados a cada atualização.
        Repeater {
            model: view.items.length

            PanelItem {
                required property int index
                item: view.items[index] || ({ label: "", kind: "level", fraction: null, text: "", series: [], lines: [] })
                view: grid.parent
            }
        }
    }
}
