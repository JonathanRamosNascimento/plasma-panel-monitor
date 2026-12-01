import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "metrics.js" as Metrics
import "i18n.js" as I18n

KCM.SimpleKCM {
    id: page

    property string cfg_panelItems
    property string cfg_panelItemsDefault
    property string cfg_style
    property string cfg_styleDefault
    property alias cfg_showLabels: showLabels.checked
    property bool cfg_showLabelsDefault
    property alias cfg_colorByLoad: colorByLoad.checked
    property bool cfg_colorByLoadDefault
    property alias cfg_intervalSeconds: interval.value
    property int cfg_intervalSecondsDefault

    property var devices: discovery.devices
    readonly property var options: Metrics.options(devices)
    readonly property alias model: rows
    readonly property var selectedKeys: cfg_panelItems.split(",").filter(k => k !== "")

    // Marcados primeiro, na ordem salva; depois o restante.
    function load() {
        var known = options.map(o => o.key)
        var chosen = selectedKeys.filter(k => known.indexOf(k) >= 0)
        var rest = known.filter(k => chosen.indexOf(k) < 0)
        rows.clear()
        chosen.concat(rest).forEach(key => rows.append({
            key: key, title: options[known.indexOf(key)].title, selected: chosen.indexOf(key) >= 0
        }))
    }

    function serialize() {
        var keys = []
        for (var i = 0; i < rows.count; i++)
            if (rows.get(i).selected) keys.push(rows.get(i).key)
        // Preserva itens de um dispositivo ausente agora (ou ainda não descoberto).
        var known = options.map(o => o.key)
        return keys.concat(selectedKeys.filter(k => known.indexOf(k) < 0)).join(",")
    }

    function setSelected(index, value) {
        rows.setProperty(index, "selected", value)
        cfg_panelItems = serialize()
    }

    function moveRow(index, delta) {
        var target = index + delta
        if (target < 0 || target >= rows.count) return
        rows.move(index, target, 1)
        cfg_panelItems = serialize()
    }

    onOptionsChanged: load()
    onCfg_panelItemsChanged: if (cfg_panelItems !== serialize()) load()
    Component.onCompleted: load()

    ListModel { id: rows }
    Discovery { id: discovery }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Heading { level: 3; text: I18n.tr("Panel style") }

        Repeater {
            model: Metrics.STYLES

            RowLayout {
                id: choice
                required property var modelData
                readonly property var shown: page.selectedKeys.slice(0, 5)
                readonly property var example: Metrics.sample(shown, page.devices)
                spacing: Kirigami.Units.largeSpacing

                QQC2.RadioButton {
                    objectName: "style_" + choice.modelData.key
                    text: choice.modelData.title
                    checked: page.cfg_style === choice.modelData.key
                    onClicked: page.cfg_style = choice.modelData.key
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                }
                Rectangle {
                    Layout.preferredWidth: Math.min(preview.implicitWidth, Kirigami.Units.gridUnit * 26)
                    Layout.preferredHeight: 40
                    color: Kirigami.Theme.alternateBackgroundColor
                    radius: 4
                    clip: true

                    CompactView {
                        id: preview
                        width: implicitWidth
                        height: 36
                        anchors.verticalCenter: parent.verticalCenter
                        items: Metrics.panelModel(choice.shown, page.devices, choice.example.values, choice.example.history)
                        style: choice.modelData.key
                        showLabels: page.cfg_showLabels
                        colorByLoad: page.cfg_colorByLoad
                    }
                    MouseArea { anchors.fill: parent; onClicked: page.cfg_style = choice.modelData.key }
                }
            }
        }

        QQC2.CheckBox { id: showLabels; text: I18n.tr("Show names (CPU, RAM…)") }
        QQC2.CheckBox { id: colorByLoad; text: I18n.tr("Change color with usage (green → red)") }
        RowLayout {
            QQC2.Label { text: I18n.tr("Update every (seconds):") }
            QQC2.SpinBox { id: interval; from: 1; to: 10 }
        }

        Kirigami.Separator { Layout.fillWidth: true }
        Kirigami.Heading { level: 3; text: I18n.tr("What to show in the panel") }
        QQC2.Label {
            text: I18n.tr("The popup always shows everything. Arrows change the order in the panel.")
            opacity: 0.7
        }

        ColumnLayout {
            spacing: 0

            Repeater {
                model: rows

                RowLayout {
                    id: entry
                    required property int index
                    required property string key
                    required property string title
                    required property bool selected
                    objectName: "item_" + key

                    QQC2.CheckBox {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 24
                        text: entry.title
                        checked: entry.selected
                        onToggled: page.setSelected(entry.index, checked)
                    }
                    QQC2.ToolButton {
                        icon.name: "arrow-up"
                        enabled: entry.index > 0
                        onClicked: page.moveRow(entry.index, -1)
                    }
                    QQC2.ToolButton {
                        icon.name: "arrow-down"
                        enabled: entry.index < rows.count - 1
                        onClicked: page.moveRow(entry.index, 1)
                    }
                }
            }
        }

        QQC2.Label {
            visible: page.devices.gpus.some(g => g.vendor === "nvidia")
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: I18n.tr("Laptop: keeping the NVIDIA GPU in the panel queries it all the time, which may stop it from sleeping and drain the battery. If unchecked, it is only queried while the popup is open.")
        }
    }
}
