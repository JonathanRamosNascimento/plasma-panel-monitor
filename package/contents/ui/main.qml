import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import "metrics.js" as Metrics
import "i18n.js" as I18n

PlasmoidItem {
    id: root

    readonly property var panelKeys: Plasmoid.configuration.panelItems.split(",").filter(k => k !== "")
    readonly property var panelModel: Metrics.panelModel(panelKeys, hub.devices, hub.values, hub.history)

    toolTipMainText: I18n.tr("System monitor")
    toolTipSubText: panelModel.map(item => item.label + " " + (item.kind === "rate"
        ? item.lines.map(l => l.symbol + " " + l.text).join("  ") : item.text)).join("\n")

    Hub {
        id: hub
        panelKeys: root.panelKeys
        detailed: root.expanded
        interval: Plasmoid.configuration.intervalSeconds * 1000
    }

    compactRepresentation: MouseArea {
        Layout.minimumWidth: compact.implicitWidth
        Layout.preferredWidth: compact.implicitWidth
        onClicked: root.expanded = !root.expanded

        CompactView {
            id: compact
            anchors.fill: parent
            items: root.panelModel
            style: Plasmoid.configuration.style
            showLabels: Plasmoid.configuration.showLabels
            colorByLoad: Plasmoid.configuration.colorByLoad
        }
    }

    fullRepresentation: FullView {
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        devices: hub.devices
        values: hub.values
        history: hub.history
        colorByLoad: Plasmoid.configuration.colorByLoad
        onConfigureRequested: Plasmoid.internalAction("configure").trigger()
    }
}
