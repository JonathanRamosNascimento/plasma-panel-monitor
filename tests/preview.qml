// Renderiza os estilos da barra e a janela com os sensores reais desta máquina:
//   QT_QPA_PLATFORM=offscreen QT_QPA_PLATFORMTHEME=kde QT_QUICK_CONTROLS_STYLE=org.kde.desktop \
//       qml6 tests/preview.qml -- /caminho/saida.png
import QtQuick
import org.kde.kirigami as Kirigami
import "../package/contents/ui"
import "../package/contents/ui/metrics.js" as Metrics

Window {
    id: window
    width: Math.max(820, full.implicitWidth) + 20
    height: strips.height + full.implicitHeight + 40
    visible: true
    color: Kirigami.Theme.backgroundColor

    readonly property var keys: ["cpu", "cputemp", "ram", "gpu0", "gpu1", "gpu1.vram", "disk", "diskio", "net"]

    Hub {
        id: hub
        panelKeys: window.keys
        detailed: true
        interval: 500
    }

    Item {
        id: scene
        anchors.fill: parent

        Rectangle { anchors.fill: parent; color: window.color }

        Column {
            id: strips
            x: 10
            y: 10
            spacing: 8
            Repeater {
                model: Metrics.STYLES
                Rectangle {
                    required property var modelData
                    width: compact.width
                    height: 36
                    color: "transparent"
                    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.15)
                    CompactView {
                        id: compact
                        width: implicitWidth
                        height: 36
                        style: parent.modelData.key
                        items: Metrics.panelModel(window.keys, hub.devices, hub.values, hub.history)
                    }
                }
            }
        }

        FullView {
            id: full
            x: 10
            y: strips.height + 30
            width: implicitWidth
            height: implicitHeight
            devices: hub.devices
            values: hub.values
            history: hub.history
        }
    }

    Timer {
        interval: 14000
        running: true
        onTriggered: scene.grabToImage(result => {
            result.saveToFile(Qt.application.arguments[Qt.application.arguments.length - 1])
            Qt.quit()
        })
    }
}
