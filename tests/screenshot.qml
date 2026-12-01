// Gera a captura do README com uma máquina de exemplo: nada daqui vem de
// sensores reais (veja o comando no README).
import QtQuick
import org.kde.kirigami as Kirigami
import "../package/contents/ui"
import "../package/contents/ui/metrics.js" as Metrics

Window {
    id: window
    width: full.width + 48
    height: full.y + full.height + 24
    visible: true
    color: "#16181b"

    readonly property var keys: ["cpu", "ram", "gpu1", "disk", "net"]
    readonly property var devices: ({
        gpus: [{ key: "gpu0", name: "Alder Lake [Intel Iris Xe]", vendor: "intel" },
               { key: "gpu1", name: "AD107M [GeForce RTX 4060]", vendor: "nvidia" }],
        disks: ["root"], interfaces: ["wlan0"], cores: Array.from({ length: 16 }, (x, i) => i),
        fans: ["fan1", "fan2"], diskTemps: ["ssd"]
    })

    readonly property real gib: 1073741824
    readonly property var values: {
        var v = {
            "cpu/all/usage": 34, "cpu/all/averageTemperature": 58, "cpu/all/maximumTemperature": 66,
            "cpu/all/averageFrequency": 3600, "cpu/all/maximumFrequency": 4700,
            "cpu/loadaverages/loadaverage1": 1.82, "cpu/loadaverages/loadaverage5": 1.41,
            "cpu/loadaverages/loadaverage15": 1.07,
            "memory/physical/used": 19.8 * gib, "memory/physical/total": 32 * gib,
            "memory/physical/usedPercent": 62, "memory/physical/application": 14.2 * gib,
            "memory/physical/cache": 8.1 * gib, "memory/physical/buffer": 0.2 * gib,
            "memory/swap/used": 0.9 * gib, "memory/swap/total": 8 * gib,
            "disk/all/usedPercent": 78, "disk/all/read": 4400000, "disk/all/write": 1150000,
            "disk/root/name": "System", "disk/root/used": 372 * gib, "disk/root/total": 476 * gib,
            "gpu/gpu0/usage": 18, "gpu/gpu0/video": 6, "gpu/gpu0/coreFrequency": 600,
            "gpu/gpu1/usage": 91, "gpu/gpu1/usedVram": 5.9 * gib, "gpu/gpu1/totalVram": 8 * gib,
            "gpu/gpu1/temperature": 72, "gpu/gpu1/power": 84, "gpu/gpu1/coreFrequency": 2310,
            "network/all/download": 2500000, "network/all/upload": 190000,
            "network/all/totalDownload": 3.2 * gib, "network/all/totalUpload": 0.4 * gib,
            "network/wlan0/ipv4address": "192.0.2.10", "network/wlan0/signal": 72,
            "os/system/uptime": 277200, "fan1": 2400, "fan2": 2500, "ssd": 44
        }
        var cores = [72, 18, 55, 12, 40, 8, 91, 22, 33, 15, 64, 9, 28, 17, 47, 11]
        cores.forEach((load, i) => v["cpu/cpu" + i + "/usage"] = load)
        return v
    }
    readonly property var history: {
        var series = {}, n = 0
        for (var id in values) {
            if (!Metrics.keepsHistory(id)) continue
            n++
            series[id] = []
            for (var i = 0; i < 60; i++)
                series[id].push(Math.max(0, values[id] * (0.75 + 0.2 * Math.sin(i / 4 + n)
                                                          + 0.05 * Math.sin(i * 1.7 + n))))
        }
        return series
    }

    Item {
        id: scene
        anchors.fill: parent

        Rectangle { anchors.fill: parent; color: window.color }

        Column {
            id: strips
            x: 24
            y: 20
            spacing: 8

            Repeater {
                model: Metrics.STYLES

                Row {
                    id: strip
                    required property var modelData
                    spacing: 12

                    Text {
                        width: 80
                        anchors.verticalCenter: parent.verticalCenter
                        text: strip.modelData.title
                        color: "#a1a5aa"
                    }
                    Rectangle {
                        width: compact.width + 16
                        height: 44
                        radius: 8
                        color: Kirigami.Theme.backgroundColor
                        CompactView {
                            id: compact
                            anchors.centerIn: parent
                            width: implicitWidth
                            height: 36
                            style: strip.modelData.key
                            items: Metrics.panelModel(window.keys, window.devices, window.values, window.history)
                        }
                    }
                }
            }
        }

        Rectangle {
            x: full.x
            y: full.y
            width: full.width
            height: full.height
            radius: 8
            color: Kirigami.Theme.backgroundColor
        }
        FullView {
            id: full
            x: 24
            y: strips.y + strips.height + 20
            width: implicitWidth
            height: implicitHeight
            devices: window.devices
            values: window.values
            history: window.history
        }
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: scene.grabToImage(result => {
            result.saveToFile(Qt.application.arguments[Qt.application.arguments.length - 1])
            Qt.quit()
        })
    }
}
