import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "metrics.js" as Metrics
import "i18n.js" as I18n

// Janela com tudo: CPU, memória e discos à esquerda; GPUs, rede e sistema à direita.
Item {
    id: view

    property var devices: Metrics.classify([])
    property var values: ({})
    property var history: ({})
    property bool colorByLoad: true

    signal configureRequested()

    readonly property real maxHeight: Kirigami.Units.gridUnit * 36

    implicitWidth: Kirigami.Units.gridUnit * 40
    implicitHeight: Math.min(content.implicitHeight, maxHeight)
        + footer.implicitHeight + Kirigami.Units.largeSpacing * 3

    function v(id) {
        return values[id]
    }

    function fraction(value, total) {
        return Metrics.has(value) && Metrics.has(total) && total > 0 ? value / total : null
    }

    function percentSeries(id, total) {
        return [(history[id] || []).map(x => x / (total || 100))]
    }

    component Chart: Sparkline {
        Layout.fillWidth: true
        implicitHeight: Kirigami.Units.gridUnit * 2.5
    }

    PC3.ScrollView {
        id: scroll
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            bottom: footer.top
            margins: Kirigami.Units.largeSpacing
        }
        contentWidth: availableWidth
        QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

        RowLayout {
            id: content
            width: scroll.availableWidth
            spacing: Kirigami.Units.gridUnit

            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                spacing: Kirigami.Units.gridUnit

                Section {
                    title: "CPU"
                    detail: view.devices.cores.length ? I18n.tr("%1 cores", view.devices.cores.length) : ""
                    headline: Metrics.percent(view.v("cpu/all/usage"))

                    Chart { series: view.percentSeries("cpu/all/usage") }
                    Row {
                        id: cores
                        Layout.fillWidth: true
                        spacing: 2
                        Repeater {
                            model: view.devices.cores.length
                            LevelBar {
                                required property int index
                                vertical: true
                                width: Math.max(2, (cores.width - cores.spacing * (view.devices.cores.length - 1))
                                                   / view.devices.cores.length)
                                height: Kirigami.Units.gridUnit * 1.6
                                radius: 1
                                colorByLoad: view.colorByLoad
                                value: view.fraction(view.v("cpu/cpu" + view.devices.cores[index] + "/usage"), 100)
                            }
                        }
                    }
                    Facts {
                        pairs: [
                            [I18n.tr("Temperature"), Metrics.temperature(view.v("cpu/all/averageTemperature"))],
                            [I18n.tr("Max"), Metrics.temperature(view.v("cpu/all/maximumTemperature"))],
                            [I18n.tr("Frequency"), Metrics.frequency(view.v("cpu/all/averageFrequency"))],
                            [I18n.tr("Peak"), Metrics.frequency(view.v("cpu/all/maximumFrequency"))]
                        ]
                    }
                    Facts {
                        pairs: [[I18n.tr("Load 1, 5 and 15 min"), ["1", "5", "15"].every(
                            n => Metrics.has(view.v("cpu/loadaverages/loadaverage" + n)))
                            ? ["1", "5", "15"].map(n => Metrics.number(view.v("cpu/loadaverages/loadaverage" + n), 2)).join(" / ")
                            : "—"]]
                    }
                }

                Section {
                    title: I18n.tr("Memory")
                    headline: Metrics.percent(view.v("memory/physical/usedPercent"))

                    Chart { series: view.percentSeries("memory/physical/usedPercent") }
                    Meter {
                        label: "RAM"
                        valueText: I18n.tr("%1 of %2", Metrics.size(view.v("memory/physical/used")),
                                           Metrics.size(view.v("memory/physical/total")))
                        value: view.fraction(view.v("memory/physical/used"), view.v("memory/physical/total"))
                        colorByLoad: view.colorByLoad
                    }
                    Meter {
                        visible: view.v("memory/swap/total") > 0
                        label: "Swap"
                        valueText: I18n.tr("%1 of %2", Metrics.size(view.v("memory/swap/used")),
                                           Metrics.size(view.v("memory/swap/total")))
                        value: view.fraction(view.v("memory/swap/used"), view.v("memory/swap/total"))
                        colorByLoad: view.colorByLoad
                    }
                    Facts {
                        pairs: [
                            [I18n.tr("Apps"), Metrics.size(view.v("memory/physical/application"))],
                            ["Cache", Metrics.size(view.v("memory/physical/cache"))],
                            ["Buffers", Metrics.size(view.v("memory/physical/buffer"))]
                        ]
                    }
                }

                Section {
                    title: I18n.tr("Disk")
                    headline: Metrics.percent(view.v("disk/all/usedPercent"))

                    Repeater {
                        model: view.devices.disks.length
                        Meter {
                            required property int index
                            readonly property string base: "disk/" + view.devices.disks[index] + "/"
                            label: view.v(base + "name") || view.devices.disks[index]
                            valueText: I18n.tr("%1 of %2", Metrics.size(view.v(base + "used")), Metrics.size(view.v(base + "total")))
                            value: view.fraction(view.v(base + "used"), view.v(base + "total"))
                            colorByLoad: view.colorByLoad
                        }
                    }
                    Chart {
                        series: Metrics.normalizeRates([view.history["disk/all/read"] || [],
                                                        view.history["disk/all/write"] || []])
                    }
                    Facts {
                        pairs: [
                            [I18n.tr("Read"), Metrics.speed(view.v("disk/all/read"))],
                            [I18n.tr("Write"), Metrics.speed(view.v("disk/all/write"))]
                        ]
                    }
                }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                spacing: Kirigami.Units.gridUnit

                Repeater {
                    model: view.devices.gpus.length

                    Section {
                        required property int index
                        readonly property var gpu: view.devices.gpus[index]
                        readonly property string base: "gpu/" + gpu.key + "/"

                        title: Metrics.gpuHeading(gpu)
                        detail: Metrics.gpuModel(gpu)
                        headline: Metrics.percent(view.v(base + "usage"))

                        Chart { series: view.percentSeries(base + "usage") }
                        Meter {
                            visible: view.v(base + "totalVram") > 0
                            label: I18n.tr("Video memory")
                            valueText: I18n.tr("%1 of %2", Metrics.size(view.v(base + "usedVram")),
                                               Metrics.size(view.v(base + "totalVram")))
                            value: view.fraction(view.v(base + "usedVram"), view.v(base + "totalVram"))
                            colorByLoad: view.colorByLoad
                        }
                        Facts {
                            pairs: [
                                [I18n.tr("Temperature"), Metrics.temperature(view.v(base + "temperature"))],
                                [I18n.tr("Power"), view.v(base + "power") > 0 ? Math.round(view.v(base + "power")) + " W" : "—"],
                                [I18n.tr("Frequency"), Metrics.frequency(view.v(base + "coreFrequency"))],
                                [I18n.tr("Video decoding"), Metrics.percent(view.v(base + "video"))]
                            ]
                        }
                    }
                }

                Section {
                    title: I18n.tr("Network")

                    Chart {
                        series: Metrics.normalizeRates([view.history["network/all/download"] || [],
                                                        view.history["network/all/upload"] || []])
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        PC3.Label {
                            text: "↓ " + Metrics.speed(view.v("network/all/download"))
                            color: Kirigami.Theme.highlightColor
                            Layout.fillWidth: true
                        }
                        PC3.Label {
                            text: "↑ " + Metrics.speed(view.v("network/all/upload"))
                            color: Kirigami.Theme.positiveTextColor
                        }
                    }
                    Facts {
                        pairs: [
                            [I18n.tr("Downloaded"), Metrics.size(view.v("network/all/totalDownload"))],
                            [I18n.tr("Uploaded"), Metrics.size(view.v("network/all/totalUpload"))]
                        ]
                    }
                    Repeater {
                        model: view.devices.interfaces.length
                        Facts {
                            required property int index
                            readonly property string name: view.devices.interfaces[index]
                            readonly property string base: "network/" + name + "/"
                            pairs: [
                                [name, view.v(base + "ipv4address") || I18n.tr("connected")],
                                [I18n.tr("Signal"), view.v(base + "signal") > 0 ? Math.round(view.v(base + "signal")) + "%" : "—"]
                            ]
                        }
                    }
                }

                Section {
                    title: I18n.tr("System")

                    Facts { pairs: [[I18n.tr("Uptime"), Metrics.uptime(view.v("os/system/uptime"))]] }
                    Facts {
                        pairs: view.devices.fans.map((id, i) => [I18n.tr("Fan %1", i + 1),
                            Metrics.has(view.v(id)) ? Math.round(view.v(id)) + " RPM" : "—"])
                    }
                    Facts {
                        pairs: view.devices.diskTemps.map((id, i) => [
                            view.devices.diskTemps.length > 1 ? "SSD " + (i + 1) : "SSD",
                            Metrics.temperature(view.v(id))])
                    }
                }
            }
        }
    }

    RowLayout {
        id: footer
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: Kirigami.Units.largeSpacing
        }
        Item { Layout.fillWidth: true }
        PC3.Button {
            icon.name: "configure"
            text: I18n.tr("Configure panel")
            onClicked: view.configureRequested()
        }
    }
}
